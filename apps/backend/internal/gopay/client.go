package gopay

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strconv"
	"strings"
	"sync"
	"time"
)

type Client struct {
	Environment  Environment
	GatewayURL   string
	GoID         string
	ClientID     string
	ClientSecret string
	HTTP         *http.Client

	mu    sync.Mutex
	token string
	until time.Time
}

type Payment struct {
	ID                int64  `json:"id"`
	OrderNumber       string `json:"order_number"`
	State             string `json:"state"`
	Amount            int    `json:"amount"`
	Currency          string `json:"currency"`
	GatewayURL        string `json:"gw_url"`
	PaymentInstrument string `json:"payment_instrument"`
}

func (c *Client) Enabled() bool {
	return c.GoID != "" && c.ClientID != "" && c.ClientSecret != "" && c.GatewayURL != ""
}

func (c *Client) Create(ctx context.Context, orderID, email, description, returnURL, notificationURL string, amount int, currency string) (Payment, error) {
	goid, err := strconv.ParseInt(c.GoID, 10, 64)
	if err != nil {
		return Payment{}, fmt.Errorf("invalid goid")
	}
	body := map[string]any{
		"payer":             map[string]any{"contact": map[string]string{"email": email}},
		"amount":            amount,
		"currency":          currency,
		"order_number":      orderID,
		"order_description": description,
		"target":            map[string]any{"type": "ACCOUNT", "goid": goid},
		"callback": map[string]string{
			"return_url":       returnURL,
			"notification_url": notificationURL,
		},
		"lang": "SK",
	}
	var created Payment
	if err := c.do(ctx, http.MethodPost, "/payments/payment", body, &created); err != nil {
		return Payment{}, err
	}
	if created.ID == 0 || created.GatewayURL == "" {
		return Payment{}, fmt.Errorf("gopay create returned no redirect")
	}
	return created, nil
}

func (c *Client) Payment(ctx context.Context, id int64) (Payment, error) {
	var payment Payment
	if err := c.do(ctx, http.MethodGet, "/payments/payment/"+strconv.FormatInt(id, 10), nil, &payment); err != nil {
		return Payment{}, err
	}
	return payment, nil
}

func (c *Client) do(ctx context.Context, method, path string, body any, dest any) error {
	token, err := c.accessToken(ctx)
	if err != nil {
		return err
	}
	var reader io.Reader
	if body != nil {
		raw, err := json.Marshal(body)
		if err != nil {
			return err
		}
		reader = strings.NewReader(string(raw))
	}
	req, err := http.NewRequestWithContext(ctx, method, strings.TrimRight(c.GatewayURL, "/")+path, reader)
	if err != nil {
		return err
	}
	req.Header.Set("Authorization", "Bearer "+token)
	req.Header.Set("Accept", "application/json")
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	resp, err := c.http().Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		return fmt.Errorf("gopay status %d", resp.StatusCode)
	}
	return json.NewDecoder(resp.Body).Decode(dest)
}

func (c *Client) accessToken(ctx context.Context) (string, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.token != "" && time.Now().Before(c.until) {
		return c.token, nil
	}
	form := url.Values{}
	form.Set("grant_type", "client_credentials")
	form.Set("scope", "payment-all")
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, strings.TrimRight(c.GatewayURL, "/")+"/oauth2/token", strings.NewReader(form.Encode()))
	if err != nil {
		return "", err
	}
	basic := base64.StdEncoding.EncodeToString([]byte(c.ClientID + ":" + c.ClientSecret))
	req.Header.Set("Authorization", "Basic "+basic)
	req.Header.Set("Content-Type", "application/x-www-form-urlencoded")
	req.Header.Set("Accept", "application/json")
	resp, err := c.http().Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()
	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		return "", fmt.Errorf("gopay token status %d", resp.StatusCode)
	}
	var token struct {
		AccessToken string `json:"access_token"`
		ExpiresIn   int    `json:"expires_in"`
	}
	if err := json.NewDecoder(resp.Body).Decode(&token); err != nil {
		return "", err
	}
	if token.AccessToken == "" {
		return "", fmt.Errorf("gopay token missing")
	}
	c.token = token.AccessToken
	ttl := time.Duration(token.ExpiresIn) * time.Second
	if ttl > time.Minute {
		ttl -= 30 * time.Second
	}
	c.until = time.Now().Add(ttl)
	return c.token, nil
}

func (c *Client) http() *http.Client {
	if c.HTTP != nil {
		return c.HTTP
	}
	return &http.Client{Timeout: 15 * time.Second}
}
