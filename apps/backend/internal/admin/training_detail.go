package admin

import (
	"fmt"
	"math"
	"strings"
	"time"

	"fitness_challenge/backend/internal/training"
)

type zoneLine struct {
	Number int
	Width  int
	Time   string
}

type repLine struct {
	Index int
	Title string
	Total string
	Marks []string
}

// zoneLines matches the app: each sample's share of the zoned pulses, times
// the whole session. Samples below zone 1 are left out of the share.
func zoneLines(samples []heartRatePoint, bounds []int, duration time.Duration) []zoneLine {
	if len(samples) == 0 || len(bounds) != 6 || duration <= 0 {
		return nil
	}
	counts := [5]int{}
	total := 0
	for _, sample := range samples {
		zone := zoneFor(sample.BPM, bounds)
		if zone == 0 {
			continue
		}
		counts[zone-1]++
		total++
	}
	if total == 0 {
		return nil
	}
	shares := [5]float64{}
	peak := 0.0
	for index, count := range counts {
		shares[index] = float64(count) / float64(total)
		if shares[index] > peak {
			peak = shares[index]
		}
	}
	lines := make([]zoneLine, 0, 5)
	for number := 5; number >= 1; number-- {
		share := shares[number-1]
		width := 0
		if peak > 0 {
			width = int(math.Round(share / peak * 100))
		}
		micros := int64(math.Round(float64(duration.Microseconds()) * share))
		lines = append(lines, zoneLine{
			Number: number,
			Width:  width,
			Time:   clock(time.Duration(micros) * time.Microsecond),
		})
	}
	return lines
}

func zoneFor(bpm int, bounds []int) int {
	if bpm < bounds[0] {
		return 0
	}
	for index := 0; index < 4; index++ {
		if bpm >= bounds[index] && bpm < bounds[index+1] {
			return index + 1
		}
	}
	return 5
}

func clock(duration time.Duration) string {
	if duration < 0 {
		duration = 0
	}
	total := int(duration / time.Second)
	hours := total / 3600
	minutes := (total / 60) % 60
	seconds := total % 60
	return fmt.Sprintf("%02d:%02d:%02d", hours, minutes, seconds)
}

func repetitionLines(kind string, raw []byte) []repLine {
	work, err := training.DecodeStored(raw)
	if err != nil {
		return nil
	}
	if kind == "cardio" || kind == "lightCardio" {
		return nil
	}
	if kind == "strength" && (hasWeight(work.Weights) || hasSetRep(work.Sets)) {
		return strengthLines(work)
	}
	if len(work.Reps) == 0 {
		return nil
	}
	names := standardNames(kind)
	lines := make([]repLine, 0, len(work.Reps))
	shown := 0
	for index, reps := range work.Reps {
		if reps == nil {
			continue
		}
		shown++
		title := fmt.Sprintf("Exercise %d", index+1)
		if index < len(names) {
			title = names[index]
		}
		lines = append(lines, repLine{Index: shown, Title: title, Total: fmt.Sprintf("%d", *reps)})
	}
	return lines
}

func strengthLines(work training.Work) []repLine {
	count := len(work.Weights)
	if len(work.Sets) > count {
		count = len(work.Sets)
	}
	lines := make([]repLine, 0, count)
	shown := 0
	for index := 0; index < count; index++ {
		weight := ""
		if index < len(work.Weights) {
			weight = strings.TrimSpace(work.Weights[index])
		}
		var marks []string
		if index < len(work.Sets) {
			for _, reps := range work.Sets[index] {
				if reps != nil {
					marks = append(marks, fmt.Sprintf("%d", *reps))
				}
			}
		}
		if weight == "" && len(marks) == 0 {
			continue
		}
		shown++
		total := "--"
		if weight != "" {
			total = weight
		}
		lines = append(lines, repLine{
			Index: shown,
			Title: fmt.Sprintf("Exercise %d", index+1),
			Total: total,
			Marks: marks,
		})
	}
	return lines
}

func hasWeight(weights []string) bool {
	for _, weight := range weights {
		if strings.TrimSpace(weight) != "" {
			return true
		}
	}
	return false
}

func hasSetRep(sets [][]*int) bool {
	for _, row := range sets {
		for _, reps := range row {
			if reps != nil {
				return true
			}
		}
	}
	return false
}

func standardNames(kind string) []string {
	switch kind {
	case "gold":
		return []string{"Chin-ups", "Squat and pull", "Dips", "Walking lunges", "Toes to bar", "Burpee press"}
	case "silver":
		return []string{"Lying pull-ups", "Hex-bar squats", "Bench dips", "Lunges", "Weighted sit-ups", "Kettlebell snatch"}
	case "bronze":
		return []string{"Chin-ups", "Kettlebell squat", "Push-ups", "Reverse lunges", "Sit-ups", "Kettlebell swing"}
	default:
		return nil
	}
}
