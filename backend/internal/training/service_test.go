package training

import "testing"

func TestNormalizeKindKeepsStrength(t *testing.T) {
	if got := normalizeKind("strength"); got != "strength" {
		t.Fatalf("strength stored as %q", got)
	}
	if got := normalizeKind("nope"); got != "gold" {
		t.Fatalf("unknown kind stored as %q", got)
	}
}
