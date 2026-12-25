package admin

import (
	"bytes"
	"context"
	"database/sql"
	"encoding/json"
	"fmt"
	"html/template"
	"math"
	"strings"

	"fitness_challenge/backend/internal/devicestate"
)

// onboardingView is the device profile the app collects before the tabs.
type onboardingView struct {
	Saved     bool
	Age       string
	Sex       string
	Weight    string
	Resting   string
	Standards string
	MaxBpm    int
	Bounds    []int
	Note      string
}

func (h *Handler) onboarding(ctx context.Context, deviceID string) (onboardingView, error) {
	var userID sql.NullString
	if err := h.DB.QueryRowContext(ctx, `SELECT user_id FROM devices WHERE id = ?`, deviceID).Scan(&userID); err != nil {
		return onboardingView{}, err
	}
	if !userID.Valid || userID.String == "" {
		return onboardingFrom(devicestate.Profile{}, false), nil
	}
	profile, ok, err := (&devicestate.Service{DB: h.DB}).LoadProfile(ctx, userID.String)
	if err != nil {
		return onboardingView{}, err
	}
	return onboardingFrom(profile, ok), nil
}

func onboardingFrom(profile devicestate.Profile, ok bool) onboardingView {
	if !ok {
		maxBpm, bounds := zoneBounds(30, "male", nil)
		return onboardingView{
			Age: "—", Sex: "—", Weight: "—", Resting: "—", Standards: "—",
			MaxBpm: maxBpm, Bounds: bounds,
			Note: fmt.Sprintf(
				"This phone is not signed in. Onboarding is kept on the account, not on the phone. The chart uses age 30 and the men's formula (%d bpm).",
				maxBpm,
			),
		}
	}
	sex := "Male"
	if profile.Sex == "female" {
		sex = "Female"
	}
	weight := "—"
	if profile.WeightKg != nil {
		weight = fmt.Sprintf("%d kg", *profile.WeightKg)
	}
	resting := "—"
	if profile.RestingBpm != nil {
		resting = fmt.Sprintf("%d bpm", *profile.RestingBpm)
	}
	standards := make([]string, 0, len(profile.Standards))
	for _, name := range profile.Standards {
		standards = append(standards, standardLabel(name))
	}
	maxBpm, bounds := zoneBounds(profile.AgeYears, profile.Sex, profile.RestingBpm)
	parts := []string{fmt.Sprintf("%d years", profile.AgeYears), sex}
	if profile.WeightKg != nil {
		parts = append(parts, weight)
	}
	if profile.RestingBpm != nil {
		parts = append(parts, "resting "+resting)
	}
	if len(standards) > 0 {
		parts = append(parts, strings.Join(standards, ", "))
	}
	return onboardingView{
		Saved: true, Age: fmt.Sprintf("%d", profile.AgeYears), Sex: sex,
		Weight: weight, Resting: resting, Standards: strings.Join(standards, ", "),
		MaxBpm: maxBpm, Bounds: bounds,
		Note: fmt.Sprintf("%s. Maximum heart rate %d bpm.", strings.Join(parts, " · "), maxBpm),
	}
}

func (v onboardingView) zonesJSON() (template.JS, error) {
	payload, err := json.Marshal(struct {
		MaxBpm int   `json:"maxBpm"`
		Bounds []int `json:"bounds"`
	}{v.MaxBpm, v.Bounds})
	if err != nil {
		return "", err
	}
	var buf bytes.Buffer
	json.HTMLEscape(&buf, payload)
	return template.JS(buf.String()), nil
}

func standardLabel(name string) string {
	switch name {
	case "bronze":
		return "Bronze"
	case "silver":
		return "Silver"
	case "gold":
		return "Gold"
	default:
		return name
	}
}

// zoneBounds matches the app: Tanaka for men, Gulati for women, then
// 50–100% of the maximum, or of heart-rate reserve when resting bpm is known.
func zoneBounds(age int, sex string, resting *int) (int, []int) {
	maxBpm := referenceMaxBpm(age, sex)
	base := 0
	span := maxBpm
	if resting != nil && *resting > 30 && *resting < maxBpm {
		base = *resting
		span = maxBpm - *resting
	}
	bounds := make([]int, 0, 6)
	for _, fraction := range []float64{0.5, 0.6, 0.7, 0.8, 0.9} {
		bounds = append(bounds, int(math.Round(float64(base)+float64(span)*fraction)))
	}
	return maxBpm, append(bounds, maxBpm)
}

func referenceMaxBpm(age int, sex string) int {
	if sex == "female" {
		return (20600 - 88*age + 50) / 100
	}
	return (2080 - 7*age) / 10
}
