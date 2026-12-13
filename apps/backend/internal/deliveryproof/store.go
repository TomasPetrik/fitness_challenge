package deliveryproof

import (
	"context"
	"database/sql"
	"encoding/json"
	"fmt"
	"strings"
	"time"
)

type Proof struct {
	ID                        string
	OrderID                   string
	OrderNumber               string
	GoPayPaymentID            string
	UserID                    string
	BuyerFirstName            string
	BuyerLastName             string
	BuyerEmail                string
	ProductCode               string
	ProductName               string
	AmountMinor               int
	Currency                  string
	OrderedAt                 time.Time
	CheckoutIP                string
	CheckoutUserAgent         string
	TermsAccepted             bool
	TermsVersion              string
	DigitalContentConsent     bool
	DigitalContentConsentText string
	ConsentAcceptedAt         time.Time
	PaidAt                    *time.Time
	PaymentMethod             string
	GoPayState                string
	RetainUntil               *time.Time
}

type Event struct {
	ID           string
	EventType    string
	OccurredAt   time.Time
	IPAddress    string
	UserAgent    string
	DeviceInfo   string
	Metadata     json.RawMessage
	MetadataMap  map[string]any
}

type ListFilter struct {
	Query     string
	DateFrom  *time.Time
	DateUntil *time.Time
	Limit     int
}

func (s *Service) List(ctx context.Context, f ListFilter) ([]Proof, error) {
	if f.Limit <= 0 || f.Limit > 200 {
		f.Limit = 100
	}
	q := strings.TrimSpace(f.Query)
	args := []any{}
	where := "WHERE 1=1"
	if q != "" {
		like := "%" + q + "%"
		where += " AND (order_number LIKE ? OR gopay_payment_id LIKE ? OR buyer_email LIKE ?)"
		args = append(args, like, like, like)
	}
	if f.DateFrom != nil {
		where += " AND ordered_at >= ?"
		args = append(args, f.DateFrom.UTC())
	}
	if f.DateUntil != nil {
		where += " AND ordered_at < ?"
		args = append(args, f.DateUntil.UTC())
	}
	args = append(args, f.Limit)
	rows, err := s.DB.QueryContext(ctx, `
		SELECT id, order_id, order_number, COALESCE(gopay_payment_id, ''),
			COALESCE(user_id, ''), COALESCE(buyer_first_name, ''), COALESCE(buyer_last_name, ''),
			buyer_email, product_code, product_name, amount_minor, currency, ordered_at
		FROM delivery_proofs `+where+`
		ORDER BY ordered_at DESC
		LIMIT ?`, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []Proof
	for rows.Next() {
		var p Proof
		if err := rows.Scan(&p.ID, &p.OrderID, &p.OrderNumber, &p.GoPayPaymentID, &p.UserID,
			&p.BuyerFirstName, &p.BuyerLastName, &p.BuyerEmail, &p.ProductCode, &p.ProductName,
			&p.AmountMinor, &p.Currency, &p.OrderedAt); err != nil {
			return nil, err
		}
		list = append(list, p)
	}
	return list, rows.Err()
}

func (s *Service) Get(ctx context.Context, id string) (Proof, []Event, error) {
	var p Proof
	var paid, retain sql.NullTime
	var terms, consent int
	err := s.DB.QueryRowContext(ctx, `
		SELECT id, order_id, order_number, COALESCE(gopay_payment_id, ''),
			COALESCE(user_id, ''), COALESCE(buyer_first_name, ''), COALESCE(buyer_last_name, ''),
			buyer_email, product_code, product_name, amount_minor, currency, ordered_at,
			COALESCE(checkout_ip, ''), COALESCE(checkout_user_agent, ''),
			terms_accepted, COALESCE(terms_version, ''), digital_content_consent,
			digital_content_consent_text, consent_accepted_at,
			paid_at, COALESCE(payment_method, ''), COALESCE(gopay_state, ''), retain_until
		FROM delivery_proofs WHERE id = ?`, id).Scan(
		&p.ID, &p.OrderID, &p.OrderNumber, &p.GoPayPaymentID, &p.UserID,
		&p.BuyerFirstName, &p.BuyerLastName, &p.BuyerEmail, &p.ProductCode, &p.ProductName,
		&p.AmountMinor, &p.Currency, &p.OrderedAt, &p.CheckoutIP, &p.CheckoutUserAgent,
		&terms, &p.TermsVersion, &consent, &p.DigitalContentConsentText, &p.ConsentAcceptedAt,
		&paid, &p.PaymentMethod, &p.GoPayState, &retain)
	if err != nil {
		return Proof{}, nil, err
	}
	p.TermsAccepted = terms == 1
	p.DigitalContentConsent = consent == 1
	if paid.Valid {
		t := paid.Time
		p.PaidAt = &t
	}
	if retain.Valid {
		t := retain.Time
		p.RetainUntil = &t
	}
	events, err := s.eventsFor(ctx, id)
	return p, events, err
}

func (s *Service) eventsFor(ctx context.Context, proofID string) ([]Event, error) {
	rows, err := s.DB.QueryContext(ctx, `
		SELECT id, event_type, occurred_at,
			COALESCE(ip_address, ''), COALESCE(user_agent, ''), COALESCE(device_info, ''),
			metadata
		FROM delivery_proof_events
		WHERE delivery_proof_id = ?
		ORDER BY occurred_at ASC, id ASC`, proofID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []Event
	for rows.Next() {
		var e Event
		var meta sql.NullString
		if err := rows.Scan(&e.ID, &e.EventType, &e.OccurredAt, &e.IPAddress, &e.UserAgent, &e.DeviceInfo, &meta); err != nil {
			return nil, err
		}
		if meta.Valid && meta.String != "" {
			e.Metadata = json.RawMessage(meta.String)
			_ = json.Unmarshal(e.Metadata, &e.MetadataMap)
		}
		list = append(list, e)
	}
	return list, rows.Err()
}

type ExportBundle struct {
	Proof  Proof   `json:"proof"`
	Events []Event `json:"events"`
}

func (s *Service) ExportJSON(ctx context.Context, id string) (ExportBundle, error) {
	p, events, err := s.Get(ctx, id)
	if err != nil {
		return ExportBundle{}, err
	}
	return ExportBundle{Proof: p, Events: events}, nil
}

func EntitlementIDsForOrder(ctx context.Context, db *sql.DB, orderID string) ([]string, []string, error) {
	rows, err := db.QueryContext(ctx, `
		SELECT e.id, COALESCE(p.name, ''), COALESCE(p.id, '')
		FROM entitlements e
		LEFT JOIN products p ON p.id = e.product_id
		WHERE e.order_id = ? AND e.status = 'active'`, orderID)
	if err != nil {
		return nil, nil, err
	}
	defer rows.Close()
	var ids []string
	plans := map[string]struct{}{}
	for rows.Next() {
		var id, name, code string
		if err := rows.Scan(&id, &name, &code); err != nil {
			return nil, nil, err
		}
		ids = append(ids, id)
		if name != "" {
			plans[name] = struct{}{}
		}
		if code != "" {
			plans[code] = struct{}{}
		}
	}
	var unlocked []string
	for k := range plans {
		unlocked = append(unlocked, k)
	}
	if err := rows.Err(); err != nil {
		return nil, nil, err
	}
	return ids, unlocked, nil
}

func FormatAmount(minor int, currency string) string {
	major := float64(minor) / 100
	if currency == "EUR" {
		return fmt.Sprintf("%.2f €", major)
	}
	return fmt.Sprintf("%s %.2f", currency, major)
}