package devicestate

import "testing"

func TestAllowUserOverwriteKeepsADifferentAccountProfile(t *testing.T) {
	if AllowUserOverwrite(true, false, false) {
		t.Fatal("a different account profile must stay until the person chooses the phone")
	}
	if !AllowUserOverwrite(true, false, true) {
		t.Fatal("an explicit choice may replace the account profile")
	}
	if !AllowUserOverwrite(false, false, false) {
		t.Fatal("an account without a profile can take the phone profile")
	}
	if !AllowUserOverwrite(true, true, false) {
		t.Fatal("the same profile can be saved again")
	}
}

func TestNormalizeProfileOrdersStandards(t *testing.T) {
	weight := 80
	profile, err := NormalizeProfile(Profile{
		AgeYears:  34,
		Sex:       "female",
		Standards: []string{"gold", "bronze", "gold"},
		WeightKg:  &weight,
	})
	if err != nil {
		t.Fatal(err)
	}
	if len(profile.Standards) != 2 || profile.Standards[0] != "bronze" || profile.Standards[1] != "gold" {
		t.Fatalf("standards = %v", profile.Standards)
	}
}

func TestNormalizeProfileRejectsAnEmptyChoice(t *testing.T) {
	_, err := NormalizeProfile(Profile{AgeYears: 30, Sex: "male"})
	if err == nil || err.Error() != "invalid_profile" {
		t.Fatalf("err = %v", err)
	}
}

func TestSettingsPatchKeepsFieldsThatWereNotSent(t *testing.T) {
	theme := "dark"
	language := "sk"
	merged := ApplyPatch(Settings{Theme: "light", LanguageSet: true, Language: "en"}, SettingsPatch{
		Theme:       &theme,
		LanguageSet: true,
		Language:    &language,
	})
	if merged.Theme != "dark" || merged.Language != "sk" || !merged.LanguageSet {
		t.Fatalf("merged = %+v", merged)
	}
}

func TestPhoneLanguageClearsAStoredLanguage(t *testing.T) {
	merged := ApplyPatch(Settings{LanguageSet: true, Language: "sk"}, SettingsPatch{LanguageSet: true})
	if !merged.LanguageSet || merged.Language != "" {
		t.Fatalf("merged = %+v", merged)
	}
	encoded := merged.JSON()
	if _, ok := encoded["language"]; !ok || encoded["language"] != nil {
		t.Fatalf("language = %#v", encoded["language"])
	}
}

func TestDecodeSettingsDistinguishesAMissingLanguage(t *testing.T) {
	patch, err := DecodeSettingsPatch([]byte(`{"theme":"light"}`))
	if err != nil {
		t.Fatal(err)
	}
	if patch.LanguageSet {
		t.Fatal("language was not in the body")
	}
	if patch.Theme == nil || *patch.Theme != "light" {
		t.Fatalf("theme = %v", patch.Theme)
	}

	cleared, err := DecodeSettingsPatch([]byte(`{"language":null}`))
	if err != nil {
		t.Fatal(err)
	}
	if !cleared.LanguageSet || cleared.Language != nil {
		t.Fatalf("cleared = %+v", cleared)
	}
}

func TestSettingsJSONOmitsTheStrapNote(t *testing.T) {
	note := "Polar H10, TICKR"
	merged := ApplyPatch(Settings{Theme: "dark"}, SettingsPatch{Straps: &note})
	if merged.Straps != note || merged.Theme != "dark" {
		t.Fatalf("merged = %+v", merged)
	}
	if _, ok := merged.JSON()["straps"]; ok {
		t.Fatal("strap note must not be returned to the app")
	}
}

func TestDecodeSettingsKeepsAStrapNote(t *testing.T) {
	patch, err := DecodeSettingsPatch([]byte(`{"straps":"  Polar H10  "}`))
	if err != nil {
		t.Fatal(err)
	}
	if patch.Straps == nil || *patch.Straps != "Polar H10" {
		t.Fatalf("straps = %v", patch.Straps)
	}
	if patch.Theme != nil || patch.LanguageSet {
		t.Fatal("a strap note is not a settings change")
	}
}

func TestValidateSettingsRejectsALeadOutsideTheTimer(t *testing.T) {
	lead := 2
	if err := ValidateSettings(Settings{LeadSeconds: &lead}); err == nil {
		t.Fatal("expected invalid lead")
	}
}
