package catalog

import "testing"

func TestBuildPlanViewAIChangeHighlight(t *testing.T) {
	html := `<main><div class="max-w-7xl">
<section id="ucel"><h2>Test</h2>
<p class="ai-change">Nový odsek.</p>
<p>Pôvodný <span class="ai-change">doplnok</span> koniec.</p>
<h3 class="ai-change">Nový nadpis</h3>
</section></div></main>`
	view, err := BuildPlanView(html, PlanLicensee{FirstName: "Test", Email: "t@example.com"})
	if err != nil {
		t.Fatal(err)
	}
	if len(view.Pages) == 0 {
		t.Fatal("no pages")
	}
	foundHighlight := false
	foundChangePart := false
	for _, page := range view.Pages {
		for _, b := range page.Blocks {
			if b.Highlight {
				foundHighlight = true
			}
			for _, p := range b.Parts {
				if p.Type == "change" {
					foundChangePart = true
				}
			}
		}
	}
	if !foundHighlight {
		t.Error("expected block highlight from p.ai-change or h3.ai-change")
	}
	if !foundChangePart {
		t.Error("expected inline part type change from span.ai-change")
	}
}