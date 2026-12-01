package trainingplan

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
)

type Service struct {
	DB *sql.DB
}

// Load returns the stored document. The bool is false when this device
// has never saved a plan.
func (s *Service) Load(ctx context.Context, deviceID string) (json.RawMessage, bool, error) {
	var raw []byte
	err := s.DB.QueryRowContext(ctx, `
		SELECT plans FROM device_training_plans WHERE device_id = ?`, deviceID).
		Scan(&raw)
	if errors.Is(err, sql.ErrNoRows) {
		return nil, false, nil
	}
	if err != nil {
		return nil, false, err
	}
	if len(raw) == 0 || string(raw) == "null" {
		return nil, false, nil
	}
	return json.RawMessage(raw), true, nil
}

// Save merges the uploaded trainings into the document already stored.
// The device row is locked so two SETs cannot drop each other's plan.
func (s *Service) Save(ctx context.Context, deviceID string, patch map[string]json.RawMessage) error {
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()

	var locked string
	if err := tx.QueryRowContext(ctx, `
		SELECT id FROM devices WHERE id = ? FOR UPDATE`, deviceID).Scan(&locked); err != nil {
		return err
	}

	current := map[string]json.RawMessage{}
	var raw []byte
	err = tx.QueryRowContext(ctx, `
		SELECT plans FROM device_training_plans WHERE device_id = ?`, deviceID).Scan(&raw)
	if err == nil {
		if err := json.Unmarshal(raw, &current); err != nil {
			return err
		}
	} else if !errors.Is(err, sql.ErrNoRows) {
		return err
	}

	encoded, err := json.Marshal(MergePlans(current, patch))
	if err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `
		INSERT INTO device_training_plans (device_id, plans) VALUES (?, ?)
		ON DUPLICATE KEY UPDATE plans = VALUES(plans)`, deviceID, encoded); err != nil {
		return err
	}
	return tx.Commit()
}
