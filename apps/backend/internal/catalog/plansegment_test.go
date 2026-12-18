package catalog

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestSegmentByPlanWrapBlocksSplitsRows(t *testing.T) {
	rows := ""
	for i := 1; i <= 7; i++ {
		rows += "<tr><td>" + string(rune('0'+i)) + "</td></tr>"
	}
	section := `<section id="x"><h2>Tabuľka</h2><p>Úvod</p>` +
		`<div class="plan-wrap"><table class="plan-table"><thead><tr><th>A</th></tr></thead><tbody>` +
		rows + `</tbody></table></div></section>`
	sheets := segmentSection(section)
	if len(sheets) != 2 {
		t.Fatalf("expected 2 sheets for 7 rows, got %d", len(sheets))
	}
	if !strings.Contains(sheets[0], "Úvod") {
		t.Fatal("first sheet should include preamble")
	}
	bodyRows := func(sheet string) int {
		i := strings.Index(sheet, "<tbody>")
		j := strings.Index(sheet, "</tbody>")
		if i < 0 || j < 0 {
			return 0
		}
		return strings.Count(sheet[i:j], "<tr>")
	}
	if bodyRows(sheets[0]) != 5 {
		t.Fatalf("first sheet expected 5 body rows, got %d", bodyRows(sheets[0]))
	}
	if bodyRows(sheets[1]) != 2 {
		t.Fatalf("second sheet expected 2 body rows, got %d", bodyRows(sheets[1]))
	}
}

func TestProfessionalPlanSegmentsIntoManySheets(t *testing.T) {
	webRoot := filepath.Join("..", "..", "..", "marketing")
	raw, err := os.ReadFile(filepath.Join(webRoot, "plan-profesional-2.html"))
	if err != nil {
		t.Fatal(err)
	}
	doc := string(raw)
	open := mainTagRe.FindStringIndex(doc)
	close := mainCloseRe.FindStringIndex(doc[open[1]:])
	if open == nil || close == nil {
		t.Fatal("main missing")
	}
	inner := strings.TrimSpace(doc[open[1] : open[1]+close[0]])
	sheets := segmentMainIntoSheets(inner)
	if len(sheets) < 12 {
		t.Fatalf("expected many fixed pages, got %d", len(sheets))
	}
	for i, s := range sheets {
		if !strings.Contains(s, "plan-sheet-frame") {
			t.Fatalf("sheet %d missing frame", i)
		}
	}
}

func TestSegmentIDArticles(t *testing.T) {
	section := `<section id="t"><h2>Tréningy</h2>` +
		`<article id="a"><h3>A</h3></article>` +
		`<article id="b"><h3>B</h3></article></section>`
	sheets := segmentSection(section)
	if len(sheets) != 2 {
		t.Fatalf("expected 2 sheets, got %d", len(sheets))
	}
	if !strings.Contains(sheets[0], "Tréningy") {
		t.Fatal("intro on first sheet")
	}
}