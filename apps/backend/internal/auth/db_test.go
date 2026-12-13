package auth

import (
	"os"
	"strings"
	"testing"
)

func TestDatabasePathIsNotProduction(t *testing.T) {
	dsn := os.Getenv("AUTH_TEST_DSN")
	if dsn == "" {
		t.Skip("AUTH_TEST_DSN is not set; password, code, and token checks run without MySQL")
	}
	if strings.Contains(dsn, "/fch?") || strings.HasSuffix(dsn, "/fch") {
		t.Fatal("AUTH_TEST_DSN must not point at the fch database")
	}
}
