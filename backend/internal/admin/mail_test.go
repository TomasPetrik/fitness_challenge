package admin

import (
	"strings"
	"testing"
)

func TestMailTemplateRenders(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	var buf strings.Builder
	err = tmpl.ExecuteTemplate(&buf, "mail.html", map[string]any{
		"Sent": 2, "SentWeek": 1, "Failed": 1,
		"ByKind": []countRow{{Label: "Manual · sent", Count: 1}},
		"Messages": []mailRow{{
			When: "04.12.2026 10:23", Recipient: "a@b.c", Subject: "Hello there",
			Kind: "Manual", Status: "sent", Provider: "resend", Body: "See you",
		}},
		"CSRF": "tok", "SentOK": true, "Query": "a@b.c",
		"To": "a@b.c", "Subject": "Hello there", "Text": "See you",
	})
	if err != nil {
		t.Fatal(err)
	}
	page := buf.String()
	for _, want := range []string{"Hello there", "See you", "a@b.c", "Mail", "verification@vorkaut.com"} {
		if !strings.Contains(page, want) {
			t.Fatalf("missing %q", want)
		}
	}
}
