package iap

import (
	"context"
	"database/sql"
	"errors"
	"strings"
	"sync"
	"time"

	"github.com/go-sql-driver/mysql"
	"github.com/google/uuid"
)

// SQLLedger persists Apple purchases in MySQL.
type SQLLedger struct {
	DB    *sql.DB
	Email func(ctx context.Context, userID string) (string, error)
	locks sync.Map
}

func (s *SQLLedger) LockOriginal(originalTransactionID string) func() {
	value, _ := s.locks.LoadOrStore(originalTransactionID, &sync.Mutex{})
	mu := value.(*sync.Mutex)
	mu.Lock()
	return mu.Unlock
}

func (s *SQLLedger) ProductByCatalogID(ctx context.Context, catalogID string) (AppleProduct, error) {
	return s.scanProduct(ctx, `
		SELECT id, product_kind, COALESCE(apple_product_id, ''), includes_premium
		FROM products WHERE id = ? AND is_active = 1`, catalogID)
}

func (s *SQLLedger) ProductByAppleID(ctx context.Context, appleProductID string) (AppleProduct, error) {
	return s.scanProduct(ctx, `
		SELECT id, product_kind, COALESCE(apple_product_id, ''), includes_premium
		FROM products WHERE apple_product_id = ? AND is_active = 1`, appleProductID)
}

func (s *SQLLedger) scanProduct(ctx context.Context, query, arg string) (AppleProduct, error) {
	var product AppleProduct
	var includes int
	err := s.DB.QueryRowContext(ctx, query, arg).Scan(
		&product.CatalogID, &product.Kind, &product.AppleProductID, &includes,
	)
	if errors.Is(err, sql.ErrNoRows) {
		return AppleProduct{}, errProductNotFound
	}
	product.IncludesPremium = includes != 0
	if product.AppleProductID == "" {
		return AppleProduct{}, errors.New("product not sold on app store")
	}
	return product, err
}

func (s *SQLLedger) UserIDByAccountToken(ctx context.Context, token string) (string, error) {
	token = strings.TrimSpace(token)
	if token == "" {
		return "", nil
	}
	var id string
	err := s.DB.QueryRowContext(ctx, `SELECT id FROM users WHERE id = ? AND status = 'active'`, token).Scan(&id)
	if errors.Is(err, sql.ErrNoRows) {
		return "", nil
	}
	return id, err
}

func (s *SQLLedger) EmailByUserID(ctx context.Context, userID string) (string, error) {
	if s.Email == nil {
		return "", errAccountEmailNotFound
	}
	return s.Email(ctx, userID)
}

func (s *SQLLedger) OwnerByOriginal(ctx context.Context, originalTransactionID string) (string, error) {
	var userID sql.NullString
	err := s.DB.QueryRowContext(ctx, `
		SELECT user_id FROM apple_subscriptions WHERE original_transaction_id = ?`, originalTransactionID).Scan(&userID)
	if err == nil && userID.Valid && userID.String != "" {
		return userID.String, nil
	}
	if err != nil && !errors.Is(err, sql.ErrNoRows) {
		return "", err
	}
	err = s.DB.QueryRowContext(ctx, `
		SELECT user_id FROM apple_transactions
		WHERE original_transaction_id = ? AND user_id IS NOT NULL
		ORDER BY signed_at DESC LIMIT 1`, originalTransactionID).Scan(&userID)
	if errors.Is(err, sql.ErrNoRows) {
		return "", nil
	}
	if err != nil {
		return "", err
	}
	if userID.Valid {
		return userID.String, nil
	}
	return "", nil
}

func (s *SQLLedger) BeginNotification(ctx context.Context, uuid, nType, subtype, original, env string, signedAt *time.Time) (bool, error) {
	var status string
	err := s.DB.QueryRowContext(ctx, `
		SELECT processing_status FROM apple_notifications WHERE notification_uuid = ?`, uuid).Scan(&status)
	if err == nil {
		return status == "processed" || status == "ignored", nil
	}
	if !errors.Is(err, sql.ErrNoRows) {
		return false, err
	}
	_, err = s.DB.ExecContext(ctx, `
		INSERT INTO apple_notifications (
			notification_uuid, notification_type, subtype, original_transaction_id,
			environment, signed_at, processing_status
		) VALUES (?, ?, ?, ?, ?, ?, 'pending')`,
		uuid, nType, nullIfEmpty(subtype), nullIfEmpty(original), nullIfEmpty(env), signedAt)
	if isDuplicateKey(err) {
		return s.BeginNotification(ctx, uuid, nType, subtype, original, env, signedAt)
	}
	return false, err
}

func (s *SQLLedger) FinishNotification(ctx context.Context, uuid, status string) error {
	_, err := s.DB.ExecContext(ctx, `
		UPDATE apple_notifications
		SET processing_status = ?, processed_at = CURRENT_TIMESTAMP(6)
		WHERE notification_uuid = ?`, status, uuid)
	return err
}

func (s *SQLLedger) SaveTransaction(ctx context.Context, tx RecordedAppleTx) error {
	_, err := s.DB.ExecContext(ctx, `
		INSERT INTO apple_transactions (
			id, user_id, transaction_id, original_transaction_id, catalog_product_id,
			apple_product_id, product_type, environment, bundle_id, app_account_token,
			purchase_at, expires_at, revoked_at, signed_at, status
		) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
		ON DUPLICATE KEY UPDATE
			user_id = COALESCE(VALUES(user_id), user_id),
			expires_at = VALUES(expires_at),
			revoked_at = VALUES(revoked_at),
			signed_at = VALUES(signed_at),
			status = VALUES(status)`,
		uuid.Must(uuid.NewV7()).String(), nullIfEmpty(tx.UserID), tx.TransactionID, tx.OriginalTransactionID,
		nullIfEmpty(tx.CatalogProductID), tx.AppleProductID, tx.ProductType, tx.Environment, tx.BundleID,
		nullIfEmpty(tx.AppAccountToken), tx.PurchaseAt, tx.ExpiresAt, tx.RevokedAt, tx.SignedAt, tx.Status)
	return err
}

func (s *SQLLedger) LoadSubscription(ctx context.Context, originalTransactionID string) (RecordedAppleSub, bool, error) {
	var sub RecordedAppleSub
	var userID, catalogID sql.NullString
	var expires sql.NullTime
	var autoRenew int
	err := s.DB.QueryRowContext(ctx, `
		SELECT original_transaction_id, user_id, catalog_product_id, apple_product_id, environment,
			status, auto_renew, started_at, expires_at, last_signed_at, last_transaction_id
		FROM apple_subscriptions WHERE original_transaction_id = ?`, originalTransactionID).Scan(
		&sub.OriginalTransactionID, &userID, &catalogID, &sub.AppleProductID, &sub.Environment,
		&sub.Status, &autoRenew, &sub.StartedAt, &expires, &sub.LastSignedAt, &sub.LastTransactionID,
	)
	if errors.Is(err, sql.ErrNoRows) {
		return RecordedAppleSub{}, false, nil
	}
	if err != nil {
		return RecordedAppleSub{}, false, err
	}
	sub.UserID = userID.String
	sub.CatalogProductID = catalogID.String
	sub.AutoRenew = autoRenew != 0
	if expires.Valid {
		value := expires.Time
		sub.ExpiresAt = &value
	}
	return sub, true, nil
}

func (s *SQLLedger) SaveSubscription(ctx context.Context, sub RecordedAppleSub) error {
	auto := 0
	if sub.AutoRenew {
		auto = 1
	}
	_, err := s.DB.ExecContext(ctx, `
		INSERT INTO apple_subscriptions (
			original_transaction_id, user_id, catalog_product_id, apple_product_id, environment,
			status, auto_renew, started_at, expires_at, last_signed_at, last_transaction_id
		) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
		ON DUPLICATE KEY UPDATE
			user_id = COALESCE(VALUES(user_id), user_id),
			catalog_product_id = VALUES(catalog_product_id),
			apple_product_id = VALUES(apple_product_id),
			environment = VALUES(environment),
			status = VALUES(status),
			auto_renew = VALUES(auto_renew),
			expires_at = VALUES(expires_at),
			last_signed_at = VALUES(last_signed_at),
			last_transaction_id = VALUES(last_transaction_id)`,
		sub.OriginalTransactionID, nullIfEmpty(sub.UserID), nullIfEmpty(sub.CatalogProductID),
		sub.AppleProductID, sub.Environment, sub.Status, auto, sub.StartedAt, sub.ExpiresAt,
		sub.LastSignedAt, sub.LastTransactionID)
	return err
}

func nullIfEmpty(value string) any {
	if strings.TrimSpace(value) == "" {
		return nil
	}
	return value
}

func isDuplicateKey(err error) bool {
	var mysqlErr *mysql.MySQLError
	return errors.As(err, &mysqlErr) && mysqlErr.Number == 1062
}
