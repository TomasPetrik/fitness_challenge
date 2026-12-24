package admin

import (
	"database/sql"
	"encoding/json"
	"fmt"
	"html/template"
	"time"

	"fitness_challenge/backend/internal/progression"
	"fitness_challenge/backend/internal/training"
)

type progressionLegend struct {
	Label string
	Span  string
}

type progressionHeartPayload struct {
	Bounds []int `json:"bounds"`
	Lines  []progressionLineJSON `json:"lines"`
}

type progressionLineJSON struct {
	Key   string              `json:"key"`
	Label string              `json:"label"`
	Color string              `json:"color"`
	Dots  []progressionDotJSON `json:"dots"`
}

type progressionDotJSON struct {
	At    int64   `json:"at"`
	Value float64 `json:"value"`
	Date  string  `json:"date"`
}

func (h *Handler) strengthHeartProgression(deviceID string, bounds []int) (template.JS, []progressionLegend, error) {
	sessions, err := h.progressionSessions(deviceID, "strength")
	if err != nil {
		return "", nil, err
	}
	chart := progression.StrengthSessionHeart(sessions)
	if chart == nil || len(chart.Series) == 0 {
		return "", nil, nil
	}
	labels := map[string]string{
		"meanPeak":      "Average peak BPM",
		"meanAfterRest": "After rest",
	}
	lines := make([]progressionLineJSON, 0, len(chart.Series))
	legend := make([]progressionLegend, 0, len(chart.Series))
	for _, series := range chart.Series {
		dots := make([]progressionDotJSON, 0, len(series.Points))
		for _, point := range series.Points {
			dots = append(dots, progressionDotJSON{
				At:    point.At.UnixMilli(),
				Value: point.Value,
				Date:  formatProgressionDate(point.At),
			})
		}
		last := series.Points[len(series.Points)-1].Value
		color := zoneStrokeColor(bounds, last)
		lines = append(lines, progressionLineJSON{
			Key:   series.Key,
			Label: labels[series.Key],
			Color: color,
			Dots:  dots,
		})
		legend = append(legend, progressionLegend{
			Label: labels[series.Key],
			Span:  progressionSpan(series.Points),
		})
	}
	payload, err := json.Marshal(progressionHeartPayload{Bounds: bounds, Lines: lines})
	if err != nil {
		return "", nil, err
	}
	return template.JS(payload), legend, nil
}

func progressionSpan(points []progression.Point) string {
	if len(points) == 0 {
		return ""
	}
	first := int(points[0].Value + 0.5)
	if len(points) == 1 {
		return fmt.Sprintf("%d", first)
	}
	last := int(points[len(points)-1].Value + 0.5)
	return fmt.Sprintf("%d → %d", first, last)
}

func formatProgressionDate(at time.Time) string {
	return at.Format("Jan 2")
}

func (h *Handler) progressionSessions(deviceID, kind string) ([]progression.Session, error) {
	rows, err := h.DB.Query(`
		SELECT client_id, started_at, ended_at, samples_json, reps_json, deleted_at
		FROM trainings
		WHERE device_id = ? AND kind = ? AND deleted_at IS NULL
		ORDER BY started_at ASC`, deviceID, kind)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []progression.Session
	for rows.Next() {
		var clientID string
		var started, ended time.Time
		var samplesRaw, repsRaw []byte
		var deleted sql.NullTime
		if err := rows.Scan(&clientID, &started, &ended, &samplesRaw, &repsRaw, &deleted); err != nil {
			return nil, err
		}
		samples, err := progression.ParseSamples(samplesRaw)
		if err != nil {
			return nil, err
		}
		work, err := training.DecodeStored(repsRaw)
		if err != nil {
			return nil, err
		}
		list = append(list, progression.Session{
			ID:        clientID,
			StartedAt: started,
			EndedAt:   ended,
			Kind:      kind,
			Samples:   samples,
			Spans:     work.Spans,
			Deleted:   deleted.Valid,
		})
	}
	return list, rows.Err()
}

func zoneStrokeColor(bounds []int, bpm float64) string {
	if len(bounds) != 6 {
		return "#7AD138"
	}
	zone := zoneFor(int(bpm+0.5), bounds)
	colors := []string{"#CBD4D5", "#52D0EF", "#7AD138", "#F8CA22", "#E92F6F"}
	if zone < 1 || zone > 5 {
		return colors[2]
	}
	return colors[zone-1]
}