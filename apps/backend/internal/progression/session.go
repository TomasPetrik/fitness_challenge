package progression

import (
	"encoding/json"
	"time"

	"fitness_challenge/backend/internal/training"
)

// Sample is one heart-rate reading.
type Sample struct {
	At  time.Time
	BPM int
}

// Session is one finished training used for progression charts.
type Session struct {
	ID        string
	StartedAt time.Time
	EndedAt   time.Time
	Kind      string
	Samples   []Sample
	Spans     []training.Span
	Deleted   bool
}

// ParseSamples reads samples_json from the database.
func ParseSamples(raw []byte) ([]Sample, error) {
	if len(raw) == 0 {
		return nil, nil
	}
	var decoded []struct {
		At  string `json:"t"`
		BPM int    `json:"bpm"`
	}
	if err := json.Unmarshal(raw, &decoded); err != nil {
		return nil, err
	}
	out := make([]Sample, 0, len(decoded))
	for _, item := range decoded {
		at, err := time.Parse(time.RFC3339Nano, item.At)
		if err != nil {
			at, err = time.Parse(time.RFC3339, item.At)
		}
		if err != nil {
			return nil, err
		}
		out = append(out, Sample{At: at, BPM: item.BPM})
	}
	return out, nil
}

// Point is one plotted session.
type Point struct {
	SessionID string
	At        time.Time
	Value     float64
}

// Series is one line on the heart progression chart.
type Series struct {
	Key    string
	Points []Point
}

// SessionHeartChart is mean peak and mean pulse after rest across sessions.
type SessionHeartChart struct {
	Series []Series
}

// StrengthSessionHeart builds the strength heart chart from oldest session first.
func StrengthSessionHeart(sessions []Session) *SessionHeartChart {
	var peaks, afterRest []Point
	for _, session := range sessions {
		if session.Kind != "strength" {
			continue
		}
		pulses := BoutPulses(session.Samples, session.Spans)
		if len(pulses) == 0 {
			continue
		}
		var peakSum int
		for _, pulse := range pulses {
			peakSum += pulse.Peak
		}
		peaks = append(peaks, Point{
			SessionID: session.ID,
			At:        session.StartedAt,
			Value:     float64(peakSum) / float64(len(pulses)),
		})
		var floorSum, floorCount int
		for _, pulse := range pulses {
			if pulse.Drop == nil {
				continue
			}
			floorSum += pulse.Peak - *pulse.Drop
			floorCount++
		}
		if floorCount > 0 {
			afterRest = append(afterRest, Point{
				SessionID: session.ID,
				At:        session.StartedAt,
				Value:     float64(floorSum) / float64(floorCount),
			})
		}
	}
	if len(peaks) == 0 && len(afterRest) == 0 {
		return nil
	}
	chart := &SessionHeartChart{}
	if len(peaks) > 0 {
		chart.Series = append(chart.Series, Series{Key: "meanPeak", Points: peaks})
	}
	if len(afterRest) > 0 {
		chart.Series = append(chart.Series, Series{Key: "meanAfterRest", Points: afterRest})
	}
	return chart
}