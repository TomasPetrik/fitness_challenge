package admin

import (
	"bytes"
	"encoding/json"
	"fmt"
	"html/template"
	"strings"
	"testing"
	"time"

	"fitness_challenge/backend/internal/devicestate"
	"fitness_challenge/backend/internal/training"
)

func TestFormatTimeUsesDayMonthYear(t *testing.T) {
	got := formatTime(time.Date(2026, 12, 1, 14, 40, 0, 0, time.UTC))
	if got != "01.12.2026 14:40" {
		t.Fatalf("time = %q", got)
	}
}

func TestHeartRateChartKeepsEverySample(t *testing.T) {
	started := time.Date(2026, 11, 29, 11, 55, 40, 0, time.UTC)
	ended := started.Add(21 * time.Second)
	var raw bytes.Buffer
	raw.WriteByte('[')
	for i := 0; i < 121; i++ {
		if i > 0 {
			raw.WriteByte(',')
		}
		at := started.Add(time.Duration(i) * 100 * time.Millisecond)
		fmt.Fprintf(&raw, `{"t":%q,"bpm":%d}`, at.UTC().Format(time.RFC3339Nano), 50+i%20)
	}
	raw.WriteByte(']')

	chart, err := heartRateChartJSON(started, ended, raw.Bytes())
	if err != nil {
		t.Fatal(err)
	}
	var decoded heartRateChart
	if err := json.Unmarshal([]byte(chart), &decoded); err != nil {
		t.Fatal(err)
	}
	if len(decoded.Samples) != 121 {
		t.Fatalf("samples = %d, want every sample", len(decoded.Samples))
	}
	if decoded.Started != started.UnixMicro() || decoded.Ended != ended.UnixMicro() {
		t.Fatalf("window = %d..%d", decoded.Started, decoded.Ended)
	}
	first, err := time.Parse(time.RFC3339Nano, started.Format(time.RFC3339Nano))
	if err != nil {
		t.Fatal(err)
	}
	if decoded.Samples[0].T != first.UnixMicro() || decoded.Samples[0].BPM != 50 {
		t.Fatalf("first sample = %+v", decoded.Samples[0])
	}
}

func TestHeartRateChartRejectsBadTime(t *testing.T) {
	_, err := heartRateChartJSON(time.Now(), time.Now(), []byte(`[{"t":"yesterday","bpm":60}]`))
	if err == nil {
		t.Fatal("expected an error")
	}
}

func TestTrainingPageRendersChart(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	started := time.Date(2026, 11, 29, 11, 55, 40, 168305000, time.UTC)
	ended := started.Add(21 * time.Second)
	raw := []byte(`[{"t":"2026-11-29T11:55:40.168305Z","bpm":53},{"t":"2026-11-29T11:55:41.158668Z","bpm":52}]`)
	chart, err := heartRateChartJSON(started, ended, raw)
	if err != nil {
		t.Fatal(err)
	}
	profile := onboardingFrom(devicestate.Profile{}, false)
	zones, err := profile.zonesJSON()
	if err != nil {
		t.Fatal(err)
	}
	var page bytes.Buffer
	err = tmpl.ExecuteTemplate(&page, "training.html", map[string]any{
		"Training": trainingView{
			DeviceID: "device-1",
			Started:  "2026-11-29 11:55 UTC",
			Ended:    "2026-11-29 11:56 UTC",
			Duration: "0m 21s",
			Name:     "EMOM",
			Avg:      "53",
			Max:      "56",
			Samples:  "21",
		},
		"HasSamples": true,
		"Chart":      chart,
		"Onboarding": profile,
		"Zones":      zones,
	})
	if err != nil {
		t.Fatal(err)
	}
	body := page.String()
	if strings.Contains(body, "<th>Time</th>") || strings.Contains(body, "Showing the first 120") {
		t.Fatal("sample table is still on the page")
	}
	if !strings.Contains(body, `id="hr-chart"`) || !strings.Contains(body, `"bpm":53`) {
		t.Fatal("chart data missing")
	}
	if !strings.Contains(body, `"maxBpm":187`) {
		t.Fatal("chart zones missing")
	}
	if strings.Contains(body, "only on the device") {
		t.Fatal("chart still ignores the saved onboarding")
	}
	if strings.Contains(body, "&#34;") {
		t.Fatal("chart json was html-escaped inside the script")
	}
}

func TestTrainingPageShowsZonesAndRepetitions(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	bounds := onboardingFrom(devicestate.Profile{AgeYears: 30, Sex: "male"}, true).Bounds
	started := time.Date(2026, 11, 29, 15, 23, 0, 0, time.UTC)
	ended := started.Add(50 * time.Minute)
	lines := zoneLines([]heartRatePoint{
		{BPM: 140},
		{BPM: 178},
	}, bounds, ended.Sub(started))
	if len(lines) != 5 || lines[0].Time != "00:25:00" || lines[2].Time != "00:25:00" {
		t.Fatalf("zones = %+v", lines)
	}
	five, four, three := 5, 4, 3
	raw, err := training.EncodeStored(training.Work{
		Weights: []string{"24", ""},
		Sets:    [][]*int{{&five, &four, &three}, {}},
	})
	if err != nil {
		t.Fatal(err)
	}
	reps := repetitionLines("strength", raw)
	var page bytes.Buffer
	err = tmpl.ExecuteTemplate(&page, "training.html", map[string]any{
		"Training": trainingView{
			Name: "Strength", Started: "now", Duration: "50 min",
			Zones: lines, Reps: reps,
		},
		"HasSamples": false,
		"Onboarding": onboardingView{Note: "profile"},
		"Zones":      template.JS(`{"maxBpm":187,"bounds":[94,112,131,150,168,187]}`),
	})
	if err != nil {
		t.Fatal(err)
	}
	body := page.String()
	for _, text := range []string{"Time in zones", "00:25:00", "Repetitions", "Exercise 1", "24", "Total"} {
		if !strings.Contains(body, text) {
			t.Fatalf("training page missing %q", text)
		}
	}
	if strings.Contains(body, "Exercise 2") {
		t.Fatal("an empty lift is on the page")
	}
}

func TestDevicePageOpensTrainingOnTheRight(t *testing.T) {
	tmpl, err := LoadTemplates()
	if err != nil {
		t.Fatal(err)
	}
	profile := onboardingFrom(devicestate.Profile{}, false)
	zones, err := profile.zonesJSON()
	if err != nil {
		t.Fatal(err)
	}
	var page bytes.Buffer
	err = tmpl.ExecuteTemplate(&page, "devices.html", map[string]any{
		"Devices":    []deviceView{{ID: "device-1", Label: "Phone", Trainings: 1}},
		"SelectedID": "device-1",
		"Selected":   deviceView{ID: "device-1", Label: "Phone", Platform: "ios", Version: "1.0"},
		"Onboarding": profile,
		"Settings":   settingsFrom(devicestate.Settings{}, false),
		"Trainings": []trainingView{{
			ID: "tr-1", Name: "EMOM", Started: "01.12.2026 14:40", Duration: "12 min",
			Href: "/admin/devices/device-1/trainings/tr-1", Selected: true,
		}},
		"Training": trainingView{
			ID: "tr-1", DeviceID: "device-1", Name: "EMOM",
			Started: "now", Ended: "later", Duration: "12 min",
		},
		"HasSamples": false,
		"Zones":      zones,
		"DeviceHref": "/admin/devices/device-1",
	})
	if err != nil {
		t.Fatal(err)
	}
	body := page.String()
	for _, text := range []string{
		`href="/admin/devices/device-1/trainings/tr-1"`,
		"01.12.2026 14:40 · 12 min",
		"Heart rate",
		"EMOM",
		"General info",
	} {
		if !strings.Contains(body, text) {
			t.Fatalf("device drill missing %q", text)
		}
	}
	if strings.Count(body, `class="column pane"`) != 1 || !strings.Contains(body, `class="column rail"`) {
		t.Fatal("training detail is not beside a narrow training list")
	}
	if !strings.Contains(body, "<details") || !strings.Contains(body, "Device details") {
		t.Fatal("device info stays open beside the training")
	}
}
