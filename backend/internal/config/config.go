package config

import (
	"fmt"
	"os"
)

type Config struct {
	Environment     string
	HTTPAddr        string
	DatabaseDSN     string
	PublicBaseURL   string
	DeviceIDHMACKey []byte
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
		PublicBaseURL: getenv("PUBLIC_BASE_URL", "https://vorkaut.com"),
	}
	key := os.Getenv("DEVICE_ID_HMAC_KEY")
	if key == "" {
		return Config{}, fmt.Errorf("DEVICE_ID_HMAC_KEY is required")
	}
	if cfg.DatabaseDSN == "" {
		return Config{}, fmt.Errorf("DATABASE_DSN is required")
	}
	cfg.DeviceIDHMACKey = []byte(key)
	return cfg, nil
}

func getenv(key, fallback string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return fallback
}
