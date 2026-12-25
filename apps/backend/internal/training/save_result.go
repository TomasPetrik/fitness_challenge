package training

import (
	"database/sql"
	"time"
)

// SaveResult is the outcome of one training row in a batch upload.
type SaveResult struct {
	ClientID  string
	UpdatedAt time.Time
	Accepted  bool
}

// SaveReport counts accepted rows and lists every client id touched.
type SaveReport struct {
	Saved   int
	Results []SaveResult
}

func staleUpload(serverUpdated time.Time, baseUpdated time.Time, hasBase bool) bool {
	return hasBase && !baseUpdated.IsZero() && serverUpdated.After(baseUpdated)
}

func degradesHeartRecord(existingMax sql.NullInt64, samples []Sample) bool {
	if !existingMax.Valid || existingMax.Int64 <= 0 {
		return false
	}
	if len(samples) == 0 {
		return false
	}
	for _, sample := range samples {
		if sample.BPM > 0 {
			return false
		}
	}
	return true
}
