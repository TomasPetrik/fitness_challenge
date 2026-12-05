package trainingplan

import (
	"bytes"
	"encoding/json"
	"errors"
	"testing"
)

func TestDecodeKeepsEmomCardioAndAnExtraField(t *testing.T) {
	raw := []byte(`{
		"emom": {"level":"silver","breakSeconds":15,"slots":[{"move":"silverSnatch","emoms":8},{"move":"silverRow","emoms":12}],"note":"keep"},
		"cardio": {"workSeconds":45,"restSeconds":15,"rounds":8,"modality":"rowing"}
	}`)
	plans, err := DecodePlans(raw)
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Contains(plans["emom"], []byte(`"note":"keep"`)) && !bytes.Contains(plans["emom"], []byte(`"note": "keep"`)) {
		t.Fatalf("emom = %s", plans["emom"])
	}
	if _, ok := plans["cardio"]; !ok {
		t.Fatal("cardio missing")
	}
}

func TestDecodeAcceptsStrengthAndAStandardInterval(t *testing.T) {
	raw := []byte(`{
		"strength": {"third":"strengthSquat","sets":4,"setSeconds":30,"setRestSeconds":120,"exerciseRestSeconds":180},
		"gold": {"workSeconds":120,"restSeconds":90,"rounds":6,"modality":null}
	}`)
	if _, err := DecodePlans(raw); err != nil {
		t.Fatal(err)
	}
}

func TestMergeReplacesOnlyTheSentPlan(t *testing.T) {
	current := map[string]json.RawMessage{
		"emom": json.RawMessage(`{"level":"gold","breakSeconds":0,"slots":[{"move":"goldChin","emoms":10}]}`),
		"gold": json.RawMessage(`{"workSeconds":120,"restSeconds":120,"rounds":6,"modality":null}`),
	}
	patch, err := DecodePlans([]byte(`{"emom":{"level":"bronze","breakSeconds":0,"slots":[{"move":"bronzeChin","emoms":6}]}}`))
	if err != nil {
		t.Fatal(err)
	}
	merged := MergePlans(current, patch)
	if !bytes.Contains(merged["emom"], []byte("bronze")) {
		t.Fatalf("emom = %s", merged["emom"])
	}
	if !bytes.Contains(merged["gold"], []byte("120")) {
		t.Fatalf("gold = %s", merged["gold"])
	}
}

func TestAccountPlansKeepThisDeviceAndFillTheRest(t *testing.T) {
	own := map[string]json.RawMessage{
		"cardio": json.RawMessage(`{"rounds":8}`),
	}
	older := map[string]json.RawMessage{
		"emom":   json.RawMessage(`{"level":"silver"}`),
		"cardio": json.RawMessage(`{"rounds":5}`),
	}
	newer := map[string]json.RawMessage{
		"gold":   json.RawMessage(`{"rounds":6}`),
		"cardio": json.RawMessage(`{"rounds":7}`),
	}
	merged := accountPlans(own, []map[string]json.RawMessage{older, newer})
	if string(merged["emom"]) != `{"level":"silver"}` {
		t.Fatalf("emom = %s", merged["emom"])
	}
	if string(merged["gold"]) != `{"rounds":6}` {
		t.Fatalf("gold = %s", merged["gold"])
	}
	if string(merged["cardio"]) != `{"rounds":8}` {
		t.Fatalf("cardio = %s", merged["cardio"])
	}
}

func TestDecodeRejectsAPlanTheAppCannotRestore(t *testing.T) {
	samples := []string{
		`{}`,
		`{"speedFit":{"workSeconds":45,"restSeconds":15,"rounds":8}}`,
		`{"emom":{"level":"platinum","breakSeconds":0,"slots":[{"move":"goldChin","emoms":10}]}}`,
		`{"emom":{"level":"gold","breakSeconds":0,"slots":[]}}`,
		`{"emom":{"level":"gold","breakSeconds":0,"slots":[{"move":"goldChin","emoms":1.5}]}}`,
		`{"cardio":{"workSeconds":45,"restSeconds":15,"rounds":8,"modality":"swim"}}`,
		`{"strength":{"third":"strengthBench","sets":5,"setRestSeconds":180,"exerciseRestSeconds":180}}`,
	}
	for _, sample := range samples {
		_, err := DecodePlans([]byte(sample))
		if !errors.Is(err, ErrInvalid) {
			t.Fatalf("%s err = %v", sample, err)
		}
	}
}
