package admin

import (
	"encoding/json"
	"testing"
)

func TestDescribePlansShowsTheSharedSetup(t *testing.T) {
	older := map[string]json.RawMessage{
		"emom": json.RawMessage(`{"level":"gold","breakSeconds":0,"slots":[{"move":"goldChin","emoms":10},{"move":"goldBurpee","emoms":10}]}`),
		"gold": json.RawMessage(`{"workSeconds":120,"restSeconds":120,"rounds":6,"modality":null}`),
	}
	newer := map[string]json.RawMessage{
		"cardio":   json.RawMessage(`{"workSeconds":45,"restSeconds":15,"rounds":8,"modality":"airBike"}`),
		"strength": json.RawMessage(`{"third":"strengthDeadlift","sets":5,"setSeconds":30,"setRestSeconds":180,"exerciseRestSeconds":180}`),
	}
	view := describePlans(mergeForTest(older, newer))
	if !view.Saved {
		t.Fatal("expected a saved setup")
	}
	got := map[string]string{}
	for _, line := range view.Lines {
		got[line.Name] = line.Detail
	}
	want := map[string]string{
		"EMOM":     "Gold · Chin × 10, Burpee × 10",
		"Strength": "Chin, dip, deadlift · 5 × 30 s · rest 3:00 · between 3:00",
		"Gold":     "2:00 work · 2:00 rest · 6 rounds",
		"Cardio":   "Air bike · 45 s work · 15 s rest · 8 rounds",
	}
	for name, detail := range want {
		if got[name] != detail {
			t.Fatalf("%s = %q", name, got[name])
		}
	}
}

func mergeForTest(layers ...map[string]json.RawMessage) map[string]json.RawMessage {
	merged := map[string]json.RawMessage{}
	for _, layer := range layers {
		for key, value := range layer {
			merged[key] = value
		}
	}
	return merged
}
