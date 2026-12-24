package admin

import (
	"context"
	"encoding/json"
	"fmt"
	"strings"
	"unicode"

	"fitness_challenge/backend/internal/trainingplan"
)

type planLine struct {
	Name   string
	Detail string
}

type plansView struct {
	Saved bool
	Lines []planLine
}

func (h *Handler) accountTrainingPlans(ctx context.Context, userID string) plansView {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT p.plans
		FROM device_training_plans p
		JOIN devices d ON d.id = p.device_id
		WHERE d.user_id = ?
		ORDER BY p.updated_at ASC, p.device_id ASC`, userID)
	if err != nil {
		return plansView{}
	}
	defer rows.Close()
	var layers []map[string]json.RawMessage
	for rows.Next() {
		var raw []byte
		if err := rows.Scan(&raw); err != nil {
			return plansView{}
		}
		var plans map[string]json.RawMessage
		if err := json.Unmarshal(raw, &plans); err != nil || len(plans) == 0 {
			continue
		}
		layers = append(layers, plans)
	}
	if err := rows.Err(); err != nil {
		return plansView{}
	}
	return describePlans(trainingplan.MergeLayers(layers))
}

func describePlans(plans map[string]json.RawMessage) plansView {
	lines := make([]planLine, 0, 8)
	for _, kind := range []string{"emom", "strength", "gold", "silver", "bronze", "speedFit", "cardio"} {
		raw, ok := plans[kind]
		if !ok {
			continue
		}
		if kind == "cardio" {
			lines = append(lines, cardioPlanLines(raw)...)
			continue
		}
		detail := planDetail(kind, raw)
		if detail == "" {
			continue
		}
		lines = append(lines, planLine{Name: planName(kind), Detail: detail})
	}
	if len(lines) == 0 {
		return plansView{}
	}
	return plansView{Saved: true, Lines: lines}
}

func planName(kind string) string {
	switch kind {
	case "emom":
		return "EMOM"
	case "cardio":
		return "Cardio"
	default:
		return splitCamel(kind)
	}
}

func planDetail(kind string, raw json.RawMessage) string {
	var body map[string]any
	if err := json.Unmarshal(raw, &body); err != nil || body == nil {
		return ""
	}
	switch kind {
	case "emom":
		return emomDetail(body)
	case "strength":
		return strengthDetail(body)
	case "speedFit":
		return speedFitDetail(body)
	default:
		return intervalDetail(body)
	}
}

func emomDetail(body map[string]any) string {
	level, _ := body["level"].(string)
	if level == "" {
		return ""
	}
	parts := []string{splitCamel(level)}
	if slots, ok := body["slots"].([]any); ok && len(slots) > 0 {
		moves := make([]string, 0, len(slots))
		for _, item := range slots {
			slot, ok := item.(map[string]any)
			if !ok {
				continue
			}
			move, _ := slot["move"].(string)
			emoms, ok := jsonInt(slot["emoms"])
			if move == "" || !ok {
				continue
			}
			moves = append(moves, fmt.Sprintf("%s × %d", moveLabel(move), emoms))
		}
		if len(moves) > 0 {
			parts = append(parts, strings.Join(moves, ", "))
		}
	}
	if seconds, ok := jsonInt(body["breakSeconds"]); ok && seconds > 0 {
		parts = append(parts, "break "+clockLabel(seconds))
	}
	return strings.Join(parts, " · ")
}

func strengthDetail(body map[string]any) string {
	third, _ := body["third"].(string)
	sets, ok := jsonInt(body["sets"])
	if third == "" || !ok {
		return ""
	}
	lifts := "Chin, dip, " + strings.ToLower(moveLabel(third))
	work := fmt.Sprintf("%d sets", sets)
	if seconds, ok := jsonInt(body["setSeconds"]); ok {
		work = fmt.Sprintf("%d × %s", sets, clockLabel(seconds))
	}
	parts := []string{lifts, work}
	if seconds, ok := jsonInt(body["setRestSeconds"]); ok {
		parts = append(parts, "rest "+clockLabel(seconds))
	}
	if seconds, ok := jsonInt(body["exerciseRestSeconds"]); ok {
		parts = append(parts, "between "+clockLabel(seconds))
	}
	return strings.Join(parts, " · ")
}

func speedFitDetail(body map[string]any) string {
	attempts, _ := body["repetitions"].([]any)
	counts := make([]string, 0, len(attempts))
	for _, item := range attempts {
		if count, ok := jsonInt(item); ok {
			counts = append(counts, fmt.Sprintf("%d", count))
		}
	}
	if len(counts) == 0 {
		return ""
	}
	return strings.Join(counts, " / ") + " reps"
}

func cardioPlanLines(raw json.RawMessage) []planLine {
	var body map[string]any
	if err := json.Unmarshal(raw, &body); err != nil || body == nil {
		return nil
	}
	mode, _ := body["mode"].(string)
	if mode == "" {
		detail := intervalDetail(body)
		if detail == "" {
			return nil
		}
		return []planLine{{Name: "Cardio", Detail: detail}}
	}
	lines := make([]planLine, 0, 3)
	if detail := cardioIntervalDetail(body["sprint"], true); detail != "" {
		lines = append(lines, planLine{
			Name:   "Cardio sprint",
			Detail: markSelected(detail, mode == "sprint"),
		})
	}
	if detail := cardioIntervalDetail(body["steady"], false); detail != "" {
		lines = append(lines, planLine{
			Name:   "Cardio 30 min",
			Detail: markSelected(detail, mode == "steady"),
		})
	}
	if detail := cardioZoneDetail(body["zone2"]); detail != "" {
		lines = append(lines, planLine{
			Name:   "Cardio zone 2",
			Detail: markSelected(detail, mode == "zone2"),
		})
	}
	return lines
}

func markSelected(detail string, selected bool) string {
	if !selected {
		return detail
	}
	return detail + " · selected"
}

func cardioIntervalDetail(raw any, sprint bool) string {
	block, ok := raw.(map[string]any)
	if !ok {
		return ""
	}
	work, workOK := jsonInt(block["workSeconds"])
	window, windowOK := jsonInt(block["windowSeconds"])
	if !workOK || !windowOK || window <= work {
		return ""
	}
	rounds := 900 / window
	if !sprint {
		rounds = 1800 / window
	}
	if rounds < 1 {
		rounds = 1
	}
	parts := []string{}
	if modality, ok := block["modality"].(string); ok && modality != "" {
		parts = append(parts, modalityLabel(modality))
	}
	effort := "work"
	if sprint {
		effort = "sprint"
	}
	parts = append(parts,
		clockLabel(work)+" "+effort,
		clockLabel(window-work)+" rest",
		fmt.Sprintf("%d rounds", rounds),
	)
	return strings.Join(parts, " · ")
}

func cardioZoneDetail(raw any) string {
	zone, ok := raw.(map[string]any)
	if !ok {
		return ""
	}
	minutes, ok := jsonInt(zone["minutes"])
	if !ok {
		return ""
	}
	parts := []string{}
	if modality, ok := zone["modality"].(string); ok && modality != "" {
		parts = append(parts, modalityLabel(modality))
	}
	parts = append(parts, fmt.Sprintf("%d min", minutes))
	return strings.Join(parts, " · ")
}

func intervalDetail(body map[string]any) string {
	work, workOK := jsonInt(body["workSeconds"])
	rest, restOK := jsonInt(body["restSeconds"])
	rounds, roundsOK := jsonInt(body["rounds"])
	if !workOK || !restOK || !roundsOK {
		return ""
	}
	parts := []string{}
	if modality, ok := body["modality"].(string); ok && modality != "" {
		parts = append(parts, modalityLabel(modality))
	}
	parts = append(parts,
		clockLabel(work)+" work",
		clockLabel(rest)+" rest",
		fmt.Sprintf("%d rounds", rounds),
	)
	return strings.Join(parts, " · ")
}

func moveLabel(name string) string {
	label := splitCamel(name)
	for _, prefix := range []string{"Gold ", "Silver ", "Bronze ", "Strength "} {
		if strings.HasPrefix(label, prefix) && len(label) > len(prefix) {
			return label[len(prefix):]
		}
	}
	return label
}

func modalityLabel(name string) string {
	switch name {
	case "airBike":
		return "Air bike"
	case "skiErg":
		return "Ski erg"
	case "crossCountry":
		return "Cross-country"
	case "jumpRope":
		return "Jump rope"
	default:
		return splitCamel(name)
	}
}

func splitCamel(name string) string {
	if name == "" {
		return ""
	}
	var b strings.Builder
	for i, r := range name {
		if i > 0 && unicode.IsUpper(r) {
			b.WriteByte(' ')
		}
		if i == 0 {
			r = unicode.ToUpper(r)
		}
		b.WriteRune(r)
	}
	return b.String()
}

func clockLabel(seconds int) string {
	if seconds < 60 {
		return fmt.Sprintf("%d s", seconds)
	}
	return fmt.Sprintf("%d:%02d", seconds/60, seconds%60)
}

func jsonInt(value any) (int, bool) {
	number, ok := value.(float64)
	if !ok {
		return 0, false
	}
	return int(number), true
}
