package payment

import "testing"

func TestDecide(t *testing.T) {
	if Decide("PAID", 2900, "EUR", 2900, "EUR") != OutcomeGrant {
		t.Fatal("paid")
	}
	if Decide("PAID", 100, "EUR", 2900, "EUR") != OutcomeReject {
		t.Fatal("wrong amount")
	}
	if Decide("PAID", 2900, "CZK", 2900, "EUR") != OutcomeReject {
		t.Fatal("wrong currency")
	}
	if Decide("CANCELED", 2900, "EUR", 2900, "EUR") != OutcomeCancel {
		t.Fatal("canceled")
	}
	if Decide("TIMEOUTED", 2900, "EUR", 2900, "EUR") != OutcomeCancel {
		t.Fatal("timeout")
	}
	if Decide("REFUNDED", 2900, "EUR", 2900, "EUR") != OutcomeRevoke {
		t.Fatal("refund")
	}
	if Decide("CREATED", 2900, "EUR", 2900, "EUR") != OutcomePending {
		t.Fatal("created")
	}
	if OrderStatus(OutcomeGrant, "PAID") != "paid" {
		t.Fatal("paid status")
	}
	if OrderStatus(OutcomeCancel, "TIMEOUTED") != "timeout" {
		t.Fatal("timeout status")
	}
}
