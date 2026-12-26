package training

import (
	"encoding/json"
	"strings"
	"testing"
	"time"
)

func TestDecodeStoredKeepsTheOldRepetitionList(t *testing.T) {
	work, err := DecodeStored([]byte(`[12,null,8]`))
	if err != nil {
		t.Fatal(err)
	}
	if len(work.Reps) != 3 || work.Reps[0] == nil || *work.Reps[0] != 12 || work.Reps[1] != nil {
		t.Fatalf("reps = %#v", work.Reps)
	}
	if len(work.Weights) != 0 || len(work.Sets) != 0 {
		t.Fatalf("old list grew extra fields: %+v", work)
	}
}

func TestEncodeStoredRoundTripsStrength(t *testing.T) {
	five, four := 5, 4
	work, err := ParseWork(
		nil,
		json.RawMessage(`["24 kg",""]`),
		json.RawMessage(`[[5,4,null],[]]`),
		json.RawMessage(`["strengthChin","strengthSquat"]`),
		nil,
	)
	if err != nil {
		t.Fatal(err)
	}
	raw, err := EncodeStored(work)
	if err != nil {
		t.Fatal(err)
	}
	decoded, err := DecodeStored(raw)
	if err != nil {
		t.Fatal(err)
	}
	if len(decoded.Weights) != 2 || decoded.Weights[0] != "24 kg" {
		t.Fatalf("weights = %#v", decoded.Weights)
	}
	if decoded.Sets[0][0] == nil || *decoded.Sets[0][0] != five || *decoded.Sets[0][1] != four || decoded.Sets[0][2] != nil {
		t.Fatalf("sets = %#v", decoded.Sets)
	}
	if len(decoded.Moves) != 2 || decoded.Moves[1] != "strengthSquat" {
		t.Fatalf("moves = %#v", decoded.Moves)
	}
}

func TestRegularSprintUsesTwoFiftyAndTen(t *testing.T) {
	start := time.Date(2026, 12, 4, 13, 44, 20, 664253000, time.UTC)
	window := 180 * time.Second
	spans := make([]Span, 0, 9)
	for lap := 0; lap < 4; lap++ {
		at := start.Add(time.Duration(lap) * window)
		spans = append(spans, Span{
			Phase:             "work",
			Exercise:          lap,
			StartedAt:         at,
			EndedAt:           at.Add(165 * time.Second),
			PrescribedSeconds: 165,
		}, Span{
			Phase:             "rest",
			Exercise:          lap,
			StartedAt:         at.Add(165 * time.Second),
			EndedAt:           at.Add(window),
			PrescribedSeconds: 15,
		})
	}
	last := start.Add(4 * window)
	spans = append(spans, Span{
		Phase:             "work",
		Exercise:          4,
		StartedAt:         last,
		EndedAt:           last.Add(165 * time.Second),
		PrescribedSeconds: 165,
	})

	got := regularSprintSpans(spans)
	if len(got) != 9 {
		t.Fatalf("spans = %d", len(got))
	}
	for lap := 0; lap < 4; lap++ {
		easy := got[lap*2]
		hard := got[lap*2+1]
		at := start.Add(time.Duration(lap) * window)
		if easy.Phase != "rest" || easy.PrescribedSeconds != 170 || !easy.EndedAt.Equal(at.Add(170*time.Second)) {
			t.Fatalf("easy %d = %+v", lap, easy)
		}
		if hard.Phase != "work" || hard.PrescribedSeconds != 10 || !hard.StartedAt.Equal(at.Add(170*time.Second)) || !hard.EndedAt.Equal(at.Add(window)) {
			t.Fatalf("sprint %d = %+v", lap, hard)
		}
	}
	tail := got[8]
	if tail.Phase != "rest" || tail.PrescribedSeconds != 170 || tail.Exercise != 4 {
		t.Fatalf("unfinished lap = %+v", tail)
	}
	again := regularSprintSpans(got)
	if len(again) != len(got) || again[1].PrescribedSeconds != 10 || again[0].PrescribedSeconds != 170 {
		t.Fatalf("second pass changed the sprint")
	}
}

func TestParseWorkRejectsAHugeRepetition(t *testing.T) {
	if _, err := ParseWork(json.RawMessage(`[1000]`), nil, nil, nil, nil); err == nil {
		t.Fatal("expected invalid repetitions")
	}
}

func TestAnUploadFromAnOlderAppKeepsTheExerciseNames(t *testing.T) {
	stored := Work{
		Moves:  []string{"strengthChin", "strengthDip", "strengthSquat"},
		Counts: []int{5, 5},
	}
	old := Work{Weights: []string{"20 kg", "40 kg", "120 kg"}}
	kept := old.keeping(stored)
	if len(kept.Moves) != 3 || kept.Moves[2] != "strengthSquat" || len(kept.Counts) != 2 {
		t.Fatalf("kept = %+v", kept)
	}

	renamed := Work{Moves: []string{"strengthChin", "strengthDip", "strengthDeadlift"}}
	if got := renamed.keeping(stored); got.Moves[2] != "strengthDeadlift" {
		t.Fatalf("a new name was lost: %+v", got.Moves)
	}
}

func TestParseWorkRejectsALongExerciseName(t *testing.T) {
	long, err := json.Marshal([]string{strings.Repeat("a", maxMoveLength+1)})
	if err != nil {
		t.Fatal(err)
	}
	if _, err := ParseWork(nil, nil, nil, long, nil); err == nil {
		t.Fatal("expected invalid moves")
	}
	if _, err := ParseWork(nil, nil, nil, nil, json.RawMessage(`[-1]`)); err == nil {
		t.Fatal("expected invalid minutes")
	}
}

func TestTheRowNamesTheExercises(t *testing.T) {
	raw, err := EncodeStored(Work{
		Weights: []string{"120 kg"},
		Moves:   []string{"strengthSquat"},
		Counts:  []int{8},
	})
	if err != nil {
		t.Fatal(err)
	}
	row := trainingJSON(Listed{ClientID: "one", Kind: "strength", Reps: raw, Samples: []byte("[]")}, nil)
	body, err := json.Marshal(row)
	if err != nil {
		t.Fatal(err)
	}
	for _, want := range []string{`"exercise_moves":["strengthSquat"]`, `"emom_counts":[8]`} {
		if !strings.Contains(string(body), want) {
			t.Fatalf("%s is not in %s", want, body)
		}
	}

	// A row without names keeps the digest that phones already stored.
	plain := trainingJSON(Listed{ClientID: "one", Kind: "gold", Samples: []byte("[]")}, nil)
	if _, ok := plain["exercise_moves"]; ok {
		t.Fatal("an empty name list changes the digest")
	}
}
