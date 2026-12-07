package auth

import (
	"context"
	"database/sql"
	"os"
	"strings"
	"testing"
	"time"

	"fitness_challenge/backend/internal/mail"
	"fitness_challenge/backend/internal/training"

	_ "github.com/go-sql-driver/mysql"
	"github.com/google/uuid"
)

func TestDeletedAccountKeysDoNotMatchTheEmail(t *testing.T) {
	const userID = "018f0b5a-6c31-7a22-9c3e-1b0a0d0e0f10"
	const email = "athlete@example.com"
	if deletedEmailKey(userID) == email || deletedAliasKey(userID, email) == email {
		t.Fatal("a deleted account must not keep the sign-in email")
	}
	if deletedEmailKey(userID) == deletedAliasKey(userID, email) {
		t.Fatal("the user row and the alias row need different keys")
	}
	if deletedAliasKey(userID, email) == deletedAliasKey(userID, "other@example.com") {
		t.Fatal("two emails on one account need different keys")
	}
}

func TestDeleteAccountKeepsHistoryOffThePhone(t *testing.T) {
	dsn := os.Getenv("AUTH_TEST_DSN")
	if dsn == "" {
		t.Skip("AUTH_TEST_DSN is not set")
	}
	if strings.Contains(dsn, "/fch?") || strings.HasSuffix(dsn, "/fch") {
		t.Fatal("AUTH_TEST_DSN must not point at the fch database")
	}
	db, err := sql.Open("mysql", dsn)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = db.Close() })
	ctx := t.Context()
	if err := db.PingContext(ctx); err != nil {
		t.Fatal(err)
	}
	if err := createDeleteFixture(ctx, db); err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { dropDeleteFixture(context.Background(), db) })

	userID := uuid.Must(uuid.NewV7()).String()
	liveID := uuid.Must(uuid.NewV7()).String()
	installID := uuid.Must(uuid.NewV7()).String()
	customerID := uuid.Must(uuid.NewV7()).String()
	const email = "athlete@example.com"
	token := make([]byte, 32)
	if _, err := db.ExecContext(ctx, `
		INSERT INTO users (id, email, email_normalized, status)
		VALUES (?, ?, ?, 'active')`, userID, email, email); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO user_emails (user_id, email, email_normalized)
		VALUES (?, ?, ?)`, userID, email, email); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO user_onboarding (user_id, age_years, sex, standards)
		VALUES (?, 30, 'male', ?)`, userID, `["gold"]`); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO devices (
			id, user_id, platform, installation_id, token_hash, status
		) VALUES (?, ?, 'ios', ?, ?, 'active')`,
		liveID, userID, installID, token); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO trainings (id, client_id, device_id, started_at, ended_at, samples_json)
		VALUES (?, 'set-1', ?, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6), ?)`,
		uuid.Must(uuid.NewV7()).String(), liveID, `[]`); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO device_profiles (device_id, age_years, sex, standards)
		VALUES (?, 30, 'male', ?)`, liveID, `["gold"]`); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO device_training_plans (device_id, plans) VALUES (?, ?)`,
		liveID, `{}`); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO customers (id, email, email_normalized, user_id)
		VALUES (?, ?, ?, ?)`, customerID, email, email, userID); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO entitlements (id, user_id, customer_id, status)
		VALUES (?, ?, ?, 'active')`,
		uuid.Must(uuid.NewV7()).String(), userID, customerID); err != nil {
		t.Fatal(err)
	}

	svc := &Service{
		DB:   db,
		Mail: discardMail{},
		Cfg: Config{
			JWTSecret:  []byte("test-secret"),
			AccessTTL:  time.Hour,
			RefreshTTL: time.Hour,
		},
	}
	if err := svc.DeleteAccount(ctx, userID); err != nil {
		t.Fatal(err)
	}

	var keptEmail string
	var deletedAt sql.NullTime
	var normalized string
	if err := db.QueryRowContext(ctx, `
		SELECT email, email_normalized, deleted_at FROM users WHERE id = ?`, userID).
		Scan(&keptEmail, &normalized, &deletedAt); err != nil {
		t.Fatal(err)
	}
	if keptEmail != email || !deletedAt.Valid || normalized == email {
		t.Fatalf("account was not kept as deleted: %s %s %v", keptEmail, normalized, deletedAt.Valid)
	}
	var onPhone, archived int
	if err := db.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM trainings WHERE device_id = ?`, liveID).Scan(&onPhone); err != nil {
		t.Fatal(err)
	}
	if err := db.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM trainings t
		JOIN devices d ON d.id = t.device_id
		WHERE d.user_id = ?`, userID).Scan(&archived); err != nil {
		t.Fatal(err)
	}
	if onPhone != 0 || archived != 1 {
		t.Fatalf("trainings on phone %d, archived %d", onPhone, archived)
	}
	listed, _, err := (&training.Service{DB: db}).List(ctx, liveID, "", "", training.PageCursor{}, 0)
	if err != nil {
		t.Fatal(err)
	}
	if len(listed) != 0 {
		t.Fatalf("live device still returns %d trainings", len(listed))
	}
	var profileMoved, plansMoved int
	if err := db.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM device_profiles WHERE device_id = ?`, liveID).Scan(&profileMoved); err != nil {
		t.Fatal(err)
	}
	if err := db.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM device_training_plans p
		JOIN devices d ON d.id = p.device_id
		WHERE d.user_id = ?`, userID).Scan(&plansMoved); err != nil {
		t.Fatal(err)
	}
	if profileMoved != 0 || plansMoved != 1 {
		t.Fatalf("profile still on phone %d, plans archived %d", profileMoved, plansMoved)
	}

	if err := svc.Register(ctx, email, "correct horse", ""); err != nil {
		t.Fatal(err)
	}
	var freshID string
	var freshDeleted sql.NullTime
	if err := db.QueryRowContext(ctx, `
		SELECT id, deleted_at FROM users WHERE email = ? AND deleted_at IS NULL`, email).
		Scan(&freshID, &freshDeleted); err != nil {
		t.Fatal(err)
	}
	if freshID == userID || freshDeleted.Valid {
		t.Fatalf("sign-in did not open a new account: %s", freshID)
	}

	hash, err := HashCode("123456")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `DELETE FROM otp_challenges WHERE email_normalized = ?`, email); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO otp_challenges (
			id, email_normalized, code_hash, purpose, expires_at
		) VALUES (?, ?, ?, 'login', DATE_ADD(UTC_TIMESTAMP(6), INTERVAL 10 MINUTE))`,
		uuid.Must(uuid.NewV7()).String(), email, hash); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.VerifyCode(ctx, email, "123456", "login", "", SessionInput{
		DeviceID: installID,
	}); err != nil {
		t.Fatal(err)
	}
	var linked sql.NullString
	if err := db.QueryRowContext(ctx, `
		SELECT user_id FROM customers WHERE id = ?`, customerID).Scan(&linked); err != nil {
		t.Fatal(err)
	}
	if !linked.Valid || linked.String != freshID {
		t.Fatalf("purchase was not attached to the new account: %v", linked.String)
	}
	listed, _, err = (&training.Service{DB: db}).List(ctx, liveID, "", freshID, training.PageCursor{}, 0)
	if err != nil {
		t.Fatal(err)
	}
	if len(listed) != 0 {
		t.Fatalf("new account still sees %d old trainings", len(listed))
	}
}

type discardMail struct{}

func (discardMail) Send(context.Context, mail.Message) error { return nil }

func createDeleteFixture(ctx context.Context, db *sql.DB) error {
	for _, query := range []string{
		`CREATE TABLE users (
			id CHAR(36) NOT NULL PRIMARY KEY,
			email VARCHAR(255) NOT NULL,
			email_normalized VARCHAR(255) NOT NULL,
			email_verified_at DATETIME(6) NULL,
			password_hash VARCHAR(255) NULL,
			status VARCHAR(16) NOT NULL DEFAULT 'active',
			last_login_at DATETIME(6) NULL,
			deleted_at DATETIME(6) NULL,
			UNIQUE KEY users_email_normalized_uq (email_normalized)
		)`,
		`CREATE TABLE user_emails (
			user_id CHAR(36) NOT NULL,
			email VARCHAR(255) NOT NULL,
			email_normalized VARCHAR(255) NOT NULL,
			created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
			PRIMARY KEY (email_normalized)
		)`,
		`CREATE TABLE user_onboarding (
			user_id CHAR(36) NOT NULL PRIMARY KEY,
			age_years TINYINT UNSIGNED NOT NULL,
			sex VARCHAR(8) NOT NULL,
			standards JSON NOT NULL,
			weight_kg SMALLINT UNSIGNED NULL,
			resting_bpm SMALLINT UNSIGNED NULL
		)`,
		`CREATE TABLE devices (
			id CHAR(36) NOT NULL PRIMARY KEY,
			account_id CHAR(36) NULL,
			user_id CHAR(36) NULL,
			platform VARCHAR(16) NOT NULL,
			environment VARCHAR(16) NULL,
			installation_id CHAR(36) NOT NULL,
			token_hash BINARY(32) NOT NULL,
			manufacturer VARCHAR(100) NULL,
			model VARCHAR(100) NULL,
			os_version VARCHAR(50) NULL,
			app_version VARCHAR(50) NULL,
			app_build INT UNSIGNED NULL,
			status VARCHAR(16) NOT NULL DEFAULT 'active',
			last_seen_at DATETIME(6) NULL,
			UNIQUE KEY devices_installation_uq (installation_id),
			UNIQUE KEY devices_token_uq (token_hash)
		)`,
		`CREATE TABLE trainings (
			id CHAR(36) NOT NULL PRIMARY KEY,
			client_id VARCHAR(64) NOT NULL,
			device_id CHAR(36) NOT NULL,
			account_id CHAR(36) NULL,
			started_at DATETIME(6) NOT NULL,
			ended_at DATETIME(6) NOT NULL,
			samples_json JSON NOT NULL,
			reps_json JSON NULL,
			kind VARCHAR(32) NOT NULL DEFAULT 'emom',
			deleted_at DATETIME(6) NULL,
			superseded_at DATETIME(6) NULL,
			UNIQUE KEY trainings_device_client_uq (device_id, client_id)
		)`,
		`CREATE TABLE device_profiles (
			device_id CHAR(36) NOT NULL PRIMARY KEY,
			age_years TINYINT UNSIGNED NOT NULL,
			sex VARCHAR(8) NOT NULL,
			standards JSON NOT NULL,
			weight_kg SMALLINT UNSIGNED NULL,
			resting_bpm SMALLINT UNSIGNED NULL
		)`,
		`CREATE TABLE device_settings (
			device_id CHAR(36) NOT NULL PRIMARY KEY,
			theme VARCHAR(8) NULL
		)`,
		`CREATE TABLE device_training_plans (
			device_id CHAR(36) NOT NULL PRIMARY KEY,
			plans JSON NOT NULL
		)`,
		`CREATE TABLE customers (
			id CHAR(36) NOT NULL PRIMARY KEY,
			email VARCHAR(255) NOT NULL,
			email_normalized VARCHAR(255) NOT NULL,
			user_id CHAR(36) NULL
		)`,
		`CREATE TABLE entitlements (
			id CHAR(36) NOT NULL PRIMARY KEY,
			user_id CHAR(36) NULL,
			customer_id CHAR(36) NOT NULL,
			status VARCHAR(16) NOT NULL
		)`,
		`CREATE TABLE otp_challenges (
			id CHAR(36) NOT NULL PRIMARY KEY,
			email_normalized VARCHAR(255) NOT NULL,
			code_hash VARCHAR(255) NOT NULL,
			purpose VARCHAR(32) NOT NULL,
			attempts INT UNSIGNED NOT NULL DEFAULT 0,
			max_attempts INT UNSIGNED NOT NULL DEFAULT 5,
			created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
			expires_at DATETIME(6) NOT NULL,
			consumed_at DATETIME(6) NULL,
			ip_address VARCHAR(45) NULL
		)`,
		`CREATE TABLE user_sessions (
			id CHAR(36) NOT NULL PRIMARY KEY,
			user_id CHAR(36) NOT NULL,
			family_id CHAR(36) NOT NULL,
			refresh_token_hash BINARY(32) NOT NULL,
			device_id VARCHAR(64) NULL,
			device_name VARCHAR(100) NULL,
			platform VARCHAR(16) NULL,
			ip_address VARCHAR(45) NULL,
			user_agent VARCHAR(255) NULL,
			created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
			last_used_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
			expires_at DATETIME(6) NOT NULL,
			revoked_at DATETIME(6) NULL
		)`,
	} {
		if _, err := db.ExecContext(ctx, query); err != nil {
			return err
		}
	}
	return nil
}

func dropDeleteFixture(ctx context.Context, db *sql.DB) {
	for _, table := range []string{
		"user_sessions", "otp_challenges", "entitlements", "customers",
		"device_training_plans", "device_settings", "device_profiles",
		"trainings", "devices", "user_onboarding", "user_emails", "users",
	} {
		_, _ = db.ExecContext(ctx, `DROP TABLE IF EXISTS `+table)
	}
}
