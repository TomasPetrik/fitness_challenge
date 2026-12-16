package admin

import (
	"strings"
	"testing"

	"fitness_challenge/backend/internal/mail"
)

func TestMailTemplateRenders(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	preview := mail.VerificationCode(mail.PreviewCode, 5).HTML
	var buf strings.Builder
	err = tmpl.ExecuteTemplate(&buf, "mail.html", map[string]any{
		"EmailFrom": "verification@fitness.petrixon.com",
		"Sent":      2, "SentWeek": 1, "Failed": 1, "Codes": 1,
		"View": "messages",
		"Nav":  mailNav("messages"),
		"Messages": []mailRow{{
			ID: "abc", Href: "/admin/mail?view=messages&id=abc", When: "04.12.2026 10:23",
			Recipient: "a@b.c", Subject: "Hello there", Kind: "Manual",
			Status: "sent", Selected: true,
		}},
		"HasOpen": true,
		"Open": LoggedView{
			When: "04.12.2026 10:23", Recipient: "a@b.c", Subject: "Hello there",
			Kind: "Manual", Status: "sent", HTML: "<p>See you</p>",
		},
		"ListHref": "/admin/mail?view=messages",
		"Preview":  preview,
		"CSRF":     "tok", "SentOK": true, "Query": "a@b.c",
		"To": "a@b.c", "Subject": "Hello there", "Text": "See you",
	})
	if err != nil {
		t.Fatal(err)
	}
	page := buf.String()
	for _, want := range []string{
		"Hello there", "a@b.c", "Create new", "Messages", "Sent", "Failed", "Templates",
		"See you", "mail-nav", "mail-read open", "mail-detail",
	} {
		if !strings.Contains(page, want) {
			t.Fatalf("missing %q", want)
		}
	}
	if strings.Contains(page, mail.PreviewCode) {
		t.Fatal("otp preview is visible while a message is open")
	}
}

func TestMailPreviewUsesTypedCode(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	code := "111222"
	var buf strings.Builder
	err = tmpl.ExecuteTemplate(&buf, "mail.html", map[string]any{
		"EmailFrom": "verification@fitness.petrixon.com",
		"Sent":      0, "SentWeek": 0, "Failed": 0, "Codes": 0,
		"View": "preview", "Template": "otp", "Code": code,
		"Nav":     mailNav("preview"),
		"Preview": mail.VerificationCode(code, 5).HTML,
		"CSRF":    "tok",
	})
	if err != nil {
		t.Fatal(err)
	}
	page := buf.String()
	if !strings.Contains(page, code) || !strings.Contains(page, `name="code"`) {
		t.Fatal("preview does not expose the typed code")
	}
	for _, want := range []string{
		"template=otp", "template=reset", "template=purchase", "template=plain",
		"Password reset", "Training plan", "Plain text",
	} {
		if !strings.Contains(page, want) {
			t.Fatalf("missing %q", want)
		}
	}
}

func TestPreviewMessagesCoverEveryKind(t *testing.T) {
	otp := previewMessage("otp", "111222")
	if otp.Kind != mail.KindVerification || !strings.Contains(otp.HTML, "111222") {
		t.Fatalf("otp: %s", otp.Kind)
	}
	reset := previewMessage("reset", "")
	if reset.Kind != mail.KindPasswordReset || !strings.Contains(reset.HTML, "reset-password") || strings.Contains(reset.HTML, "token=") {
		t.Fatal(reset.HTML)
	}
	purchase := previewMessage("purchase", "")
	if purchase.Kind != mail.KindPurchase || !strings.Contains(purchase.HTML, "POKROČILÝ") || !strings.Contains(purchase.Subject, "training plan") {
		t.Fatal(purchase.HTML)
	}
	plain := previewMessage("plain", "")
	if plain.Kind != mail.KindManual || !strings.Contains(plain.HTML, "plain message") {
		t.Fatal(plain.HTML)
	}
	if previewTemplate("nope") != "otp" || previewTemplate("reset") != "reset" {
		t.Fatal(previewTemplate("nope"))
	}
}

func TestMailWebPreviewListsPaymentPages(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	pages := webPages("paid", "ZLATO", "anna@example.com")
	var buf strings.Builder
	err = tmpl.ExecuteTemplate(&buf, "mail.html", map[string]any{
		"EmailFrom": "verification@fitness.petrixon.com",
		"Sent":      0, "SentWeek": 0, "Failed": 0, "Codes": 0,
		"View": "web", "WebPage": "paid", "WebPlan": "ZLATO", "WebEmail": "anna@example.com",
		"Nav":      mailNav("web"),
		"WebPages": pages,
		"WebFrame": webFrame("paid", "ZLATO", "anna@example.com"),
		"CSRF":     "tok",
	})
	if err != nil {
		t.Fatal(err)
	}
	page := buf.String()
	for _, want := range []string{
		"Vytvorená", "Spôsob platby", "Predautorizácia", "Zaplatená", "Zrušená",
		"Čas vypršal", "Vrátená", "Čiastočne vrátená", "Nesúlad sumy",
		"ZLATO", "anna@example.com", "preview=paid",
	} {
		if !strings.Contains(page, want) {
			t.Fatalf("missing %q", want)
		}
	}
}

func TestNormalizeManualCode(t *testing.T) {
	code, ok := normalizeManualCode(" 482-916 ")
	if !ok || code != "482916" {
		t.Fatalf("%q %v", code, ok)
	}
	if _, ok := normalizeManualCode("this code is far too long"); ok {
		t.Fatal("accepted a long code")
	}
}
