package iap

import (
	"context"
	"errors"
	"fmt"
	"strconv"
	"time"

	androidpublisher "google.golang.org/api/androidpublisher/v3"
	"google.golang.org/api/option"
)

// PlayVerifier checks purchase tokens with Google Play Developer API.
type PlayVerifier interface {
	Subscription(ctx context.Context, subscriptionID, token string) (expiry *time.Time, err error)
	Product(ctx context.Context, productID, token string) error
}

type GooglePlay struct {
	Service *androidpublisher.Service
	Package string
}

func NewGooglePlay(ctx context.Context, packageName, credentialsFile string) (*GooglePlay, error) {
	if credentialsFile == "" {
		return nil, errors.New("google play credentials not configured")
	}
	svc, err := androidpublisher.NewService(ctx, option.WithCredentialsFile(credentialsFile))
	if err != nil {
		return nil, err
	}
	if packageName == "" {
		packageName = "com.petrixon.fch"
	}
	return &GooglePlay{Service: svc, Package: packageName}, nil
}

func (g *GooglePlay) Subscription(ctx context.Context, subscriptionID, token string) (*time.Time, error) {
	if g == nil || g.Service == nil {
		return nil, errors.New("google play client unavailable")
	}
	sub, err := g.Service.Purchases.Subscriptionsv2.Get(g.Package, token).Context(ctx).Do()
	if err != nil {
		return nil, err
	}
	switch sub.SubscriptionState {
	case "SUBSCRIPTION_STATE_ACTIVE", "SUBSCRIPTION_STATE_IN_GRACE_PERIOD", "SUBSCRIPTION_STATE_CANCELED":
	default:
		return nil, fmt.Errorf("subscription state %s", sub.SubscriptionState)
	}
	expiry := latestSubscriptionExpiry(sub.LineItems, subscriptionID)
	if expiry == nil {
		return nil, errors.New("subscription missing expiry")
	}
	if !expiry.After(time.Now().UTC()) {
		return nil, errors.New("subscription expired")
	}
	if sub.AcknowledgementState != "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED" {
		err := g.Service.Purchases.Subscriptions.Acknowledge(
			g.Package,
			subscriptionID,
			token,
			&androidpublisher.SubscriptionPurchasesAcknowledgeRequest{},
		).Context(ctx).Do()
		if err != nil {
			return nil, fmt.Errorf("subscription acknowledge: %w", err)
		}
	}
	return expiry, nil
}

func latestSubscriptionExpiry(
	items []*androidpublisher.SubscriptionPurchaseLineItem,
	subscriptionID string,
) *time.Time {
	var expiry *time.Time
	pick := func(filterByProduct bool) {
		for _, item := range items {
			if item == nil || item.ExpiryTime == "" {
				continue
			}
			if filterByProduct &&
				item.ProductId != "" &&
				item.ProductId != subscriptionID {
				continue
			}
			parsed, err := time.Parse(time.RFC3339Nano, item.ExpiryTime)
			if err != nil {
				parsed, err = time.Parse(time.RFC3339, item.ExpiryTime)
				if err != nil {
					continue
				}
			}
			parsed = parsed.UTC()
			if expiry == nil || parsed.After(*expiry) {
				next := parsed
				expiry = &next
			}
		}
	}
	pick(true)
	if expiry == nil {
		pick(false)
	}
	return expiry
}

func (g *GooglePlay) Product(ctx context.Context, productID, token string) error {
	if g == nil || g.Service == nil {
		return errors.New("google play client unavailable")
	}
	purchase, err := g.Service.Purchases.Products.Get(g.Package, productID, token).Context(ctx).Do()
	if err != nil {
		return err
	}
	if purchase.PurchaseState != 0 {
		return fmt.Errorf("product not purchased (state %s)", strconv.FormatInt(purchase.PurchaseState, 10))
	}
	if purchase.AcknowledgementState == 0 {
		err := g.Service.Purchases.Products.Acknowledge(
			g.Package,
			productID,
			token,
			&androidpublisher.ProductPurchasesAcknowledgeRequest{},
		).Context(ctx).Do()
		if err != nil {
			return fmt.Errorf("product acknowledge: %w", err)
		}
	}
	return nil
}
