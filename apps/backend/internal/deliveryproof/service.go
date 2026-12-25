package deliveryproof

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/go-sql-driver/mysql"
	"github.com/google/uuid"
)

const (
	EventOrderCreated              = "ORDER_CREATED"
	EventPaymentConfirmed          = "PAYMENT_CONFIRMED"
	EventEntitlementGranted        = "ENTITLEMENT_GRANTED"
	EventConfirmationEmailSent     = "CONFIRMATION_EMAIL_SENT"
	EventConfirmationEmailDelivered = "CONFIRMATION_EMAIL_DELIVERED"
	EventAccountFirstLogin         = "ACCOUNT_FIRST_LOGIN"
	EventPlanAccessedInApp         = "PLAN_ACCESSED_IN_APP"
	EventPlanOpenedOnWeb           = "PLAN_OPENED_ON_WEB"
	EventRefundOrRevocation        = "REFUND_OR_REVOCATION"
)

const retentionYears = 10

type Service struct {
	DB  *sql.DB
	Now func() time.Time
}

func (s *Service) now() time.Time {
	if s.Now != nil {
		return s.Now().UTC()
	}
	return time.Now().UTC()
}

type OrderSnapshot struct {
	OrderID                  string
	OrderNumber              string
	UserID                   string
	BuyerFirstName           string
	BuyerLastName            string
	BuyerEmail               string
	ProductCode              string
	ProductName              string
	AmountMinor              int
	Currency                 string
	CheckoutIP               string
	CheckoutUserAgent        string
	TermsAccepted            bool
	TermsVersion             string
	DigitalContentConsent    bool
	DigitalContentConsentText string
}

// RecordOrder creates the proof row and ORDER_CREATED (idempotent per order).
func (s *Service) RecordOrder(ctx context.Context, in OrderSnapshot) error {
	if s == nil || s.DB == nil {
		return nil
	}
	now := s.now()
	if in.OrderNumber == "" {
		in.OrderNumber = in.OrderID
	}
	if strings.TrimSpace(in.TermsVersion) == "" {
		in.TermsVersion = DefaultTermsVersion
	}
	if strings.TrimSpace(in.DigitalContentConsentText) == "" {
		in.DigitalContentConsentText = DefaultDigitalContentConsentText
	}
	proofID := uuid.Must(uuid.NewV7()).String()
	var userID any
	if strings.TrimSpace(in.UserID) != "" {
		userID = in.UserID
	}
	_, err := s.DB.ExecContext(ctx, `
		INSERT INTO delivery_proofs (
			id, order_id, order_number, user_id,
			buyer_first_name, buyer_last_name, buyer_email,
			product_code, product_name, amount_minor, currency,
			ordered_at, checkout_ip, checkout_user_agent,
			terms_accepted, terms_version, digital_content_consent,
			digital_content_consent_text, consent_accepted_at
		) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		proofID, in.OrderID, in.OrderNumber, userID,
		nullableTrim(in.BuyerFirstName), nullableTrim(in.BuyerLastName), in.BuyerEmail,
		in.ProductCode, in.ProductName, in.AmountMinor, in.Currency,
		now, nullableTrim(in.CheckoutIP), clipUA(in.CheckoutUserAgent),
		boolInt(in.TermsAccepted), in.TermsVersion, boolInt(in.DigitalContentConsent),
		in.DigitalContentConsentText, now)
	if err != nil {
		if isDuplicate(err) {
			return s.appendEventByOrder(ctx, in.OrderID, EventOrderCreated, "order_created", now, in.CheckoutIP, in.CheckoutUserAgent, "", map[string]any{
				"order_id": in.OrderID,
			})
		}
		return err
	}
	return s.appendEvent(ctx, proofID, EventOrderCreated, "order_created", now, in.CheckoutIP, in.CheckoutUserAgent, "", map[string]any{
		"order_id": in.OrderID,
	})
}

type PaymentConfirmed struct {
	OrderID         string
	GoPayPaymentID  string
	PaidAt          time.Time
	PaymentMethod   string
	GoPayState      string
}

func (s *Service) RecordPaymentConfirmed(ctx context.Context, in PaymentConfirmed) error {
	if s == nil || s.DB == nil || in.OrderID == "" {
		return nil
	}
	paid := in.PaidAt.UTC()
	if paid.IsZero() {
		paid = s.now()
	}
	retain := paid.AddDate(retentionYears, 0, 0)
	proofID, err := s.proofIDByOrder(ctx, in.OrderID)
	if err != nil {
		return err
	}
	_, err = s.DB.ExecContext(ctx, `
		UPDATE delivery_proofs SET
			gopay_payment_id = ?,
			paid_at = ?,
			retain_until = ?,
			payment_method = ?,
			gopay_state = ?
		WHERE id = ? AND paid_at IS NULL`,
		in.GoPayPaymentID, paid, retain, nullableTrim(in.PaymentMethod), nullableTrim(in.GoPayState), proofID)
	if err != nil {
		return err
	}
	key := "payment:" + in.GoPayPaymentID
	return s.appendEvent(ctx, proofID, EventPaymentConfirmed, key, paid, "", "", "", map[string]any{
		"gopay_payment_id": in.GoPayPaymentID,
		"payment_method":   in.PaymentMethod,
		"gopay_state":      in.GoPayState,
		"paid_at":          paid.Format(time.RFC3339Nano),
		"retain_until":     retain.Format(time.RFC3339Nano),
	})
}

func (s *Service) RecordEntitlementsGranted(ctx context.Context, orderID string, entitlementIDs []string, unlockedPlans []string) error {
	if s == nil || s.DB == nil || orderID == "" {
		return nil
	}
	proofID, err := s.proofIDByOrder(ctx, orderID)
	if err != nil {
		return err
	}
	now := s.now()
	if err := s.linkUserFromOrder(ctx, proofID, orderID); err != nil {
		return err
	}
	key := "entitlements:" + strings.Join(entitlementIDs, ",")
	if key == "entitlements:" {
		key = "entitlements:order"
	}
	return s.appendEvent(ctx, proofID, EventEntitlementGranted, key, now, "", "", "", map[string]any{
		"entitlement_ids":  entitlementIDs,
		"unlocked_plans":   unlockedPlans,
	})
}

func (s *Service) RecordConfirmationEmailSent(ctx context.Context, orderID, recipient, providerMessageID string) error {
	if s == nil || s.DB == nil || orderID == "" {
		return nil
	}
	proofID, err := s.proofIDByOrder(ctx, orderID)
	if err != nil {
		return err
	}
	key := "email_sent"
	if providerMessageID != "" {
		key = "email_sent:" + providerMessageID
	}
	return s.appendEvent(ctx, proofID, EventConfirmationEmailSent, key, s.now(), "", "", "", map[string]any{
		"recipient_email":       recipient,
		"provider_message_id": providerMessageID,
	})
}

func (s *Service) RecordConfirmationEmailDelivered(ctx context.Context, providerMessageID string) error {
	if s == nil || s.DB == nil || providerMessageID == "" {
		return nil
	}
	proofID, err := s.proofIDByProviderMessage(ctx, providerMessageID)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil
		}
		return err
	}
	return s.appendEvent(ctx, proofID, EventConfirmationEmailDelivered, "email_delivered:"+providerMessageID, s.now(), "", "", "", map[string]any{
		"provider_message_id": providerMessageID,
	})
}

func (s *Service) RecordAccountFirstLogin(ctx context.Context, userID, ip, userAgent, deviceInfo string) error {
	if s == nil || s.DB == nil || userID == "" {
		return nil
	}
	rows, err := s.DB.QueryContext(ctx, `
		SELECT id FROM delivery_proofs
		WHERE user_id = ? OR buyer_email IN (
			SELECT email_normalized FROM user_emails WHERE user_id = ?
		)`, userID, userID)
	if err != nil {
		return err
	}
	defer rows.Close()
	now := s.now()
	for rows.Next() {
		var proofID string
		if err := rows.Scan(&proofID); err != nil {
			return err
		}
		_, _ = s.DB.ExecContext(ctx, `UPDATE delivery_proofs SET user_id = ? WHERE id = ? AND user_id IS NULL`, userID, proofID)
		if err := s.appendEvent(ctx, proofID, EventAccountFirstLogin, "first_login", now, ip, userAgent, deviceInfo, map[string]any{
			"user_id": userID,
		}); err != nil && !isDuplicate(err) {
			return err
		}
	}
	return rows.Err()
}

func (s *Service) RecordPlanAccessed(ctx context.Context, userID, productCode, ip, userAgent, deviceInfo string) error {
	if s == nil || s.DB == nil || userID == "" || productCode == "" {
		return nil
	}
	rows, err := s.DB.QueryContext(ctx, `
		SELECT id FROM delivery_proofs
		WHERE user_id = ? OR buyer_email IN (
			SELECT email_normalized FROM user_emails WHERE user_id = ?
		)`, userID, userID)
	if err != nil {
		return err
	}
	defer rows.Close()
	now := s.now()
	dayKey := now.Format("2006-01-02")
	for rows.Next() {
		var proofID string
		if err := rows.Scan(&proofID); err != nil {
			return err
		}
		if blocked, err := s.planAccessThrottled(ctx, proofID, productCode, now); err != nil {
			return err
		} else if blocked {
			continue
		}
		key := fmt.Sprintf("plan_access:%s:%s", productCode, dayKey)
		if err := s.appendEvent(ctx, proofID, EventPlanAccessedInApp, key, now, ip, userAgent, deviceInfo, map[string]any{
			"product_code": productCode,
			"user_id":      userID,
		}); err != nil && !isDuplicate(err) {
			return err
		}
	}
	return rows.Err()
}

// RecordPlanOpenedOnWeb keeps one event a day for the personal web link.
func (s *Service) RecordPlanOpenedOnWeb(ctx context.Context, orderID, productCode, ip, userAgent string) error {
	if s == nil || s.DB == nil || orderID == "" {
		return nil
	}
	proofID, err := s.proofIDByOrder(ctx, orderID)
	if err != nil {
		return err
	}
	now := s.now()
	key := fmt.Sprintf("plan_web:%s:%s", productCode, now.Format("2006-01-02"))
	err = s.appendEvent(ctx, proofID, EventPlanOpenedOnWeb, key, now, ip, userAgent, strings.TrimSpace(userAgent), map[string]any{
		"product_code": productCode,
	})
	if isDuplicate(err) {
		return nil
	}
	return err
}

func (s *Service) RecordRefundOrRevocation(ctx context.Context, orderID, reason string, amountMinor int, currency string) error {
	if s == nil || s.DB == nil || orderID == "" {
		return nil
	}
	proofID, err := s.proofIDByOrder(ctx, orderID)
	if err != nil {
		return err
	}
	now := s.now()
	key := "refund:" + now.Format(time.RFC3339Nano)
	return s.appendEvent(ctx, proofID, EventRefundOrRevocation, key, now, "", "", "", map[string]any{
		"reason":       reason,
		"amount_minor": amountMinor,
		"currency":     currency,
	})
}

func (s *Service) planAccessThrottled(ctx context.Context, proofID, productCode string, now time.Time) (bool, error) {
	var count int
	since := now.Add(-24 * time.Hour)
	err := s.DB.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM delivery_proof_events
		WHERE delivery_proof_id = ?
		  AND event_type = ?
		  AND occurred_at > ?
		  AND JSON_UNQUOTE(JSON_EXTRACT(metadata, '$.product_code')) = ?`,
		proofID, EventPlanAccessedInApp, since, productCode).Scan(&count)
	if err != nil {
		return false, err
	}
	return count > 0, nil
}

func (s *Service) linkUserFromOrder(ctx context.Context, proofID, orderID string) error {
	var userID sql.NullString
	err := s.DB.QueryRowContext(ctx, `
		SELECT c.user_id FROM orders o
		JOIN customers c ON c.id = o.customer_id
		WHERE o.id = ?`, orderID).Scan(&userID)
	if err != nil || !userID.Valid || userID.String == "" {
		return err
	}
	_, err = s.DB.ExecContext(ctx, `UPDATE delivery_proofs SET user_id = ? WHERE id = ? AND user_id IS NULL`, userID.String, proofID)
	return err
}

func (s *Service) proofIDByOrder(ctx context.Context, orderID string) (string, error) {
	var id string
	err := s.DB.QueryRowContext(ctx, `SELECT id FROM delivery_proofs WHERE order_id = ?`, orderID).Scan(&id)
	return id, err
}

func (s *Service) proofIDByProviderMessage(ctx context.Context, providerMessageID string) (string, error) {
	var id string
	err := s.DB.QueryRowContext(ctx, `
		SELECT delivery_proof_id FROM delivery_proof_events
		WHERE event_type = ? AND JSON_UNQUOTE(JSON_EXTRACT(metadata, '$.provider_message_id')) = ?
		LIMIT 1`, EventConfirmationEmailSent, providerMessageID).Scan(&id)
	return id, err
}

func (s *Service) appendEventByOrder(ctx context.Context, orderID, eventType, idemKey string, at time.Time, ip, ua, device string, meta map[string]any) error {
	proofID, err := s.proofIDByOrder(ctx, orderID)
	if err != nil {
		return err
	}
	return s.appendEvent(ctx, proofID, eventType, idemKey, at, ip, ua, device, meta)
}

func (s *Service) appendEvent(ctx context.Context, proofID, eventType, idemKey string, at time.Time, ip, ua, device string, meta map[string]any) error {
	raw, err := marshalMeta(meta)
	if err != nil {
		return err
	}
	_, err = s.DB.ExecContext(ctx, `
		INSERT INTO delivery_proof_events (
			id, delivery_proof_id, event_type, occurred_at,
			ip_address, user_agent, device_info, metadata, idempotency_key
		) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		uuid.Must(uuid.NewV7()).String(), proofID, eventType, at.UTC(),
		nullableTrim(ip), clipUA(ua), nullableTrim(device), raw, idemKey)
	if isDuplicate(err) {
		return nil
	}
	return err
}

func isDuplicate(err error) bool {
	if err == nil {
		return false
	}
	var mysqlErr *mysql.MySQLError
	return errors.As(err, &mysqlErr) && mysqlErr.Number == 1062
}

func boolInt(v bool) int {
	if v {
		return 1
	}
	return 0
}

func nullableTrim(v string) any {
	v = strings.TrimSpace(v)
	if v == "" {
		return nil
	}
	return v
}

func clipUA(v string) any {
	v = strings.TrimSpace(v)
	if v == "" {
		return nil
	}
	if len(v) > 512 {
		v = v[:512]
	}
	return v
}