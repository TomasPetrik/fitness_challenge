package training

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/google/uuid"
)

type Listed struct {
	ClientID   string
	StartedAt  time.Time
	EndedAt    time.Time
	UpdatedAt  time.Time
	DeletedAt  sql.NullTime
	Samples    json.RawMessage
	Reps       json.RawMessage
	Kind       string
	CardioMode string
}

const maxBatch = 50
const maxSamples = 20000

type Sample struct {
	At  time.Time
	BPM int
}

type Record struct {
	ClientID      string
	StartedAt     time.Time
	EndedAt       time.Time
	Deleted       bool
	Samples       []Sample
	Work          Work
	Kind          string
	CardioMode    string
	BaseUpdatedAt time.Time
}

type Service struct {
	DB *sql.DB
}

// List returns trainings for this device and, when the device belongs to an
// account, every training on that account. limit 0 returns the whole set.
// A positive limit walks newest-first and reports the cursor of the next page.
func (s *Service) List(ctx context.Context, deviceID, accountID, userID string, cursor PageCursor, limit int) ([]Listed, string, error) {
	query, args := listQuery(deviceID, accountID, userID, cursor, limit)
	rows, err := s.DB.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, "", err
	}
	defer rows.Close()
	var list []Listed
	for rows.Next() {
		var item Listed
		// NULL reps cannot be scanned straight into json.RawMessage.
		var samples, reps []byte
		var cardioMode sql.NullString
		if err := rows.Scan(&item.ClientID, &item.StartedAt, &item.EndedAt, &item.UpdatedAt, &item.DeletedAt, &samples, &reps, &item.Kind, &cardioMode); err != nil {
			return nil, "", err
		}
		if len(samples) == 0 {
			item.Samples = json.RawMessage("[]")
		} else {
			item.Samples = samples
		}
		if len(reps) > 0 {
			item.Reps = reps
		}
		if cardioMode.Valid {
			item.CardioMode = cardioMode.String
		}
		list = append(list, item)
	}
	if err := rows.Err(); err != nil {
		return nil, "", err
	}
	if limit <= 0 || len(list) <= limit {
		return list, "", nil
	}
	last := list[limit-1]
	return list[:limit], EncodeCursor(last.StartedAt, last.ClientID), nil
}

// Get loads one training visible to this device or account.
func (s *Service) Get(ctx context.Context, deviceID, accountID, userID, clientID string) (*Listed, error) {
	query, args := getQuery(deviceID, accountID, userID, clientID)
	row := s.DB.QueryRowContext(ctx, query, args...)
	var item Listed
	var samples, reps []byte
	var cardioMode sql.NullString
	if err := row.Scan(&item.ClientID, &item.StartedAt, &item.EndedAt, &item.UpdatedAt, &item.DeletedAt, &samples, &reps, &item.Kind, &cardioMode); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}
	if len(samples) == 0 {
		item.Samples = json.RawMessage("[]")
	} else {
		item.Samples = samples
	}
	if len(reps) > 0 {
		item.Reps = reps
	}
	if cardioMode.Valid {
		item.CardioMode = cardioMode.String
	}
	return &item, nil
}

func getQuery(deviceID, accountID, userID, clientID string) (string, []any) {
	args := make([]any, 0, 6)
	args = append(args, clientID)
	var b strings.Builder
	b.WriteString(`
		SELECT client_id, started_at, ended_at, updated_at, deleted_at, samples_json, reps_json, kind, cardio_mode
		FROM trainings
		WHERE client_id = ? AND `)
	scope, scopeArgs := visibleScope(deviceID, accountID, userID)
	b.WriteString(scope)
	args = append(args, scopeArgs...)
	b.WriteString(` AND superseded_at IS NULL AND deleted_at IS NULL
		LIMIT 1`)
	return b.String(), args
}

// A phone that trained before stretches were stored re-uploads the session
// without them. Keep the stretches already saved for that session.
func keptSpans(ctx context.Context, tx *sql.Tx, deviceID, clientID string) ([]Span, error) {
	var raw []byte
	err := tx.QueryRowContext(ctx, `
		SELECT reps_json FROM trainings WHERE device_id = ? AND client_id = ?`,
		deviceID, clientID).Scan(&raw)
	if errors.Is(err, sql.ErrNoRows) || len(raw) == 0 {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	stored, err := DecodeStored(raw)
	if err != nil {
		return nil, nil
	}
	return stored.Spans, nil
}

func (s *Service) Save(ctx context.Context, deviceID, accountID, userID string, records []Record) (SaveReport, error) {
	if len(records) == 0 {
		return SaveReport{}, fmt.Errorf("empty")
	}
	if len(records) > maxBatch {
		return SaveReport{}, fmt.Errorf("too_many")
	}
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return SaveReport{}, err
	}
	defer func() { _ = tx.Rollback() }()

	report := SaveReport{Results: make([]SaveResult, 0, len(records))}
	for _, record := range records {
		if err := validate(record); err != nil {
			return SaveReport{}, err
		}
		// The phone re-uploads local deletions. Inserting one that is no
		// longer stored would bring a removed training back as deleted.
		if record.Deleted {
			var existing string
			err := tx.QueryRowContext(ctx, `
				SELECT id FROM trainings WHERE device_id = ? AND client_id = ?`,
				deviceID, record.ClientID).Scan(&existing)
			if errors.Is(err, sql.ErrNoRows) {
				continue
			}
			if err != nil {
				return SaveReport{}, err
			}
		}
		var serverUpdated time.Time
		var existingMax sql.NullInt64
		rowErr := tx.QueryRowContext(ctx, `
			SELECT updated_at, max_bpm FROM trainings WHERE device_id = ? AND client_id = ?`,
			deviceID, record.ClientID).Scan(&serverUpdated, &existingMax)
		hasRow := rowErr == nil
		if rowErr != nil && !errors.Is(rowErr, sql.ErrNoRows) {
			return SaveReport{}, rowErr
		}
		hasBase := !record.BaseUpdatedAt.IsZero()
		if hasRow && (staleUpload(serverUpdated, record.BaseUpdatedAt, hasBase) ||
			degradesHeartRecord(existingMax, record.Samples)) {
			report.Results = append(report.Results, SaveResult{
				ClientID:  record.ClientID,
				UpdatedAt: serverUpdated.UTC(),
				Accepted:  false,
			})
			continue
		}
		payload, avg, maxBPM, err := summarize(record.Samples)
		if err != nil {
			return SaveReport{}, err
		}
		var account any
		if accountID != "" {
			account = accountID
		}
		var owner any
		if userID != "" {
			owner = userID
		}
		var deletedAt any
		if record.Deleted {
			deletedAt = time.Now().UTC()
		}
		if len(record.Work.Spans) == 0 {
			kept, keepErr := keptSpans(ctx, tx, deviceID, record.ClientID)
			if keepErr != nil {
				return SaveReport{}, keepErr
			}
			record.Work.Spans = kept
		}
		if record.ClientID == legacySprintClientID {
			record.Work.Spans = regularSprintSpans(record.Work.Spans)
		}
		var reps any
		encoded, err := EncodeStored(record.Work)
		if err != nil {
			return SaveReport{}, err
		}
		if len(encoded) > 0 {
			reps = encoded
		}
		var cardioMode any
		if mode := normalizeCardioMode(record.CardioMode); mode != "" {
			cardioMode = mode
		}
		res, err := tx.ExecContext(ctx, `
			INSERT INTO trainings (
				id, client_id, device_id, account_id, user_id, started_at, ended_at,
				avg_bpm, max_bpm, sample_count, samples_json, deleted_at, reps_json, kind,
				cardio_mode
			) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) AS new
			ON DUPLICATE KEY UPDATE
				account_id = new.account_id,
				user_id = COALESCE(new.user_id, trainings.user_id),
				started_at = new.started_at,
				ended_at = new.ended_at,
				avg_bpm = new.avg_bpm,
				max_bpm = new.max_bpm,
				sample_count = new.sample_count,
				samples_json = new.samples_json,
				deleted_at = COALESCE(trainings.deleted_at, new.deleted_at),
				reps_json = COALESCE(new.reps_json, trainings.reps_json),
				kind = IF(new.kind = 'gold' AND trainings.kind <> 'gold', trainings.kind, new.kind),
				cardio_mode = IF(new.cardio_mode IS NULL, trainings.cardio_mode, new.cardio_mode)`,
			uuid.Must(uuid.NewV7()).String(), record.ClientID, deviceID, account, owner,
			record.StartedAt.UTC(), record.EndedAt.UTC(), avg, maxBPM, len(record.Samples), payload, deletedAt, reps, normalizeKind(record.Kind), cardioMode)
		if err != nil {
			return SaveReport{}, err
		}
		_ = res
		var updated time.Time
		if err := tx.QueryRowContext(ctx, `
			SELECT updated_at FROM trainings WHERE device_id = ? AND client_id = ?`,
			deviceID, record.ClientID).Scan(&updated); err != nil {
			return SaveReport{}, err
		}
		report.Saved++
		report.Results = append(report.Results, SaveResult{
			ClientID:  record.ClientID,
			UpdatedAt: updated.UTC(),
			Accepted:  true,
		})
	}
	if err := tx.Commit(); err != nil {
		return SaveReport{}, err
	}
	return report, nil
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
	if err := record.Work.validate(); err != nil {
		return err
	}
	return nil
}

func (s *Service) Supersede(ctx context.Context, deviceID, userID string, keep []string) error {
	if userID == "" {
		return fmt.Errorf("no_user")
	}
	if len(keep) == 0 || len(keep) > 5000 {
		return fmt.Errorf("invalid_training")
	}
	return s.markSuperseded(ctx, deviceID, userID, keep, true)
}

func (s *Service) Restore(ctx context.Context, deviceID, userID string) error {
	if userID == "" {
		return fmt.Errorf("no_user")
	}
	return s.markSuperseded(ctx, deviceID, userID, nil, false)
}

func (s *Service) ArchiveCount(ctx context.Context, deviceID, userID string) (int, error) {
	if userID == "" {
		return 0, fmt.Errorf("no_user")
	}
	var count int
	err := s.DB.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM trainings
		WHERE superseded_at IS NOT NULL AND `+accountTrainings(0),
		scopeArgs(deviceID, userID)...).Scan(&count)
	return count, err
}

func (s *Service) markSuperseded(ctx context.Context, deviceID, userID string, keep []string, archive bool) error {
	query := `UPDATE trainings SET superseded_at = `
	if archive {
		query += `UTC_TIMESTAMP(6) WHERE superseded_at IS NULL AND deleted_at IS NULL AND `
	} else {
		query += `NULL WHERE superseded_at IS NOT NULL AND `
	}
	query += accountTrainings(len(keep))
	args := scopeArgs(deviceID, userID)
	for _, id := range keep {
		args = append(args, id)
	}
	_, err := s.DB.ExecContext(ctx, query, args...)
	return err
}

func accountTrainings(keep int) string {
	query := `user_id = ?`
	if keep == 0 {
		return query
	}
	return query + ` AND client_id NOT IN (` + marks(keep) + `)`
}

func scopeArgs(_ string, userID string) []any {
	return []any{userID}
}

func marks(n int) string {
	if n <= 0 {
		return ""
	}
	out := "?"
	for i := 1; i < n; i++ {
		out += ",?"
	}
	return out
}

func normalizeCardioMode(mode string) string {
	switch mode {
	case "sprint", "steady", "zone2":
		return mode
	default:
		return ""
	}
}

func normalizeKind(kind string) string {
	switch kind {
	case "emom", "speedFit", "silver", "bronze", "cardio", "strength", "lightCardio":
		return kind
	default:
		return "gold"
	}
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
