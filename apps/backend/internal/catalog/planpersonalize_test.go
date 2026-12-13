package catalog

import (
	"html"
	"strings"
	"testing"
)

func TestPersonalizePlanForAppPagesAndLicense(t *testing.T) {
	doc := `<!DOCTYPE html><html><head></head><body><header>web</header><main><div>
<header><p class="font-label-caps text-primary">X</p><h1>Title</h1></header>
<section id="a"><h2>A</h2></section>
<section id="b"><h2>B</h2></section>
</div></main><footer>f</footer></body></html>`
	out := PersonalizePlanForApp(doc, PlanLicensee{
		FirstName: "Ján",
		LastName:  "Novák",
		Email:     "jan@example.com",
		UserID:    "uid-1",
	})
	if !strings.Contains(out, `fch-plan-page`) {
		t.Fatal("missing pages")
	}
	if strings.Count(out, `<div class="fch-plan-page">`) != 3 {
		t.Fatalf("expected 3 pages, got %d", strings.Count(out, `<div class="fch-plan-page">`))
	}
	want := html.EscapeString("Licencované pre Ján Novák, jan@example.com")
	if strings.Count(out, want) < 6 {
		t.Fatalf("license should appear top+bottom on each page: %d", strings.Count(out, want))
	}
	if strings.Contains(out, "<main") {
		t.Fatal("main should be replaced")
	}
}

func TestLicenseLineOmitEmptyNameAndUserID(t *testing.T) {
	got := licenseLine(PlanLicensee{Email: "a@b.cz"})
	if got != "Licencované pre a@b.cz" {
		t.Fatalf("got %q", got)
	}
	if strings.Contains(got, "—") {
		t.Fatal("no placeholder dash")
	}
	got = licenseLine(PlanLicensee{FirstName: "Ján", LastName: "Novák", Email: "a@b.cz", UserID: "hide-me"})
	if got != "Licencované pre Ján Novák, a@b.cz" {
		t.Fatalf("got %q", got)
	}
}