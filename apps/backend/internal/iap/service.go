package iap

import (
	"context"
	"database/sql"
	"errors"
	"strings"

	"fitness_challenge/backend/internal/entitlement"
)

type Service struct {
	DB           *sql.DB
	Entitlements *entitlement.Service
	Play         PlayVerifier
	Email        func(ctx context.Context, userID string) (string, error)
	Apple        *AppleRuntime
}

type ProductRow struct {
	Kind            string
	GoogleProductID string
	IncludesPremium bool
}

func (s *Service) loadProduct(ctx context.Context, catalogID string) (ProductRow, error) {
	var row ProductRow
	err := s.DB.QueryRowContext(ctx, `
		SELECT product_kind, COALESCE(google_product_id, ''), includes_premium
		FROM products WHERE id = ? AND is_active = 1`, catalogID).Scan(
		&row.Kind, &row.GoogleProductID, &row.IncludesPremium)
	if errors.Is(err, sql.ErrNoRows) {
		return row, errors.New("product not found")
	}
	return row, err
}

// ConfirmGoogle verifies a Play purchase token and grants entitlements.
func (s *Service) ConfirmGoogle(
	ctx context.Context,
	userID, catalogProductID, purchaseToken, clientIP string,
) (entitlement.Summary, error) {
	if s.Play == nil {
		return entitlement.Summary{}, errors.New("google play verify not configured")
	}
	if s.Email == nil || s.Entitlements == nil {
		return entitlement.Summary{}, errors.New("iap service misconfigured")
	}
	token := strings.TrimSpace(purchaseToken)
	if token == "" {
		return entitlement.Summary{}, errors.New("purchase token required")
	}
	product, err := s.loadProduct(ctx, catalogProductID)
	if err != nil {
		return entitlement.Summary{}, err
	}
	if product.GoogleProductID == "" {
		return entitlement.Summary{}, errors.New("product not sold on google play")
	}
	email, err := s.Email(ctx, userID)
	if err != nil {
		return entitlement.Summary{}, err
	}
	external := token
	switch product.Kind {
	case "subscription":
		if err := s.ensureGoogleRefsFree(ctx, userID, external); err != nil {
			return entitlement.Summary{}, err
		}
		expiry, err := s.Play.Subscription(ctx, product.GoogleProductID, token)
		if err != nil {
			return entitlement.Summary{}, err
		}
		if _, err := s.Entitlements.Grant(ctx, entitlement.Grant{
			Email: email, Type: "subscription", ProductID: catalogProductID,
			ValidUntil: expiry, Source: "google", ExternalRef: external, IP: clientIP,
		}); err != nil {
			return entitlement.Summary{}, err
		}
	case "plan", "upgrade":
		if err := s.Play.Product(ctx, product.GoogleProductID, token); err != nil {
			return entitlement.Summary{}, err
		}
		refs := []string{external + ":program"}
		if product.IncludesPremium {
			refs = append(refs, external+":premium")
		}
		if err := s.ensureGoogleRefsFree(ctx, userID, refs...); err != nil {
			return entitlement.Summary{}, err
		}
		if _, err := s.Entitlements.Grant(ctx, entitlement.Grant{
			Email: email, Type: "purchased_program", ProductID: catalogProductID,
			Source: "google", ExternalRef: external + ":program", IP: clientIP,
		}); err != nil {
			return entitlement.Summary{}, err
		}
		if product.IncludesPremium {
			if _, err := s.Entitlements.Grant(ctx, entitlement.Grant{
				Email: email, Type: "premium", ProductID: catalogProductID,
				Source: "google", ExternalRef: external + ":premium", IP: clientIP,
			}); err != nil {
				return entitlement.Summary{}, err
			}
		}
	default:
		return entitlement.Summary{}, errors.New("product kind not purchasable in app")
	}
	return s.Entitlements.ForUser(ctx, userID)
}

func (s *Service) ensureGoogleRefsFree(ctx context.Context, userID string, refs ...string) error {
	for _, ref := range refs {
		owner, err := s.Entitlements.ActiveOwnerForRef(ctx, "google", ref)
		if err != nil {
			return err
		}
		if owner != "" && owner != userID {
			return errPurchaseLinkedElsewhere
		}
	}
	return nil
}
