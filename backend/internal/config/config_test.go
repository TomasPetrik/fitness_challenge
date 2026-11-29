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
	if cfg.PublicBaseURL != "https://vorkaut.com" {
		t.Fatalf("public base url = %q", cfg.PublicBaseURL)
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
