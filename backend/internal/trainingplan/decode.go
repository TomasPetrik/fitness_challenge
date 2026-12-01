package trainingplan

import (
	"encoding/json"
	"errors"
	"math"
	"unicode"
	"unicode/utf8"
)

// ErrInvalid means the body is not a set of training plans the app can restore.
var ErrInvalid = errors.New("invalid_plans")

var intervalKinds = map[string]bool{
	"gold":   true,
	"silver": true,
	"bronze": true,
	"cardio": true,
}

var modalities = map[string]bool{
	"airBike":      true,
	"skiErg":       true,
	"rowing":       true,
	"running":      true,
	"bike":         true,
	"crossCountry": true,
	"jumpRope":     true,
}

// DecodePlans checks one upload. Keys the app does not send are rejected.
// A value is kept as the phone sent it once the required fields check out,
// so a later field still round-trips.
func DecodePlans(raw json.RawMessage) (map[string]json.RawMessage, error) {
	if len(raw) == 0 || string(raw) == "null" {
		return nil, ErrInvalid
	}
	var fields map[string]json.RawMessage
	if err := json.Unmarshal(raw, &fields); err != nil || len(fields) == 0 {
		return nil, ErrInvalid
	}
	for key, value := range fields {
		if err := validatePlan(key, value); err != nil {
			return nil, ErrInvalid
		}
	}
	return fields, nil
}

// MergePlans replaces only the trainings present in the upload.
func MergePlans(current, patch map[string]json.RawMessage) map[string]json.RawMessage {
	merged := make(map[string]json.RawMessage, len(current)+len(patch))
	for key, value := range current {
		merged[key] = value
	}
	for key, value := range patch {
		merged[key] = append(json.RawMessage(nil), value...)
	}
	return merged
}

func validatePlan(kind string, raw json.RawMessage) error {
	var body map[string]any
	if err := json.Unmarshal(raw, &body); err != nil || body == nil {
		return ErrInvalid
	}
	switch kind {
	case "emom":
		return validateEmom(body)
	case "strength":
		return validateStrength(body)
	default:
		if !intervalKinds[kind] {
			return ErrInvalid
		}
		return validateInterval(body)
	}
}

func validateEmom(body map[string]any) error {
	level, _ := body["level"].(string)
	switch level {
	case "gold", "silver", "bronze":
	default:
		return ErrInvalid
	}
	breakSeconds, ok := asInt(body["breakSeconds"])
	if !ok || breakSeconds < 0 || breakSeconds > 300 {
		return ErrInvalid
	}
	slots, ok := body["slots"].([]any)
	if !ok || len(slots) == 0 || len(slots) > 12 {
		return ErrInvalid
	}
	for _, item := range slots {
		slot, ok := item.(map[string]any)
		if !ok {
			return ErrInvalid
		}
		move, _ := slot["move"].(string)
		if !validMoveName(move) {
			return ErrInvalid
		}
		emoms, ok := asInt(slot["emoms"])
		if !ok || emoms < 1 || emoms > 20 {
			return ErrInvalid
		}
	}
	return nil
}

func validateStrength(body map[string]any) error {
	third, _ := body["third"].(string)
	if third != "strengthDeadlift" && third != "strengthSquat" {
		return ErrInvalid
	}
	sets, ok := asInt(body["sets"])
	if !ok || sets < 1 || sets > 12 {
		return ErrInvalid
	}
	if _, exists := body["setSeconds"]; exists {
		if !validSpan(body["setSeconds"]) {
			return ErrInvalid
		}
	}
	if !validSpan(body["setRestSeconds"]) || !validSpan(body["exerciseRestSeconds"]) {
		return ErrInvalid
	}
	return nil
}

func validateInterval(body map[string]any) error {
	if !validSpan(body["workSeconds"]) || !validSpan(body["restSeconds"]) {
		return ErrInvalid
	}
	rounds, ok := asInt(body["rounds"])
	if !ok || rounds < 1 || rounds > 12 {
		return ErrInvalid
	}
	modality, exists := body["modality"]
	if !exists || modality == nil {
		return nil
	}
	name, ok := modality.(string)
	if !ok || !modalities[name] {
		return ErrInvalid
	}
	return nil
}

func validSpan(value any) bool {
	seconds, ok := asInt(value)
	return ok && seconds >= 5 && seconds <= 600
}

func validMoveName(name string) bool {
	if name == "" || utf8.RuneCountInString(name) > 64 {
		return false
	}
	for i, r := range name {
		if i == 0 && !unicode.IsLetter(r) {
			return false
		}
		if !unicode.IsLetter(r) && !unicode.IsDigit(r) {
			return false
		}
	}
	return true
}

func asInt(value any) (int, bool) {
	number, ok := value.(float64)
	if !ok || math.IsNaN(number) || math.IsInf(number, 0) {
		return 0, false
	}
	if number != math.Trunc(number) {
		return 0, false
	}
	return int(number), true
}
