package accesspreview

import (
	"database/sql"
	"testing"
)

func TestParse(t *testing.T) {
	free, err := Parse(Free)
	if err != nil || free != Free {
		t.Fatalf("free: %q %v", free, err)
	}
	premium, err := Parse(Premium)
	if err != nil || premium != Premium {
		t.Fatalf("premium: %q %v", premium, err)
	}
	if _, err := Parse("open"); err == nil {
		t.Fatal("unknown mode must be rejected")
	}
}

func TestResolvePrefersDeviceThenAccountThenGlobal(t *testing.T) {
	free := sql.NullString{String: Free, Valid: true}
	premium := sql.NullString{String: Premium, Valid: true}
	none := sql.NullString{}

	if got := Resolve(free, premium, Premium); got != Free {
		t.Fatalf("device wins: got %s", got)
	}
	if got := Resolve(none, premium, Free); got != Premium {
		t.Fatalf("account wins over global: got %s", got)
	}
	if got := Resolve(none, none, Free); got != Free {
		t.Fatalf("global free: got %s", got)
	}
	if got := Resolve(none, none, "nope"); got != Free {
		t.Fatalf("unknown global stays free: got %s", got)
	}
}

func TestModeDefaultsToPremium(t *testing.T) {
	svc := New(nil)
	if svc.Mode() != Premium {
		t.Fatalf("default mode: got %s", svc.Mode())
	}
}
