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

	reset := PasswordReset("https://fitness.petrixon.com/reset-password?token=secret-token", 30)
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
	if !strings.Contains(msg.HTML, "PETRIK FITNESS CHALLENGE") || !strings.Contains(msg.HTML, "#F59E0B") {
		t.Fatal(msg.HTML)
	}
}

func TestManualEscapesHTML(t *testing.T) {
	msg := Manual("Hi <b>", "Line one\n<script>alert(1)</script>")
	if strings.Contains(msg.HTML, "<script>") || strings.Contains(msg.HTML, "<b>") {
		t.Fatal(msg.HTML)
	}
	if !strings.Contains(msg.HTML, "&lt;script&gt;") || !strings.Contains(msg.HTML, "Line one<br>") {
		t.Fatal(msg.HTML)
	}
}

func TestLettersShareTheVerificationShell(t *testing.T) {
	link := `https://fitness.petrixon.com/reset-password?token=secret&next="x"`
	msgs := []Message{
		VerificationCode(PreviewCode, 5),
		PasswordReset(link, 30),
		PurchaseReady(`Gold <plan>`, `ord&1`, `https://fitness.petrixon.com/continue?src=mail&sig=2`),
		Manual("Hello", "See you"),
	}
	for _, msg := range msgs {
		for _, want := range []string{"PETRIK FITNESS CHALLENGE", "#F59E0B", "#141922", "#0A0E17", "verification@fitness.petrixon.com"} {
			if !strings.Contains(msg.HTML, want) {
				t.Fatalf("%s missing %s", msg.Kind, want)
			}
		}
	}
	reset := msgs[1]
	if !strings.Contains(reset.HTML, "secret") || !strings.Contains(reset.HTML, "Reset password") {
		t.Fatal(reset.HTML)
	}
	if strings.Contains(reset.HTML, `&next="x"`) || !strings.Contains(reset.HTML, "&amp;next=&#34;x&#34;") {
		t.Fatal(reset.HTML)
	}
	if strings.Contains(reset.ArchiveHTML, "secret") || !strings.Contains(reset.ArchiveHTML, "https://fitness.petrixon.com/reset-password") {
		t.Fatal(reset.ArchiveHTML)
	}
	purchase := msgs[2]
	if strings.Contains(purchase.HTML, "<plan>") || strings.Contains(purchase.HTML, "&sig=2") {
		t.Fatal(purchase.HTML)
	}
	if !strings.Contains(purchase.HTML, "Gold &lt;plan&gt;") || !strings.Contains(purchase.HTML, "ord&amp;1") || !strings.Contains(purchase.HTML, "&amp;sig=2") || !strings.Contains(purchase.HTML, "Open the app") || !strings.Contains(purchase.HTML, "premium account") {
		t.Fatal(purchase.HTML)
	}
}
