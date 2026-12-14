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
	CardLabel       string
	Subtitle        string
	Point1          string
	Point2          string
	Point3          string
	PriceSuffix     string
	ButtonLabel     string
	Footnote        string
	PlanSlug        string
	PlanHTML        string
	PriceMinor      int
	Currency        string
	PDFPath         string
	IncludesPremium bool
	Featured        bool
	Active          bool
	SortOrder       int
	Kind                  string
	SubscriptionPeriod    string
	UpgradeRequiresID     string
	AppleProductID        string
	GoogleProductID       string
}

type PublicProduct struct {
	ID              string   `json:"id"`
	Name            string   `json:"name"`
	Description     string   `json:"description,omitempty"`
	Label           string   `json:"label,omitempty"`
	Subtitle        string   `json:"subtitle,omitempty"`
	Points          []string `json:"points,omitempty"`
	PriceMinor      int      `json:"price_minor"`
	Price           string   `json:"price"`
	PriceSuffix     string   `json:"price_suffix,omitempty"`
	Currency        string   `json:"currency"`
	ButtonLabel     string   `json:"button_label,omitempty"`
	Footnote        string   `json:"footnote,omitempty"`
	Featured        bool     `json:"featured"`
	IncludesPremium bool     `json:"includes_premium"`
	ProductKind             string `json:"product_kind"`
	SubscriptionPeriod      string `json:"subscription_period,omitempty"`
	UpgradeRequiresProductID string `json:"upgrade_requires_product_id,omitempty"`
	AppleProductID          string `json:"apple_product_id,omitempty"`
	GoogleProductID         string `json:"google_product_id,omitempty"`
}

const productColumns = `id, name, COALESCE(description, ''), COALESCE(card_label, ''), COALESCE(subtitle, ''),
	COALESCE(point_1, ''), COALESCE(point_2, ''), COALESCE(point_3, ''),
	COALESCE(price_suffix, ''), COALESCE(button_label, ''), COALESCE(footnote, ''),
	COALESCE(plan_slug, ''), COALESCE(plan_html, ''),
	price_minor, currency, COALESCE(pdf_path, ''), includes_premium, is_featured, is_active, sort_order,
	product_kind, COALESCE(subscription_period, ''), COALESCE(upgrade_requires_product_id, ''),
	COALESCE(apple_product_id, ''), COALESCE(google_product_id, '')`

type Service struct {
	DB      *sql.DB
	Dir     string
	WebRoot string
}

// CatalogEpoch changes whenever an active product row is created or updated.
// Mobile compares this to the epoch stored at the last GET /products.
func (s *Service) CatalogEpoch(ctx context.Context) (int64, error) {
	var epoch sql.NullInt64
	err := s.DB.QueryRowContext(ctx, `
		SELECT COALESCE(UNIX_TIMESTAMP(MAX(updated_at)), 0)
		FROM products WHERE is_active = 1`).Scan(&epoch)
	if err != nil {
		return 0, err
	}
	if !epoch.Valid {
		return 0, nil
	}
	return epoch.Int64, nil
}

func (s *Service) Active(ctx context.Context) ([]PublicProduct, error) {
	rows, err := s.DB.QueryContext(ctx, `
		SELECT id, name, COALESCE(description, ''), COALESCE(card_label, ''), COALESCE(subtitle, ''),
			COALESCE(point_1, ''), COALESCE(point_2, ''), COALESCE(point_3, ''),
			COALESCE(price_suffix, ''), COALESCE(button_label, ''), COALESCE(footnote, ''),
			price_minor, currency, includes_premium, is_featured,
			product_kind, COALESCE(subscription_period, ''), COALESCE(upgrade_requires_product_id, ''),
			COALESCE(apple_product_id, ''), COALESCE(google_product_id, '')
		FROM products WHERE is_active = 1 ORDER BY sort_order, name`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	list := []PublicProduct{}
	for rows.Next() {
		var item PublicProduct
		var point1, point2, point3 string
		var premium, featured int
		if err := rows.Scan(
			&item.ID, &item.Name, &item.Description, &item.Label, &item.Subtitle,
			&point1, &point2, &point3, &item.PriceSuffix, &item.ButtonLabel, &item.Footnote,
			&item.PriceMinor, &item.Currency, &premium, &featured,
			&item.ProductKind, &item.SubscriptionPeriod, &item.UpgradeRequiresProductID,
			&item.AppleProductID, &item.GoogleProductID,
		); err != nil {
			return nil, err
		}
		item.Price = FormatEUR(item.PriceMinor)
		item.Points = points(point1, point2, point3)
		item.IncludesPremium = premium == 1
		item.Featured = featured == 1
		list = append(list, item)
	}
	return list, rows.Err()
}

func (s *Service) List(ctx context.Context) ([]Product, error) {
	rows, err := s.DB.QueryContext(ctx, `SELECT `+productColumns+` FROM products ORDER BY sort_order, created_at`)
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
	row := s.DB.QueryRowContext(ctx, `SELECT `+productColumns+` FROM products WHERE id = ?`, id)
	item, err := scanProduct(row)
	if errors.Is(err, sql.ErrNoRows) {
		return Product{}, err
	}
	return item, err
}

type SaveInput struct {
	Name            string
	Description     string
	CardLabel       string
	Subtitle        string
	Point1          string
	Point2          string
	Point3          string
	PriceSuffix     string
	ButtonLabel     string
	Footnote        string
	PlanSlug        string
	PlanHTML        string
	PriceMinor      int
	IncludesPremium bool
	Featured        bool
	Active          bool
	SortOrder       int
	Kind                  string
	SubscriptionPeriod    string
	UpgradeRequiresID     string
	AppleProductID        string
	GoogleProductID       string
	AdminID         string
	IP              string
}

func (s *Service) Create(ctx context.Context, in SaveInput) (string, error) {
	var err error
	in, err = prepareSave(in)
	if err != nil {
		return "", err
	}
	planHTML, err := s.preparePlanHTML(in.PlanHTML)
	if err != nil {
		return "", err
	}
	if err := validatePlanHTML(planHTML); err != nil {
		return "", err
	}
	in.PlanHTML = planHTML
	id := uuid.Must(uuid.NewV7()).String()
	_, err = s.DB.ExecContext(ctx, `
		INSERT INTO products (
			id, name, description, card_label, subtitle, point_1, point_2, point_3,
			price_suffix, button_label, footnote, plan_slug, plan_html,
			price_minor, currency, includes_premium,
			is_featured, is_active, sort_order,
			product_kind, subscription_period, upgrade_requires_product_id,
			apple_product_id, google_product_id
		) VALUES (?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''),
			NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''),
			?, 'EUR', ?, ?, ?, ?,
			?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''))`,
		id, strings.TrimSpace(in.Name), strings.TrimSpace(in.Description), in.CardLabel, in.Subtitle,
		in.Point1, in.Point2, in.Point3, in.PriceSuffix, in.ButtonLabel, in.Footnote,
		nullIfEmpty(in.PlanSlug), nullPlanHTML(in.PlanHTML),
		in.PriceMinor, boolInt(in.IncludesPremium), boolInt(in.Featured), boolInt(in.Active), in.SortOrder,
		in.Kind, in.SubscriptionPeriod, nullIfEmpty(in.UpgradeRequiresID),
		nullIfEmpty(in.AppleProductID), nullIfEmpty(in.GoogleProductID))
	if err != nil {
		return "", err
	}
	s.audit(ctx, in.AdminID, in.IP, "product.create", id, map[string]any{
		"price_minor": in.PriceMinor, "is_active": in.Active, "includes_premium": in.IncludesPremium,
	})
	if err := s.syncPlanToWeb(in.PlanSlug, in.PlanHTML); err != nil {
		return "", err
	}
	return id, nil
}

func (s *Service) Update(ctx context.Context, id string, in SaveInput) error {
	var err error
	in, err = prepareSave(in)
	if err != nil {
		return err
	}
	planHTML, err := s.preparePlanHTML(in.PlanHTML)
	if err != nil {
		return err
	}
	if err := validatePlanHTML(planHTML); err != nil {
		return err
	}
	in.PlanHTML = planHTML
	current, err := s.Get(ctx, id)
	if err != nil {
		return err
	}
	_, err = s.DB.ExecContext(ctx, `
		UPDATE products
		SET name = ?, description = NULLIF(?, ''), card_label = NULLIF(?, ''), subtitle = NULLIF(?, ''),
			point_1 = NULLIF(?, ''), point_2 = NULLIF(?, ''), point_3 = NULLIF(?, ''),
			price_suffix = NULLIF(?, ''), button_label = NULLIF(?, ''), footnote = NULLIF(?, ''),
			plan_slug = NULLIF(?, ''), plan_html = NULLIF(?, ''),
			price_minor = ?, includes_premium = ?, is_featured = ?, is_active = ?, sort_order = ?,
			product_kind = ?, subscription_period = NULLIF(?, ''), upgrade_requires_product_id = NULLIF(?, ''),
			apple_product_id = NULLIF(?, ''), google_product_id = NULLIF(?, '')
		WHERE id = ?`,
		strings.TrimSpace(in.Name), strings.TrimSpace(in.Description), in.CardLabel, in.Subtitle,
		in.Point1, in.Point2, in.Point3, in.PriceSuffix, in.ButtonLabel, in.Footnote,
		nullIfEmpty(in.PlanSlug), nullPlanHTML(in.PlanHTML),
		in.PriceMinor, boolInt(in.IncludesPremium), boolInt(in.Featured), boolInt(in.Active), in.SortOrder,
		in.Kind, in.SubscriptionPeriod, nullIfEmpty(in.UpgradeRequiresID),
		nullIfEmpty(in.AppleProductID), nullIfEmpty(in.GoogleProductID), id)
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
	if current.PlanSlug != in.PlanSlug || current.PlanHTML != in.PlanHTML {
		s.audit(ctx, in.AdminID, in.IP, "product.plan_page", id, map[string]any{"plan_slug": in.PlanSlug})
	}
	if err := s.syncPlanToWeb(in.PlanSlug, in.PlanHTML); err != nil {
		return err
	}
	return nil
}

func (s *Service) GetByPlanSlug(ctx context.Context, slug string) (Product, error) {
	row := s.DB.QueryRowContext(ctx, `SELECT `+productColumns+` FROM products WHERE plan_slug = ? AND is_active = 1`, slug)
	item, err := scanProduct(row)
	if errors.Is(err, sql.ErrNoRows) {
		return Product{}, err
	}
	return item, err
}

func (s *Service) RepublishAllWebPlans(ctx context.Context) error {
	if s.WebRoot == "" {
		return nil
	}
	rows, err := s.DB.QueryContext(ctx, `SELECT id, COALESCE(plan_slug, ''), COALESCE(plan_html, '') FROM products WHERE plan_slug IS NOT NULL`)
	if err != nil {
		return err
	}
	defer rows.Close()
	for rows.Next() {
		var id, slug, html string
		if err := rows.Scan(&id, &slug, &html); err != nil {
			return err
		}
		bundled, err := s.preparePlanHTML(html)
		if err != nil {
			return err
		}
		if bundled != html {
			if _, err := s.DB.ExecContext(ctx, `UPDATE products SET plan_html = ? WHERE id = ?`, nullPlanHTML(bundled), id); err != nil {
				return err
			}
			html = bundled
		}
		if err := s.syncPlanToWeb(slug, html); err != nil {
			return err
		}
	}
	return rows.Err()
}

func (s *Service) PlanHTML(ctx context.Context, productID string) (string, error) {
	var html sql.NullString
	err := s.DB.QueryRowContext(ctx, `SELECT plan_html FROM products WHERE id = ?`, productID).Scan(&html)
	if err != nil {
		return "", err
	}
	if !html.Valid || strings.TrimSpace(html.String) == "" {
		return "", sql.ErrNoRows
	}
	return html.String, nil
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
	var premium, featured, active int
	err := row.Scan(
		&item.ID, &item.Name, &item.Description, &item.CardLabel, &item.Subtitle,
		&item.Point1, &item.Point2, &item.Point3, &item.PriceSuffix, &item.ButtonLabel, &item.Footnote,
		&item.PlanSlug, &item.PlanHTML,
		&item.PriceMinor, &item.Currency, &item.PDFPath, &premium, &featured, &active, &item.SortOrder,
		&item.Kind, &item.SubscriptionPeriod, &item.UpgradeRequiresID,
		&item.AppleProductID, &item.GoogleProductID,
	)
	item.IncludesPremium = premium == 1
	item.Featured = featured == 1
	item.Active = active == 1
	return item, err
}

func points(values ...string) []string {
	var list []string
	for _, value := range values {
		if strings.TrimSpace(value) != "" {
			list = append(list, value)
		}
	}
	return list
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

func nullPlanHTML(value string) any {
	if strings.TrimSpace(value) == "" {
		return nil
	}
	return value
}

func prepareSave(in SaveInput) (SaveInput, error) {
	kind, err := NormalizeKind(in.Kind)
	if err != nil {
		return SaveInput{}, err
	}
	period, err := NormalizeSubscriptionPeriod(in.SubscriptionPeriod)
	if err != nil {
		return SaveInput{}, err
	}
	in.Kind = kind
	in.SubscriptionPeriod = period
	in.UpgradeRequiresID = strings.TrimSpace(in.UpgradeRequiresID)
	in.AppleProductID = strings.TrimSpace(in.AppleProductID)
	in.GoogleProductID = strings.TrimSpace(in.GoogleProductID)
	if err := ValidateProductRules(kind, period, in.UpgradeRequiresID); err != nil {
		return SaveInput{}, err
	}
	if in.Kind == KindSubscription {
		in.IncludesPremium = true
	}
	return in, nil
}
