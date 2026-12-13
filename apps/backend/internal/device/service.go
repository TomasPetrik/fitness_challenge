package device

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/google/uuid"
)

type Service struct {
	DB      *sql.DB
	HMACKey []byte
}

type RegisterRequest struct {
	InstallationID   string
	DeviceIdentifier string
	Platform         string
	Manufacturer     string
	Model            string
	OSVersion        string
	Environment      string
	AppVersion       string
	AppBuild         int
	BearerToken      string
}

type RegisterResult struct {
	DeviceID    string  `json:"device_id"`
	AccountID   *string `json:"account_id"`
	DeviceToken string  `json:"device_token,omitempty"`
	Created     bool    `json:"created"`
}

type Identity struct {
	ID        string
	AccountID string
	UserID    string
	Status    string
}

func (s *Service) Register(ctx context.Context, req RegisterRequest) (RegisterResult, error) {
	req.Platform = strings.ToLower(strings.TrimSpace(req.Platform))
	if req.Platform != "android" && req.Platform != "ios" {
		return RegisterResult{}, fmt.Errorf("invalid platform")
	}
	environment, err := NormalizeEnvironment(req.Environment)
	if err != nil {
		return RegisterResult{}, err
	}
	req.Environment = environment
	if _, err := uuid.Parse(req.InstallationID); err != nil {
		return RegisterResult{}, fmt.Errorf("invalid installation_id")
	}
	var idHash []byte
	if identifier := strings.TrimSpace(req.DeviceIdentifier); identifier != "" {
		idHash = IdentifierHash(s.HMACKey, req.Platform, identifier)
	}

	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return RegisterResult{}, err
	}
	defer func() { _ = tx.Rollback() }()

	var (
		deviceID  string
		accountID sql.NullString
		status    string
		tokenHash []byte
	)
	found := false
	if req.BearerToken != "" {
		err = tx.QueryRowContext(ctx, `
			SELECT id, account_id, status, token_hash FROM devices WHERE token_hash = ?`,
			HashToken(req.BearerToken)).Scan(&deviceID, &accountID, &status, &tokenHash)
		if err != nil && !errors.Is(err, sql.ErrNoRows) {
			return RegisterResult{}, err
		}
		found = err == nil
	}
	if !found && idHash != nil {
		err = tx.QueryRowContext(ctx, `
			SELECT id, account_id, status, token_hash FROM devices
			WHERE platform = ? AND identifier_hash = ?`, req.Platform, idHash).
			Scan(&deviceID, &accountID, &status, &tokenHash)
		if err != nil && !errors.Is(err, sql.ErrNoRows) {
			return RegisterResult{}, err
		}
		found = err == nil
	}
	if !found {
		err = tx.QueryRowContext(ctx, `
			SELECT id, account_id, status, token_hash FROM devices WHERE installation_id = ?`,
			req.InstallationID).Scan(&deviceID, &accountID, &status, &tokenHash)
		if err != nil && !errors.Is(err, sql.ErrNoRows) {
			return RegisterResult{}, err
		}
		found = err == nil
	}

	now := time.Now().UTC()
	if found {
		if status == "blocked" {
			return RegisterResult{}, fmt.Errorf("device_blocked")
		}
		plain := ""
		newHash := tokenHash
		if req.BearerToken == "" || !hmacEqual(tokenHash, HashToken(req.BearerToken)) {
			plain, newHash, err = NewToken()
			if err != nil {
				return RegisterResult{}, err
			}
		}
		_, err = tx.ExecContext(ctx, `
			UPDATE devices SET
				installation_id = ?,
				environment = COALESCE(NULLIF(?, ''), environment),
				manufacturer = COALESCE(NULLIF(?, ''), manufacturer),
				model = COALESCE(NULLIF(?, ''), model),
				os_version = COALESCE(NULLIF(?, ''), os_version),
				app_version = NULLIF(?, ''),
				app_build = NULLIF(?, 0),
				identifier_hash = COALESCE(?, identifier_hash),
				token_hash = ?,
				last_seen_at = ?,
				updated_at = ?
			WHERE id = ?`,
			req.InstallationID, req.Environment, req.Manufacturer, req.Model, req.OSVersion,
			req.AppVersion, req.AppBuild, nullableBytes(idHash), newHash, now, now, deviceID)
		if err != nil {
			return RegisterResult{}, err
		}
		if err := tx.Commit(); err != nil {
			return RegisterResult{}, err
		}
		return RegisterResult{
			DeviceID:    deviceID,
			AccountID:   nullStringPtr(accountID),
			DeviceToken: plain,
			Created:     false,
		}, nil
	}

	deviceID = uuid.Must(uuid.NewV7()).String()
	plain, newHash, err := NewToken()
	if err != nil {
		return RegisterResult{}, err
	}
	_, err = tx.ExecContext(ctx, `
		INSERT INTO devices (
			id, platform, environment, installation_id, identifier_hash, token_hash,
			manufacturer, model, os_version, app_version, app_build, last_seen_at
		) VALUES (?, ?, NULLIF(?, ''), ?, ?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, 0), ?)`,
		deviceID, req.Platform, req.Environment, req.InstallationID, nullableBytes(idHash), newHash,
		req.Manufacturer, req.Model, req.OSVersion, req.AppVersion, req.AppBuild, now)
	if err != nil {
		return RegisterResult{}, err
	}
	if err := tx.Commit(); err != nil {
		return RegisterResult{}, err
	}
	return RegisterResult{DeviceID: deviceID, DeviceToken: plain, Created: true}, nil
}

func (s *Service) Authenticate(ctx context.Context, token string) (Identity, error) {
	if strings.TrimSpace(token) == "" {
		return Identity{}, fmt.Errorf("invalid_token")
	}
	var id Identity
	var accountID, userID sql.NullString
	err := s.DB.QueryRowContext(ctx, `
		SELECT id, account_id, user_id, status FROM devices WHERE token_hash = ?`, HashToken(token)).
		Scan(&id.ID, &accountID, &userID, &id.Status)
	if errors.Is(err, sql.ErrNoRows) {
		return Identity{}, fmt.Errorf("invalid_token")
	}
	if err != nil {
		return Identity{}, err
	}
	if id.Status == "blocked" {
		return Identity{}, fmt.Errorf("device_blocked")
	}
	if accountID.Valid {
		id.AccountID = accountID.String
	}
	if userID.Valid {
		id.UserID = userID.String
	}
	return id, nil
}

func (s *Service) TouchSeen(ctx context.Context, deviceID string, build int, version string) {
	_, _ = s.DB.ExecContext(ctx, `
		UPDATE devices
		SET app_build = COALESCE(NULLIF(?, 0), app_build),
			app_version = COALESCE(NULLIF(?, ''), app_version),
			last_seen_at = UTC_TIMESTAMP(6)
		WHERE id = ?`, build, version, deviceID)
}

func NormalizeEnvironment(value string) (string, error) {
	switch strings.ToLower(strings.TrimSpace(value)) {
	case "":
		return "", nil
	case "dev", "prod":
		return strings.ToLower(strings.TrimSpace(value)), nil
	default:
		return "", fmt.Errorf("invalid environment")
	}
}

func nullableBytes(value []byte) any {
	if len(value) == 0 {
		return nil
	}
	return value
}

func nullStringPtr(value sql.NullString) *string {
	if !value.Valid {
		return nil
	}
	text := value.String
	return &text
}
