package mail

import (
	"context"
	"database/sql"
	"strings"
	"time"

	"github.com/google/uuid"
)

type Store struct {
	DB *sql.DB
}

type Summary struct {
	Sent     int
	SentWeek int
	Failed   int
	ByKind   []KindCount
}

type KindCount struct {
	Kind   string
	Status string
	Count  int
}

type Logged struct {
	ID        string
	Created   time.Time
	Recipient string
	Subject   string
	Kind      string
	Status    string
	Error     string
	Provider  string
	Body      string
}

func (s Store) RecordEmail(ctx context.Context, delivery Delivery) error {
	if s.DB == nil {
		return nil
	}
	var failure any
	if delivery.Error != "" {
		failure = delivery.Error
	}
	var body any
	if delivery.Body != "" {
		body = delivery.Body
	}
	_, err := s.DB.ExecContext(ctx, `
		INSERT INTO outbound_emails
			(id, recipient, subject, kind, status, error_message, provider, body)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
		uuid.Must(uuid.NewV7()).String(),
		delivery.Recipient, delivery.Subject, delivery.Kind, delivery.Status,
		failure, delivery.Provider, body)
	return err
}

func (s Store) Summary(ctx context.Context) (Summary, error) {
	var out Summary
	if s.DB == nil {
		return out, nil
	}
	if err := s.DB.QueryRowContext(ctx, `SELECT COUNT(*) FROM outbound_emails WHERE status = 'sent'`).Scan(&out.Sent); err != nil {
		return out, err
	}
	if err := s.DB.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM outbound_emails
		WHERE status = 'sent' AND created_at >= UTC_TIMESTAMP(6) - INTERVAL 7 DAY`).Scan(&out.SentWeek); err != nil {
		return out, err
	}
	if err := s.DB.QueryRowContext(ctx, `SELECT COUNT(*) FROM outbound_emails WHERE status = 'failed'`).Scan(&out.Failed); err != nil {
		return out, err
	}
	rows, err := s.DB.QueryContext(ctx, `
		SELECT kind, status, COUNT(*)
		FROM outbound_emails
		GROUP BY kind, status
		ORDER BY kind, status`)
	if err != nil {
		return out, err
	}
	defer rows.Close()
	for rows.Next() {
		var item KindCount
		if err := rows.Scan(&item.Kind, &item.Status, &item.Count); err != nil {
			return out, err
		}
		out.ByKind = append(out.ByKind, item)
	}
	return out, rows.Err()
}

func (s Store) Recent(ctx context.Context, recipient string, limit int) ([]Logged, error) {
	if s.DB == nil {
		return nil, nil
	}
	if limit <= 0 || limit > 100 {
		limit = 50
	}
	recipient = strings.TrimSpace(strings.ToLower(recipient))
	query := `
		SELECT id, created_at, recipient, subject, kind, status,
			COALESCE(error_message, ''), provider, COALESCE(body, '')
		FROM outbound_emails`
	args := []any{}
	if recipient != "" {
		query += ` WHERE recipient LIKE ? ESCAPE '\\'`
		args = append(args, "%"+escapeLike(recipient)+"%")
	}
	query += ` ORDER BY created_at DESC LIMIT ?`
	args = append(args, limit)
	rows, err := s.DB.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []Logged
	for rows.Next() {
		var item Logged
		if err := rows.Scan(&item.ID, &item.Created, &item.Recipient, &item.Subject, &item.Kind, &item.Status, &item.Error, &item.Provider, &item.Body); err != nil {
			return nil, err
		}
		list = append(list, item)
	}
	return list, rows.Err()
}

func escapeLike(value string) string {
	value = strings.ReplaceAll(value, `\`, `\\`)
	value = strings.ReplaceAll(value, `%`, `\%`)
	value = strings.ReplaceAll(value, `_`, `\_`)
	return value
}
