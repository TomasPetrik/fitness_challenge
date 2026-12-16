package paymentsettings

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"sync"

	"fitness_challenge/backend/internal/gopay"
)

type Service struct {
	DB *sql.DB

	mu                    sync.RWMutex
	sandboxPaymentsEnable bool
	activeEnvironment     gopay.Environment
}

type View struct {
	SandboxPaymentsEnabled bool
	ActiveEnvironment      gopay.Environment
	SandboxConfigured      bool
	ProductionConfigured   bool
	TestModeActive         bool
}

// NewTestService builds an in-memory settings row for unit tests.
func NewTestService(sandboxEnabled bool, env gopay.Environment) *Service {
	return &Service{sandboxPaymentsEnable: sandboxEnabled, activeEnvironment: env}
}

func (s *Service) Reload(ctx context.Context) error {
	var sandboxEnabled int
	var env string
	err := s.DB.QueryRowContext(ctx, `
		SELECT sandbox_payments_enabled, create_environment
		FROM payment_settings WHERE id = 1`).Scan(&sandboxEnabled, &env)
	if err != nil {
		return err
	}
	parsed, err := gopay.ParseEnvironment(env)
	if err != nil {
		parsed = gopay.Production
	}
	s.mu.Lock()
	s.sandboxPaymentsEnable = sandboxEnabled == 1
	s.activeEnvironment = parsed
	s.mu.Unlock()
	return nil
}

func (s *Service) View(sandboxConfigured, productionConfigured bool) View {
	s.mu.RLock()
	defer s.mu.RUnlock()
	active := gopay.Production
	if s.sandboxPaymentsEnable {
		active = s.activeEnvironment
		if active == gopay.Sandbox && !sandboxConfigured {
			active = gopay.Production
		}
	}
	return View{
		SandboxPaymentsEnabled: s.sandboxPaymentsEnable,
		ActiveEnvironment:      active,
		SandboxConfigured:      sandboxConfigured,
		ProductionConfigured:   productionConfigured,
		TestModeActive:         active == gopay.Sandbox,
	}
}

// CreateEnvironment picks the GoPay realm for a newly created payment.
func (s *Service) CreateEnvironment(sandboxConfigured bool) (gopay.Environment, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	if !s.sandboxPaymentsEnable {
		return gopay.Production, nil
	}
	env := s.activeEnvironment
	if env == gopay.Sandbox {
		if !sandboxConfigured {
			return gopay.Production, nil
		}
		return gopay.Sandbox, nil
	}
	return gopay.Production, nil
}

func (s *Service) SetSandboxPaymentsEnabled(ctx context.Context, enabled bool, sandboxConfigured bool) error {
	if enabled && !sandboxConfigured {
		return fmt.Errorf("sandbox credentials are not configured")
	}
	value := 0
	if enabled {
		value = 1
	}
	result, err := s.DB.ExecContext(ctx, `
		UPDATE payment_settings SET sandbox_payments_enabled = ? WHERE id = 1`, value)
	if err != nil {
		return err
	}
	affected, err := result.RowsAffected()
	if err != nil {
		return err
	}
	if affected == 0 {
		var one int
		err = s.DB.QueryRowContext(ctx, `SELECT 1 FROM payment_settings WHERE id = 1`).Scan(&one)
		if err != nil && !errors.Is(err, sql.ErrNoRows) {
			return err
		}
		if errors.Is(err, sql.ErrNoRows) {
			if _, err := s.DB.ExecContext(ctx, `
				INSERT INTO payment_settings (id, sandbox_payments_enabled, create_environment)
				VALUES (1, ?, 'production')`, value); err != nil {
				return err
			}
		}
	}
	s.mu.Lock()
	s.sandboxPaymentsEnable = enabled
	if !enabled {
		s.activeEnvironment = gopay.Production
	}
	s.mu.Unlock()
	if !enabled {
		_, _ = s.DB.ExecContext(ctx, `UPDATE payment_settings SET create_environment = 'production' WHERE id = 1`)
	}
	return nil
}

func (s *Service) SetCreateEnvironment(ctx context.Context, env gopay.Environment, sandboxConfigured bool) error {
	s.mu.RLock()
	enabled := s.sandboxPaymentsEnable
	s.mu.RUnlock()
	if !enabled {
		return fmt.Errorf("sandbox payments are disabled")
	}
	if env == gopay.Sandbox && !sandboxConfigured {
		return fmt.Errorf("sandbox credentials are not configured")
	}
	if _, err := gopay.ParseEnvironment(string(env)); err != nil {
		return err
	}
	result, err := s.DB.ExecContext(ctx, `
		UPDATE payment_settings SET create_environment = ? WHERE id = 1`, string(env))
	if err != nil {
		return err
	}
	affected, err := result.RowsAffected()
	if err != nil {
		return err
	}
	if affected == 0 {
		var current string
		err = s.DB.QueryRowContext(ctx, `
			SELECT create_environment FROM payment_settings WHERE id = 1`).Scan(&current)
		if errors.Is(err, sql.ErrNoRows) {
			return errors.New("payment settings missing")
		}
		if err != nil {
			return err
		}
		if current != string(env) {
			return fmt.Errorf("payment settings could not be updated")
		}
	}
	s.mu.Lock()
	s.activeEnvironment = env
	s.mu.Unlock()
	return nil
}