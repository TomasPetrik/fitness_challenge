package progression

import (
	"testing"
	"time"

	"fitness_challenge/backend/internal/training"
)

func TestBoutPulsesLastSetDropsAcrossCooldown(t *testing.T) {
	start := time.Date(2026, 6, 1, 8, 0, 0, 0, time.UTC)
	done := start.Add(40 * time.Second)
	cooled := done.Add(time.Minute)
	samples := []Sample{
		{At: start.Add(20 * time.Second), BPM: 150},
		{At: done.Add(20 * time.Second), BPM: 168},
		{At: cooled, BPM: 132},
	}
	spans := []training.Span{
		{Phase: "work", Exercise: 2, Round: 4, StartedAt: start, EndedAt: done},
		{Phase: "rest", Exercise: 2, Round: 4, StartedAt: done, EndedAt: cooled, PrescribedSeconds: 60},
	}
	pulses := BoutPulses(samples, spans)
	if len(pulses) != 1 {
		t.Fatalf("pulses: got %d want 1", len(pulses))
	}
	if pulses[0].Peak != 168 {
		t.Fatalf("peak: got %d want 168", pulses[0].Peak)
	}
	if pulses[0].Drop == nil || *pulses[0].Drop != 36 {
		t.Fatalf("drop: got %v want 36", pulses[0].Drop)
	}
}

func TestStrengthSessionHeart(t *testing.T) {
	t1 := time.Date(2026, 11, 26, 12, 0, 0, 0, time.UTC)
	t2 := t1.Add(7 * 24 * time.Hour)
	sessions := []Session{
		strengthSession("a", t1, 140, 120),
		strengthSession("b", t2, 136, 96),
	}
	chart := StrengthSessionHeart(sessions)
	if chart == nil || len(chart.Series) != 2 {
		t.Fatal("expected two series")
	}
	if chart.Series[0].Key != "meanPeak" || len(chart.Series[0].Points) != 2 {
		t.Fatal("meanPeak series")
	}
	if int(chart.Series[0].Points[0].Value) != 140 {
		t.Fatalf("first peak %v", chart.Series[0].Points[0].Value)
	}
}

func strengthSession(id string, start time.Time, peak, floor int) Session {
	workEnd := start.Add(30 * time.Second)
	restEnd := workEnd.Add(2 * time.Minute)
	return Session{
		ID:        id,
		StartedAt: start,
		EndedAt:   restEnd,
		Kind:      "strength",
		Samples: []Sample{
			{At: start.Add(10 * time.Second), BPM: peak},
			{At: restEnd.Add(-2 * time.Second), BPM: floor},
		},
		Spans: []training.Span{
			{Phase: "work", Exercise: 0, Round: 1, StartedAt: start, EndedAt: workEnd},
			{Phase: "rest", Exercise: 0, Round: 1, StartedAt: workEnd, EndedAt: restEnd},
		},
	}
}