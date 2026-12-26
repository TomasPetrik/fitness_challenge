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
	if box.last.Subject != "Your PETRIK FITNESS CHALLENGE verification code" {
		t.Fatalf("stored subject: %q", box.last.Subject)
	}
	if !strings.Contains(box.last.Body, "••••••") || !strings.Contains(box.last.Body, "Your verification code") {
		t.Fatalf("verification layout missing: %s", box.last.Body)
	}
	if box.last.Kind != KindVerification || box.last.Status != "sent" || box.last.Recipient != "jan@gmail.com" {
		t.Fatalf("delivery: %+v", box.last)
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

func TestVerificationLinkCarriesTheCodeInTheFragment(t *testing.T) {
	msg := VerificationCodeWithLink("654321", 5, "https://fitness.petrixon.com/continue")
	want := "https://fitness.petrixon.com/continue#code=654321"
	if !strings.Contains(msg.HTML, `href="`+want+`"`) || !strings.Contains(msg.Text, want) {
		t.Fatalf("link missing: %s", msg.Text)
	}
	if strings.Contains(msg.ArchiveHTML, "654321") || !strings.Contains(msg.ArchiveHTML, "Sign in to the app") {
		t.Fatal("archive must keep the layout without the code")
	}
	plain := VerificationCode("654321", 5)
	if strings.Contains(plain.HTML+plain.Text, "/continue") {
		t.Fatal("older apps must not get the link")
	}
}

func TestVerificationSubjectStartsWithTheCode(t *testing.T) {
	msg := VerificationCode("654321", 5)
	if !strings.HasPrefix(msg.Subject, "654321 ") {
		t.Fatalf("subject: %q", msg.Subject)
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
	msgs := []Message{
		VerificationCode(PreviewCode, 5),
		PurchaseReady(`Gold <plan>`, `ord&1`, `https://fitness.petrixon.com/continue?src=mail&sig=2`, `https://fitness.petrixon.com/program?sig=3&lang=ru`),
		Manual("Hello", "See you"),
	}
	for _, msg := range msgs {
		for _, want := range []string{"PETRIK FITNESS CHALLENGE", "#F59E0B", "#141922", "#0A0E17", "verification@fitness.petrixon.com"} {
			if !strings.Contains(msg.HTML, want) {
				t.Fatalf("%s missing %s", msg.Kind, want)
			}
		}
	}
	purchase := msgs[1]
	if !strings.Contains(purchase.HTML, "Read the program") || !strings.Contains(purchase.HTML, "sig=3&amp;lang=ru") || !strings.Contains(purchase.Text, "sig=3&lang=ru") {
		t.Fatal("the purchase letter must link the program")
	}
	if plain := PurchaseReady("Gold", "ord", "https://fitness.petrixon.com/continue", ""); strings.Contains(plain.HTML+plain.Text, "Read the program") {
		t.Fatal("a product without a program must not promise one")
	}
	if strings.Contains(purchase.HTML, "<plan>") || strings.Contains(purchase.HTML, "&sig=2") {
		t.Fatal(purchase.HTML)
	}
	if !strings.Contains(purchase.HTML, "Gold &lt;plan&gt;") || !strings.Contains(purchase.HTML, "ord&amp;1") || !strings.Contains(purchase.HTML, "&amp;sig=2") || !strings.Contains(purchase.HTML, "Open the app") || !strings.Contains(purchase.HTML, "premium account") {
		t.Fatal(purchase.HTML)
	}
}
