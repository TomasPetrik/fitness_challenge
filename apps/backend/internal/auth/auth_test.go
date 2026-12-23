package auth

import (
	"bytes"
	"log/slog"
	"strings"
	"testing"
	"time"

	"fitness_challenge/backend/internal/mail"
)

func TestNormalizeEmail(t *testing.T) {
	got, err := NormalizeEmail("  Jan@Gmail.com ")
	if err != nil || got != "jan@gmail.com" {
		t.Fatalf("normalize: %q %v", got, err)
	}
	if _, err := NormalizeEmail("not-an-email"); err == nil {
		t.Fatal("expected invalid email")
	}
}

func TestPasswordRoundTrip(t *testing.T) {
	hash, err := HashPassword("correct horse")
	if err != nil {
		t.Fatal(err)
	}
	if !VerifyPassword(hash, "correct horse") {
		t.Fatal("password should match")
	}
	if VerifyPassword(hash, "wrong horse") {
		t.Fatal("password should not match")
	}
}

func TestCodeRoundTrip(t *testing.T) {
	hash, err := HashCode("123456")
	if err != nil {
		t.Fatal(err)
	}
	if !VerifyCode(hash, "123456") || VerifyCode(hash, "000000") {
		t.Fatal("code hash mismatch")
	}
}

func TestJWTExpiry(t *testing.T) {
	secret := []byte("test-secret")
	now := time.Date(2026, 12, 2, 12, 0, 0, 0, time.UTC)
	signed, err := signAccess(secret, "user-1", "jan@gmail.com", "session-1", time.Minute, now)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := parseAccess(secret, signed, now.Add(30*time.Second)); err != nil {
		t.Fatal(err)
	}
	if _, err := parseAccess(secret, signed, now.Add(2*time.Minute)); err == nil {
		t.Fatal("expired token should fail")
	}
	if _, err := parseAccess([]byte("other"), signed, now); err == nil {
		t.Fatal("wrong secret should fail")
	}
}

func TestClassifyRefresh(t *testing.T) {
	now := time.Now().UTC()
	if classifyRefresh(false, false, now.Add(time.Hour), now) != refreshMissing {
		t.Fatal("missing")
	}
	if classifyRefresh(true, true, now.Add(time.Hour), now) != refreshReuse {
		t.Fatal("a revoked session must not keep the phone signed in")
	}
	if classifyRefresh(true, false, now.Add(-time.Second), now) != refreshExpired {
		t.Fatal("expired")
	}
	if classifyRefresh(true, false, now.Add(time.Hour), now) != refreshOK {
		t.Fatal("ok")
	}
}

func TestReviewLoginOnlyMatchesConfiguredAccount(t *testing.T) {
	svc := &Service{Cfg: Config{
		ReviewEmail: "Test-Premium@Petrixon.com",
		ReviewCode:  "246810",
	}}
	if !svc.reviewEmail("test-premium@petrixon.com") {
		t.Fatal("review email should be recognized")
	}
	if !svc.reviewLogin("test-premium@petrixon.com", "246810", purposeLogin) {
		t.Fatal("review account should accept the fixed code")
	}
	if svc.reviewLogin("someone@petrixon.com", "246810", purposeLogin) {
		t.Fatal("fixed code must stay bound to the review email")
	}
	if svc.reviewLogin("test-premium@petrixon.com", "246810", purposePurchaseLink) {
		t.Fatal("fixed code must not unlock a purchase-link check")
	}
	if svc.reviewLogin("test-premium@petrixon.com", "000000", purposeLogin) {
		t.Fatal("wrong review code must fail")
	}
	off := &Service{}
	if off.reviewLogin("test-premium@petrixon.com", "246810", purposeLogin) {
		t.Fatal("review login stays off until both values are set")
	}
}

func TestLogMailerOmitsCode(t *testing.T) {
	var buf bytes.Buffer
	logger := slog.New(slog.NewTextHandler(&buf, nil))
	msg := mail.VerificationCode("654321", 5)
	msg.To = "jan@gmail.com"
	if err := (mail.LogSender{Log: logger}).Send(t.Context(), msg); err != nil {
		t.Fatal(err)
	}
	if strings.Contains(buf.String(), "654321") {
		t.Fatalf("log contains the code: %s", buf.String())
	}
	if !mail.ContainsSecret(msg, "654321") {
		t.Fatal("message should carry the code for the recipient")
	}
}
