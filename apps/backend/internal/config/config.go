package config

import (
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"
)

type Config struct {
	Environment                   string
	HTTPAddr                      string
	DatabaseDSN                   string
	PublicBaseURL                 string
	LegacyReturnHosts             []string
	DeviceIDHMACKey               []byte
	JWTSecret                     []byte
	AccessTTL                     time.Duration
	RefreshTTL                    time.Duration
	OTPTTL                        time.Duration
	OTPMaxAttempts                int
	OTPCooldown                   time.Duration
	EmailProvider                 string
	EmailAPIKey                   string
	EmailFrom                     string
	EmailFromName                 string
	EmailReplyTo                  string
	ProgramsDir                   string
	WebRoot                       string
	GoPayProdGoID                 string
	GoPayProdClientID             string
	GoPayProdClientSecret         string
	GoPaySandboxGoID              string
	GoPaySandboxClientID          string
	GoPaySandboxClientSecret      string
	GoPaySandboxGrantEntitlements bool
	GooglePlayPackage             string
	GooglePlayCreds               string
	AppleBundleID                 string
	AppleIssuerID                 string
	AppleKeyID                    string
	ApplePrivateKeyFile           string
	ApplePrivateKey               string
	AppleStoreEnvironment         string
	AppleAcceptSandbox            bool
	AppleReviewEmail              string
	AppleReviewCode               string
}

func Load() (Config, error) {
	env := getenv("APP_ENV", "dev")
	if env != "dev" && env != "prod" {
		return Config{}, fmt.Errorf("APP_ENV must be dev or prod")
	}
	cfg := Config{
		Environment:   env,
		HTTPAddr:      getenv("HTTP_ADDR", "127.0.0.1:8092"),
		DatabaseDSN:   os.Getenv("DATABASE_DSN"),
		PublicBaseURL: getenv("PUBLIC_BASE_URL", "https://fitness.petrixon.com"),
	}
	cfg.LegacyReturnHosts = splitHosts(getenv("LEGACY_RETURN_HOSTS", "vorkaut.com,www.vorkaut.com"))
	key := os.Getenv("DEVICE_ID_HMAC_KEY")
	if key == "" {
		return Config{}, fmt.Errorf("DEVICE_ID_HMAC_KEY is required")
	}
	if cfg.DatabaseDSN == "" {
		return Config{}, fmt.Errorf("DATABASE_DSN is required")
	}
	cfg.DeviceIDHMACKey = []byte(key)
	if secret := os.Getenv("JWT_ACCESS_SECRET"); secret != "" {
		cfg.JWTSecret = []byte(secret)
	}
	cfg.AccessTTL = durationEnv("JWT_ACCESS_EXPIRATION", 15*time.Minute)
	days := intEnv("REFRESH_TOKEN_EXPIRATION_DAYS", 30)
	cfg.RefreshTTL = time.Duration(days) * 24 * time.Hour
	cfg.OTPTTL = time.Duration(intEnv("OTP_EXPIRATION_MINUTES", 5)) * time.Minute
	cfg.OTPMaxAttempts = intEnv("OTP_MAX_ATTEMPTS", 5)
	cfg.OTPCooldown = time.Duration(intEnv("OTP_RESEND_COOLDOWN_SECONDS", 60)) * time.Second
	cfg.EmailProvider = getenv("EMAIL_PROVIDER", "log")
	cfg.EmailAPIKey = os.Getenv("EMAIL_API_KEY")
	cfg.EmailFrom = getenv("EMAIL_FROM_ADDRESS", "verification@fitness.petrixon.com")
	cfg.EmailFromName = getenv("EMAIL_FROM_NAME", "PETRIK FITNESS CHALLENGE")
	cfg.EmailReplyTo = os.Getenv("EMAIL_REPLY_TO")
	cfg.ProgramsDir = getenv("PROGRAMS_DIR", "/var/lib/fch-api/programs")
	cfg.WebRoot = os.Getenv("WEB_ROOT")
	cfg.GoPayProdGoID = os.Getenv("GOPAY_PROD_GOID")
	cfg.GoPayProdClientID = os.Getenv("GOPAY_PROD_CLIENT_ID")
	cfg.GoPayProdClientSecret = os.Getenv("GOPAY_PROD_CLIENT_SECRET")
	cfg.GoPaySandboxGoID = os.Getenv("GOPAY_SANDBOX_GOID")
	cfg.GoPaySandboxClientID = os.Getenv("GOPAY_SANDBOX_CLIENT_ID")
	cfg.GoPaySandboxClientSecret = os.Getenv("GOPAY_SANDBOX_CLIENT_SECRET")
	cfg.GoPaySandboxGrantEntitlements = strings.EqualFold(os.Getenv("GOPAY_SANDBOX_GRANT_ENTITLEMENTS"), "true")
	cfg.GooglePlayPackage = getenv("GOOGLE_PLAY_PACKAGE", "com.petrixon.fch")
	cfg.GooglePlayCreds = os.Getenv("GOOGLE_PLAY_SERVICE_ACCOUNT_FILE")
	cfg.AppleBundleID = getenv("APPLE_BUNDLE_ID", "com.petrixon.fch")
	cfg.AppleIssuerID = os.Getenv("APPLE_ISSUER_ID")
	cfg.AppleKeyID = os.Getenv("APPLE_KEY_ID")
	cfg.ApplePrivateKeyFile = os.Getenv("APPLE_PRIVATE_KEY_FILE")
	cfg.ApplePrivateKey = os.Getenv("APPLE_PRIVATE_KEY")
	defaultAppleEnv := "Sandbox"
	if env == "prod" {
		defaultAppleEnv = "Production"
	}
	cfg.AppleStoreEnvironment = getenv("APPLE_STORE_ENVIRONMENT", defaultAppleEnv)
	if cfg.AppleStoreEnvironment != "Sandbox" && cfg.AppleStoreEnvironment != "Production" {
		return Config{}, fmt.Errorf("APPLE_STORE_ENVIRONMENT must be Sandbox or Production")
	}
	cfg.AppleAcceptSandbox = strings.EqualFold(os.Getenv("APPLE_ACCEPT_SANDBOX"), "true")
	if cfg.Environment == "dev" {
		cfg.AppleAcceptSandbox = true
	}
	cfg.AppleReviewEmail = strings.ToLower(strings.TrimSpace(os.Getenv("APPLE_REVIEW_EMAIL")))
	cfg.AppleReviewCode = strings.TrimSpace(os.Getenv("APPLE_REVIEW_CODE"))
	if cfg.AppleReviewEmail != "" || cfg.AppleReviewCode != "" {
		if cfg.AppleReviewEmail == "" || !sixDigits(cfg.AppleReviewCode) {
			return Config{}, fmt.Errorf("APPLE_REVIEW_EMAIL and a 6-digit APPLE_REVIEW_CODE must both be set")
		}
	}
	return cfg, nil
}

func sixDigits(value string) bool {
	if len(value) != 6 {
		return false
	}
	for _, r := range value {
		if r < '0' || r > '9' {
			return false
		}
	}
	return true
}

func durationEnv(key string, fallback time.Duration) time.Duration {
	raw := os.Getenv(key)
	if raw == "" {
		return fallback
	}
	parsed, err := time.ParseDuration(raw)
	if err != nil || parsed <= 0 {
		return fallback
	}
	return parsed
}

func intEnv(key string, fallback int) int {
	raw := os.Getenv(key)
	if raw == "" {
		return fallback
	}
	parsed, err := strconv.Atoi(raw)
	if err != nil || parsed <= 0 {
		return fallback
	}
	return parsed
}

func getenv(key, fallback string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return fallback
}

func splitHosts(raw string) []string {
	parts := strings.Split(raw, ",")
	out := make([]string, 0, len(parts))
	for _, part := range parts {
		host := strings.TrimSpace(part)
		if host != "" {
			out = append(out, host)
		}
	}
	return out
}
