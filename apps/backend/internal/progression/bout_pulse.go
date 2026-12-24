package progression

import (
	"fmt"
	"sort"
	"time"

	"fitness_challenge/backend/internal/training"
)

// BoutPulse is the peak heart rate of one effort and the drop before the next starts.
type BoutPulse struct {
	Exercise  int
	Round     int
	StartedAt time.Time
	Peak      int
	Drop      *int
}

const boundary = 15 * time.Second

// BoutPulses matches the mobile bout_pulse.dart logic.
func BoutPulses(samples []Sample, spans []training.Span) []BoutPulse {
	if len(samples) == 0 || len(spans) == 0 {
		return nil
	}
	grouped := map[string][]training.Span{}
	for _, span := range spans {
		if span.Phase != "work" {
			continue
		}
		key := spanKey(span.Exercise, span.Round)
		grouped[key] = append(grouped[key], span)
	}
	bouts := make([][]training.Span, 0, len(grouped))
	for _, bout := range grouped {
		bouts = append(bouts, bout)
	}
	sort.Slice(bouts, func(i, j int) bool {
		byTime := spanStart(bouts[i]).Compare(spanStart(bouts[j]))
		if byTime != 0 {
			return byTime < 0
		}
		if bouts[i][0].Exercise != bouts[j][0].Exercise {
			return bouts[i][0].Exercise < bouts[j][0].Exercise
		}
		return bouts[i][0].Round < bouts[j][0].Round
	})
	pulses := make([]BoutPulse, 0, len(bouts))
	for index, bout := range bouts {
		start := spanStart(bout)
		workEnd := spanEnd(bout)
		hasNext := index+1 < len(bouts)
		end := workEnd
		if hasNext {
			end = spanStart(bouts[index+1])
		} else {
			end = cooldownEnd(spans, bout, workEnd)
		}
		peak := peakBPM(samples, start, end)
		if peak == nil {
			continue
		}
		var drop *int
		if hasNext || end.After(workEnd) {
			if next := nearestBPM(samples, end); next != nil {
				d := *peak - *next
				drop = &d
			}
		}
		pulses = append(pulses, BoutPulse{
			Exercise:  bout[0].Exercise,
			Round:     bout[0].Round,
			StartedAt: start,
			Peak:      *peak,
			Drop:      drop,
		})
	}
	return pulses
}

func spanKey(exercise, round int) string {
	return fmt.Sprintf("%d:%d", exercise, round)
}

func spanStart(spans []training.Span) time.Time {
	start := spans[0].StartedAt
	for _, span := range spans[1:] {
		if span.StartedAt.Before(start) {
			start = span.StartedAt
		}
	}
	return start
}

func spanEnd(spans []training.Span) time.Time {
	end := spans[0].EndedAt
	for _, span := range spans[1:] {
		if span.EndedAt.After(end) {
			end = span.EndedAt
		}
	}
	return end
}

func cooldownEnd(spans []training.Span, bout []training.Span, workEnd time.Time) time.Time {
	end := workEnd
	exercise := bout[0].Exercise
	round := bout[0].Round
	for _, span := range spans {
		if span.Phase == "work" || span.Exercise != exercise || span.Round != round {
			continue
		}
		if span.StartedAt.Before(workEnd) || !span.EndedAt.After(end) {
			continue
		}
		end = span.EndedAt
	}
	return end
}

func peakBPM(samples []Sample, start, end time.Time) *int {
	var peak *int
	for _, sample := range samples {
		if sample.At.Before(start) || !sample.At.Before(end) {
			continue
		}
		if peak == nil || sample.BPM > *peak {
			v := sample.BPM
			peak = &v
		}
	}
	return peak
}

func nearestBPM(samples []Sample, instant time.Time) *int {
	var best *Sample
	var gap time.Duration
	for i := range samples {
		sample := &samples[i]
		distance := sample.At.Sub(instant)
		if distance < 0 {
			distance = -distance
		}
		if distance > boundary {
			continue
		}
		if best == nil || distance < gap {
			best = sample
			gap = distance
		}
	}
	if best == nil {
		return nil
	}
	return &best.BPM
}