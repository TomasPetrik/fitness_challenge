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

// Load returns this device's plans with any training the account already
// saved on another phone filled in. This device wins where both chose
// the same training. The bool is false when the account has no plans.
func (s *Service) Load(ctx context.Context, deviceID string) (json.RawMessage, bool, error) {
	own, err := readPlans(ctx, s.DB, deviceID)
	if err != nil {
		return nil, false, err
	}
	var userID sql.NullString
	err = s.DB.QueryRowContext(ctx, `SELECT user_id FROM devices WHERE id = ?`, deviceID).Scan(&userID)
	if errors.Is(err, sql.ErrNoRows) || (err == nil && !userID.Valid) {
		return encodePlans(own)
	}
	if err != nil {
		return nil, false, err
	}
	rows, err := s.DB.QueryContext(ctx, `
		SELECT p.plans
		FROM device_training_plans p
		JOIN devices d ON d.id = p.device_id
		WHERE d.user_id = ? AND p.device_id <> ?
		ORDER BY p.updated_at ASC, p.device_id ASC`, userID.String, deviceID)
	if err != nil {
		return nil, false, err
	}
	defer rows.Close()
	var siblings []map[string]json.RawMessage
	for rows.Next() {
		var raw []byte
		if err := rows.Scan(&raw); err != nil {
			return nil, false, err
		}
		plans, err := decodeStoredPlans(raw)
		if err != nil {
			return nil, false, err
		}
		siblings = append(siblings, plans)
	}
	if err := rows.Err(); err != nil {
		return nil, false, err
	}
	return encodePlans(accountPlans(own, siblings))
}

func readPlans(ctx context.Context, db *sql.DB, deviceID string) (map[string]json.RawMessage, error) {
	var raw []byte
	err := db.QueryRowContext(ctx, `
		SELECT plans FROM device_training_plans WHERE device_id = ?`, deviceID).Scan(&raw)
	if errors.Is(err, sql.ErrNoRows) {
		return map[string]json.RawMessage{}, nil
	}
	if err != nil {
		return nil, err
	}
	return decodeStoredPlans(raw)
}

func decodeStoredPlans(raw []byte) (map[string]json.RawMessage, error) {
	if len(raw) == 0 || string(raw) == "null" {
		return map[string]json.RawMessage{}, nil
	}
	var plans map[string]json.RawMessage
	if err := json.Unmarshal(raw, &plans); err != nil {
		return nil, err
	}
	if plans == nil {
		return map[string]json.RawMessage{}, nil
	}
	return plans, nil
}

func encodePlans(plans map[string]json.RawMessage) (json.RawMessage, bool, error) {
	if len(plans) == 0 {
		return nil, false, nil
	}
	raw, err := json.Marshal(plans)
	if err != nil {
		return nil, false, err
	}
	return raw, true, nil
}

// accountPlans stacks the other phones oldest-first, then this device.
func accountPlans(own map[string]json.RawMessage, siblings []map[string]json.RawMessage) map[string]json.RawMessage {
	merged := map[string]json.RawMessage{}
	for _, plans := range siblings {
		merged = MergePlans(merged, plans)
	}
	return MergePlans(merged, own)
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
