package training

import (
	"encoding/json"
	"testing"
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
}

func TestParseWorkRejectsAHugeRepetition(t *testing.T) {
	if _, err := ParseWork(json.RawMessage(`[1000]`), nil, nil); err == nil {
		t.Fatal("expected invalid repetitions")
	}
}
