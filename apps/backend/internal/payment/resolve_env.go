package payment

import (
	"encoding/json"
	"errors"
	"fmt"

	"fitness_challenge/backend/internal/gopay"
	"fitness_challenge/backend/internal/paymentsettings"
)

var errUnknownPayment = errors.New("unknown gopay payment")

func rejectCustomerGoPayHints(raw json.RawMessage) error {
	if len(raw) == 0 {
		return nil
	}
	var probe map[string]json.RawMessage
	if err := json.Unmarshal(raw, &probe); err != nil {
		return nil
	}
	for _, key := range []string{
		"gopay_environment", "gopay_env", "environment", "sandbox",
		"use_sandbox", "test_mode", "payment_environment",
	} {
		if _, ok := probe[key]; ok {
			return fmt.Errorf("client cannot choose gopay environment")
		}
	}
	return nil
}

func environmentForCreate(view paymentsettings.View, settings *paymentsettings.Service) (gopay.Environment, error) {
	if settings == nil || !view.ProductionConfigured {
		return "", errors.New("gopay not configured")
	}
	env, err := settings.CreateEnvironment(view.SandboxConfigured)
	if err != nil {
		return "", err
	}
	if env == gopay.Sandbox && !view.SandboxConfigured {
		return gopay.Production, nil
	}
	// Flag off always yields production even if DB were stale.
	if !view.SandboxPaymentsEnabled && env == gopay.Sandbox {
		return gopay.Production, nil
	}
	return env, nil
}