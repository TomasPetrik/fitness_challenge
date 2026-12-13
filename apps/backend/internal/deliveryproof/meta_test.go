package deliveryproof

import "testing"

func TestSafeMetadataDropsSecrets(t *testing.T) {
	out := SafeMetadata(map[string]any{
		"provider_message_id": "re_123",
		"password_reset":      "secret",
		"card_pan":            "4111",
		"note":                "ok",
	})
	if out["password_reset"] != nil || out["card_pan"] != nil {
		t.Fatal("sensitive keys must be removed")
	}
	if out["provider_message_id"] != "re_123" || out["note"] != "ok" {
		t.Fatalf("unexpected safe metadata: %#v", out)
	}
}