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

func TestDecodeAcceptsThreeCardioTypes(t *testing.T) {
	raw := []byte(`{"cardio":{"mode":"sprint","sprint":{"workSeconds":10,"windowSeconds":180,"modality":"airBike"},"steady":{"workSeconds":30,"windowSeconds":120,"modality":"rowing"},"zone2":{"minutes":30,"modality":"running"}}}`)
	if _, err := DecodePlans(raw); err != nil {
		t.Fatal(err)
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

func TestDecodeAcceptsSpeedFitRepetitions(t *testing.T) {
	if _, err := DecodePlans([]byte(`{"speedFit":{"repetitions":[8,7,5]}}`)); err != nil {
		t.Fatal(err)
	}
}

func TestDecodeAcceptsTheCalendarOfAPlan(t *testing.T) {
	raw := []byte(`{"calendar":{"productId":"p","startDate":"2027-01-04","inputs":{"level":"gold"},
		"layouts":{"1":{"order":[6,0,1,2,3,4,5],"rest":[1]}},"moves":{"3":[0,2,1,3,4,5,6]},
		"applied":{"week":3,"day":2},"ended":false}}`)
	if _, err := DecodePlans(raw); err != nil {
		t.Fatal(err)
	}
}

func TestDecodeKeepsTheCalculatorInputs(t *testing.T) {
	raw := []byte(`{"programInputs":{"level":"gold","bodyWeightKg":82.5,
		"lifts":{"pullUp":{"loadKg":45,"repetitions":3}},"enduranceTests":{"legRaise":35},
		"verifiedStarts":{"legRaise":10}}}`)
	plans, err := DecodePlans(raw)
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Contains(plans["programInputs"], []byte(`"legRaise":10`)) {
		t.Fatalf("programInputs = %s", plans["programInputs"])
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

func TestMergeLayersLetsTheNewestChoiceWin(t *testing.T) {
	older := map[string]json.RawMessage{
		"emom":   json.RawMessage(`{"level":"silver"}`),
		"cardio": json.RawMessage(`{"rounds":5}`),
	}
	newer := map[string]json.RawMessage{
		"gold":   json.RawMessage(`{"rounds":6}`),
		"cardio": json.RawMessage(`{"rounds":8}`),
	}
	merged := MergePlans(MergeLayers([]map[string]json.RawMessage{older, newer}), map[string]json.RawMessage{
		"cardio": json.RawMessage(`{"rounds":9}`),
	})
	if string(merged["emom"]) != `{"level":"silver"}` {
		t.Fatalf("emom = %s", merged["emom"])
	}
	if string(merged["gold"]) != `{"rounds":6}` {
		t.Fatalf("gold = %s", merged["gold"])
	}
	if string(merged["cardio"]) != `{"rounds":9}` {
		t.Fatalf("cardio = %s", merged["cardio"])
	}
}

func TestDecodeRejectsAPlanTheAppCannotRestore(t *testing.T) {
	samples := []string{
		`{}`,
		`{"speedFit":{"workSeconds":45,"restSeconds":15,"rounds":8}}`,
		`{"speedFit":{"repetitions":[]}}`,
		`{"calendar":{}}`,
		`{"programInputs":{}}`,
		`{"programInputs":{"level":"gold","lifts":[1]}}`,
		`{"calendar":{"productId":"p","startDate":"4.1.2027","inputs":{"level":"gold"},"layouts":{},"moves":{}}}`,
		`{"calendar":{"productId":"p","startDate":"2027-01-04","inputs":{"level":"gold"},"layouts":{"1":{"order":[0,0,1,2,3,4,5]}},"moves":{}}}`,
		`{"calendar":{"productId":"p","startDate":"2027-01-04","inputs":{"level":"gold"},"layouts":{},"moves":{"49":[0,1,2,3,4,5,6]}}}`,
		`{"speedFit":{"repetitions":[8,0,5]}}`,
		`{"emom":{"level":"platinum","breakSeconds":0,"slots":[{"move":"goldChin","emoms":10}]}}`,
		`{"emom":{"level":"gold","breakSeconds":0,"slots":[]}}`,
		`{"emom":{"level":"gold","breakSeconds":0,"slots":[{"move":"goldChin","emoms":1.5}]}}`,
		`{"cardio":{"workSeconds":45,"restSeconds":15,"rounds":8,"modality":"swim"}}`,
		`{"cardio":{"mode":"easy"}}`,
		`{"cardio":{"mode":"sprint","sprint":{"workSeconds":45,"windowSeconds":180,"modality":"bike"},"steady":{"workSeconds":15,"windowSeconds":180,"modality":"bike"},"zone2":{"minutes":45,"modality":"bike"}}}`,
		`{"strength":{"third":"strengthBench","sets":5,"setRestSeconds":180,"exerciseRestSeconds":180}}`,
	}
	for _, sample := range samples {
		_, err := DecodePlans([]byte(sample))
		if !errors.Is(err, ErrInvalid) {
			t.Fatalf("%s err = %v", sample, err)
		}
	}
}
