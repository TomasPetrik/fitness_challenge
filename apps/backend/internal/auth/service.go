package auth

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"database/sql"
	"encoding/hex"
	"errors"
	"fmt"
	"math/big"
	"strings"
	"time"

	"fitness_challenge/backend/internal/mail"
	"fitness_challenge/backend/internal/training"

	"github.com/google/uuid"
)

const (
	purposeLogin        = "login"
	purposePurchaseLink = "purchase_link"
)

type Config struct {
	JWTSecret      []byte
	AccessTTL      time.Duration
	RefreshTTL     time.Duration
	OTPTTL         time.Duration
	OTPMaxAttempts int
	OTPCooldown    time.Duration
	PublicBaseURL  string
	ReplyTo        string
	ReviewEmail    string
	ReviewCode     string
}

type LoginHook interface {
	RecordAccountFirstLogin(ctx context.Context, userID, ip, userAgent, deviceInfo string) error
}

type Service struct {
	DB      *sql.DB
	Mail    mail.Sender
	Cfg     Config
	Now     func() time.Time
	OnLogin LoginHook
}

type SessionInput struct {
	DeviceID   string
	DeviceName string
	Platform   string
	IP         string
	UserAgent  string
}

type Tokens struct {
	AccessToken  string `json:"access_token"`
	RefreshToken string `json:"refresh_token"`
	ExpiresIn    int    `json:"expires_in"`
	User         User   `json:"user"`
}

type User struct {
	ID            string `json:"id"`
	Email         string `json:"email"`
	EmailVerified bool   `json:"email_verified"`
	Status        string `json:"status"`
	FullName      string `json:"full_name,omitempty"`
}

type SessionView struct {
	ID         string    `json:"id"`
	DeviceName string    `json:"device_name,omitempty"`
	Platform   string    `json:"platform,omitempty"`
	CreatedAt  time.Time `json:"created_at"`
	LastUsedAt time.Time `json:"last_used_at"`
	ExpiresAt  time.Time `json:"expires_at"`
	Current    bool      `json:"current"`
}

func (s *Service) now() time.Time {
	if s.Now != nil {
		return s.Now().UTC()
	}
	return time.Now().UTC()
}

func (s *Service) enabled() bool {
	return len(s.Cfg.JWTSecret) > 0
}

func (s *Service) Register(ctx context.Context, email, password, ip string) error {
	if !s.enabled() {
		return errNotConfigured
	}
	normalized, err := NormalizeEmail(email)
	if err != nil {
		return errInvalidEmail
	}
	if len(password) < 10 || len(password) > 200 {
		return errInvalidPassword
	}
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()
	if _, err := findUserID(ctx, tx, normalized); err == nil {
		return nil
	} else if !errors.Is(err, sql.ErrNoRows) {
		return err
	}
	hash, err := HashPassword(password)
	if err != nil {
		return err
	}
	id := uuid.Must(uuid.NewV7()).String()
	if _, err := tx.ExecContext(ctx, `
		INSERT INTO users (id, email, email_normalized, password_hash, status)
		VALUES (?, ?, ?, ?, 'active')`, id, normalized, normalized, hash); err != nil {
		return err
	}
	if err := bindEmail(ctx, tx, id, normalized); err != nil {
		return err
	}
	if err := tx.Commit(); err != nil {
		return err
	}
	return s.issueCode(ctx, normalized, purposeLogin, ip, false)
}

func (s *Service) Login(ctx context.Context, email, password string, session SessionInput) (Tokens, error) {
	if !s.enabled() {
		return Tokens{}, errNotConfigured
	}
	normalized, err := NormalizeEmail(email)
	if err != nil {
		return Tokens{}, errInvalidEmail
	}
	var id, primary, hash, status string
	var verified sql.NullTime
	err = s.DB.QueryRowContext(ctx, `
		SELECT u.id, u.email, COALESCE(u.password_hash, ''), u.status, u.email_verified_at
		FROM user_emails e
		JOIN users u ON u.id = e.user_id
		WHERE e.email_normalized = ? AND u.deleted_at IS NULL`, normalized).Scan(&id, &primary, &hash, &status, &verified)
	if errors.Is(err, sql.ErrNoRows) || !VerifyPassword(hash, password) {
		return Tokens{}, errCredentials
	}
	if err != nil {
		return Tokens{}, err
	}
	if status == "blocked" {
		return Tokens{}, errBlocked
	}
	if !verified.Valid {
		if err := s.issueCode(ctx, normalized, purposeLogin, session.IP, false); err != nil && !errors.Is(err, errRateLimited) {
			return Tokens{}, err
		}
		return Tokens{}, errUnverified
	}
	return s.openSession(ctx, id, primary, true, session)
}

// RequestCode emails a sign-in code. appLink adds a button that hands the code
// to the app; older app versions would leave the code screen when it opens.
func (s *Service) RequestCode(ctx context.Context, email, purpose, ip string, appLink bool) error {
	if !s.enabled() {
		return errNotConfigured
	}
	normalized, err := NormalizeEmail(email)
	if err != nil {
		return errInvalidEmail
	}
	purpose = normalizePurpose(purpose)
	if s.reviewEmail(normalized) {
		return nil
	}
	return s.issueCode(ctx, normalized, purpose, ip, appLink)
}

func (s *Service) VerifyCode(ctx context.Context, email, code, purpose, currentUserID string, session SessionInput) (Tokens, error) {
	if !s.enabled() {
		return Tokens{}, errNotConfigured
	}
	normalized, err := NormalizeEmail(email)
	if err != nil {
		return Tokens{}, errInvalidEmail
	}
	purpose = normalizePurpose(purpose)
	code = strings.TrimSpace(code)
	if len(code) != 6 {
		return Tokens{}, errInvalidCode
	}
	if purpose == purposeLogin && s.reviewEmail(normalized) {
		if !s.reviewLogin(normalized, code, purpose) {
			return Tokens{}, errInvalidCode
		}
		return s.openReviewSession(ctx, normalized, session)
	}
	var id, hash string
	var attempts, maxAttempts int
	var expires time.Time
	var consumed sql.NullTime
	err = s.DB.QueryRowContext(ctx, `
		SELECT id, code_hash, attempts, max_attempts, expires_at, consumed_at
		FROM otp_challenges
		WHERE email_normalized = ? AND purpose = ?
		ORDER BY created_at DESC LIMIT 1`, normalized, purpose).
		Scan(&id, &hash, &attempts, &maxAttempts, &expires, &consumed)
	if errors.Is(err, sql.ErrNoRows) || consumed.Valid {
		return Tokens{}, errInvalidCode
	}
	if err != nil {
		return Tokens{}, err
	}
	now := s.now()
	if !expires.After(now) {
		return Tokens{}, errExpiredCode
	}
	if attempts >= maxAttempts {
		return Tokens{}, errTooManyAttempts
	}
	if _, err := s.DB.ExecContext(ctx, `UPDATE otp_challenges SET attempts = attempts + 1 WHERE id = ? AND consumed_at IS NULL`, id); err != nil {
		return Tokens{}, err
	}
	attempts++
	if !VerifyCode(hash, code) {
		if attempts >= maxAttempts {
			_, _ = s.DB.ExecContext(ctx, `UPDATE otp_challenges SET consumed_at = ? WHERE id = ?`, now, id)
			return Tokens{}, errTooManyAttempts
		}
		return Tokens{}, errInvalidCode
	}
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return Tokens{}, err
	}
	defer func() { _ = tx.Rollback() }()
	res, err := tx.ExecContext(ctx, `UPDATE otp_challenges SET consumed_at = ? WHERE id = ? AND consumed_at IS NULL`, now, id)
	if err != nil {
		return Tokens{}, err
	}
	n, _ := res.RowsAffected()
	if n == 0 {
		return Tokens{}, errInvalidCode
	}
	userID, tokenEmail, err := s.finishCode(ctx, tx, normalized, purpose, currentUserID, now)
	if err != nil {
		return Tokens{}, err
	}
	tokens, err := s.insertSession(ctx, tx, userID, tokenEmail, true, session, now)
	if err != nil {
		return Tokens{}, err
	}
	if err := tx.Commit(); err != nil {
		return Tokens{}, err
	}
	s.markLogin(ctx, userID, session.IP, session.UserAgent, session.Platform, session.DeviceName, now)
	return tokens, nil
}

func (s *Service) Refresh(ctx context.Context, refreshToken, ip string) (Tokens, error) {
	if !s.enabled() {
		return Tokens{}, errNotConfigured
	}
	now := s.now()
	var sessionID, userID, familyID, email, status string
	var expires time.Time
	var revoked sql.NullTime
	var verified sql.NullTime
	err := s.DB.QueryRowContext(ctx, `
		SELECT s.id, s.user_id, s.family_id, s.expires_at, s.revoked_at, u.email, u.status, u.email_verified_at
		FROM user_sessions s
		JOIN users u ON u.id = s.user_id
		WHERE s.refresh_token_hash = ?`, hashRefresh(refreshToken)).
		Scan(&sessionID, &userID, &familyID, &expires, &revoked, &email, &status, &verified)
	found := err == nil
	if err != nil && !errors.Is(err, sql.ErrNoRows) {
		return Tokens{}, err
	}
	switch classifyRefresh(found, revoked.Valid, expires, now) {
	case refreshMissing, refreshExpired:
		return Tokens{}, errCredentials
	case refreshReuse:
		_, _ = s.DB.ExecContext(ctx, `UPDATE user_sessions SET revoked_at = ? WHERE family_id = ? AND revoked_at IS NULL`, now, familyID)
		return Tokens{}, errCredentials
	}
	if status == "blocked" {
		return Tokens{}, errBlocked
	}
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return Tokens{}, err
	}
	defer func() { _ = tx.Rollback() }()
	res, err := tx.ExecContext(ctx, `UPDATE user_sessions SET revoked_at = ? WHERE id = ? AND revoked_at IS NULL`, now, sessionID)
	if err != nil {
		return Tokens{}, err
	}
	n, _ := res.RowsAffected()
	if n == 0 {
		_, _ = tx.ExecContext(ctx, `UPDATE user_sessions SET revoked_at = ? WHERE family_id = ? AND revoked_at IS NULL`, now, familyID)
		return Tokens{}, errCredentials
	}
	var deviceID, deviceName, platform, ua sql.NullString
	_ = tx.QueryRowContext(ctx, `SELECT device_id, device_name, platform, user_agent FROM user_sessions WHERE id = ?`, sessionID).
		Scan(&deviceID, &deviceName, &platform, &ua)
	session := SessionInput{
		DeviceID: deviceID.String, DeviceName: deviceName.String, Platform: platform.String,
		IP: ip, UserAgent: ua.String,
	}
	tokens, err := s.insertSessionFamily(ctx, tx, userID, email, verified.Valid, familyID, session, now)
	if err != nil {
		return Tokens{}, err
	}
	if err := tx.Commit(); err != nil {
		return Tokens{}, err
	}
	return tokens, nil
}

func (s *Service) Logout(ctx context.Context, userID, sessionID string) error {
	now := s.now()
	var deviceKey sql.NullString
	_ = s.DB.QueryRowContext(ctx, `SELECT device_id FROM user_sessions WHERE id = ? AND user_id = ?`, sessionID, userID).Scan(&deviceKey)
	if _, err := s.DB.ExecContext(ctx, `UPDATE user_sessions SET revoked_at = ? WHERE id = ? AND user_id = ? AND revoked_at IS NULL`, now, sessionID, userID); err != nil {
		return err
	}
	if deviceKey.Valid {
		if err := training.StampOrphanTrainingsOnDevice(ctx, s.DB, deviceKey.String, userID); err != nil {
			return err
		}
		return releaseSignedOutDevice(ctx, s.DB, deviceKey.String)
	}
	return nil
}

func (s *Service) LogoutAll(ctx context.Context, userID string) error {
	now := s.now()
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()
	if _, err := tx.ExecContext(ctx, `UPDATE user_sessions SET revoked_at = ? WHERE user_id = ? AND revoked_at IS NULL`, now, userID); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `UPDATE devices SET user_id = NULL WHERE user_id = ?`, userID); err != nil {
		return err
	}
	return tx.Commit()
}

func (s *Service) DeleteAccount(ctx context.Context, userID string) error {
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()
	var normalized string
	var deleted sql.NullTime
	err = tx.QueryRowContext(ctx, `
		SELECT email_normalized, deleted_at FROM users WHERE id = ? FOR UPDATE`, userID).
		Scan(&normalized, &deleted)
	if errors.Is(err, sql.ErrNoRows) {
		return errNotFound
	}
	if err != nil {
		return err
	}
	if deleted.Valid {
		return nil
	}
	aliases, err := accountEmails(ctx, tx, userID)
	if err != nil {
		return err
	}
	if !containsEmail(aliases, normalized) {
		aliases = append(aliases, normalized)
	}
	devices, err := accountDevices(ctx, tx, userID)
	if err != nil {
		return err
	}
	for _, deviceID := range devices {
		if err := archiveDevice(ctx, tx, deviceID, userID); err != nil {
			return err
		}
	}
	for _, query := range []string{
		`UPDATE customers SET user_id = NULL WHERE user_id = ?`,
		`UPDATE entitlements SET user_id = NULL WHERE user_id = ?`,
	} {
		if _, err := tx.ExecContext(ctx, query, userID); err != nil {
			return err
		}
	}
	for _, alias := range aliases {
		if _, err := tx.ExecContext(ctx, `DELETE FROM otp_challenges WHERE email_normalized = ?`, alias); err != nil {
			return err
		}
	}
	for _, alias := range aliases {
		if _, err := tx.ExecContext(ctx, `
			UPDATE user_emails SET email_normalized = ?
			WHERE user_id = ? AND email_normalized = ?`,
			deletedAliasKey(userID, alias), userID, alias); err != nil {
			return err
		}
	}
	now := s.now()
	if _, err := tx.ExecContext(ctx, `
		UPDATE user_sessions SET revoked_at = ?
		WHERE user_id = ? AND revoked_at IS NULL`, now, userID); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `
		UPDATE users SET deleted_at = ?, email_normalized = ? WHERE id = ?`,
		now, deletedEmailKey(userID), userID); err != nil {
		return err
	}
	return tx.Commit()
}

func deletedEmailKey(userID string) string {
	return "d#" + userID
}

func deletedAliasKey(userID, email string) string {
	sum := sha256.Sum256([]byte(userID + "\n" + email))
	return "d#" + hex.EncodeToString(sum[:16])
}

func containsEmail(list []string, email string) bool {
	for _, item := range list {
		if item == email {
			return true
		}
	}
	return false
}

func accountEmails(ctx context.Context, tx *sql.Tx, userID string) ([]string, error) {
	rows, err := tx.QueryContext(ctx, `
		SELECT email_normalized FROM user_emails WHERE user_id = ?`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []string
	for rows.Next() {
		var email string
		if err := rows.Scan(&email); err != nil {
			return nil, err
		}
		list = append(list, email)
	}
	return list, rows.Err()
}

func accountDevices(ctx context.Context, tx *sql.Tx, userID string) ([]string, error) {
	rows, err := tx.QueryContext(ctx, `SELECT id FROM devices WHERE user_id = ?`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []string
	for rows.Next() {
		var id string
		if err := rows.Scan(&id); err != nil {
			return nil, err
		}
		list = append(list, id)
	}
	return list, rows.Err()
}

// archiveDevice keeps the phone's token and installation, and moves the
// account's trainings and settings onto a device the phone cannot open.
func archiveDevice(ctx context.Context, tx *sql.Tx, liveID, userID string) error {
	archiveID := uuid.Must(uuid.NewV7()).String()
	installationID := uuid.Must(uuid.NewV7()).String()
	token := make([]byte, 32)
	if _, err := rand.Read(token); err != nil {
		return err
	}
	res, err := tx.ExecContext(ctx, `
		INSERT INTO devices (
			id, user_id, platform, environment, installation_id, token_hash,
			manufacturer, model, os_version, app_version, app_build, status, last_seen_at
		)
		SELECT ?, ?, platform, environment, ?, ?,
			manufacturer, model, os_version, app_version, app_build, status, last_seen_at
		FROM devices WHERE id = ?`,
		archiveID, userID, installationID, token, liveID)
	if err != nil {
		return err
	}
	copied, err := res.RowsAffected()
	if err != nil {
		return err
	}
	if copied == 0 {
		return nil
	}
	_, err = tx.ExecContext(ctx, `UPDATE devices SET user_id = NULL WHERE id = ?`, liveID)
	return err
}

func (s *Service) Me(ctx context.Context, userID string) (User, error) {
	var user User
	var verified sql.NullTime
	var name sql.NullString
	err := s.DB.QueryRowContext(ctx, `
		SELECT u.id, u.email, u.status, u.email_verified_at, p.full_name
		FROM users u
		LEFT JOIN user_profiles p ON p.user_id = u.id
		WHERE u.id = ?`, userID).Scan(&user.ID, &user.Email, &user.Status, &verified, &name)
	if errors.Is(err, sql.ErrNoRows) {
		return User{}, errNotFound
	}
	if err != nil {
		return User{}, err
	}
	user.EmailVerified = verified.Valid
	user.FullName = name.String
	return user, nil
}

func (s *Service) Sessions(ctx context.Context, userID, currentID string) ([]SessionView, error) {
	now := s.now()
	rows, err := s.DB.QueryContext(ctx, `
		SELECT id, COALESCE(device_name, ''), COALESCE(platform, ''), created_at, last_used_at, expires_at
		FROM user_sessions
		WHERE user_id = ? AND revoked_at IS NULL AND expires_at > ?
		ORDER BY last_used_at DESC`, userID, now)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []SessionView
	for rows.Next() {
		var item SessionView
		if err := rows.Scan(&item.ID, &item.DeviceName, &item.Platform, &item.CreatedAt, &item.LastUsedAt, &item.ExpiresAt); err != nil {
			return nil, err
		}
		item.Current = item.ID == currentID
		list = append(list, item)
	}
	if list == nil {
		list = []SessionView{}
	}
	return list, rows.Err()
}

func (s *Service) RevokeSession(ctx context.Context, userID, sessionID string) error {
	now := s.now()
	var deviceKey sql.NullString
	err := s.DB.QueryRowContext(ctx, `SELECT device_id FROM user_sessions WHERE id = ? AND user_id = ? AND revoked_at IS NULL`, sessionID, userID).Scan(&deviceKey)
	if errors.Is(err, sql.ErrNoRows) {
		return errNotFound
	}
	if err != nil {
		return err
	}
	res, err := s.DB.ExecContext(ctx, `UPDATE user_sessions SET revoked_at = ? WHERE id = ? AND user_id = ? AND revoked_at IS NULL`, now, sessionID, userID)
	if err != nil {
		return err
	}
	n, _ := res.RowsAffected()
	if n == 0 {
		return errNotFound
	}
	if deviceKey.Valid {
		if err := training.StampOrphanTrainingsOnDevice(ctx, s.DB, deviceKey.String, userID); err != nil {
			return err
		}
		return releaseSignedOutDevice(ctx, s.DB, deviceKey.String)
	}
	return nil
}

// ReleaseGuestDevice signs this phone out of the account after the app no
// longer holds a user session, for example after a reinstall. The live
// refresh token is gone, so the leftover device link must not keep the
// previous account's access force.
func (s *Service) ReleaseGuestDevice(ctx context.Context, deviceID string) error {
	if strings.TrimSpace(deviceID) == "" {
		return errNotFound
	}
	var userID sql.NullString
	var installationID string
	err := s.DB.QueryRowContext(ctx, `
		SELECT user_id, installation_id FROM devices WHERE id = ?`, deviceID).
		Scan(&userID, &installationID)
	if errors.Is(err, sql.ErrNoRows) {
		return errNotFound
	}
	if err != nil {
		return err
	}
	now := s.now()
	if _, err := s.DB.ExecContext(ctx, `
		UPDATE user_sessions
		SET revoked_at = ?
		WHERE revoked_at IS NULL
			AND (device_id = ? OR device_id = ?)`,
		now, deviceID, installationID); err != nil {
		return err
	}
	if userID.Valid && userID.String != "" {
		if err := training.StampOrphanTrainingsOnDevice(ctx, s.DB, deviceID, userID.String); err != nil {
			return err
		}
	}
	_, err = s.DB.ExecContext(ctx, `UPDATE devices SET user_id = NULL WHERE id = ?`, deviceID)
	return err
}

// releaseSignedOutDevice drops the account link once this phone has no live
// session. Onboarding stays on the account and is not kept on the phone.
func releaseSignedOutDevice(ctx context.Context, exec interface {
	ExecContext(context.Context, string, ...any) (sql.Result, error)
}, sessionDeviceID string) error {
	_, err := exec.ExecContext(ctx, `
		UPDATE devices d
		SET d.user_id = NULL
		WHERE (d.id = ? OR d.installation_id = ?)
			AND NOT EXISTS (
				SELECT 1 FROM user_sessions s
				WHERE s.revoked_at IS NULL
					AND s.expires_at > UTC_TIMESTAMP(6)
					AND s.user_id = d.user_id
					AND (s.device_id = d.id OR s.device_id = d.installation_id)
			)`, sessionDeviceID, sessionDeviceID)
	return err
}

func (s *Service) issueCode(ctx context.Context, email, purpose, ip string, appLink bool) error {
	now := s.now()
	var recent int
	if err := s.DB.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM otp_challenges
		WHERE email_normalized = ? AND created_at > ?`, email, now.Add(-time.Hour)).Scan(&recent); err != nil {
		return err
	}
	if recent >= 10 {
		return errRateLimited
	}
	if ip != "" {
		var byIP int
		if err := s.DB.QueryRowContext(ctx, `
			SELECT COUNT(*) FROM otp_challenges
			WHERE ip_address = ? AND created_at > ?`, ip, now.Add(-time.Hour)).Scan(&byIP); err != nil {
			return err
		}
		if byIP >= 20 {
			return errRateLimited
		}
	}
	var last time.Time
	err := s.DB.QueryRowContext(ctx, `
		SELECT created_at FROM otp_challenges
		WHERE email_normalized = ? AND purpose = ? AND consumed_at IS NULL
		ORDER BY created_at DESC LIMIT 1`, email, purpose).Scan(&last)
	if err == nil && now.Sub(last) < s.Cfg.OTPCooldown {
		return errRateLimited
	}
	if err != nil && !errors.Is(err, sql.ErrNoRows) {
		return err
	}
	code, err := newCode()
	if err != nil {
		return err
	}
	hash, err := HashCode(code)
	if err != nil {
		return err
	}
	_, _ = s.DB.ExecContext(ctx, `
		UPDATE otp_challenges SET consumed_at = ?
		WHERE email_normalized = ? AND purpose = ? AND consumed_at IS NULL`, now, email, purpose)
	maxAttempts := s.Cfg.OTPMaxAttempts
	if maxAttempts <= 0 {
		maxAttempts = 5
	}
	_, err = s.DB.ExecContext(ctx, `
		INSERT INTO otp_challenges (id, email_normalized, code_hash, purpose, max_attempts, expires_at, ip_address)
		VALUES (?, ?, ?, ?, ?, ?, ?)`,
		uuid.Must(uuid.NewV7()).String(), email, hash, purpose, maxAttempts, now.Add(s.Cfg.OTPTTL), nullIfEmpty(ip))
	if err != nil {
		return err
	}
	minutes := int(s.Cfg.OTPTTL.Minutes())
	msg := mail.VerificationCode(code, minutes)
	if appLink {
		msg = mail.VerificationCodeWithLink(code, minutes, strings.TrimRight(s.Cfg.PublicBaseURL, "/")+"/continue")
	}
	msg.To = email
	msg.ReplyTo = s.Cfg.ReplyTo
	return s.Mail.Send(ctx, msg)
}

func (s *Service) reviewEmail(email string) bool {
	want := strings.TrimSpace(strings.ToLower(s.Cfg.ReviewEmail))
	return want != "" && email == want && len(strings.TrimSpace(s.Cfg.ReviewCode)) == 6
}

func (s *Service) reviewLogin(email, code, purpose string) bool {
	if purpose != purposeLogin || !s.reviewEmail(email) {
		return false
	}
	want := strings.TrimSpace(s.Cfg.ReviewCode)
	if len(code) != len(want) {
		return false
	}
	return subtle.ConstantTimeCompare([]byte(code), []byte(want)) == 1
}

func (s *Service) openReviewSession(ctx context.Context, email string, session SessionInput) (Tokens, error) {
	now := s.now()
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return Tokens{}, err
	}
	defer func() { _ = tx.Rollback() }()
	userID, tokenEmail, err := s.finishCode(ctx, tx, email, purposeLogin, "", now)
	if err != nil {
		return Tokens{}, err
	}
	tokens, err := s.insertSession(ctx, tx, userID, tokenEmail, true, session, now)
	if err != nil {
		return Tokens{}, err
	}
	if err := tx.Commit(); err != nil {
		return Tokens{}, err
	}
	s.markLogin(ctx, userID, session.IP, session.UserAgent, session.Platform, session.DeviceName, now)
	return tokens, nil
}

func (s *Service) openSession(ctx context.Context, userID, email string, verified bool, session SessionInput) (Tokens, error) {
	now := s.now()
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return Tokens{}, err
	}
	defer func() { _ = tx.Rollback() }()
	tokens, err := s.insertSession(ctx, tx, userID, email, verified, session, now)
	if err != nil {
		return Tokens{}, err
	}
	if err := tx.Commit(); err != nil {
		return Tokens{}, err
	}
	s.markLogin(ctx, userID, session.IP, session.UserAgent, session.Platform, session.DeviceName, now)
	return tokens, nil
}

func (s *Service) markLogin(ctx context.Context, userID, ip, ua, platform, deviceName string, now time.Time) {
	var last sql.NullTime
	_ = s.DB.QueryRowContext(ctx, `SELECT last_login_at FROM users WHERE id = ?`, userID).Scan(&last)
	first := !last.Valid
	_, _ = s.DB.ExecContext(ctx, `UPDATE users SET last_login_at = ? WHERE id = ?`, now, userID)
	if first && s.OnLogin != nil {
		info := strings.TrimSpace(strings.Join([]string{platform, deviceName}, " "))
		_ = s.OnLogin.RecordAccountFirstLogin(ctx, userID, ip, ua, info)
	}
}

func (s *Service) insertSession(ctx context.Context, tx *sql.Tx, userID, email string, verified bool, session SessionInput, now time.Time) (Tokens, error) {
	return s.insertSessionFamily(ctx, tx, userID, email, verified, uuid.Must(uuid.NewV7()).String(), session, now)
}

func (s *Service) insertSessionFamily(ctx context.Context, tx *sql.Tx, userID, email string, verified bool, familyID string, session SessionInput, now time.Time) (Tokens, error) {
	plain, sum, err := newRefreshToken()
	if err != nil {
		return Tokens{}, err
	}
	sessionID := uuid.Must(uuid.NewV7()).String()
	_, err = tx.ExecContext(ctx, `
		INSERT INTO user_sessions (
			id, user_id, family_id, refresh_token_hash, device_id, device_name, platform,
			ip_address, user_agent, expires_at
		) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		sessionID, userID, familyID, sum,
		nullIfEmpty(session.DeviceID), nullIfEmpty(session.DeviceName), nullIfEmpty(session.Platform),
		nullIfEmpty(session.IP), nullIfEmpty(session.UserAgent), now.Add(s.Cfg.RefreshTTL))
	if err != nil {
		return Tokens{}, err
	}
	if session.DeviceID != "" {
		_, _ = tx.ExecContext(ctx, `
			UPDATE devices SET user_id = ? WHERE installation_id = ? OR id = ?`,
			userID, session.DeviceID, session.DeviceID)
	}
	access, err := signAccess(s.Cfg.JWTSecret, userID, email, sessionID, s.Cfg.AccessTTL, now)
	if err != nil {
		return Tokens{}, err
	}
	return Tokens{
		AccessToken:  access,
		RefreshToken: plain,
		ExpiresIn:    int(s.Cfg.AccessTTL.Seconds()),
		User: User{
			ID: userID, Email: email, EmailVerified: verified, Status: "active",
		},
	}, nil
}

type rower interface {
	QueryRowContext(context.Context, string, ...any) *sql.Row
}

func findUserID(ctx context.Context, q rower, email string) (string, error) {
	var id string
	err := q.QueryRowContext(ctx, `SELECT user_id FROM user_emails WHERE email_normalized = ?`, email).Scan(&id)
	return id, err
}

func bindEmail(ctx context.Context, tx *sql.Tx, userID, email string) error {
	_, err := tx.ExecContext(ctx, `
		INSERT INTO user_emails (user_id, email, email_normalized) VALUES (?, ?, ?)`,
		userID, email, email)
	return err
}

func (s *Service) finishCode(ctx context.Context, tx *sql.Tx, email, purpose, currentUserID string, now time.Time) (string, string, error) {
	if purpose == purposePurchaseLink && currentUserID != "" {
		primary, err := primaryEmail(ctx, tx, currentUserID)
		if err != nil || primary != email {
			currentUserID = ""
		}
	}
	if purpose != purposePurchaseLink || currentUserID == "" {
		userID, err := s.upsertVerifiedUser(ctx, tx, email, now)
		if err != nil {
			return "", "", err
		}
		if err := s.linkCustomer(ctx, tx, email, userID); err != nil {
			return "", "", err
		}
		primary, err := primaryEmail(ctx, tx, userID)
		return userID, primary, err
	}
	ownerID, err := findUserID(ctx, tx, email)
	if errors.Is(err, sql.ErrNoRows) {
		ownerID = ""
		err = nil
	}
	if err != nil {
		return "", "", err
	}
	var sessions int
	if ownerID != "" && ownerID != currentUserID {
		if err := tx.QueryRowContext(ctx, `SELECT COUNT(*) FROM user_sessions WHERE user_id = ?`, ownerID).Scan(&sessions); err != nil {
			return "", "", err
		}
	}
	switch claimKind(currentUserID, ownerID, sessions) {
	case claimReject:
		return "", "", errLinkConflict
	case claimAbsorb:
		if err := absorbShell(ctx, tx, currentUserID, ownerID); err != nil {
			return "", "", err
		}
	default:
		if err := bindEmail(ctx, tx, currentUserID, email); err != nil && !isDuplicate(err) {
			return "", "", err
		}
	}
	if err := s.linkCustomer(ctx, tx, email, currentUserID); err != nil {
		return "", "", err
	}
	primary, err := primaryEmail(ctx, tx, currentUserID)
	return currentUserID, primary, err
}

func absorbShell(ctx context.Context, tx *sql.Tx, currentID, shellID string) error {
	if _, err := tx.ExecContext(ctx, `UPDATE user_emails SET user_id = ? WHERE user_id = ?`, currentID, shellID); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `UPDATE customers SET user_id = ? WHERE user_id = ?`, currentID, shellID); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `UPDATE entitlements SET user_id = ? WHERE user_id = ?`, currentID, shellID); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `UPDATE audit_logs SET user_id = NULL WHERE user_id = ?`, shellID); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `DELETE FROM users WHERE id = ?`, shellID); err != nil {
		return err
	}
	return nil
}

func primaryEmail(ctx context.Context, tx *sql.Tx, userID string) (string, error) {
	var email string
	err := tx.QueryRowContext(ctx, `SELECT email FROM users WHERE id = ?`, userID).Scan(&email)
	return email, err
}

func isDuplicate(err error) bool {
	return err != nil && strings.Contains(strings.ToLower(err.Error()), "duplicate")
}

func (s *Service) upsertVerifiedUser(ctx context.Context, tx *sql.Tx, email string, now time.Time) (string, error) {
	id, err := findUserID(ctx, tx, email)
	var status string
	if err == nil {
		err = tx.QueryRowContext(ctx, `SELECT status FROM users WHERE id = ? FOR UPDATE`, id).Scan(&status)
	}
	if errors.Is(err, sql.ErrNoRows) {
		id = uuid.Must(uuid.NewV7()).String()
		_, err = tx.ExecContext(ctx, `
			INSERT INTO users (id, email, email_normalized, email_verified_at, status)
			VALUES (?, ?, ?, ?, 'active')`, id, email, email, now)
		if err != nil {
			return "", err
		}
		if err := bindEmail(ctx, tx, id, email); err != nil {
			return "", err
		}
		return id, nil
	}
	if err != nil {
		return "", err
	}
	if status == "blocked" {
		return "", errBlocked
	}
	_, err = tx.ExecContext(ctx, `UPDATE users SET email_verified_at = COALESCE(email_verified_at, ?) WHERE id = ?`, now, id)
	return id, err
}

func (s *Service) linkCustomer(ctx context.Context, tx *sql.Tx, email, userID string) error {
	var customerID string
	var linked sql.NullString
	err := tx.QueryRowContext(ctx, `SELECT id, user_id FROM customers WHERE email_normalized = ? FOR UPDATE`, email).Scan(&customerID, &linked)
	if errors.Is(err, sql.ErrNoRows) {
		return nil
	}
	if err != nil {
		return err
	}
	if linked.Valid && linked.String != userID {
		return errLinkConflict
	}
	if !linked.Valid {
		if _, err := tx.ExecContext(ctx, `UPDATE customers SET user_id = ? WHERE id = ?`, userID, customerID); err != nil {
			return err
		}
	}
	_, err = tx.ExecContext(ctx, `UPDATE entitlements SET user_id = ? WHERE customer_id = ? AND user_id IS NULL`, userID, customerID)
	return err
}

func (s *Service) Authenticate(raw string, now time.Time) (accessClaims, error) {
	if !s.enabled() {
		return accessClaims{}, errNotConfigured
	}
	return parseAccess(s.Cfg.JWTSecret, raw, now)
}

// RequireLiveSession rejects an access token whose sign-in was revoked.
// The token stays signed until it expires, so the signature check alone
// leaves the phone signed in after the console ends that session.
func (s *Service) RequireLiveSession(ctx context.Context, userID, sessionID string, now time.Time) error {
	var revoked sql.NullTime
	var expires time.Time
	err := s.DB.QueryRowContext(ctx, `
		SELECT revoked_at, expires_at FROM user_sessions
		WHERE id = ? AND user_id = ?`, sessionID, userID).Scan(&revoked, &expires)
	found := err == nil
	if err != nil && !errors.Is(err, sql.ErrNoRows) {
		return err
	}
	if classifyRefresh(found, revoked.Valid, expires, now) != refreshOK {
		return errCredentials
	}
	return nil
}

func normalizePurpose(purpose string) string {
	switch strings.TrimSpace(purpose) {
	case purposeLogin:
		return purposeLogin
	default:
		return purposePurchaseLink
	}
}

func newCode() (string, error) {
	n, err := rand.Int(rand.Reader, big.NewInt(1000000))
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%06d", n.Int64()), nil
}

func nullIfEmpty(value string) any {
	if strings.TrimSpace(value) == "" {
		return nil
	}
	return value
}

// PrimaryEmail returns the account e-mail used for entitlements and mail.
func (s *Service) PrimaryEmail(ctx context.Context, userID string) (string, error) {
	var email string
	err := s.DB.QueryRowContext(ctx, `
		SELECT email_normalized FROM user_emails WHERE user_id = ? ORDER BY email_normalized LIMIT 1`,
		userID).Scan(&email)
	if errors.Is(err, sql.ErrNoRows) {
		return "", errors.New("account email not found")
	}
	return email, err
}
