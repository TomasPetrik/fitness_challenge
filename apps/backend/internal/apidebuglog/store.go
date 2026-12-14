package apidebuglog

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

type Entry struct {
	Timestamp    time.Time `json:"timestamp"`
	Method       string    `json:"method"`
	Path         string    `json:"path"`
	StatusCode   *int      `json:"status_code"`
	DurationMs   int       `json:"duration_ms"`
	RequestBody       string `json:"request_body,omitempty"`
	ResponseBody      string `json:"response_body,omitempty"`
	ResponseBodyBytes *int   `json:"response_body_bytes,omitempty"`
}

type BatchSummary struct {
	ID          string
	DeviceID    string
	DeviceLabel string
	Platform    string
	Environment string
	AppVersion  string
	AppBuild    int
	EntryCount  int
	CreatedAt   time.Time
}

type BatchDetail struct {
	BatchSummary
	Entries []Entry
}

type Store struct {
	DB *sql.DB
}

func (s *Store) DeviceDevOK(ctx context.Context, deviceID string) (bool, error) {
	var env sql.NullString
	err := s.DB.QueryRowContext(ctx, `SELECT environment FROM devices WHERE id = ?`, deviceID).Scan(&env)
	if errors.Is(err, sql.ErrNoRows) {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	return env.Valid && env.String == "dev", nil
}

func (s *Store) InsertBatch(
	ctx context.Context,
	deviceID, platform, appVersion string,
	appBuild int,
	entries []Entry,
) (string, error) {
	if len(entries) == 0 {
		return "", fmt.Errorf("empty entries")
	}
	raw, err := json.Marshal(entries)
	if err != nil {
		return "", err
	}
	id := uuid.NewString()
	_, err = s.DB.ExecContext(ctx, `
		INSERT INTO device_api_log_batches (
			id, device_id, platform, app_version, app_build, entry_count, entries
		) VALUES (?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, 0), ?, ?)`,
		id, deviceID, platform, appVersion, appBuild, len(entries), raw,
	)
	if err != nil {
		return "", err
	}
	return id, nil
}

func (s *Store) DeleteForDevice(ctx context.Context, deviceID string) error {
	_, err := s.DB.ExecContext(ctx, `DELETE FROM device_api_log_batches WHERE device_id = ?`, deviceID)
	return err
}

func (s *Store) DeleteBatch(ctx context.Context, batchID string) error {
	res, err := s.DB.ExecContext(ctx, `DELETE FROM device_api_log_batches WHERE id = ?`, batchID)
	if err != nil {
		return err
	}
	n, _ := res.RowsAffected()
	if n == 0 {
		return sql.ErrNoRows
	}
	return nil
}

func (s *Store) ListBatches(ctx context.Context, limit int) ([]BatchSummary, error) {
	if limit <= 0 || limit > 200 {
		limit = 50
	}
	rows, err := s.DB.QueryContext(ctx, `
		SELECT b.id, b.device_id,
			CONCAT(COALESCE(d.manufacturer, ''), ' ', COALESCE(d.model, '')),
			COALESCE(d.platform, ''), COALESCE(d.environment, ''),
			COALESCE(b.app_version, ''), COALESCE(b.app_build, 0),
			b.entry_count, b.created_at
		FROM device_api_log_batches b
		JOIN devices d ON d.id = b.device_id
		ORDER BY b.created_at DESC
		LIMIT ?`, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []BatchSummary
	for rows.Next() {
		var row BatchSummary
		var label string
		if err := rows.Scan(
			&row.ID, &row.DeviceID, &label, &row.Platform, &row.Environment,
			&row.AppVersion, &row.AppBuild, &row.EntryCount, &row.CreatedAt,
		); err != nil {
			return nil, err
		}
		row.DeviceLabel = deviceLabel(label)
		list = append(list, row)
	}
	return list, rows.Err()
}

func (s *Store) GetBatch(ctx context.Context, batchID string) (BatchDetail, error) {
	var detail BatchDetail
	var label string
	var raw []byte
	err := s.DB.QueryRowContext(ctx, `
		SELECT b.id, b.device_id,
			CONCAT(COALESCE(d.manufacturer, ''), ' ', COALESCE(d.model, '')),
			COALESCE(d.platform, ''), COALESCE(d.environment, ''),
			COALESCE(b.app_version, ''), COALESCE(b.app_build, 0),
			b.entry_count, b.created_at, b.entries
		FROM device_api_log_batches b
		JOIN devices d ON d.id = b.device_id
		WHERE b.id = ?`, batchID).Scan(
		&detail.ID, &detail.DeviceID, &label, &detail.Platform, &detail.Environment,
		&detail.AppVersion, &detail.AppBuild, &detail.EntryCount, &detail.CreatedAt, &raw,
	)
	if errors.Is(err, sql.ErrNoRows) {
		return BatchDetail{}, sql.ErrNoRows
	}
	if err != nil {
		return BatchDetail{}, err
	}
	detail.DeviceLabel = deviceLabel(label)
	if err := json.Unmarshal(raw, &detail.Entries); err != nil {
		return BatchDetail{}, err
	}
	return detail, nil
}

func deviceLabel(label string) string {
	label = strings.TrimSpace(label)
	if label == "" {
		return "Device"
	}
	return label
}