package trainingplan

import (
	"encoding/json"
	"errors"
	"math"
	"strconv"
	"time"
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
	"airBike":  true,
	"skiErg":   true,
	"rowing":   true,
	"running":  true,
	"bike":     true,
	"jumpRope": true,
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
	case "cardio":
		return validateCardio(body)
	case "speedFit":
		return validateSpeedFit(body)
	case "calendar":
		return validateCalendar(body)
	case "programInputs":
		return validateProgramInputs(body)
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

func validateCardio(body map[string]any) error {
	if _, legacy := body["workSeconds"]; legacy && body["mode"] == nil {
		return validateInterval(body)
	}
	mode, _ := body["mode"].(string)
	switch mode {
	case "sprint", "steady", "zone2":
	default:
		return ErrInvalid
	}
	if err := validateCardioBlock(body["sprint"], true); err != nil {
		return err
	}
	if err := validateCardioBlock(body["steady"], false); err != nil {
		return err
	}
	zone, ok := body["zone2"].(map[string]any)
	if !ok {
		return ErrInvalid
	}
	minutes, ok := asInt(zone["minutes"])
	if !ok || minutes < 30 || minutes > 60 || minutes%5 != 0 {
		return ErrInvalid
	}
	return optionalModality(zone["modality"])
}

// validateSpeedFit expects one repetition count for each attempt.
func validateSpeedFit(body map[string]any) error {
	attempts, ok := body["repetitions"].([]any)
	if !ok || len(attempts) == 0 || len(attempts) > 5 {
		return ErrInvalid
	}
	for _, item := range attempts {
		count, ok := asInt(item)
		if !ok || count < 1 || count > 99 {
			return ErrInvalid
		}
	}
	return nil
}

// Longest preparation in the app: twelve months of four weeks.
const maxCalendarWeeks = 48

// validateCalendar checks the training plan the athlete follows: its start,
// the calculator inputs, and the order of days by week.
func validateCalendar(body map[string]any) error {
	productID, _ := body["productId"].(string)
	if productID == "" || len(productID) > 64 {
		return ErrInvalid
	}
	start, _ := body["startDate"].(string)
	if _, err := time.Parse(time.DateOnly, start); err != nil {
		return ErrInvalid
	}
	if inputs, ok := body["inputs"].(map[string]any); !ok || validateProgramInputs(inputs) != nil {
		return ErrInvalid
	}
	layouts, ok := body["layouts"].(map[string]any)
	if !ok {
		return ErrInvalid
	}
	for week, item := range layouts {
		layout, ok := item.(map[string]any)
		if !ok || !validCalendarWeek(week) || !validDayOrder(layout["order"]) {
			return ErrInvalid
		}
	}
	moves, ok := body["moves"].(map[string]any)
	if !ok {
		return ErrInvalid
	}
	for week, order := range moves {
		if !validCalendarWeek(week) || !validDayOrder(order) {
			return ErrInvalid
		}
	}
	return nil
}

// validateProgramInputs checks what was typed into the plan calculator. The
// app falls back to a default for a single bad value, so only the shape counts.
func validateProgramInputs(inputs map[string]any) error {
	if len(inputs) == 0 {
		return ErrInvalid
	}
	for _, key := range []string{"lifts", "enduranceTests", "verifiedStarts"} {
		value, exists := inputs[key]
		if !exists {
			continue
		}
		if _, ok := value.(map[string]any); !ok {
			return ErrInvalid
		}
	}
	return nil
}

func validCalendarWeek(key string) bool {
	week, err := strconv.Atoi(key)
	return err == nil && week >= 1 && week <= maxCalendarWeeks
}

// validDayOrder wants each of the seven days exactly once.
func validDayOrder(value any) bool {
	days, ok := value.([]any)
	if !ok || len(days) != 7 {
		return false
	}
	var seen [7]bool
	for _, item := range days {
		day, ok := asInt(item)
		if !ok || day < 0 || day > 6 || seen[day] {
			return false
		}
		seen[day] = true
	}
	return true
}

func validateCardioBlock(raw any, sprint bool) error {
	block, ok := raw.(map[string]any)
	if !ok {
		return ErrInvalid
	}
	work, workOK := asInt(block["workSeconds"])
	window, windowOK := asInt(block["windowSeconds"])
	if !workOK || !windowOK || window <= work {
		return ErrInvalid
	}
	if sprint {
		if work < 5 || work > 10 || window < 60 || window > 180 || window%15 != 0 {
			return ErrInvalid
		}
	} else if work < 15 || work > 30 || work%5 != 0 || window < 90 || window > 180 || window%15 != 0 {
		return ErrInvalid
	}
	return optionalModality(block["modality"])
}

func optionalModality(value any) error {
	if value == nil {
		return nil
	}
	name, ok := value.(string)
	if !ok || !modalities[name] {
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
