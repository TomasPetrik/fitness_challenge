package payment

import (
	"context"
	"strings"
	"testing"

	"fitness_challenge/backend/internal/gopay"
)

func TestCreateRequiresDigitalContentConsent(t *testing.T) {
	_, err := (&Service{}).Create(context.Background(), "product", "a@b.c", "https://vorkaut.com/payment/success.html", false, CheckoutContext{TermsAccepted: true})
	if err == nil || err.Error() != "digital content consent required" {
		t.Fatalf("missing consent must be refused, got %v", err)
	}
}

func TestPaidMismatchDoesNotGrant(t *testing.T) {
	if Decide("PAID", 100, "EUR", 2900, "EUR") != OutcomeReject {
		t.Fatal("a different amount must not grant")
	}
	if Decide("AUTHORIZED", 2900, "EUR", 2900, "EUR") != OutcomePending {
		t.Fatal("authorized must stay pending")
	}
}

func TestRefundRevokesAndDuplicateEventKeepsItsOwnState(t *testing.T) {
	if Decide("REFUNDED", 2900, "EUR", 2900, "EUR") != OutcomeRevoke {
		t.Fatal("refund")
	}
	if Decide("PARTIALLY_REFUNDED", 2900, "EUR", 2900, "EUR") != OutcomeRevoke {
		t.Fatal("partial refund")
	}
	paid := fmtEvent(gopay.Payment{ID: 42, State: "PAID"})
	again := fmtEvent(gopay.Payment{ID: 42, State: "PAID"})
	refund := fmtEvent(gopay.Payment{ID: 42, State: "REFUNDED"})
	if paid != again {
		t.Fatal("the same state must stay one event")
	}
	if paid == refund {
		t.Fatal("a refund must not be hidden by the paid event")
	}
}

func TestProgramFileStaysWithTheCaller(t *testing.T) {
	if strings.Count(openForUserSQL, "user_id = ?") != 2 {
		t.Fatal("the file query must bind the signed-in user twice")
	}
	if strings.Contains(openForUserSQL, "user_id IS NULL") {
		t.Fatal("a program with no user must not open")
	}
}
