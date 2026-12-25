package training

import (
	"context"
	"database/sql"
	"errors"
)

// StampOrphanTrainingsOnDevice marks rows with no owner before the phone unlinks
// from the signed-out account. Otherwise the next user on the same device_id
// would keep seeing them through list queries.
func StampOrphanTrainingsOnDevice(ctx context.Context, db *sql.DB, deviceKey, userID string) error {
	if userID == "" || deviceKey == "" {
		return nil
	}
	var deviceID string
	err := db.QueryRowContext(ctx, `
		SELECT id FROM devices WHERE id = ? OR installation_id = ? LIMIT 1`,
		deviceKey, deviceKey).Scan(&deviceID)
	if errors.Is(err, sql.ErrNoRows) {
		return nil
	}
	if err != nil {
		return err
	}
	_, err = db.ExecContext(ctx, `
		UPDATE trainings
		SET user_id = ?
		WHERE device_id = ? AND user_id IS NULL`,
		userID, deviceID)
	return err
}
