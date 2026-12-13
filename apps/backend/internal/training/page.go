package training

import (
	"encoding/base64"
	"fmt"
	"strconv"
	"strings"
	"time"
)

const maxPage = 50

// PageCursor is the last row of the previous page, newest first.
type PageCursor struct {
	StartedAt time.Time
	ClientID  string
	Valid     bool
}

func EncodeCursor(started time.Time, clientID string) string {
	raw := started.UTC().Format(time.RFC3339Nano) + "\n" + clientID
	return base64.RawURLEncoding.EncodeToString([]byte(raw))
}

func DecodeCursor(value string) (PageCursor, error) {
	if value == "" {
		return PageCursor{}, nil
	}
	decoded, err := base64.RawURLEncoding.DecodeString(value)
	if err != nil {
		return PageCursor{}, fmt.Errorf("invalid_cursor")
	}
	stamp, clientID, ok := strings.Cut(string(decoded), "\n")
	if !ok || clientID == "" || strings.Contains(clientID, "\n") {
		return PageCursor{}, fmt.Errorf("invalid_cursor")
	}
	started, err := time.Parse(time.RFC3339Nano, stamp)
	if err != nil {
		return PageCursor{}, fmt.Errorf("invalid_cursor")
	}
	return PageCursor{StartedAt: started.UTC(), ClientID: clientID, Valid: true}, nil
}

// parseLimit treats an empty value as "the whole list" so older apps keep
// working. A number is clamped to the page cap.
func parseLimit(raw string) (int, error) {
	if raw == "" {
		return 0, nil
	}
	n, err := strconv.Atoi(raw)
	if err != nil || n < 1 {
		return 0, fmt.Errorf("invalid_limit")
	}
	if n > maxPage {
		return maxPage, nil
	}
	return n, nil
}

func listQuery(deviceID, accountID, userID string, cursor PageCursor, limit int) (string, []any) {
	var b strings.Builder
	args := make([]any, 0, 8)
	b.WriteString(`
		SELECT client_id, started_at, ended_at, deleted_at, samples_json, reps_json, kind, cardio_mode
		FROM trainings
		WHERE `)
	if accountID == "" && userID == "" {
		b.WriteString(`device_id = ?`)
		args = append(args, deviceID)
	} else {
		b.WriteString(`(device_id = ?`)
		args = append(args, deviceID)
		if accountID != "" {
			b.WriteString(` OR account_id = ? OR device_id IN (SELECT id FROM devices WHERE account_id = ?)`)
			args = append(args, accountID, accountID)
		}
		if userID != "" {
			b.WriteString(` OR device_id IN (SELECT id FROM devices WHERE user_id = ?)`)
			args = append(args, userID)
		}
		b.WriteString(`)`)
	}
	b.WriteString(` AND superseded_at IS NULL AND deleted_at IS NULL`)
	if cursor.Valid {
		b.WriteString(` AND (started_at < ? OR (started_at = ? AND client_id < ?))`)
		args = append(args, cursor.StartedAt.UTC(), cursor.StartedAt.UTC(), cursor.ClientID)
	}
	b.WriteString(` ORDER BY started_at DESC, client_id DESC`)
	if limit > 0 {
		b.WriteString(` LIMIT ?`)
		args = append(args, limit+1)
	}
	return b.String(), args
}
