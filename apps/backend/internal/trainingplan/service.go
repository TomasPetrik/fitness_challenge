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

// Load returns the setup of this account. The bool is false when nothing is stored.
func (s *Service) Load(ctx context.Context, userID string) (json.RawMessage, bool, error) {
	if userID == "" {
		return nil, false, nil
	}
	own, err := readPlans(ctx, s.DB, userID)
	if err != nil {
		return nil, false, err
	}
	return encodePlans(own)
}

func readPlans(ctx context.Context, db planQuery, userID string) (map[string]json.RawMessage, error) {
	var raw []byte
	err := db.QueryRowContext(ctx, `
		SELECT plans FROM user_training_plans WHERE user_id = ?`, userID).Scan(&raw)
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

// Save merges the upload into the account setup.
func (s *Service) Save(ctx context.Context, userID string, patch map[string]json.RawMessage) error {
	if userID == "" {
		return errors.New("no_user")
	}
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()

	var locked string
	err = tx.QueryRowContext(ctx, `SELECT user_id FROM user_training_plans WHERE user_id = ? FOR UPDATE`, userID).Scan(&locked)
	if err != nil && !errors.Is(err, sql.ErrNoRows) {
		return err
	}
	own, err := readPlans(ctx, tx, userID)
	if err != nil {
		return err
	}
	encoded, err := json.Marshal(MergePlans(own, patch))
	if err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `
		INSERT INTO user_training_plans (user_id, plans) VALUES (?, ?)
		ON DUPLICATE KEY UPDATE plans = VALUES(plans)`, userID, encoded); err != nil {
		return err
	}
	return tx.Commit()
}
