package deliveryproof

import (
	"encoding/json"
	"strings"
)

// SafeMetadata drops keys that must never be stored (card numbers, secrets, full tokens).
func SafeMetadata(in map[string]any) map[string]any {
	if len(in) == 0 {
		return nil
	}
	out := make(map[string]any, len(in))
	for key, value := range in {
		lower := strings.ToLower(key)
		if strings.Contains(lower, "password") ||
			strings.Contains(lower, "card") ||
			strings.Contains(lower, "pan") ||
			strings.Contains(lower, "cvv") ||
			strings.Contains(lower, "token") && !strings.Contains(lower, "provider") {
			continue
		}
		switch v := value.(type) {
		case string:
			if redacted, skip := scrubString(v); skip {
				continue
			} else if redacted != "" {
				out[key] = redacted
			} else {
				out[key] = v
			}
		default:
			out[key] = value
		}
	}
	if len(out) == 0 {
		return nil
	}
	return out
}

// scrubString returns (replacement, skip). skip means drop the field entirely.
func scrubString(value string) (string, bool) {
	value = strings.TrimSpace(value)
	if value == "" {
		return "", true
	}
	lower := strings.ToLower(value)
	if strings.Contains(lower, "password") || strings.Contains(lower, "bearer ") {
		return "", true
	}
	if len(value) > 512 {
		return "[truncated]", false
	}
	return "", false
}

func marshalMeta(in map[string]any) ([]byte, error) {
	safe := SafeMetadata(in)
	if safe == nil {
		return nil, nil
	}
	return json.Marshal(safe)
}