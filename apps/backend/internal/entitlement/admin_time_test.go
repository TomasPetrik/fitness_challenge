package entitlement

import (
	"testing"
	"time"
)

func TestParseAdminUntilUsesBratislava(t *testing.T) {
	got, err := ParseAdminUntil("2026-12-04T21:15")
	if err != nil {
		t.Fatal(err)
	}
	want := time.Date(2026, 12, 4, 20, 15, 0, 0, time.UTC)
	if !got.Equal(want) {
		t.Fatalf("winter: got %s want %s", got, want)
	}
	if FormatAdminUntil(got) != "2026-12-04 21:15 CET" {
		t.Fatalf("winter format: %s", FormatAdminUntil(got))
	}

	summer, err := ParseAdminUntil("2026-07-04T21:15:00")
	if err != nil {
		t.Fatal(err)
	}
	wantSummer := time.Date(2026, 7, 4, 19, 15, 0, 0, time.UTC)
	if !summer.Equal(wantSummer) {
		t.Fatalf("summer: got %s want %s", summer, wantSummer)
	}
	if FormatAdminUntil(summer) != "2026-07-04 21:15 CEST" {
		t.Fatalf("summer format: %s", FormatAdminUntil(summer))
	}
}
