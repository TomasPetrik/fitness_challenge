package admin

import (
	"bytes"
	"strings"
	"testing"

	"fitness_challenge/backend/internal/devicestate"
)

func TestTemplatesParse(t *testing.T) {
	if _, err := LoadTemplates(); err != nil {
		t.Fatal(err)
	}
}

func TestAPIDebugLogEntryOpensBesideTheList(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	var buf bytes.Buffer
	err = tmpl.ExecuteTemplate(&buf, "api_debug_logs.html", map[string]any{
		"Batches": []map[string]any{{
			"ID": "b1", "When": "today", "EntryCount": 1, "DeviceLabel": "Phone",
		}},
		"SelectedBatchID":    "b1",
		"SelectedEntryIndex": 0,
		"BatchWhen":          "today",
		"EntryCount":         1,
		"DeviceID":           "d1",
		"DeviceLabel":        "Phone",
		"Entries": []map[string]any{{
			"Index": 0, "Method": "GET", "Status": "200", "Path": "/api/v1/settings",
		}},
		"Entry": map[string]any{
			"Method": "GET", "Status": "200", "Path": "/api/v1/settings",
			"RequestBody": "", "ResponseBody": `{"ok":true}`,
		},
		"CSRF": "tok",
	})
	if err != nil {
		t.Fatal(err)
	}
	body := buf.String()
	if !strings.Contains(body, `class="drill with-detail"`) {
		t.Fatal("entry detail is not beside the lists")
	}
	if !strings.Contains(body, "record active") || !strings.Contains(body, "ok") {
		t.Fatal("active call or response body missing")
	}
}

func TestAccountDetailOpensBesideTheList(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	var buf bytes.Buffer
	err = tmpl.ExecuteTemplate(&buf, "users.html", map[string]any{
		"Users":      []shopUser{{ID: "u1", Email: "app@user.com", Verified: true}},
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
	if strings.Contains(body, "General info") {
		t.Fatal("general info is still a separate card")
	}
}

func TestDeletedAccountStaysUnderlined(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	var buf bytes.Buffer
	err = tmpl.ExecuteTemplate(&buf, "users.html", map[string]any{
		"Users": []shopUser{{
			ID: "new", Email: "app@user.com",
		}},
		"SelectedID": "new", "ID": "new", "Email": "app@user.com", "Status": "active",
		"Emails": []string{"app@user.com"},
		"Former": []shopUser{{
			ID: "old", Email: "app@user.com", Deleted: true, DeletedAt: "07.12.2026 12:00",
		}},
	})
	if err != nil {
		t.Fatal(err)
	}
	body := buf.String()
	if strings.Contains(body, "record deleted sub") {
		t.Fatal("deleted account is still a sub-item of the list")
	}
	if !strings.Contains(body, "Previous deleted accounts") || !strings.Contains(body, `href="/admin/users/old"`) {
		t.Fatal("previous deleted accounts are not listed under the current account")
	}
}

func TestAccountTrainingOpensBesideTheList(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	profile := onboardingFrom(devicestate.Profile{}, false)
	zones, err := profile.zonesJSON()
	if err != nil {
		t.Fatal(err)
	}
	var buf bytes.Buffer
	err = tmpl.ExecuteTemplate(&buf, "users.html", map[string]any{
		"Users":      []shopUser{{ID: "u1", Email: "app@user.com", Verified: true}},
		"SelectedID": "u1", "ID": "u1", "Email": "app@user.com", "Status": "active",
		"Emails": []string{"app@user.com"},
		"Plans": plansView{Saved: true, Lines: []planLine{{
			Name: "EMOM", Detail: "Gold · Chin × 10",
		}}},
		"Trainings": []trainingView{{
			ID: "tr-1", Name: "EMOM", Started: "04.12.2026 14:40", Duration: "12 min",
			Href: "/admin/users/u1/trainings/tr-1", Selected: true,
		}},
		"Training": trainingView{
			ID: "tr-1", DeviceID: "device-1", Name: "EMOM",
			Started: "now", Ended: "later", Duration: "12 min",
		},
		"Onboarding": profile,
		"HasSamples": false,
		"Zones":      zones,
		"DeviceHref": "/admin/devices/device-1",
	})
	if err != nil {
		t.Fatal(err)
	}
	body := buf.String()
	for _, text := range []string{
		`class="drill with-detail"`,
		`class="column rail"`,
		`href="/admin/users/u1/trainings/tr-1"`,
		"Training settings",
		"Gold · Chin × 10",
		"Heart rate",
		"Account details",
	} {
		if !strings.Contains(body, text) {
			t.Fatalf("account drill missing %q", text)
		}
	}
	if strings.Count(body, `class="column pane"`) != 1 {
		t.Fatal("training detail is not the only wide column")
	}
	if strings.Contains(body, "General info") || strings.Count(body, "<h2>General</h2>") != 1 {
		t.Fatal("general is not one card")
	}
}
