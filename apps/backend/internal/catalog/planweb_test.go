package catalog

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestPersonalizePlanForWebMarksEveryChapter(t *testing.T) {
	for _, name := range []string{"plan-profesional-2.html", filepath.Join("ru", "plan-profesional-2.html")} {
		raw, err := os.ReadFile(filepath.Join("..", "..", "..", "marketing", name))
		if err != nil {
			t.Fatal(err)
		}
		plan := string(raw)
		out := PersonalizePlanForWeb(plan, PlanLicensee{FirstName: "Eva", LastName: "<b>Nová</b>", Email: "eva@example.com"},
			PlanWebLink{Label: "RU", URL: "/x?sig=1&lang=ru"})
		sections := strings.Count(plan, "<section ")
		if sections != 15 {
			t.Fatalf("%s: %d sections", name, sections)
		}
		if got := strings.Count(out, `<div class="fch-license">`); got != sections+2 {
			t.Fatalf("%s: %d license lines", name, got)
		}
		if strings.Contains(out, "<b>Nová</b>") || !strings.Contains(out, "Eva &lt;b&gt;Nová&lt;/b&gt;, eva@example.com") {
			t.Fatalf("%s: the buyer must be shown escaped", name)
		}
		if !strings.Contains(out, `href="/x?sig=1&amp;lang=ru"`) || !strings.Contains(out, `content="noindex, nofollow"`) {
			t.Fatalf("%s: missing language link or robots rule", name)
		}
		if strings.Count(out, "<section ") != sections || !strings.HasSuffix(out, "</html>") {
			t.Fatalf("%s: the text changed", name)
		}
	}
}

func TestProgramHasNoCalculator(t *testing.T) {
	for _, name := range []string{"plan-profesional-2.html", filepath.Join("ru", "plan-profesional-2.html")} {
		raw, err := os.ReadFile(filepath.Join("..", "..", "..", "marketing", name))
		if err != nil {
			t.Fatal(err)
		}
		for _, part := range []string{"plan-months", "plan-form", `id="periodizacia-09"`, `id="plan-strength"`} {
			if strings.Contains(string(raw), part) {
				t.Errorf("%s still has %s", name, part)
			}
		}
		if !strings.Contains(string(raw), "Plán na mieru") && !strings.Contains(string(raw), "Персональный план") {
			t.Errorf("%s does not name the personalized plan", name)
		}
	}
}
