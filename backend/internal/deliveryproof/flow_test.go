package deliveryproof

import (
	"context"
	"database/sql"
	"os"
	"strings"
	"testing"
	"time"

	_ "github.com/go-sql-driver/mysql"
	"github.com/google/uuid"
)

func TestFullDeliveryProofFlow(t *testing.T) {
	dsn := os.Getenv("DELIVERY_PROOF_TEST_DSN")
	if dsn == "" {
		t.Skip("DELIVERY_PROOF_TEST_DSN is not set")
	}
	if strings.Contains(dsn, "/fch?") || strings.HasSuffix(dsn, "/fch") {
		t.Fatal("DELIVERY_PROOF_TEST_DSN must not point at the fch database")
	}
	db, err := sql.Open("mysql", dsn)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = db.Close() })
	ctx := context.Background()
	if err := db.PingContext(ctx); err != nil {
		t.Fatal(err)
	}
	if err := ensureProofFixture(ctx, db); err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = dropProofFixture(context.Background(), db) })

	now := time.Date(2026, 6, 1, 12, 0, 0, 0, time.UTC)
	svc := &Service{DB: db, Now: func() time.Time { return now }}

	orderID := uuid.Must(uuid.NewV7()).String()
	userID := uuid.Must(uuid.NewV7()).String()
	productID := uuid.Must(uuid.NewV7()).String()
	customerID := uuid.Must(uuid.NewV7()).String()
	const email = "proof-flow@example.com"

	if _, err := db.ExecContext(ctx, `INSERT INTO users (id, email, email_normalized, status) VALUES (?, ?, ?, 'active')`, userID, email, email); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `INSERT INTO user_emails (user_id, email, email_normalized) VALUES (?, ?, ?)`, userID, email, email); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `INSERT INTO customers (id, email, email_normalized, user_id) VALUES (?, ?, ?, ?)`, customerID, email, email, userID); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `INSERT INTO products (id, name, price_minor, currency, is_active) VALUES (?, 'Test Plan', 2900, 'EUR', 1)`, productID); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `
		INSERT INTO orders (id, customer_id, product_id, email, amount_minor, currency, payment_status, digital_content_consent, digital_content_consent_at)
		VALUES (?, ?, ?, ?, 2900, 'EUR', 'pending', 1, ?)`, orderID, customerID, productID, email, now); err != nil {
		t.Fatal(err)
	}

	if err := svc.RecordOrder(ctx, OrderSnapshot{
		OrderID: orderID, UserID: userID, BuyerEmail: email, ProductCode: productID, ProductName: "Test Plan",
		AmountMinor: 2900, Currency: "EUR", TermsAccepted: true, DigitalContentConsent: true,
	}); err != nil {
		t.Fatal(err)
	}
	if err := svc.RecordPaymentConfirmed(ctx, PaymentConfirmed{
		OrderID: orderID, GoPayPaymentID: "999001", PaidAt: now, PaymentMethod: "PAYMENT_CARD", GoPayState: "PAID",
	}); err != nil {
		t.Fatal(err)
	}
	if err := svc.RecordEntitlementsGranted(ctx, orderID, []string{"ent-1"}, []string{"Test Plan"}); err != nil {
		t.Fatal(err)
	}
	if err := svc.RecordConfirmationEmailSent(ctx, orderID, email, "re_flow"); err != nil {
		t.Fatal(err)
	}
	if err := svc.RecordPlanAccessed(ctx, userID, productID, "1.2.3.4", "VorkautTest", "ios"); err != nil {
		t.Fatal(err)
	}
	bundle, err := svc.ExportJSON(ctx, mustProofID(t, db, orderID))
	if err != nil {
		t.Fatal(err)
	}
	if bundle.Proof.PaidAt == nil || bundle.Proof.RetainUntil == nil {
		t.Fatal("paid and retain_until expected")
	}
	if len(bundle.Events) < 4 {
		t.Fatalf("expected events, got %d", len(bundle.Events))
	}

	if _, err := db.ExecContext(ctx, `UPDATE users SET deleted_at = ?, email_normalized = CONCAT('deleted-', id) WHERE id = ?`, now, userID); err != nil {
		t.Fatal(err)
	}
	if _, err := db.ExecContext(ctx, `UPDATE entitlements SET user_id = NULL WHERE 1=0`); err != nil {
		t.Fatal(err)
	}
	var proofUser sql.NullString
	if err := db.QueryRowContext(ctx, `SELECT user_id FROM delivery_proofs WHERE order_id = ?`, orderID).Scan(&proofUser); err != nil {
		t.Fatal(err)
	}
	if !proofUser.Valid || proofUser.String != userID {
		t.Fatalf("proof must keep user_id snapshot, got %#v", proofUser)
	}
	var eventCount int
	if err := db.QueryRowContext(ctx, `SELECT COUNT(*) FROM delivery_proof_events e JOIN delivery_proofs p ON p.id = e.delivery_proof_id WHERE p.order_id = ?`, orderID).Scan(&eventCount); err != nil {
		t.Fatal(err)
	}
	if eventCount < 4 {
		t.Fatal("events must survive account tombstone")
	}
}

func mustProofID(t *testing.T, db *sql.DB, orderID string) string {
	t.Helper()
	var id string
	if err := db.QueryRow(`SELECT id FROM delivery_proofs WHERE order_id = ?`, orderID).Scan(&id); err != nil {
		t.Fatal(err)
	}
	return id
}

func ensureProofFixture(ctx context.Context, db *sql.DB) error {
	stmts := []string{
		`CREATE TABLE IF NOT EXISTS users (
			id CHAR(36) NOT NULL PRIMARY KEY,
			email VARCHAR(255) NOT NULL,
			email_normalized VARCHAR(255) NOT NULL,
			status VARCHAR(16) NOT NULL DEFAULT 'active',
			deleted_at DATETIME(6) NULL
		)`,
		`CREATE TABLE IF NOT EXISTS user_emails (
			user_id CHAR(36) NOT NULL,
			email VARCHAR(255) NOT NULL,
			email_normalized VARCHAR(255) NOT NULL,
			PRIMARY KEY (user_id, email_normalized)
		)`,
		`CREATE TABLE IF NOT EXISTS customers (
			id CHAR(36) NOT NULL PRIMARY KEY,
			email VARCHAR(255) NOT NULL,
			email_normalized VARCHAR(255) NOT NULL,
			user_id CHAR(36) NULL
		)`,
		`CREATE TABLE IF NOT EXISTS products (
			id CHAR(36) NOT NULL PRIMARY KEY,
			name VARCHAR(200) NOT NULL,
			price_minor INT UNSIGNED NOT NULL,
			currency CHAR(3) NOT NULL,
			is_active TINYINT(1) NOT NULL DEFAULT 1
		)`,
		`CREATE TABLE IF NOT EXISTS orders (
			id CHAR(36) NOT NULL PRIMARY KEY,
			customer_id CHAR(36) NOT NULL,
			product_id CHAR(36) NOT NULL,
			email VARCHAR(255) NOT NULL,
			amount_minor INT UNSIGNED NOT NULL,
			currency CHAR(3) NOT NULL,
			payment_status VARCHAR(32) NOT NULL,
			digital_content_consent TINYINT(1) NULL,
			digital_content_consent_at DATETIME(6) NULL
		)`,
		`CREATE TABLE IF NOT EXISTS delivery_proofs (
			id CHAR(36) NOT NULL PRIMARY KEY,
			order_id CHAR(36) NOT NULL UNIQUE,
			order_number VARCHAR(64) NOT NULL,
			gopay_payment_id VARCHAR(64) NULL UNIQUE,
			user_id CHAR(36) NULL,
			buyer_first_name VARCHAR(100) NULL,
			buyer_last_name VARCHAR(100) NULL,
			buyer_email VARCHAR(255) NOT NULL,
			product_code VARCHAR(64) NOT NULL,
			product_name VARCHAR(200) NOT NULL,
			amount_minor INT UNSIGNED NOT NULL,
			currency CHAR(3) NOT NULL,
			ordered_at DATETIME(6) NOT NULL,
			checkout_ip VARCHAR(45) NULL,
			checkout_user_agent VARCHAR(512) NULL,
			terms_accepted TINYINT(1) NOT NULL,
			terms_version VARCHAR(32) NULL,
			digital_content_consent TINYINT(1) NOT NULL,
			digital_content_consent_text TEXT NOT NULL,
			consent_accepted_at DATETIME(6) NOT NULL,
			paid_at DATETIME(6) NULL,
			payment_method VARCHAR(32) NULL,
			gopay_state VARCHAR(32) NULL,
			retain_until DATETIME(6) NULL
		)`,
		`CREATE TABLE IF NOT EXISTS delivery_proof_events (
			id CHAR(36) NOT NULL PRIMARY KEY,
			delivery_proof_id CHAR(36) NOT NULL,
			event_type VARCHAR(64) NOT NULL,
			occurred_at DATETIME(6) NOT NULL,
			ip_address VARCHAR(45) NULL,
			user_agent VARCHAR(512) NULL,
			device_info VARCHAR(255) NULL,
			metadata JSON NULL,
			idempotency_key VARCHAR(128) NOT NULL,
			UNIQUE KEY (delivery_proof_id, idempotency_key)
		)`,
	}
	for _, stmt := range stmts {
		if _, err := db.ExecContext(ctx, stmt); err != nil {
			return err
		}
	}
	return nil
}

func dropProofFixture(ctx context.Context, db *sql.DB) error {
	for _, table := range []string{"delivery_proof_events", "delivery_proofs", "orders", "products", "customers", "user_emails", "users"} {
		_, _ = db.ExecContext(ctx, "DELETE FROM "+table)
	}
	return nil
}