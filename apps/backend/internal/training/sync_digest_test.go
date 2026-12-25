package training

import (
	"encoding/json"
	"testing"
)

func TestTrainingSyncDigestStable(t *testing.T) {
	row := map[string]any{
		"id":            "abc",
		"started_at":    "2026-11-30T10:00:00Z",
		"ended_at":      "2026-11-30T10:30:00Z",
		"deleted_at":    nil,
		"exercise_reps": []any{12, 10},
		"kind":          "gold",
		"samples":       json.RawMessage(`[{"t":"2026-11-30T10:00:01Z","bpm":120}]`),
	}
	a := TrainingSyncDigest(row)
	b := TrainingSyncDigest(row)
	if a == "" || a != b {
		t.Fatalf("digest %q vs %q", a, b)
	}
	if a != TrainingSyncDigest(map[string]any{
		"samples":       json.RawMessage(`[{"t":"2026-11-30T10:00:01Z","bpm":120}]`),
		"kind":          "gold",
		"id":            "abc",
		"ended_at":      "2026-11-30T10:30:00Z",
		"deleted_at":    nil,
		"started_at":    "2026-11-30T10:00:00Z",
		"exercise_reps": []any{12, 10},
	}) {
		t.Fatal("digest should not depend on map key order")
	}
}
