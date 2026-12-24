package admin

import (
	"bytes"
	"html/template"
	"strings"
	"testing"

	"fitness_challenge/backend/internal/progression"
)

func TestStrengthHeartProgressionRendersOnDevicePage(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	bounds := []int{95, 114, 133, 152, 171, 220}
	chart := template.JS(`{"bounds":[95,114,133,152,171,220],"lines":[{"key":"meanPeak","label":"Average peak BPM","color":"#7AD138","dots":[{"at":1732626427098,"value":135,"date":"Nov 26"},{"at":1733231227098,"value":134,"date":"Dec 3"}]},{"key":"meanAfterRest","label":"After rest","color":"#52D0EF","dots":[{"at":1732626427098,"value":123,"date":"Nov 26"},{"at":1733231227098,"value":95,"date":"Dec 3"}]}]}`)
	var page bytes.Buffer
	err = tmpl.ExecuteTemplate(&page, "devices.html", map[string]any{
		"Devices":    nil,
		"SelectedID": "dev-1",
		"Selected":   deviceView{ID: "dev-1", Label: "Phone"},
		"Trainings":  nil,
		"Onboarding": onboardingView{Bounds: bounds},
		"AccessNow":  accessView{},
		"CSRF":       "test",
		"HasStrengthHeartChart": true,
		"StrengthHeartChart":    chart,
		"StrengthHeartLegend": []progressionLegend{
			{Label: "Average peak BPM", Span: "135 → 134"},
			{Label: "After rest", Span: "123 → 95"},
		},
	})
	if err != nil {
		t.Fatal(err)
	}
	body := page.String()
	if !strings.Contains(body, `id="strength-heart-progression"`) {
		t.Fatal("progression canvas missing")
	}
	if !strings.Contains(body, "Average peak BPM") || !strings.Contains(body, "135 → 134") {
		t.Fatal("legend missing")
	}
	if strings.Contains(body, "&#34;meanPeak") {
		t.Fatal("chart json was html-escaped")
	}
}

func TestProgressionSpan(t *testing.T) {
	points := []progression.Point{
		{Value: 135.4},
		{Value: 133.6},
	}
	if got := progressionSpan(points); got != "135 → 134" {
		t.Fatalf("span: got %q", got)
	}
}