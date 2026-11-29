package training

import (
	"context"
	"database/sql"
	"encoding/json"
	"fmt"
	"time"

	"github.com/google/uuid"
)

const maxBatch = 50
const maxSamples = 20000

type Sample struct {
	At  time.Time
	BPM int
}

type Record struct {
	ClientID  string
	StartedAt time.Time
	EndedAt   time.Time
	Samples   []Sample
}

type Service struct {
	DB *sql.DB
}

func (s *Service) Save(ctx context.Context, deviceID, accountID string, records []Record) (int, error) {
	if len(records) == 0 {
		return 0, fmt.Errorf("empty")
	}
	if len(records) > maxBatch {
		return 0, fmt.Errorf("too_many")
	}
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return 0, err
	}
	defer func() { _ = tx.Rollback() }()

	saved := 0
	for _, record := range records {
		if err := validate(record); err != nil {
			return 0, err
		}
		payload, avg, maxBPM, err := summarize(record.Samples)
		if err != nil {
			return 0, err
		}
		var account any
		if accountID != "" {
			account = accountID
		}
		res, err := tx.ExecContext(ctx, `
			INSERT INTO trainings (
				id, client_id, device_id, account_id, started_at, ended_at,
				avg_bpm, max_bpm, sample_count, samples_json
			) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
			ON DUPLICATE KEY UPDATE
				account_id = VALUES(account_id),
				started_at = VALUES(started_at),
				ended_at = VALUES(ended_at),
				avg_bpm = VALUES(avg_bpm),
				max_bpm = VALUES(max_bpm),
				sample_count = VALUES(sample_count),
				samples_json = VALUES(samples_json)`,
			uuid.Must(uuid.NewV7()).String(), record.ClientID, deviceID, account,
			record.StartedAt.UTC(), record.EndedAt.UTC(), avg, maxBPM, len(record.Samples), payload)
		if err != nil {
			return 0, err
		}
		if n, _ := res.RowsAffected(); n >= 0 {
			saved++
		}
	}
	if err := tx.Commit(); err != nil {
		return 0, err
	}
	return saved, nil
}

func validate(record Record) error {
	if len(record.ClientID) == 0 || len(record.ClientID) > 64 {
		return fmt.Errorf("invalid_training")
	}
	if record.StartedAt.IsZero() || record.EndedAt.IsZero() || record.EndedAt.Before(record.StartedAt) {
		return fmt.Errorf("invalid_training")
	}
	if len(record.Samples) > maxSamples {
		return fmt.Errorf("too_many_samples")
	}
	for _, sample := range record.Samples {
		if sample.At.IsZero() || sample.BPM < 0 || sample.BPM > 300 {
			return fmt.Errorf("invalid_training")
		}
	}
	return nil
}

func summarize(samples []Sample) (payload []byte, avg any, maxBPM any, err error) {
	encoded := make([]map[string]any, 0, len(samples))
	if len(samples) == 0 {
		payload, err = json.Marshal(encoded)
		return payload, nil, nil, err
	}
	sum := 0
	peak := 0
	for _, sample := range samples {
		if sample.BPM > peak {
			peak = sample.BPM
		}
		sum += sample.BPM
		encoded = append(encoded, map[string]any{
			"t":   sample.At.UTC().Format(time.RFC3339Nano),
			"bpm": sample.BPM,
		})
	}
	payload, err = json.Marshal(encoded)
	if err != nil {
		return nil, nil, nil, err
	}
	return payload, (sum + len(samples)/2) / len(samples), peak, nil
}
