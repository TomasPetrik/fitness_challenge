package training

import (
	"strings"
)

// visibleScope is the trainings WHERE fragment for list/get. Signed-in users
// only see rows they own. A shared physical device must not leak another
// account's workouts through device_id alone.
func visibleScope(deviceID, accountID, userID string) (string, []any) {
	if accountID == "" && userID == "" {
		return `device_id = ?`, []any{deviceID}
	}
	var b strings.Builder
	args := make([]any, 0, 6)
	b.WriteString(`(`)
	parts := 0
	if userID != "" {
		b.WriteString(`user_id = ?`)
		args = append(args, userID)
		parts++
	}
	if accountID != "" {
		if parts > 0 {
			b.WriteString(` OR `)
		}
		b.WriteString(`account_id = ? OR device_id IN (SELECT id FROM devices WHERE account_id = ?)`)
		args = append(args, accountID, accountID)
		parts++
	}
	b.WriteString(`)`)
	return b.String(), args
}