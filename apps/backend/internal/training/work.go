package training

import (
	"bytes"
	"encoding/json"
	"fmt"
	"time"
)

// Work is the logged repetitions and, for strength, the weight of each lift.
// Older rows stored only the repetition list.
// Span is one uninterrupted work or rest stretch inside a training.
type Span struct {
	Phase             string    `json:"phase"`
	Exercise          int       `json:"exercise"`
	Round             int       `json:"round"`
	StartedAt         time.Time `json:"started_at"`
	EndedAt           time.Time `json:"ended_at"`
	PrescribedSeconds int       `json:"prescribed_seconds"`
}

// Moves and Counts name the exercises and the minutes of each EMOM exercise.
// Without them a squat and a deadlift look the same on another phone.
type Work struct {
	Reps    []*int
	Weights []string
	Sets    [][]*int
	Spans   []Span
	Moves   []string
	Counts  []int
}

// maxMoveLength fits every exercise id of the app with room to spare.
const maxMoveLength = 64

// The 4 December 2026 sprint was stored with 2:45 labeled as work and the
// 15 s effort labeled as rest. A regular sprint is 2:50 easy and 0:10 hard.
const legacySprintClientID = "1796391855664"

func regularSprintSpans(spans []Span) []Span {
	if len(spans) == 0 {
		return spans
	}
	out := make([]Span, 0, len(spans)+1)
	for i := 0; i < len(spans); i++ {
		span := spans[i]
		if span.Phase == "work" && span.PrescribedSeconds == 165 && i+1 < len(spans) {
			next := spans[i+1]
			if next.Phase == "rest" && next.PrescribedSeconds == 15 && next.Exercise == span.Exercise {
				split := span.StartedAt.Add(170 * time.Second)
				out = append(out, Span{
					Phase:             "rest",
					Exercise:          span.Exercise,
					Round:             span.Round,
					StartedAt:         span.StartedAt,
					EndedAt:           split,
					PrescribedSeconds: 170,
				}, Span{
					Phase:             "work",
					Exercise:          span.Exercise,
					Round:             span.Round,
					StartedAt:         split,
					EndedAt:           next.EndedAt,
					PrescribedSeconds: 10,
				})
				i++
				continue
			}
		}
		if span.Phase == "work" && span.PrescribedSeconds == 165 {
			span.Phase = "rest"
			span.PrescribedSeconds = 170
		}
		out = append(out, span)
	}
	return out
}

func (w Work) empty() bool {
	return len(w.Reps) == 0 && len(w.Weights) == 0 && len(w.Sets) == 0 && len(w.Spans) == 0 &&
		len(w.Moves) == 0 && len(w.Counts) == 0
}

// keeping fills what an older app does not upload from the stored session.
func (w Work) keeping(stored Work) Work {
	if len(w.Spans) == 0 {
		w.Spans = stored.Spans
	}
	if len(w.Moves) == 0 {
		w.Moves = stored.Moves
	}
	if len(w.Counts) == 0 {
		w.Counts = stored.Counts
	}
	return w
}

// ParseWork reads the lists the app uploads. Empty fields are absent.
func ParseWork(reps, weights, sets, moves, counts json.RawMessage) (Work, error) {
	var work Work
	if err := decodeList(reps, &work.Reps); err != nil {
		return Work{}, err
	}
	if err := decodeList(weights, &work.Weights); err != nil {
		return Work{}, err
	}
	if err := decodeList(sets, &work.Sets); err != nil {
		return Work{}, err
	}
	if err := decodeList(moves, &work.Moves); err != nil {
		return Work{}, err
	}
	if err := decodeList(counts, &work.Counts); err != nil {
		return Work{}, err
	}
	if err := work.validate(); err != nil {
		return Work{}, err
	}
	return work, nil
}

// DecodeStored reads reps_json. A JSON array is the older repetition list.
func DecodeStored(raw []byte) (Work, error) {
	raw = bytes.TrimSpace(raw)
	if len(raw) == 0 || bytes.Equal(raw, []byte("null")) {
		return Work{}, nil
	}
	switch raw[0] {
	case '[':
		var reps []*int
		if err := json.Unmarshal(raw, &reps); err != nil {
			return Work{}, err
		}
		return Work{Reps: reps}, nil
	case '{':
		var body struct {
			Reps    []*int   `json:"reps"`
			Weights []string `json:"weights"`
			Sets    [][]*int `json:"sets"`
			Spans   []Span   `json:"spans"`
			Moves   []string `json:"moves"`
			Counts  []int    `json:"counts"`
		}
		if err := json.Unmarshal(raw, &body); err != nil {
			return Work{}, err
		}
		work := Work(body)
		if err := work.validate(); err != nil {
			return Work{}, err
		}
		return work, nil
	default:
		return Work{}, fmt.Errorf("invalid_training")
	}
}

// EncodeStored returns nil when there is nothing to keep.
func EncodeStored(work Work) ([]byte, error) {
	if work.empty() {
		return nil, nil
	}
	body := struct {
		Reps    []*int   `json:"reps,omitempty"`
		Weights []string `json:"weights,omitempty"`
		Sets    [][]*int `json:"sets,omitempty"`
		Spans   []Span   `json:"spans,omitempty"`
		Moves   []string `json:"moves,omitempty"`
		Counts  []int    `json:"counts,omitempty"`
	}(work)
	return json.Marshal(body)
}

func (w Work) validate() error {
	if len(w.Reps) > 12 {
		return fmt.Errorf("invalid_training")
	}
	for _, value := range w.Reps {
		if value != nil && (*value < 0 || *value > 999) {
			return fmt.Errorf("invalid_training")
		}
	}
	if len(w.Weights) > 12 {
		return fmt.Errorf("invalid_training")
	}
	for _, weight := range w.Weights {
		if len(weight) > 80 {
			return fmt.Errorf("invalid_training")
		}
	}
	if len(w.Sets) > 12 {
		return fmt.Errorf("invalid_training")
	}
	for _, row := range w.Sets {
		if len(row) > 30 {
			return fmt.Errorf("invalid_training")
		}
		for _, value := range row {
			if value != nil && (*value < 0 || *value > 999) {
				return fmt.Errorf("invalid_training")
			}
		}
	}
	if len(w.Moves) > 12 {
		return fmt.Errorf("invalid_training")
	}
	for _, move := range w.Moves {
		if len(move) > maxMoveLength {
			return fmt.Errorf("invalid_training")
		}
	}
	if len(w.Counts) > 12 {
		return fmt.Errorf("invalid_training")
	}
	for _, count := range w.Counts {
		if count < 0 || count > 999 {
			return fmt.Errorf("invalid_training")
		}
	}
	if len(w.Spans) > 400 {
		return fmt.Errorf("invalid_training")
	}
	for _, span := range w.Spans {
		if span.Phase != "work" && span.Phase != "rest" {
			return fmt.Errorf("invalid_training")
		}
		if span.Exercise < 0 || span.Exercise > 20 || span.Round < 0 || span.Round > 40 {
			return fmt.Errorf("invalid_training")
		}
		if span.PrescribedSeconds < 0 || span.PrescribedSeconds > 3600 {
			return fmt.Errorf("invalid_training")
		}
		if !span.EndedAt.After(span.StartedAt) {
			return fmt.Errorf("invalid_training")
		}
	}
	return nil
}

func parseSpans(raw json.RawMessage) ([]Span, error) {
	raw = bytes.TrimSpace(raw)
	if len(raw) == 0 || bytes.Equal(raw, []byte("null")) {
		return nil, nil
	}
	var spans []Span
	if err := json.Unmarshal(raw, &spans); err != nil {
		return nil, fmt.Errorf("invalid_training")
	}
	return spans, nil
}

func decodeList(raw json.RawMessage, dest any) error {
	raw = bytes.TrimSpace(raw)
	if len(raw) == 0 || bytes.Equal(raw, []byte("null")) {
		return nil
	}
	if err := json.Unmarshal(raw, dest); err != nil {
		return fmt.Errorf("invalid_training")
	}
	return nil
}
