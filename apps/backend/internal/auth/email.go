package auth

import (
	"net/mail"
	"strings"
)

func NormalizeEmail(raw string) (string, error) {
	parsed, err := mail.ParseAddress(strings.TrimSpace(raw))
	if err != nil {
		return "", err
	}
	address := strings.ToLower(strings.TrimSpace(parsed.Address))
	if len(address) < 3 || len(address) > 255 || !strings.Contains(address, "@") {
		return "", errInvalidEmail
	}
	return address, nil
}
