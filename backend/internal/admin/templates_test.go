package admin

import (
	"bytes"
	"strings"
	"testing"
)

func TestTemplatesParse(t *testing.T) {
	if _, err := LoadTemplates(); err != nil {
		t.Fatal(err)
	}
}

func TestAccountDetailOpensBesideTheList(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	var buf bytes.Buffer
	err = tmpl.ExecuteTemplate(&buf, "users.html", map[string]any{
		"Users": []shopUser{{ID: "u1", Email: "app@user.com", Verified: true}},
		"SelectedID": "u1", "ID": "u1", "Email": "app@user.com", "Status": "active",
		"Emails": []string{"app@user.com", "customer@user.com"},
	})
	if err != nil {
		t.Fatal(err)
	}
	body := buf.String()
	if !strings.Contains(body, `class="drill"`) || !strings.Contains(body, "customer@user.com") {
		t.Fatal("account detail is not beside the list")
	}
	if !strings.Contains(body, "record active") {
		t.Fatal("the open account is not marked in the list")
	}
}
