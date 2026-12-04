package entitlement

import (
	"strings"
	"time"
	_ "time/tzdata"
)

// adminLocation is the clock the console uses. The grant form sends a
// datetime-local value, which is a wall time with no zone. Reading that
// value as UTC kept a plan active for an hour after the time shown in the list.
var adminLocation = loadAdminLocation()

func loadAdminLocation() *time.Location {
	loc, err := time.LoadLocation("Europe/Bratislava")
	if err != nil {
		return time.UTC
	}
	return loc
}

func ParseAdminUntil(raw string) (time.Time, error) {
	raw = strings.TrimSpace(raw)
	var parsed time.Time
	var err error
	for _, layout := range []string{"2006-01-02T15:04", "2006-01-02T15:04:05"} {
		parsed, err = time.ParseInLocation(layout, raw, adminLocation)
		if err == nil {
			return parsed.UTC(), nil
		}
	}
	return time.Time{}, err
}

func FormatAdminUntil(t time.Time) string {
	if t.IsZero() {
		return ""
	}
	return t.In(adminLocation).Format("2006-01-02 15:04 MST")
}
