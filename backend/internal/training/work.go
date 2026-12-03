package training

import (
	"bytes"
	"encoding/json"
	"fmt"
)

// Work is the logged repetitions and, for strength, the weight of each lift.
// Older rows stored only the repetition list.
type Work struct {
	Reps    []*int
	Weights []string
	Sets    [][]*int
}

func (w Work) empty() bool {
	return len(w.Reps) == 0 && len(w.Weights) == 0 && len(w.Sets) == 0
}

// ParseWork reads the three fields the app uploads. Empty fields are absent.
func ParseWork(reps, weights, sets json.RawMessage) (Work, error) {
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
		}
		if err := json.Unmarshal(raw, &body); err != nil {
			return Work{}, err
		}
		return Work{Reps: body.Reps, Weights: body.Weights, Sets: body.Sets}, nil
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
	}{Reps: work.Reps, Weights: work.Weights, Sets: work.Sets}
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
	return nil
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
