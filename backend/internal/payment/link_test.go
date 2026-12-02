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
