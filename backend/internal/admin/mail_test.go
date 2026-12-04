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
		"Sent": 2, "SentWeek": 1, "Failed": 1, "Codes": 1,
		"Messages": []mailRow{{
			ID: "abc", Href: "/admin/mail?id=abc", When: "04.12.2026 10:23",
			Recipient: "a@b.c", Subject: "Hello there", Kind: "Manual",
			Status: "sent", Selected: true,
		}},
		"HasOpen": true,
		"Open": LoggedView{
			When: "04.12.2026 10:23", Recipient: "a@b.c", Subject: "Hello there",
			Kind: "Manual", Status: "sent", HTML: "<p>See you</p>",
		},
		"Preview": preview,
		"CSRF":    "tok", "SentOK": true, "Query": "a@b.c",
		"To": "a@b.c", "Subject": "Hello there", "Text": "See you",
	})
	if err != nil {
		t.Fatal(err)
	}
	page := buf.String()
	for _, want := range []string{
		"Hello there", "a@b.c", "Mail", "mail-stats", "History", "Verification email",
		"See you", mail.PreviewCode, "srcdoc=",
	} {
		if !strings.Contains(page, want) {
			t.Fatalf("missing %q", want)
		}
	}
}
