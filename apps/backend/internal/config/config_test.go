package config

import "testing"

func TestLoadDefaultsToDev(t *testing.T) {
	t.Setenv("APP_ENV", "")
	t.Setenv("DATABASE_DSN", "user:pass@tcp(127.0.0.1:3306)/fch")
	t.Setenv("DEVICE_ID_HMAC_KEY", "secret")
	t.Setenv("PUBLIC_BASE_URL", "")

	cfg, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if cfg.Environment != "dev" {
		t.Fatalf("environment = %q", cfg.Environment)
	}
	if cfg.PublicBaseURL != "https://fitness.petrixon.com" {
		t.Fatalf("public base url = %q", cfg.PublicBaseURL)
	}
	if len(cfg.LegacyReturnHosts) != 2 {
		t.Fatalf("legacy return hosts = %v", cfg.LegacyReturnHosts)
	}
	if cfg.AppleBundleID != "com.petrixon.fch" {
		t.Fatalf("apple bundle id = %q", cfg.AppleBundleID)
	}
	if cfg.AppleStoreEnvironment != "Sandbox" {
		t.Fatalf("apple store environment = %q", cfg.AppleStoreEnvironment)
	}
}

func TestLoadProdDefaultsAppleStoreToProduction(t *testing.T) {
	t.Setenv("APP_ENV", "prod")
	t.Setenv("DATABASE_DSN", "user:pass@tcp(127.0.0.1:3306)/fch")
	t.Setenv("DEVICE_ID_HMAC_KEY", "secret")
	t.Setenv("APPLE_STORE_ENVIRONMENT", "")

	cfg, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if cfg.AppleStoreEnvironment != "Production" {
		t.Fatalf("apple store environment = %q", cfg.AppleStoreEnvironment)
	}
}

func TestLoadReviewLogin(t *testing.T) {
	t.Setenv("APP_ENV", "prod")
	t.Setenv("DATABASE_DSN", "user:pass@tcp(127.0.0.1:3306)/fch")
	t.Setenv("DEVICE_ID_HMAC_KEY", "secret")
	t.Setenv("APPLE_REVIEW_EMAIL", "Test-Premium@Petrixon.com")
	t.Setenv("APPLE_REVIEW_CODE", "246810")

	cfg, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if cfg.AppleReviewEmail != "test-premium@petrixon.com" || cfg.AppleReviewCode != "246810" {
		t.Fatalf("review login = %q %q", cfg.AppleReviewEmail, cfg.AppleReviewCode)
	}
}

func TestLoadRejectsIncompleteReviewLogin(t *testing.T) {
	t.Setenv("APP_ENV", "prod")
	t.Setenv("DATABASE_DSN", "user:pass@tcp(127.0.0.1:3306)/fch")
	t.Setenv("DEVICE_ID_HMAC_KEY", "secret")
	t.Setenv("APPLE_REVIEW_EMAIL", "test-premium@petrixon.com")
	t.Setenv("APPLE_REVIEW_CODE", "12")

	if _, err := Load(); err == nil {
		t.Fatal("expected error")
	}
}

func TestLoadRejectsUnknownEnvironment(t *testing.T) {
	t.Setenv("APP_ENV", "staging")
	t.Setenv("DATABASE_DSN", "user:pass@tcp(127.0.0.1:3306)/fch")
	t.Setenv("DEVICE_ID_HMAC_KEY", "secret")

	if _, err := Load(); err == nil {
		t.Fatal("expected error")
	}
}
