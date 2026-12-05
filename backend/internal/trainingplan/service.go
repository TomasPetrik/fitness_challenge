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

// Load returns the setup shared by this account. The newest save wins
// where two phones chose the same training. A phone without an account
// still reads only its own row. The bool is false when nothing is stored.
func (s *Service) Load(ctx context.Context, deviceID string) (json.RawMessage, bool, error) {
	var userID sql.NullString
	err := s.DB.QueryRowContext(ctx, `SELECT user_id FROM devices WHERE id = ?`, deviceID).Scan(&userID)
	if errors.Is(err, sql.ErrNoRows) || (err == nil && !userID.Valid) {
		own, readErr := readPlans(ctx, s.DB, deviceID)
		if readErr != nil {
			return nil, false, readErr
		}
		return encodePlans(own)
	}
	if err != nil {
		return nil, false, err
	}
	layers, err := readAccountPlans(ctx, s.DB, userID.String)
	if err != nil {
		return nil, false, err
	}
	return encodePlans(MergeLayers(layers))
}

func readPlans(ctx context.Context, db planQuery, deviceID string) (map[string]json.RawMessage, error) {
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

// MergeLayers stacks stored documents oldest-first. A later document
// replaces only the trainings it contains.
func MergeLayers(layers []map[string]json.RawMessage) map[string]json.RawMessage {
	merged := map[string]json.RawMessage{}
	for _, plans := range layers {
		merged = MergePlans(merged, plans)
	}
	return merged
}

type planQuery interface {
	QueryRowContext(context.Context, string, ...any) *sql.Row
	QueryContext(context.Context, string, ...any) (*sql.Rows, error)
}

func readAccountPlans(ctx context.Context, q planQuery, userID string) ([]map[string]json.RawMessage, error) {
	rows, err := q.QueryContext(ctx, `
		SELECT p.plans
		FROM device_training_plans p
		JOIN devices d ON d.id = p.device_id
		WHERE d.user_id = ?
		ORDER BY p.updated_at ASC, p.device_id ASC`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var layers []map[string]json.RawMessage
	for rows.Next() {
		var raw []byte
		if err := rows.Scan(&raw); err != nil {
			return nil, err
		}
		plans, err := decodeStoredPlans(raw)
		if err != nil {
			return nil, err
		}
		layers = append(layers, plans)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	return layers, nil
}

// Save merges the upload into the account setup and writes that same
// document onto every phone of the account. A phone without an account
// keeps the document on its own row.
func (s *Service) Save(ctx context.Context, deviceID string, patch map[string]json.RawMessage) error {
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()

	var userID sql.NullString
	err = tx.QueryRowContext(ctx, `SELECT user_id FROM devices WHERE id = ?`, deviceID).Scan(&userID)
	if err != nil {
		return err
	}

	ids := []string{deviceID}
	layers := []map[string]json.RawMessage{}
	if userID.Valid {
		rows, err := tx.QueryContext(ctx, `
			SELECT id FROM devices WHERE user_id = ? ORDER BY id FOR UPDATE`, userID.String)
		if err != nil {
			return err
		}
		ids = nil
		for rows.Next() {
			var id string
			if err := rows.Scan(&id); err != nil {
				rows.Close()
				return err
			}
			ids = append(ids, id)
		}
		if err := rows.Err(); err != nil {
			rows.Close()
			return err
		}
		rows.Close()
		layers, err = readAccountPlans(ctx, tx, userID.String)
		if err != nil {
			return err
		}
	} else {
		var locked string
		if err := tx.QueryRowContext(ctx, `SELECT id FROM devices WHERE id = ? FOR UPDATE`, deviceID).Scan(&locked); err != nil {
			return err
		}
		own, err := readPlans(ctx, tx, deviceID)
		if err != nil {
			return err
		}
		if len(own) > 0 {
			layers = []map[string]json.RawMessage{own}
		}
	}

	encoded, err := json.Marshal(MergePlans(MergeLayers(layers), patch))
	if err != nil {
		return err
	}
	for _, id := range ids {
		if _, err := tx.ExecContext(ctx, `
			INSERT INTO device_training_plans (device_id, plans) VALUES (?, ?)
			ON DUPLICATE KEY UPDATE plans = VALUES(plans)`, id, encoded); err != nil {
			return err
		}
	}
	return tx.Commit()
}
