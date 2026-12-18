package catalog

import (
	"os"
	"path/filepath"
	"testing"
)

func TestBuildPlanViewProfessionalPlan(t *testing.T) {
	webRoot := filepath.Join("..", "..", "..", "marketing")
	raw, err := os.ReadFile(filepath.Join(webRoot, "plan-profesional-2.html"))
	if err != nil {
		t.Fatal(err)
	}
	view, err := BuildPlanView(string(raw), PlanLicensee{
		FirstName: "Ján",
		LastName:  "Novák",
		Email:     "jan@example.com",
	})
	if err != nil {
		t.Fatal(err)
	}
	if view.Title == "" {
		t.Fatal("missing title")
	}
	if len(view.Pages) < 12 {
		t.Fatalf("expected many pages, got %d", len(view.Pages))
	}
	if view.License != "Licencované pre Ján Novák, jan@example.com" {
		t.Fatalf("license %q", view.License)
	}
	var tables int
	for _, p := range view.Pages {
		for _, b := range p.Blocks {
			if b.Type == "table" {
				tables++
			}
		}
	}
	if tables < 5 {
		t.Fatalf("expected tables in plan, got %d", tables)
	}
	if len(view.Chapters) < 5 {
		t.Fatalf("expected chapters, got %d", len(view.Chapters))
	}
}