package catalog

import (
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"
)

func professionalPlan(t *testing.T) PlanView {
	t.Helper()
	raw, err := os.ReadFile(filepath.Join("..", "..", "..", "marketing", "plan-profesional-2.html"))
	if err != nil {
		t.Fatal(err)
	}
	view, err := BuildPlanView(string(raw), PlanLicensee{FirstName: "Test"})
	if err != nil {
		t.Fatal(err)
	}
	return view
}

func TestInlinePartsKeepSpacesAndStyles(t *testing.T) {
	blocks := parseSheetBlocks(`<p><strong>Štart:</strong> vis,
 lakte <b>vystreté</b>.<br><strong>Koniec:</strong> pozri <a href="#x">3.1</a>
 <a href="https://a.sk/x">pravidlá</a> <span class="app-chip"><span class="material-symbols-outlined">play_arrow</span>EMOM</span>
 <span class="source"><button>zdroj</button><span hidden><a href="https://b.sk">Zdroj B</a></span></span></p><p> </p>`)
	want := []PlanBlock{{Type: "paragraph", Parts: []PlanInlinePart{
		{Type: "strong", Text: "Štart:"},
		{Type: "text", Text: " vis, lakte "},
		{Type: "strong", Text: "vystreté"},
		{Type: "text", Text: ".\n"},
		{Type: "strong", Text: "Koniec:"},
		{Type: "text", Text: " pozri 3.1 "},
		{Type: "link", Text: "pravidlá", Links: []PlanLink{{Text: "pravidlá", URL: "https://a.sk/x"}}},
		{Type: "text", Text: " "},
		{Type: "chip", Text: "EMOM"},
		{Type: "text", Text: " "},
		{Type: "source", Text: "zdroj", Links: []PlanLink{{Text: "Zdroj B", URL: "https://b.sk"}}},
	}}}
	if !reflect.DeepEqual(blocks, want) {
		t.Fatalf("got %+v", blocks)
	}
}

func TestListsAndFigures(t *testing.T) {
	blocks := parseSheetBlocks(`<ul><li><strong>Sila</strong> prvá</li><li>Druhá</li></ul>
<ol><li><strong>1.</strong> Vek</li></ol><ol><li>A</li><li>B</li></ol>
<figure><ol><li><img src="img/a.png" alt="Fáza 1"></li></ol><figcaption>Popis</figcaption></figure>`)
	if len(blocks) != 4 {
		t.Fatalf("blocks %+v", blocks)
	}
	if e := blocks[0].Entries; len(e) != 2 || e[0].Marker != "•" || e[0].Parts[0].Type != "strong" {
		t.Fatalf("bullets %+v", e)
	}
	if e := blocks[1].Entries[0]; e.Marker != "1." || len(e.Parts) != 1 || e.Parts[0].Text != "Vek" {
		t.Fatalf("typed number %+v", e)
	}
	if e := blocks[2].Entries; e[1].Marker != "2." {
		t.Fatalf("numbers %+v", e)
	}
	want := PlanBlock{Type: "figure", Text: "Popis", Images: []PlanImage{
		{URL: "https://fitness.petrixon.com/img/a.png", Alt: "Fáza 1"},
	}}
	if !reflect.DeepEqual(blocks[3], want) {
		t.Fatalf("figure %+v", blocks[3])
	}
}

func TestPagesFollowNumberedHeadings(t *testing.T) {
	long := `<p>` + strings.Repeat("slovo ", 300) + `</p>`
	view, err := BuildPlanView(`<main><section id="x"><h2>1. Kapitola</h2><p>Úvod</p>
<h3>1.1 Dlhá</h3>`+long+`<h3>1.1.1 Druhá</h3>`+long+`<h3>Bez čísla</h3><p>Krátky zvyšok</p>
<h3>1.2 Krátka</h3><p>a</p><h3>1.3 Krátka</h3><p>b</p></section></main>`, PlanLicensee{})
	if err != nil {
		t.Fatal(err)
	}
	var got [][]string
	for _, page := range view.Pages {
		var headings []string
		for _, block := range page.Blocks {
			if block.Type == "heading" {
				headings = append(headings, block.Text)
			}
		}
		got = append(got, headings)
	}
	want := [][]string{
		{"1. Kapitola", "1.1 Dlhá"},
		{"1.1.1 Druhá", "Bez čísla"},
		{"1.2 Krátka", "1.3 Krátka"},
	}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("got %v", got)
	}
	if c := view.Chapters[0]; c.StartPage != 0 || c.PageCount != 3 {
		t.Fatalf("chapter %+v", c)
	}
}

// Nothing of the published plan may get lost on the way to the app.
func TestProfessionalPlanIsComplete(t *testing.T) {
	view := professionalPlan(t)
	count := map[string]int{}
	next := 0
	for _, chapter := range view.Chapters {
		if chapter.StartPage != next || chapter.PageCount < 1 {
			t.Fatalf("chapter pages %+v, expected start %d", chapter, next)
		}
		next += chapter.PageCount
	}
	if next != len(view.Pages) || len(view.Chapters) != 16 {
		t.Fatalf("%d chapters over %d of %d pages", len(view.Chapters), next, len(view.Pages))
	}
	for i, page := range view.Pages {
		for _, block := range page.Blocks {
			count[block.Type]++
			count["image"] += len(block.Images)
			for _, row := range block.Rows {
				if len(row) != len(block.Columns) {
					t.Errorf("page %d: row %v under %v", i, row, block.Columns)
				}
			}
			for _, part := range block.Parts {
				count[part.Type]++
				if strings.Contains(part.Text, "play_arrow") {
					t.Errorf("page %d: icon name in %q", i, part.Text)
				}
			}
		}
	}
	for kind, want := range map[string]int{"table": 22, "list": 36, "image": 18} {
		if count[kind] != want {
			t.Errorf("%s: %d, want %d", kind, count[kind], want)
		}
	}
	if count["source"] == 0 || count["strong"] == 0 {
		t.Errorf("inline parts %v", count)
	}
}
