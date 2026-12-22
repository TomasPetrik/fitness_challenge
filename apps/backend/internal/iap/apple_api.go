package iap

import (
	"context"
	"crypto/ecdsa"
	"crypto/rand"
	"crypto/sha256"
	"crypto/x509"
	"encoding/base64"
	"encoding/json"
	"encoding/pem"
	"errors"
	"fmt"
	"io"
	"math/big"
	"net/http"
	"os"
	"strings"
	"time"
)

const (
	appleProdHost    = "https://api.storekit.itunes.apple.com"
	appleSandboxHost = "https://api.storekit-sandbox.itunes.apple.com"
)

// AppleAPI loads the latest signed transaction from App Store Server API.
type AppleAPI interface {
	GetTransaction(ctx context.Context, environment, transactionID string) (string, error)
}

type AppStoreClient struct {
	HTTP       *http.Client
	IssuerID   string
	KeyID      string
	BundleID   string
	PrivateKey *ecdsa.PrivateKey
	Now        func() time.Time
}

type appleTransactionInfoResponse struct {
	SignedTransactionInfo string `json:"signedTransactionInfo"`
}

func NewAppStoreClient(issuerID, keyID, bundleID, keyFile, keyPEM string) (*AppStoreClient, error) {
	issuerID = strings.TrimSpace(issuerID)
	keyID = strings.TrimSpace(keyID)
	bundleID = strings.TrimSpace(bundleID)
	if issuerID == "" || keyID == "" || bundleID == "" {
		return nil, errors.New("apple app store api credentials not configured")
	}
	raw := strings.TrimSpace(keyPEM)
	if raw == "" && strings.TrimSpace(keyFile) != "" {
		body, err := os.ReadFile(keyFile)
		if err != nil {
			return nil, err
		}
		raw = string(body)
	}
	if raw == "" {
		return nil, errors.New("apple app store api private key not configured")
	}
	key, err := parseApplePrivateKey(raw)
	if err != nil {
		return nil, err
	}
	return &AppStoreClient{
		HTTP:       &http.Client{Timeout: 15 * time.Second},
		IssuerID:   issuerID,
		KeyID:      keyID,
		BundleID:   bundleID,
		PrivateKey: key,
	}, nil
}

func parseApplePrivateKey(raw string) (*ecdsa.PrivateKey, error) {
	block, _ := pem.Decode([]byte(raw))
	if block == nil {
		return nil, errors.New("apple private key pem is invalid")
	}
	parsed, err := x509.ParsePKCS8PrivateKey(block.Bytes)
	if err != nil {
		return nil, err
	}
	key, ok := parsed.(*ecdsa.PrivateKey)
	if !ok {
		return nil, errors.New("apple private key is not ECDSA")
	}
	return key, nil
}

func (c *AppStoreClient) now() time.Time {
	if c != nil && c.Now != nil {
		return c.Now().UTC()
	}
	return time.Now().UTC()
}

func appleAPIHost(environment string) (string, error) {
	switch strings.TrimSpace(environment) {
	case "Sandbox", "sandbox":
		return appleSandboxHost, nil
	case "Production", "production":
		return appleProdHost, nil
	default:
		return "", fmt.Errorf("unknown apple environment %q", environment)
	}
}

func (c *AppStoreClient) GetTransaction(ctx context.Context, environment, transactionID string) (string, error) {
	if c == nil || c.PrivateKey == nil {
		return "", errors.New("apple app store api unavailable")
	}
	transactionID = strings.TrimSpace(transactionID)
	if transactionID == "" {
		return "", errors.New("transaction id required")
	}
	host, err := appleAPIHost(environment)
	if err != nil {
		return "", err
	}
	token, err := c.bearerToken()
	if err != nil {
		return "", err
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, host+"/inApps/v1/transactions/"+transactionID, nil)
	if err != nil {
		return "", err
	}
	req.Header.Set("Authorization", "Bearer "+token)
	req.Header.Set("Accept", "application/json")
	client := c.HTTP
	if client == nil {
		client = http.DefaultClient
	}
	resp, err := client.Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()
	body, err := io.ReadAll(io.LimitReader(resp.Body, 1<<20))
	if err != nil {
		return "", err
	}
	if resp.StatusCode == http.StatusNotFound {
		return "", errAppleTransactionNotFound
	}
	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("apple app store api status %d", resp.StatusCode)
	}
	var parsed appleTransactionInfoResponse
	if err := json.Unmarshal(body, &parsed); err != nil {
		return "", err
	}
	if strings.TrimSpace(parsed.SignedTransactionInfo) == "" {
		return "", errors.New("apple app store api missing signed transaction")
	}
	return parsed.SignedTransactionInfo, nil
}

func (c *AppStoreClient) bearerToken() (string, error) {
	now := c.now()
	header, err := json.Marshal(map[string]string{
		"alg": "ES256",
		"kid": c.KeyID,
		"typ": "JWT",
	})
	if err != nil {
		return "", err
	}
	payload, err := json.Marshal(map[string]any{
		"iss": c.IssuerID,
		"iat": now.Unix(),
		"exp": now.Add(15 * time.Minute).Unix(),
		"aud": "appstoreconnect-v1",
		"bid": c.BundleID,
	})
	if err != nil {
		return "", err
	}
	signing := base64.RawURLEncoding.EncodeToString(header) + "." + base64.RawURLEncoding.EncodeToString(payload)
	sum := sha256.Sum256([]byte(signing))
	r, s, err := ecdsa.Sign(rand.Reader, c.PrivateKey, sum[:])
	if err != nil {
		return "", err
	}
	sig := append(pad32(r), pad32(s)...)
	return signing + "." + base64.RawURLEncoding.EncodeToString(sig), nil
}

func pad32(n *big.Int) []byte {
	out := make([]byte, 32)
	raw := n.Bytes()
	copy(out[32-len(raw):], raw)
	return out
}

var errAppleTransactionNotFound = errors.New("apple transaction not found")
