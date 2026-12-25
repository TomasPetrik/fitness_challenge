package training

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
)

// TrainingSyncDigest fingerprints the API row the list handler would return,
// including samples. Mobile compares this to decide whether a full fetch is needed.
func TrainingSyncDigest(row map[string]any) string {
	raw, err := json.Marshal(row)
	if err != nil {
		return ""
	}
	sum := sha256.Sum256(raw)
	return hex.EncodeToString(sum[:])
}
