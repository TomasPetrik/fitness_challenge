package payment

import (
	"strconv"
	"testing"
	"time"
)

func TestDownloadLink(t *testing.T) {
	secret := []byte("key")
	exp := time.Date(2026, 12, 10, 0, 0, 0, 0, time.UTC)
	sig := SignDownload(secret, "order-1", exp)
	expRaw := strconv.FormatInt(exp.Unix(), 10)
	if !ValidDownload(secret, "order-1", expRaw, sig, exp.Add(-time.Hour)) {
		t.Fatal("valid link rejected")
	}
	if ValidDownload(secret, "order-1", expRaw, sig, exp.Add(time.Second)) {
		t.Fatal("expired link accepted")
	}
	if ValidDownload([]byte("other"), "order-1", expRaw, sig, exp.Add(-time.Hour)) {
		t.Fatal("wrong key accepted")
	}
}

func TestProgramLinkBelongsToOneOrder(t *testing.T) {
	secret := []byte("key")
	sig := SignProgram(secret, "order-1")
	if !ValidProgram(secret, "order-1", sig) {
		t.Fatal("valid link rejected")
	}
	for name, valid := range map[string]bool{
		"other order":     ValidProgram(secret, "order-2", sig),
		"other key":       ValidProgram([]byte("other"), "order-1", sig),
		"no key":          ValidProgram(nil, "order-1", SignProgram(nil, "order-1")),
		"no signature":    ValidProgram(secret, "order-1", ""),
		"download signed": ValidProgram(secret, "order-1", SignDownload(secret, "order-1", time.Unix(0, 0))),
	} {
		if valid {
			t.Errorf("%s accepted", name)
		}
	}
	if got := programLink(secret, "order-1", "ru"); got != "/api/v1/orders/order-1/program?sig="+sig+"&lang=ru" {
		t.Fatal(got)
	}
}
