package devicestate

import (
	"encoding/json"
	"strings"
	"unicode/utf8"
)

func DecodeSettingsPatch(raw json.RawMessage) (SettingsPatch, error) {
	if len(raw) == 0 || string(raw) == "null" {
		return SettingsPatch{}, errInvalidSettings
	}
	var fields map[string]json.RawMessage
	if err := json.Unmarshal(raw, &fields); err != nil {
		return SettingsPatch{}, errInvalidSettings
	}
	var patch SettingsPatch
	if value, ok := fields["theme"]; ok {
		text, err := decodeString(value)
		if err != nil {
			return SettingsPatch{}, errInvalidSettings
		}
		patch.Theme = &text
	}
	if value, ok := fields["units"]; ok {
		text, err := decodeString(value)
		if err != nil {
			return SettingsPatch{}, errInvalidSettings
		}
		patch.Units = &text
	}
	if value, ok := fields["language"]; ok {
		patch.LanguageSet = true
		if string(value) != "null" {
			text, err := decodeString(value)
			if err != nil {
				return SettingsPatch{}, errInvalidSettings
			}
			patch.Language = &text
		}
	}
	if value, ok := fields["sound"]; ok {
		flag, err := decodeBool(value)
		if err != nil {
			return SettingsPatch{}, errInvalidSettings
		}
		patch.Sound = &flag
	}
	if value, ok := fields["vibrate"]; ok {
		flag, err := decodeBool(value)
		if err != nil {
			return SettingsPatch{}, errInvalidSettings
		}
		patch.Vibrate = &flag
	}
	if value, ok := fields["lead_seconds"]; ok {
		number, err := decodeInt(value)
		if err != nil {
			return SettingsPatch{}, errInvalidSettings
		}
		patch.LeadSeconds = &number
	}
	if value, ok := fields["straps"]; ok {
		text, err := decodeString(value)
		if err != nil {
			return SettingsPatch{}, errInvalidSettings
		}
		text = clipStraps(text)
		patch.Straps = &text
	}
	return patch, nil
}

func decodeString(raw json.RawMessage) (string, error) {
	var text string
	if err := json.Unmarshal(raw, &text); err != nil {
		return "", err
	}
	return text, nil
}

func decodeBool(raw json.RawMessage) (bool, error) {
	var flag bool
	if err := json.Unmarshal(raw, &flag); err != nil {
		return false, err
	}
	return flag, nil
}

func decodeInt(raw json.RawMessage) (int, error) {
	var number int
	if err := json.Unmarshal(raw, &number); err != nil {
		return 0, err
	}
	return number, nil
}

func clipStraps(text string) string {
	text = strings.TrimSpace(text)
	if utf8.RuneCountInString(text) <= 500 {
		return text
	}
	runes := []rune(text)
	return string(runes[:500])
}

var errInvalidSettings = errString("invalid_settings")

type errString string

func (e errString) Error() string { return string(e) }
