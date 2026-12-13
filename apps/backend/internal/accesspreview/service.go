package accesspreview

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"net/http"
	"strings"
	"sync"

	"fitness_challenge/backend/internal/device"
)

const (
	Free    = "free"
	Premium = "premium"
)

type Service struct {
	DB *sql.DB

	mu   sync.RWMutex
	mode string
}

func New(sqlDB *sql.DB) *Service {
	return &Service{DB: sqlDB, mode: Premium}
}

func Parse(mode string) (string, error) {
	switch mode {
	case Free, Premium:
		return mode, nil
	default:
		return "", fmt.Errorf("invalid mode")
	}
}

// Resolve picks a device override, then that device's account override, then the global mode.
func Resolve(deviceMode, accountMode sql.NullString, global string) string {
	if parsed, ok := explicit(deviceMode); ok {
		return parsed
	}
	if parsed, ok := explicit(accountMode); ok {
		return parsed
	}
	parsed, err := Parse(global)
	if err != nil {
		return Free
	}
	return parsed
}

// Picture is the account's real premium next to a force, when one is on.
// Global free does not force anything. Global premium forces premium for
// every phone that does not set its own mode.
type Picture struct {
	Entitled bool
	Forced   bool
	Mode     string
	By       string
}

// Decision is what one phone is told. Forced false leaves its entitlement alone.
type Decision struct {
	Forced bool
	Mode   string
}

func PictureOf(deviceMode, accountMode, global string, entitled bool) Picture {
	decision, by := decide(storedMode(deviceMode), storedMode(accountMode), global)
	return Picture{
		Entitled: entitled,
		Forced:   decision.Forced,
		Mode:     decision.Mode,
		By:       by,
	}
}

func decide(deviceMode, accountMode sql.NullString, global string) (Decision, string) {
	if parsed, ok := explicit(deviceMode); ok {
		return Decision{Forced: true, Mode: parsed}, "device"
	}
	if parsed, ok := explicit(accountMode); ok {
		return Decision{Forced: true, Mode: parsed}, "account"
	}
	if global == Premium {
		return Decision{Forced: true, Mode: Premium}, "global"
	}
	return Decision{}, "global"
}

func storedMode(mode string) sql.NullString {
	parsed, err := Parse(mode)
	if err != nil {
		return sql.NullString{}
	}
	return sql.NullString{String: parsed, Valid: true}
}

func explicit(value sql.NullString) (string, bool) {
	if !value.Valid {
		return "", false
	}
	parsed, err := Parse(value.String)
	if err != nil {
		return "", false
	}
	return parsed, true
}

func (s *Service) ForRequest(r *http.Request) string {
	decision := s.DecisionFor(r)
	if !decision.Forced {
		return Free
	}
	return decision.Mode
}

func (s *Service) DecisionFor(r *http.Request) Decision {
	bearer := strings.TrimSpace(strings.TrimPrefix(r.Header.Get("Authorization"), "Bearer "))
	if bearer == "" {
		decision, _ := decide(sql.NullString{}, sql.NullString{}, s.Mode())
		return decision
	}
	var deviceMode, accountMode sql.NullString
	err := s.DB.QueryRowContext(r.Context(), `
		SELECT d.access_mode, COALESCE(u.access_mode, a.access_mode)
		FROM devices d
		LEFT JOIN users u ON u.id = d.user_id
		LEFT JOIN accounts a ON a.id = d.account_id
		WHERE d.token_hash = ? AND d.status = 'active'`, device.HashToken(bearer)).
		Scan(&deviceMode, &accountMode)
	if err != nil {
		decision, _ := decide(sql.NullString{}, sql.NullString{}, s.Mode())
		return decision
	}
	decision, _ := decide(deviceMode, accountMode, s.Mode())
	return decision
}

func (s *Service) SetDevice(ctx context.Context, id, mode string) error {
	return s.setScope(ctx, `UPDATE devices SET access_mode = ? WHERE id = ?`, `SELECT 1 FROM devices WHERE id = ?`, id, mode)
}

func (s *Service) SetAccount(ctx context.Context, id, mode string) error {
	return s.setScope(ctx, `UPDATE accounts SET access_mode = ? WHERE id = ?`, `SELECT 1 FROM accounts WHERE id = ?`, id, mode)
}

func (s *Service) SetUser(ctx context.Context, id, mode string) error {
	return s.setScope(ctx, `UPDATE users SET access_mode = ? WHERE id = ?`, `SELECT 1 FROM users WHERE id = ?`, id, mode)
}

func (s *Service) setScope(ctx context.Context, update, exists, id, mode string) error {
	var value any
	if mode == "" || mode == "inherit" {
		value = nil
	} else {
		parsed, err := Parse(mode)
		if err != nil {
			return err
		}
		value = parsed
	}
	result, err := s.DB.ExecContext(ctx, update, value, id)
	if err != nil {
		return err
	}
	affected, err := result.RowsAffected()
	if err != nil {
		return err
	}
	if affected > 0 {
		return nil
	}
	// MySQL reports zero when the stored value is already the one being saved.
	var one int
	err = s.DB.QueryRowContext(ctx, exists, id).Scan(&one)
	if errors.Is(err, sql.ErrNoRows) {
		return sql.ErrNoRows
	}
	return err
}

func (s *Service) Mode() string {
	s.mu.RLock()
	defer s.mu.RUnlock()
	if s.mode != Free {
		return Premium
	}
	return Free
}

func (s *Service) Reload(ctx context.Context) error {
	var mode string
	err := s.DB.QueryRowContext(ctx, `SELECT mode FROM access_preview WHERE id = 1`).Scan(&mode)
	if err != nil {
		return err
	}
	parsed, err := Parse(mode)
	if err != nil {
		parsed = Premium
	}
	s.mu.Lock()
	s.mode = parsed
	s.mu.Unlock()
	return nil
}

func (s *Service) Set(ctx context.Context, mode string) error {
	parsed, err := Parse(mode)
	if err != nil {
		return err
	}
	result, err := s.DB.ExecContext(ctx, `UPDATE access_preview SET mode = ? WHERE id = 1`, parsed)
	if err != nil {
		return err
	}
	affected, err := result.RowsAffected()
	if err != nil {
		return err
	}
	if affected == 0 {
		// MySQL reports zero when the stored value is already the one being saved.
		var one int
		err = s.DB.QueryRowContext(ctx, `SELECT 1 FROM access_preview WHERE id = 1`).Scan(&one)
		if err != nil && !errors.Is(err, sql.ErrNoRows) {
			return err
		}
		if errors.Is(err, sql.ErrNoRows) {
			if _, err := s.DB.ExecContext(ctx, `INSERT INTO access_preview (id, mode) VALUES (1, ?)`, parsed); err != nil {
				return err
			}
		}
	}
	s.mu.Lock()
	s.mode = parsed
	s.mu.Unlock()
	return nil
}
