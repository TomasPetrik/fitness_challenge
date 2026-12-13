package admin

import (
	"fmt"
	"unicode"

	"fitness_challenge/backend/internal/devicestate"
)

// settingsView is the preference row, plus the strap names sent as a note.
type settingsView struct {
	Saved    bool
	Theme    string
	Units    string
	Language string
	Sound    string
	Vibrate  string
	Lead     string
	Straps   string
}

func settingsFrom(settings devicestate.Settings, ok bool) settingsView {
	view := settingsView{
		Theme: "—", Units: "—", Language: "—", Sound: "—", Vibrate: "—", Lead: "—", Straps: "—",
	}
	if !ok {
		return view
	}
	if settings.Theme != "" {
		view.Saved = true
		view.Theme = titleWord(settings.Theme)
	}
	if settings.Units != "" {
		view.Saved = true
		view.Units = titleWord(settings.Units)
	}
	if settings.LanguageSet {
		view.Saved = true
		view.Language = languageLabel(settings.Language)
	}
	if settings.Sound != nil {
		view.Saved = true
		view.Sound = onOff(*settings.Sound)
	}
	if settings.Vibrate != nil {
		view.Saved = true
		view.Vibrate = onOff(*settings.Vibrate)
	}
	if settings.LeadSeconds != nil {
		view.Saved = true
		view.Lead = fmt.Sprintf("%d s", *settings.LeadSeconds)
	}
	if settings.Straps != "" {
		view.Saved = true
		view.Straps = settings.Straps
	}
	return view
}

func titleWord(value string) string {
	if value == "" {
		return "—"
	}
	runes := []rune(value)
	runes[0] = unicode.ToUpper(runes[0])
	return string(runes)
}

func languageLabel(code string) string {
	switch code {
	case "":
		return "Phone"
	case "en":
		return "English"
	case "sk":
		return "Slovak"
	case "ru":
		return "Russian"
	case "ar":
		return "Arabic"
	default:
		return code
	}
}

func onOff(value bool) string {
	if value {
		return "On"
	}
	return "Off"
}
