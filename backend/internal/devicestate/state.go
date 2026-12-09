package devicestate

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
)

// Profile is the onboarding record of one account.
type Profile struct {
	AgeYears   int
	Sex        string
	Standards  []string
	WeightKg   *int
	RestingBpm *int
}

// Settings is the merged preference row. A nil pointer was never chosen.
// LanguageSet with an empty Language means the phone language.
type Settings struct {
	Theme       string
	Units       string
	Language    string
	LanguageSet bool
	Sound       *bool
	Vibrate     *bool
	LeadSeconds *int
	// Straps is a one-way note. JSON omits it so a download cannot restore the list.
	Straps string
}

// SettingsPatch carries only the fields present in one upload.
type SettingsPatch struct {
	Theme       *string
	Units       *string
	Language    *string
	LanguageSet bool
	Sound       *bool
	Vibrate     *bool
	LeadSeconds *int
	Straps      *string
}

type Service struct {
	DB *sql.DB
}

// LoadProfileSource returns the onboarding of the account this device is signed
// in to. Onboarding belongs to the account only: a phone without an account
// has none on the server, whatever it uploaded before. The source is `user`
// or `none`.
func (s *Service) LoadProfileSource(ctx context.Context, deviceID string) (Profile, string, error) {
	profile, ok, err := s.LoadProfile(ctx, deviceID)
	if err != nil || !ok {
		return Profile{}, "none", err
	}
	return profile, "user", nil
}

// AllowUserOverwrite reports whether an upload may change the account profile.
// A different account profile is kept unless the person explicitly chose the phone.
func AllowUserOverwrite(exists, same, replace bool) bool {
	if !exists || same {
		return true
	}
	return replace
}

func sameProfile(left, right Profile) bool {
	if left.AgeYears != right.AgeYears || left.Sex != right.Sex {
		return false
	}
	if !sameOptionalInt(left.WeightKg, right.WeightKg) || !sameOptionalInt(left.RestingBpm, right.RestingBpm) {
		return false
	}
	if len(left.Standards) != len(right.Standards) {
		return false
	}
	for i := range left.Standards {
		if left.Standards[i] != right.Standards[i] {
			return false
		}
	}
	return true
}

func sameOptionalInt(left, right *int) bool {
	if left == nil || right == nil {
		return left == nil && right == nil
	}
	return *left == *right
}

// SignedInUserID is the account this phone is signed in to right now.
// A user id left on the device after sign-out does not count: onboarding
// belongs to the account, and only a live session may read or write it.
func (s *Service) SignedInUserID(ctx context.Context, deviceID string) (string, bool, error) {
	return signedInUserID(ctx, s.DB, deviceID)
}

func (s *Service) LoadProfile(ctx context.Context, deviceID string) (Profile, bool, error) {
	userID, ok, err := s.SignedInUserID(ctx, deviceID)
	if err != nil || !ok {
		return Profile{}, false, err
	}
	return s.LoadUserProfile(ctx, userID)
}

func (s *Service) LoadUserProfile(ctx context.Context, userID string) (Profile, bool, error) {
	return loadUserProfile(ctx, s.DB, userID)
}

// SaveProfile stores onboarding on the account this device is signed in to.
// A device without an account has nowhere to keep it, so the upload is
// accepted and dropped: the phone keeps its own copy.
func (s *Service) SaveProfile(ctx context.Context, deviceID string, profile Profile, replaceUser bool) error {
	normalized, err := NormalizeProfile(profile)
	if err != nil {
		return err
	}
	raw, err := json.Marshal(normalized.Standards)
	if err != nil {
		return err
	}
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()
	userID, signedIn, err := signedInUserID(ctx, tx, deviceID)
	if err != nil {
		return err
	}
	if signedIn {
		existing, exists, err := loadUserProfile(ctx, tx, userID)
		if err != nil {
			return err
		}
		if AllowUserOverwrite(exists, exists && sameProfile(existing, normalized), replaceUser) {
			if err := upsertUserProfile(ctx, tx, userID, normalized, raw); err != nil {
				return err
			}
		}
	}
	return tx.Commit()
}

type profileQuery interface {
	QueryRowContext(context.Context, string, ...any) *sql.Row
}

func signedInUserID(ctx context.Context, q profileQuery, deviceID string) (string, bool, error) {
	var userID string
	err := q.QueryRowContext(ctx, `
		SELECT d.user_id
		FROM devices d
		JOIN user_sessions s
			ON s.user_id = d.user_id
			AND s.revoked_at IS NULL
			AND s.expires_at > UTC_TIMESTAMP(6)
			AND (s.device_id = d.id OR s.device_id = d.installation_id)
		WHERE d.id = ?
		LIMIT 1`, deviceID).Scan(&userID)
	if errors.Is(err, sql.ErrNoRows) {
		return "", false, nil
	}
	if err != nil {
		return "", false, err
	}
	return userID, true, nil
}

func loadUserProfile(ctx context.Context, q profileQuery, userID string) (Profile, bool, error) {
	return scanProfile(q.QueryRowContext(ctx, `
		SELECT age_years, sex, standards, weight_kg, resting_bpm
		FROM user_onboarding WHERE user_id = ?`, userID))
}

func scanProfile(row *sql.Row) (Profile, bool, error) {
	var (
		profile Profile
		raw     []byte
		weight  sql.NullInt64
		resting sql.NullInt64
	)
	err := row.Scan(&profile.AgeYears, &profile.Sex, &raw, &weight, &resting)
	if errors.Is(err, sql.ErrNoRows) {
		return Profile{}, false, nil
	}
	if err != nil {
		return Profile{}, false, err
	}
	if err := json.Unmarshal(raw, &profile.Standards); err != nil {
		return Profile{}, false, err
	}
	profile.WeightKg = nullInt(weight)
	profile.RestingBpm = nullInt(resting)
	return profile, true, nil
}

func upsertUserProfile(ctx context.Context, tx *sql.Tx, userID string, profile Profile, raw []byte) error {
	_, err := tx.ExecContext(ctx, `
		INSERT INTO user_onboarding (
			user_id, age_years, sex, standards, weight_kg, resting_bpm
		) VALUES (?, ?, ?, ?, ?, ?)
		ON DUPLICATE KEY UPDATE
			age_years = VALUES(age_years),
			sex = VALUES(sex),
			standards = VALUES(standards),
			weight_kg = VALUES(weight_kg),
			resting_bpm = VALUES(resting_bpm)`,
		userID, profile.AgeYears, profile.Sex, raw,
		nullableInt(profile.WeightKg), nullableInt(profile.RestingBpm))
	return err
}

func (s *Service) LoadSettings(ctx context.Context, deviceID string) (Settings, bool, error) {
	var (
		theme    sql.NullString
		units    sql.NullString
		language sql.NullString
		set      int
		sound    sql.NullInt64
		vibrate  sql.NullInt64
		lead     sql.NullInt64
		straps   sql.NullString
	)
	err := s.DB.QueryRowContext(ctx, `
		SELECT theme, units, language_code, language_set, sound, vibrate, lead_seconds, straps_note
		FROM device_settings WHERE device_id = ?`, deviceID).
		Scan(&theme, &units, &language, &set, &sound, &vibrate, &lead, &straps)
	if errors.Is(err, sql.ErrNoRows) {
		return Settings{}, false, nil
	}
	if err != nil {
		return Settings{}, false, err
	}
	settings := Settings{
		Theme:       theme.String,
		Units:       units.String,
		Language:    language.String,
		LanguageSet: set != 0,
		Sound:       nullBit(sound),
		Vibrate:     nullBit(vibrate),
		LeadSeconds: nullInt(lead),
		Straps:      straps.String,
	}
	if !theme.Valid {
		settings.Theme = ""
	}
	if !units.Valid {
		settings.Units = ""
	}
	if !language.Valid {
		settings.Language = ""
	}
	return settings, true, nil
}

func (s *Service) SaveSettings(ctx context.Context, deviceID string, patch SettingsPatch) error {
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()

	current, err := loadSettingsTx(ctx, tx, deviceID)
	if err != nil {
		return err
	}
	merged := ApplyPatch(current, patch)
	if err := ValidateSettings(merged); err != nil {
		return err
	}
	_, err = tx.ExecContext(ctx, `
		INSERT INTO device_settings (
			device_id, theme, units, language_code, language_set, sound, vibrate, lead_seconds, straps_note
		) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
		ON DUPLICATE KEY UPDATE
			theme = VALUES(theme),
			units = VALUES(units),
			language_code = VALUES(language_code),
			language_set = VALUES(language_set),
			sound = VALUES(sound),
			vibrate = VALUES(vibrate),
			lead_seconds = VALUES(lead_seconds),
			straps_note = VALUES(straps_note)`,
		deviceID,
		nullableString(merged.Theme),
		nullableString(merged.Units),
		nullableString(merged.Language),
		merged.LanguageSet,
		nullableBool(merged.Sound),
		nullableBool(merged.Vibrate),
		nullableInt(merged.LeadSeconds),
		nullableString(merged.Straps),
	)
	if err != nil {
		return err
	}
	return tx.Commit()
}

func loadSettingsTx(ctx context.Context, tx *sql.Tx, deviceID string) (Settings, error) {
	var (
		theme    sql.NullString
		units    sql.NullString
		language sql.NullString
		set      int
		sound    sql.NullInt64
		vibrate  sql.NullInt64
		lead     sql.NullInt64
		straps   sql.NullString
	)
	err := tx.QueryRowContext(ctx, `
		SELECT theme, units, language_code, language_set, sound, vibrate, lead_seconds, straps_note
		FROM device_settings WHERE device_id = ?`, deviceID).
		Scan(&theme, &units, &language, &set, &sound, &vibrate, &lead, &straps)
	if errors.Is(err, sql.ErrNoRows) {
		return Settings{}, nil
	}
	if err != nil {
		return Settings{}, err
	}
	settings := Settings{
		Theme:       theme.String,
		Units:       units.String,
		LanguageSet: set != 0,
		Sound:       nullBit(sound),
		Vibrate:     nullBit(vibrate),
		LeadSeconds: nullInt(lead),
		Straps:      straps.String,
	}
	if language.Valid {
		settings.Language = language.String
	}
	if !theme.Valid {
		settings.Theme = ""
	}
	if !units.Valid {
		settings.Units = ""
	}
	return settings, nil
}

func (p Profile) JSON() map[string]any {
	body := map[string]any{
		"age_years":   p.AgeYears,
		"sex":         p.Sex,
		"standards":   p.Standards,
		"weight_kg":   nil,
		"resting_bpm": nil,
	}
	if p.WeightKg != nil {
		body["weight_kg"] = *p.WeightKg
	}
	if p.RestingBpm != nil {
		body["resting_bpm"] = *p.RestingBpm
	}
	return body
}

func (s Settings) JSON() map[string]any {
	out := map[string]any{}
	if s.Theme != "" {
		out["theme"] = s.Theme
	}
	if s.Units != "" {
		out["units"] = s.Units
	}
	if s.LanguageSet {
		if s.Language == "" {
			out["language"] = nil
		} else {
			out["language"] = s.Language
		}
	}
	if s.Sound != nil {
		out["sound"] = *s.Sound
	}
	if s.Vibrate != nil {
		out["vibrate"] = *s.Vibrate
	}
	if s.LeadSeconds != nil {
		out["lead_seconds"] = *s.LeadSeconds
	}
	return out
}

func ApplyPatch(current Settings, patch SettingsPatch) Settings {
	if patch.Theme != nil {
		current.Theme = *patch.Theme
	}
	if patch.Units != nil {
		current.Units = *patch.Units
	}
	if patch.LanguageSet {
		current.LanguageSet = true
		if patch.Language == nil {
			current.Language = ""
		} else {
			current.Language = *patch.Language
		}
	}
	if patch.Sound != nil {
		current.Sound = patch.Sound
	}
	if patch.Vibrate != nil {
		current.Vibrate = patch.Vibrate
	}
	if patch.LeadSeconds != nil {
		current.LeadSeconds = patch.LeadSeconds
	}
	if patch.Straps != nil {
		current.Straps = *patch.Straps
	}
	return current
}

func NormalizeProfile(profile Profile) (Profile, error) {
	standards, err := canonicalStandards(profile.Standards)
	if err != nil {
		return Profile{}, err
	}
	if profile.AgeYears < 15 || profile.AgeYears > 90 {
		return Profile{}, fmt.Errorf("invalid_profile")
	}
	if profile.Sex != "male" && profile.Sex != "female" {
		return Profile{}, fmt.Errorf("invalid_profile")
	}
	if profile.WeightKg != nil && (*profile.WeightKg < 30 || *profile.WeightKg > 250) {
		return Profile{}, fmt.Errorf("invalid_profile")
	}
	if profile.RestingBpm != nil && (*profile.RestingBpm < 30 || *profile.RestingBpm > 220) {
		return Profile{}, fmt.Errorf("invalid_profile")
	}
	profile.Standards = standards
	return profile, nil
}

func ValidateSettings(settings Settings) error {
	switch settings.Theme {
	case "", "light", "dark":
	default:
		return fmt.Errorf("invalid_settings")
	}
	switch settings.Units {
	case "", "metric", "imperial":
	default:
		return fmt.Errorf("invalid_settings")
	}
	switch settings.Language {
	case "", "en", "sk", "ru", "ar":
	default:
		return fmt.Errorf("invalid_settings")
	}
	if settings.LeadSeconds != nil && (*settings.LeadSeconds < 3 || *settings.LeadSeconds > 10) {
		return fmt.Errorf("invalid_settings")
	}
	return nil
}

func canonicalStandards(in []string) ([]string, error) {
	seen := map[string]bool{}
	for _, name := range in {
		switch name {
		case "bronze", "silver", "gold":
			seen[name] = true
		default:
			return nil, fmt.Errorf("invalid_profile")
		}
	}
	if len(seen) == 0 {
		return nil, fmt.Errorf("invalid_profile")
	}
	out := make([]string, 0, len(seen))
	for _, name := range []string{"bronze", "silver", "gold"} {
		if seen[name] {
			out = append(out, name)
		}
	}
	return out, nil
}

func nullInt(value sql.NullInt64) *int {
	if !value.Valid {
		return nil
	}
	number := int(value.Int64)
	return &number
}

func nullBit(value sql.NullInt64) *bool {
	if !value.Valid {
		return nil
	}
	flag := value.Int64 != 0
	return &flag
}

func nullableInt(value *int) any {
	if value == nil {
		return nil
	}
	return *value
}

func nullableString(value string) any {
	if value == "" {
		return nil
	}
	return value
}

func nullableBool(value *bool) any {
	if value == nil {
		return nil
	}
	return *value
}
