package entitlement

import (
	"testing"
	"time"
)

func TestSummarizeKeepsProgramWithoutPremium(t *testing.T) {
	now := time.Date(2026, 12, 3, 0, 0, 0, 0, time.UTC)
	got := Summarize([]Row{{
		Type: "purchased_program", Status: "active", ProductID: "p1", Name: "Plan",
	}}, now)
	if got.Premium || len(got.PurchasedPrograms) != 1 || got.PurchasedPrograms[0].Name != "Plan" {
		t.Fatalf("%+v", got)
	}
}

func TestSummarizeProgramWithIncludedPremiumOpensPremium(t *testing.T) {
	now := time.Date(2026, 12, 3, 0, 0, 0, 0, time.UTC)
	got := Summarize([]Row{{
		Type:            "purchased_program",
		Status:          "active",
		ProductID:       "p1",
		Name:            "Plan",
		IncludesPremium: true,
	}}, now)
	if !got.Premium || len(got.PurchasedPrograms) != 1 || got.PremiumValidUntil != nil {
		t.Fatalf("%+v", got)
	}
}

func TestSummarizeIgnoresClosedRows(t *testing.T) {
	now := time.Date(2026, 12, 3, 0, 0, 0, 0, time.UTC)
	past := now.Add(-time.Hour)
	got := Summarize([]Row{
		{Type: "premium", Status: "revoked"},
		{Type: "premium", Status: "refunded"},
		{Type: "subscription", Status: "active", Until: &past},
		{Type: "purchased_program", Status: "expired", ProductID: "p1", Name: "Plan"},
	}, now)
	if got.Premium || len(got.PurchasedPrograms) != 0 {
		t.Fatalf("%+v", got)
	}
}

func TestSummarizeLifetimePremiumHasNoEnd(t *testing.T) {
	now := time.Date(2026, 12, 3, 0, 0, 0, 0, time.UTC)
	end := now.Add(24 * time.Hour)
	got := Summarize([]Row{
		{Type: "subscription", Status: "active", Until: &end},
		{Type: "premium", Status: "active"},
	}, now)
	if !got.Premium || got.PremiumValidUntil != nil {
		t.Fatalf("%+v", got)
	}
}
