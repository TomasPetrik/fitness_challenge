package mail

import (
	"context"
	"errors"
	"strings"
	"testing"
)

type storedMail struct {
	last Delivery
}

func (s *storedMail) RecordEmail(ctx context.Context, delivery Delivery) error {
	s.last = delivery
	return nil
}

type refusedMail struct{}

func (refusedMail) Send(ctx context.Context, msg Message) error {
	return errors.New("resend status 422")
}

func TestRecordingSenderOmitsSecrets(t *testing.T) {
	box := &storedMail{}
	sender := RecordingSender{Next: LogSender{}, Record: box, Provider: "log"}
	msg := VerificationCode("654321", 5)
	msg.To = "jan@gmail.com"
	if err := sender.Send(context.Background(), msg); err != nil {
		t.Fatal(err)
	}
	if strings.Contains(box.last.Body, "654321") || strings.Contains(box.last.Error, "654321") || strings.Contains(box.last.Subject, "654321") {
		t.Fatalf("verification secret stored: %+v", box.last)
	}
	if !strings.Contains(box.last.Body, "••••••") || !strings.Contains(box.last.Body, "Your verification code") {
		t.Fatalf("verification layout missing: %s", box.last.Body)
	}
	if box.last.Kind != KindVerification || box.last.Status != "sent" || box.last.Recipient != "jan@gmail.com" {
		t.Fatalf("delivery: %+v", box.last)
	}

	reset := PasswordReset("https://vorkaut.com/reset-password?token=secret-token", 30)
	reset.To = "jan@gmail.com"
	if err := sender.Send(context.Background(), reset); err != nil {
		t.Fatal(err)
	}
	if strings.Contains(box.last.Body, "secret-token") || strings.Contains(box.last.Subject, "secret-token") {
		t.Fatalf("reset link stored: %+v", box.last)
	}

	manual := Manual("Hello", "The door code is 654321")
	manual.To = "jan@gmail.com"
	if err := sender.Send(context.Background(), manual); err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(box.last.Body, "654321") || box.last.Kind != KindManual {
		t.Fatalf("manual body missing: %+v", box.last)
	}
}

func TestRecordingSenderKeepsFailure(t *testing.T) {
	box := &storedMail{}
	sender := RecordingSender{Next: refusedMail{}, Record: box, Provider: "resend"}
	msg := Manual("Hello", "Hi")
	msg.To = "jan@gmail.com"
	err := sender.Send(context.Background(), msg)
	if err == nil {
		t.Fatal("expected send error")
	}
	if box.last.Status != "failed" || !strings.Contains(box.last.Error, "422") {
		t.Fatalf("failure not stored: %+v", box.last)
	}
}

func TestVerificationHTMLShowsTheCode(t *testing.T) {
	msg := VerificationCode(PreviewCode, 5)
	if !strings.Contains(msg.HTML, PreviewCode) {
		t.Fatal("preview html missing the sample code")
	}
	if strings.Contains(msg.ArchiveHTML, PreviewCode) {
		t.Fatal("archive kept the sample code")
	}
	if !strings.Contains(msg.HTML, "VORKAUT") || !strings.Contains(msg.HTML, "#F59E0B") {
		t.Fatal(msg.HTML)
	}
}

func TestManualEscapesHTML(t *testing.T) {
	msg := Manual("Hi", "<script>alert(1)</script>")
	if strings.Contains(msg.HTML, "<script>") {
		t.Fatal(msg.HTML)
	}
	if !strings.Contains(msg.HTML, "&lt;script&gt;") {
		t.Fatal(msg.HTML)
	}
}
