package catalog

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"io"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/google/uuid"
)

type Product struct {
	ID              string
	Name            string
	Description     string
	PriceMinor      int
	Currency        string
	PDFPath         string
	IncludesPremium bool
	Active          bool
}

type PublicProduct struct {
	ID              string `json:"id"`
	Name            string `json:"name"`
	Description     string `json:"description,omitempty"`
	PriceMinor      int    `json:"price_minor"`
	Price           string `json:"price"`
	Currency        string `json:"currency"`
	IncludesPremium bool   `json:"includes_premium"`
}

type Service struct {
	DB  *sql.DB
	Dir string
}

func (s *Service) Active(ctx context.Context) ([]PublicProduct, error) {
	rows, err := s.DB.QueryContext(ctx, `
		SELECT id, name, COALESCE(description, ''), price_minor, currency, includes_premium
		FROM products WHERE is_active = 1 ORDER BY name`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	list := []PublicProduct{}
	for rows.Next() {
		var item PublicProduct
		var premium int
		if err := rows.Scan(&item.ID, &item.Name, &item.Description, &item.PriceMinor, &item.Currency, &premium); err != nil {
			return nil, err
		}
		item.Price = FormatEUR(item.PriceMinor)
		item.IncludesPremium = premium == 1
		list = append(list, item)
	}
	return list, rows.Err()
}

func (s *Service) List(ctx context.Context) ([]Product, error) {
	rows, err := s.DB.QueryContext(ctx, `
		SELECT id, name, COALESCE(description, ''), price_minor, currency,
			COALESCE(pdf_path, ''), includes_premium, is_active
		FROM products ORDER BY created_at DESC`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []Product
	for rows.Next() {
		item, err := scanProduct(rows)
		if err != nil {
			return nil, err
		}
		list = append(list, item)
	}
	return list, rows.Err()
}

func (s *Service) Get(ctx context.Context, id string) (Product, error) {
	row := s.DB.QueryRowContext(ctx, `
		SELECT id, name, COALESCE(description, ''), price_minor, currency,
			COALESCE(pdf_path, ''), includes_premium, is_active
		FROM products WHERE id = ?`, id)
	item, err := scanProduct(row)
	if errors.Is(err, sql.ErrNoRows) {
		return Product{}, err
	}
	return item, err
}

type SaveInput struct {
	Name            string
	Description     string
	PriceMinor      int
	IncludesPremium bool
	Active          bool
	AdminID         string
	IP              string
}

func (s *Service) Create(ctx context.Context, in SaveInput) (string, error) {
	id := uuid.Must(uuid.NewV7()).String()
	_, err := s.DB.ExecContext(ctx, `
		INSERT INTO products (id, name, description, price_minor, currency, includes_premium, is_active)
		VALUES (?, ?, NULLIF(?, ''), ?, 'EUR', ?, ?)`,
		id, strings.TrimSpace(in.Name), strings.TrimSpace(in.Description), in.PriceMinor, boolInt(in.IncludesPremium), boolInt(in.Active))
	if err != nil {
		return "", err
	}
	s.audit(ctx, in.AdminID, in.IP, "product.create", id, map[string]any{
		"price_minor": in.PriceMinor, "is_active": in.Active, "includes_premium": in.IncludesPremium,
	})
	return id, nil
}

func (s *Service) Update(ctx context.Context, id string, in SaveInput) error {
	current, err := s.Get(ctx, id)
	if err != nil {
		return err
	}
	_, err = s.DB.ExecContext(ctx, `
		UPDATE products
		SET name = ?, description = NULLIF(?, ''), price_minor = ?, includes_premium = ?, is_active = ?
		WHERE id = ?`,
		strings.TrimSpace(in.Name), strings.TrimSpace(in.Description), in.PriceMinor, boolInt(in.IncludesPremium), boolInt(in.Active), id)
	if err != nil {
		return err
	}
	if current.PriceMinor != in.PriceMinor {
		s.audit(ctx, in.AdminID, in.IP, "product.price", id, map[string]any{
			"from": current.PriceMinor, "to": in.PriceMinor,
		})
	}
	if current.Active != in.Active {
		s.audit(ctx, in.AdminID, in.IP, "product.publish", id, map[string]any{"is_active": in.Active})
	}
	if current.IncludesPremium != in.IncludesPremium {
		s.audit(ctx, in.AdminID, in.IP, "product.premium", id, map[string]any{"includes_premium": in.IncludesPremium})
	}
	return nil
}

func (s *Service) SavePDF(ctx context.Context, id string, r io.Reader, adminID, ip string) error {
	if _, err := s.Get(ctx, id); err != nil {
		return err
	}
	if err := os.MkdirAll(s.Dir, 0o750); err != nil {
		return err
	}
	name := id + ".pdf"
	dest := filepath.Join(s.Dir, name)
	tmp := dest + ".tmp"
	file, err := os.OpenFile(tmp, os.O_CREATE|os.O_TRUNC|os.O_WRONLY, 0o640)
	if err != nil {
		return err
	}
	if _, err := io.Copy(file, io.LimitReader(r, 20<<20)); err != nil {
		_ = file.Close()
		_ = os.Remove(tmp)
		return err
	}
	if err := file.Close(); err != nil {
		_ = os.Remove(tmp)
		return err
	}
	if err := os.Rename(tmp, dest); err != nil {
		_ = os.Remove(tmp)
		return err
	}
	_, err = s.DB.ExecContext(ctx, `UPDATE products SET pdf_path = ? WHERE id = ?`, name, id)
	if err != nil {
		return err
	}
	s.audit(ctx, adminID, ip, "product.pdf", id, map[string]any{"stored": true})
	return nil
}

func (s *Service) audit(ctx context.Context, adminID, ip, action, id string, meta map[string]any) {
	raw, _ := json.Marshal(meta)
	var admin any
	if adminID != "" {
		admin = adminID
	}
	_, _ = s.DB.ExecContext(ctx, `
		INSERT INTO audit_logs (id, admin_id, action, entity_type, entity_id, ip_address, metadata, created_at)
		VALUES (?, ?, ?, 'product', ?, ?, ?, ?)`,
		uuid.Must(uuid.NewV7()).String(), admin, action, id, nullIfEmpty(ip), raw, time.Now().UTC())
}

type scanner interface {
	Scan(dest ...any) error
}

func scanProduct(row scanner) (Product, error) {
	var item Product
	var premium, active int
	err := row.Scan(&item.ID, &item.Name, &item.Description, &item.PriceMinor, &item.Currency, &item.PDFPath, &premium, &active)
	item.IncludesPremium = premium == 1
	item.Active = active == 1
	return item, err
}

func boolInt(value bool) int {
	if value {
		return 1
	}
	return 0
}

func nullIfEmpty(value string) any {
	if strings.TrimSpace(value) == "" {
		return nil
	}
	return value
}
