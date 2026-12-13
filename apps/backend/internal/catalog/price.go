package catalog

import (
	"fmt"
	"strconv"
	"strings"
)

// ParseEUR reads a euro amount and returns cents. "29", "29.00" and "29,99" are accepted.
func ParseEUR(raw string) (int, error) {
	raw = strings.TrimSpace(strings.ReplaceAll(raw, ",", "."))
	if raw == "" {
		return 0, fmt.Errorf("price is required")
	}
	parts := strings.Split(raw, ".")
	if len(parts) > 2 {
		return 0, fmt.Errorf("invalid price")
	}
	euros, err := strconv.Atoi(parts[0])
	if err != nil || euros < 0 {
		return 0, fmt.Errorf("invalid price")
	}
	cents := 0
	if len(parts) == 2 {
		frac := parts[1]
		if len(frac) == 1 {
			frac += "0"
		}
		if len(frac) != 2 {
			return 0, fmt.Errorf("invalid price")
		}
		cents, err = strconv.Atoi(frac)
		if err != nil {
			return 0, fmt.Errorf("invalid price")
		}
	}
	return euros*100 + cents, nil
}

func FormatEUR(minor int) string {
	sign := ""
	if minor < 0 {
		sign = "-"
		minor = -minor
	}
	return fmt.Sprintf("%s%d.%02d", sign, minor/100, minor%100)
}
