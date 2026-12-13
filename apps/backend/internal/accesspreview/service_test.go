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

func TestPictureNamesTheForceAndTheRealEntitlement(t *testing.T) {
	global := PictureOf("", "", Premium, false)
	if global.Entitled || !global.Forced || global.Mode != Premium || global.By != "global" {
		t.Fatalf("global premium: %+v", global)
	}
	open := PictureOf("", "", Free, true)
	if !open.Entitled || open.Forced {
		t.Fatalf("global free leaves the entitlement: %+v", open)
	}
	device := PictureOf(Free, Premium, Premium, true)
	if !device.Entitled || !device.Forced || device.Mode != Free || device.By != "device" {
		t.Fatalf("device override: %+v", device)
	}
	account := PictureOf("", Premium, Free, false)
	if account.Forced && account.Mode == Premium && account.By == "account" {
		return
	}
	t.Fatalf("account override: %+v", account)
}

func TestModeDefaultsToPremium(t *testing.T) {
	svc := New(nil)
	if svc.Mode() != Premium {
		t.Fatalf("default mode: got %s", svc.Mode())
	}
}
