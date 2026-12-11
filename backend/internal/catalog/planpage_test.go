package catalog

import "testing"

func TestNormalizePlanSlug(t *testing.T) {
	got, err := NormalizePlanSlug(" Plan-Profesional.HTML ")
	if err != nil || got != "plan-profesional" {
		t.Fatalf("got %q err %v", got, err)
	}
	if _, err := NormalizePlanSlug("bad_slug"); err == nil {
		t.Fatal("expected error")
	}
}