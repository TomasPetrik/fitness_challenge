package admin

import (
	"bytes"
	"strings"
	"testing"

	"fitness_challenge/backend/internal/devicestate"
)

func TestOnboardingViewUsesTheSavedProfile(t *testing.T) {
	weight := 61
	resting := 58
	view := onboardingFrom(devicestate.Profile{
		AgeYears: 34, Sex: "female",
		Standards:  []string{"bronze", "gold"},
		WeightKg:   &weight,
		RestingBpm: &resting,
	}, true)
	if !view.Saved || view.Age != "34" || view.Sex != "Female" || view.Weight != "61 kg" {
		t.Fatalf("view = %+v", view)
	}
	if view.Resting != "58 bpm" || view.Standards != "Bronze, Gold" {
		t.Fatalf("view = %+v", view)
	}
	if view.MaxBpm != 176 {
		t.Fatalf("max = %d, want Gulati at 34", view.MaxBpm)
	}
	// Reserve from 58 up to 176. The 50% edge is 58 + 0.5*(176-58) = 117.
	if view.Bounds[0] != 117 || view.Bounds[5] != 176 {
		t.Fatalf("bounds = %v", view.Bounds)
	}
}

func TestDevicePageShowsOnboarding(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	weight := 80
	view := onboardingFrom(devicestate.Profile{
		AgeYears: 30, Sex: "male",
		Standards: []string{"gold"},
		WeightKg:  &weight,
	}, true)
	var page bytes.Buffer
	err = tmpl.ExecuteTemplate(&page, "devices.html", map[string]any{
		"Devices":    []deviceView{{ID: "device-1", Label: "Phone", Platform: "ios", Version: "1.0"}},
		"SelectedID": "device-1",
		"Selected": deviceView{
			ID: "device-1", InstallationID: "install-1", Environment: "dev",
			Label: "Phone", Platform: "ios", Version: "1.0",
			Status: "active", LastSeen: "now", Created: "today",
		},
		"Onboarding": view,
		"Settings": settingsFrom(devicestate.Settings{
			Theme: "dark", Units: "metric", LanguageSet: true, Language: "sk", Straps: "Polar H10",
		}, true),
		"Trainings": []trainingView{},
	})
	if err != nil {
		t.Fatal(err)
	}
	body := page.String()
	for _, text := range []string{"General info", "Device info", "Account onboarding", "30", "Male", "80 kg", "Gold", "Environment", "dev", "Device ID", "install-1", "Settings", "Dark", "Metric", "Slovak", "Polar H10"} {
		if !strings.Contains(body, text) {
			t.Fatalf("device page missing %q", text)
		}
	}
}
