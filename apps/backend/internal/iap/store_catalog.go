package iap

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strings"
)

const appStoreConnectHost = "https://api.appstoreconnect.apple.com"

// StoreSKU is one purchasable identifier in Google Play or the App Store.
type StoreSKU struct {
	ID    string `json:"id"`
	Title string `json:"title,omitempty"`
	Kind  string `json:"kind,omitempty"`
}

// ListGoogleSKUs returns in-app products and subscriptions from Play Console.
func (g *GooglePlay) ListGoogleSKUs(ctx context.Context) ([]StoreSKU, error) {
	if g == nil || g.Service == nil {
		return nil, errors.New("google play client unavailable")
	}
	var out []StoreSKU
	pageToken := ""
	for {
		call := g.Service.Monetization.Onetimeproducts.List(g.Package).Context(ctx)
		if pageToken != "" {
			call = call.PageToken(pageToken)
		}
		resp, err := call.Do()
		if err != nil {
			return nil, err
		}
		for _, item := range resp.OneTimeProducts {
			if item == nil {
				continue
			}
			id := strings.TrimSpace(item.ProductId)
			if id == "" {
				continue
			}
			title := ""
			for _, listing := range item.Listings {
				if listing != nil && strings.TrimSpace(listing.Title) != "" {
					title = listing.Title
					break
				}
			}
			out = append(out, StoreSKU{ID: id, Title: title, Kind: "one_time"})
		}
		pageToken = resp.NextPageToken
		if pageToken == "" {
			break
		}
	}
	subToken := ""
	for {
		call := g.Service.Monetization.Subscriptions.List(g.Package).Context(ctx)
		if subToken != "" {
			call = call.PageToken(subToken)
		}
		resp, err := call.Do()
		if err != nil {
			return out, nil
		}
		for _, item := range resp.Subscriptions {
			if item == nil {
				continue
			}
			id := strings.TrimSpace(item.ProductId)
			if id == "" {
				continue
			}
			title := ""
			for _, listing := range item.Listings {
				if listing != nil && strings.TrimSpace(listing.Title) != "" {
					title = listing.Title
					break
				}
			}
			out = append(out, StoreSKU{ID: id, Title: title, Kind: "subscription"})
		}
		subToken = resp.NextPageToken
		if subToken == "" {
			break
		}
	}
	return out, nil
}

// ListAppleSKUs returns in-app purchases and subscriptions from App Store Connect.
func (c *AppStoreClient) ListAppleSKUs(ctx context.Context) ([]StoreSKU, error) {
	if c == nil || c.PrivateKey == nil {
		return nil, errors.New("apple app store connect unavailable")
	}
	appID, err := c.appStoreConnectAppID(ctx)
	if err != nil {
		return nil, err
	}
	var out []StoreSKU
	iapSKUs, err := c.listAppleInAppPurchases(ctx, appID)
	if err != nil {
		return nil, err
	}
	out = append(out, iapSKUs...)
	subSKUs, err := c.listAppleSubscriptions(ctx, appID)
	if err != nil {
		return out, nil
	}
	out = append(out, subSKUs...)
	return out, nil
}

func (c *AppStoreClient) appStoreConnectAppID(ctx context.Context) (string, error) {
	q := url.Values{}
	q.Set("filter[bundleId]", c.BundleID)
	body, err := c.appStoreConnectGET(ctx, "/v1/apps?"+q.Encode())
	if err != nil {
		return "", err
	}
	var parsed struct {
		Data []struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	if err := json.Unmarshal(body, &parsed); err != nil {
		return "", err
	}
	if len(parsed.Data) == 0 || strings.TrimSpace(parsed.Data[0].ID) == "" {
		return "", fmt.Errorf("no app store connect app for bundle %q", c.BundleID)
	}
	return parsed.Data[0].ID, nil
}

func (c *AppStoreClient) listAppleInAppPurchases(ctx context.Context, appID string) ([]StoreSKU, error) {
	body, err := c.appStoreConnectGET(ctx, "/v1/apps/"+url.PathEscape(appID)+"/inAppPurchasesV2?limit=200")
	if err != nil {
		return nil, err
	}
	var parsed struct {
		Data []struct {
			Attributes struct {
				Name              string `json:"name"`
				ProductID         string `json:"productId"`
				InAppPurchaseType string `json:"inAppPurchaseType"`
			} `json:"attributes"`
		} `json:"data"`
	}
	if err := json.Unmarshal(body, &parsed); err != nil {
		return nil, err
	}
	out := make([]StoreSKU, 0, len(parsed.Data))
	for _, row := range parsed.Data {
		id := strings.TrimSpace(row.Attributes.ProductID)
		if id == "" {
			continue
		}
		out = append(out, StoreSKU{
			ID:    id,
			Title: strings.TrimSpace(row.Attributes.Name),
			Kind:  strings.TrimSpace(row.Attributes.InAppPurchaseType),
		})
	}
	return out, nil
}

func (c *AppStoreClient) listAppleSubscriptions(ctx context.Context, appID string) ([]StoreSKU, error) {
	body, err := c.appStoreConnectGET(ctx, "/v1/apps/"+url.PathEscape(appID)+"/subscriptionGroups?limit=50")
	if err != nil {
		return nil, err
	}
	var groups struct {
		Data []struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	if err := json.Unmarshal(body, &groups); err != nil {
		return nil, err
	}
	var out []StoreSKU
	for _, g := range groups.Data {
		if strings.TrimSpace(g.ID) == "" {
			continue
		}
		subBody, err := c.appStoreConnectGET(ctx, "/v1/subscriptionGroups/"+url.PathEscape(g.ID)+"/subscriptions?limit=50")
		if err != nil {
			continue
		}
		var subs struct {
			Data []struct {
				Attributes struct {
					Name      string `json:"name"`
					ProductID string `json:"productId"`
				} `json:"attributes"`
			} `json:"data"`
		}
		if err := json.Unmarshal(subBody, &subs); err != nil {
			continue
		}
		for _, sub := range subs.Data {
			id := strings.TrimSpace(sub.Attributes.ProductID)
			if id == "" {
				continue
			}
			out = append(out, StoreSKU{
				ID:    id,
				Title: strings.TrimSpace(sub.Attributes.Name),
				Kind:  "subscription",
			})
		}
	}
	return out, nil
}

func (c *AppStoreClient) appStoreConnectGET(ctx context.Context, path string) ([]byte, error) {
	token, err := c.bearerToken()
	if err != nil {
		return nil, err
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, appStoreConnectHost+path, nil)
	if err != nil {
		return nil, err
	}
	req.Header.Set("Authorization", "Bearer "+token)
	req.Header.Set("Accept", "application/json")
	client := c.HTTP
	if client == nil {
		client = http.DefaultClient
	}
	resp, err := client.Do(req)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()
	body, err := io.ReadAll(io.LimitReader(resp.Body, 2<<20))
	if err != nil {
		return nil, err
	}
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("app store connect status %d: %s", resp.StatusCode, strings.TrimSpace(string(body)))
	}
	return body, nil
}