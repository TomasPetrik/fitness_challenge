package payment

import (
	"testing"

	"fitness_challenge/backend/internal/gopay"
	"fitness_challenge/backend/internal/paymentsettings"
)

func TestEnvironmentForCreateHonoursFlag(t *testing.T) {
	settings := paymentsettings.NewTestService(true, gopay.Sandbox)
	view := paymentsettings.View{SandboxPaymentsEnabled: true, SandboxConfigured: true, ProductionConfigured: true}
	env, err := environmentForCreate(view, settings)
	if err != nil || env != gopay.Sandbox {
		t.Fatalf("want sandbox, got %v %v", env, err)
	}
	view.SandboxPaymentsEnabled = false
	env, err = environmentForCreate(view, settings)
	if err != nil || env != gopay.Production {
		t.Fatalf("want production when flag off, got %v %v", env, err)
	}
}

func TestRejectCustomerGoPayHints(t *testing.T) {
	if err := rejectCustomerGoPayHints([]byte(`{"product_id":"x","sandbox":true}`)); err == nil {
		t.Fatal("customer sandbox hint must be rejected")
	}
	if err := rejectCustomerGoPayHints([]byte(`{"product_id":"x"}`)); err != nil {
		t.Fatal(err)
	}
}