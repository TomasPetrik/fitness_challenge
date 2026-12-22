package entitlement

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"strings"
	"time"

	"github.com/go-sql-driver/mysql"
	"github.com/google/uuid"
)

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

func (s *Service) ForUser(ctx context.Context, userID string) (Summary, error) {
	now := s.now()
	if _, err := s.DB.ExecContext(ctx, `
		UPDATE entitlements SET status = 'expired'
		WHERE status = 'active' AND valid_until IS NOT NULL AND valid_until <= ?`, now); err != nil {
		return Summary{}, err
	}
	rows, err := s.DB.QueryContext(ctx, `
		SELECT e.entitlement_type, e.status, e.valid_until, COALESCE(p.id, ''), COALESCE(p.name, ''),
			COALESCE(p.plan_slug, ''), COALESCE(p.includes_premium, 0)
		FROM entitlements e
		LEFT JOIN products p ON p.id = e.product_id
		WHERE e.user_id = ?
		   OR e.customer_id IN (SELECT id FROM customers WHERE user_id = ?)`, userID, userID)
	if err != nil {
		return Summary{}, err
	}
	defer rows.Close()
	var list []Row
	for rows.Next() {
		var row Row
		var until sql.NullTime
		var includesPremium int
		if err := rows.Scan(
			&row.Type, &row.Status, &until, &row.ProductID, &row.Name, &row.PlanSlug, &includesPremium,
		); err != nil {
			return Summary{}, err
		}
		if until.Valid {
			value := until.Time
			row.Until = &value
		}
		row.IncludesPremium = includesPremium != 0
		list = append(list, row)
	}
	if err := rows.Err(); err != nil {
		return Summary{}, err
	}
	return Summarize(list, now), nil
}

type Grant struct {
	Email       string
	Type        string
	ProductID   string
	ValidUntil  *time.Time
	Source      string
	OrderID     string
	ExternalRef string
	AdminID     string
	IP          string
}

// ActiveOwnerForRef returns the user id when an active entitlement already uses ref.
func (s *Service) ActiveOwnerForRef(ctx context.Context, source, ref string) (string, error) {
	ref = strings.TrimSpace(ref)
	if ref == "" {
		return "", nil
	}
	var userID sql.NullString
	err := s.DB.QueryRowContext(ctx, `
		SELECT user_id FROM entitlements
		WHERE source = ? AND external_reference = ? AND status = 'active'
		LIMIT 1`, source, ref).Scan(&userID)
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

func (s *Service) Grant(ctx context.Context, in Grant) (string, error) {
	switch in.Type {
	case "purchased_program", "premium", "subscription":
	default:
		return "", errors.New("invalid type")
	}
	switch in.Source {
	case "gopay", "apple", "google", "admin":
	default:
		return "", errors.New("invalid source")
	}
	if in.Type == "purchased_program" && in.ProductID == "" {
		return "", errors.New("product required")
	}
	email := strings.TrimSpace(strings.ToLower(in.Email))
	if email == "" {
		return "", errors.New("email required")
	}
	tx, err := s.DB.BeginTx(ctx, nil)
	if err != nil {
		return "", err
	}
	defer func() { _ = tx.Rollback() }()
	now := s.now()
	personID, err := ensurePerson(ctx, tx, email, now)
	if err != nil {
		return "", err
	}
	var customerID string
	var linked sql.NullString
	err = tx.QueryRowContext(ctx, `SELECT id, user_id FROM customers WHERE email_normalized = ?`, email).Scan(&customerID, &linked)
	if errors.Is(err, sql.ErrNoRows) {
		customerID = uuid.Must(uuid.NewV7()).String()
		_, err = tx.ExecContext(ctx, `
			INSERT INTO customers (id, email, email_normalized, user_id) VALUES (?, ?, ?, ?)`,
			customerID, email, email, personID)
		linked = sql.NullString{String: personID, Valid: true}
	}
	if err != nil {
		return "", err
	}
	owner := personID
	if linked.Valid && linked.String != "" {
		owner = linked.String
	} else {
		_, _ = tx.ExecContext(ctx, `UPDATE customers SET user_id = ? WHERE id = ? AND user_id IS NULL`, personID, customerID)
	}
	id := uuid.Must(uuid.NewV7()).String()
	_, err = tx.ExecContext(ctx, `
		INSERT INTO entitlements (
			id, user_id, customer_id, product_id, order_id, entitlement_type, status,
			valid_from, valid_until, source, external_reference
		) VALUES (?, ?, ?, ?, ?, ?, 'active', ?, ?, ?, ?)`,
		id, owner, customerID, nullable(in.ProductID), nullable(in.OrderID),
		in.Type, now, in.ValidUntil, in.Source, nullable(in.ExternalRef))
	if isDuplicate(err) {
		return "", nil
	}
	if err != nil {
		return "", err
	}
	if err := tx.Commit(); err != nil {
		return "", err
	}
	s.audit(ctx, in.AdminID, in.IP, "entitlement.grant", id, map[string]any{
		"email": email, "type": in.Type, "source": in.Source,
	})
	return id, nil
}

// UpsertStore writes or refreshes a store entitlement identified by source + external ref.
// Duplicate inserts update validity so subscription renewals extend access.
func (s *Service) UpsertStore(ctx context.Context, in Grant) error {
	if _, err := s.Grant(ctx, in); err != nil {
		return err
	}
	ref := strings.TrimSpace(in.ExternalRef)
	if ref == "" {
		return nil
	}
	_, err := s.DB.ExecContext(ctx, `
		UPDATE entitlements
		SET status = 'active', valid_until = ?, product_id = COALESCE(?, product_id), updated_at = ?
		WHERE source = ? AND external_reference = ?`,
		in.ValidUntil, nullable(in.ProductID), s.now(), in.Source, ref)
	return err
}

// CloseStoreRef marks every matching store entitlement with the given closed status.
func (s *Service) CloseStoreRef(ctx context.Context, source, ref, status string) error {
	switch status {
	case "revoked", "expired", "refunded":
	default:
		return errors.New("invalid close status")
	}
	ref = strings.TrimSpace(ref)
	if ref == "" {
		return nil
	}
	_, err := s.DB.ExecContext(ctx, `
		UPDATE entitlements
		SET status = ?, updated_at = ?
		WHERE source = ? AND status = 'active'
		  AND (external_reference = ? OR external_reference LIKE ?)`,
		status, s.now(), source, ref, ref+":%")
	return err
}

func (s *Service) Revoke(ctx context.Context, id, adminID, ip string) error {
	res, err := s.DB.ExecContext(ctx, `
		UPDATE entitlements SET status = 'revoked' WHERE id = ? AND status = 'active'`, id)
	if err != nil {
		return err
	}
	n, _ := res.RowsAffected()
	if n == 0 {
		var one int
		err = s.DB.QueryRowContext(ctx, `SELECT 1 FROM entitlements WHERE id = ?`, id).Scan(&one)
		if errors.Is(err, sql.ErrNoRows) {
			return sql.ErrNoRows
		}
		return err
	}
	s.audit(ctx, adminID, ip, "entitlement.revoke", id, map[string]any{"status": "revoked"})
	return nil
}

type AdminRow struct {
	ID, Email, Type, Status, Source, ProductName string
	ValidUntil                                   string
}

func (s *Service) AdminList(ctx context.Context) ([]AdminRow, error) {
	rows, err := s.DB.QueryContext(ctx, `
		SELECT e.id, c.email, e.entitlement_type, e.status, e.source,
			COALESCE(p.name, ''), e.valid_until
		FROM entitlements e
		JOIN customers c ON c.id = e.customer_id
		LEFT JOIN products p ON p.id = e.product_id
		ORDER BY e.created_at DESC
		LIMIT 100`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	list := []AdminRow{}
	for rows.Next() {
		var item AdminRow
		var until sql.NullTime
		if err := rows.Scan(&item.ID, &item.Email, &item.Type, &item.Status, &item.Source, &item.ProductName, &until); err != nil {
			return nil, err
		}
		if until.Valid {
			item.ValidUntil = FormatAdminUntil(until.Time)
		}
		list = append(list, item)
	}
	return list, rows.Err()
}

func (s *Service) audit(ctx context.Context, adminID, ip, action, id string, meta map[string]any) {
	raw, _ := json.Marshal(meta)
	_, _ = s.DB.ExecContext(ctx, `
		INSERT INTO audit_logs (id, admin_id, action, entity_type, entity_id, ip_address, metadata, created_at)
		VALUES (?, ?, ?, 'entitlement', ?, ?, ?, ?)`,
		uuid.Must(uuid.NewV7()).String(), nullable(adminID), action, id, nullable(ip), raw, s.now())
}

func ensurePerson(ctx context.Context, tx *sql.Tx, email string, now time.Time) (string, error) {
	var id string
	err := tx.QueryRowContext(ctx, `SELECT user_id FROM user_emails WHERE email_normalized = ?`, email).Scan(&id)
	if err == nil {
		return id, nil
	}
	if !errors.Is(err, sql.ErrNoRows) {
		return "", err
	}
	id = uuid.Must(uuid.NewV7()).String()
	if _, err := tx.ExecContext(ctx, `
		INSERT INTO users (id, email, email_normalized, status, created_at)
		VALUES (?, ?, ?, 'active', ?)`, id, email, email, now); err != nil {
		return "", err
	}
	_, err = tx.ExecContext(ctx, `
		INSERT INTO user_emails (user_id, email, email_normalized) VALUES (?, ?, ?)`,
		id, email, email)
	return id, err
}

func nullable(value string) any {
	if strings.TrimSpace(value) == "" {
		return nil
	}
	return value
}

func isDuplicate(err error) bool {
	var mysqlErr *mysql.MySQLError
	return errors.As(err, &mysqlErr) && mysqlErr.Number == 1062
}
