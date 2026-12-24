package catalog

import (
	"errors"
	"regexp"
	"strings"

	"golang.org/x/net/html"
)

// PlanView is the in-app training plan (native UI, not WebView).
// JSON shape: packages/contracts/training-plan-view.schema.json
type PlanView struct {
	Title    string        `json:"title"`
	License  string        `json:"license"`
	Chapters []PlanChapter `json:"chapters"`
	Pages    []PlanPage    `json:"pages"`
}

// PlanChapter is a TOC segment on the vertical chapter rail.
type PlanChapter struct {
	ID        string `json:"id"`
	Title     string `json:"title"`
	Group     int    `json:"group"`
	StartPage int    `json:"start_page"`
	PageCount int    `json:"page_count"`
}

// PlanPage is one full-screen page in the plan reader.
type PlanPage struct {
	Blocks []PlanBlock `json:"blocks"`
}

// PlanBlock is a single content unit rendered by the app.
type PlanBlock struct {
	Type      string           `json:"type"`
	Level     int              `json:"level,omitempty"`
	Text      string           `json:"text,omitempty"`
	Title     string           `json:"title,omitempty"`
	Items     []string         `json:"items,omitempty"`
	Columns   []string         `json:"columns,omitempty"`
	Rows      [][]string       `json:"rows,omitempty"`
	Parts     []PlanInlinePart `json:"parts,omitempty"`
	Entries   []PlanListEntry  `json:"entries,omitempty"`
	Images    []PlanImage      `json:"images,omitempty"`
	Highlight bool             `json:"highlight,omitempty"`
}

// PlanInlinePart is a text run, app chip, link, or source label inside a
// paragraph. Text keeps the spaces around it, so the parts join as they are.
type PlanInlinePart struct {
	Type  string     `json:"type"`
	Text  string     `json:"text"`
	Links []PlanLink `json:"links,omitempty"`
}

// PlanLink is a web address behind a link or a source label.
type PlanLink struct {
	Text string `json:"text"`
	URL  string `json:"url"`
}

// PlanListEntry is one line of a list with its bullet or number.
type PlanListEntry struct {
	Marker string           `json:"marker"`
	Parts  []PlanInlinePart `json:"parts"`
}

// PlanImage is one picture of a figure. The pictures of a figure form a row.
type PlanImage struct {
	URL string `json:"url"`
	Alt string `json:"alt,omitempty"`
}

var planH1Re = regexp.MustCompile(`(?is)<h1[^>]*>(.*?)</h1>`)

// BuildPlanView segments plan HTML into pages and structured blocks.
func BuildPlanView(planHTML string, lic PlanLicensee) (PlanView, error) {
	planHTML = strings.TrimSpace(planHTML)
	if planHTML == "" {
		return PlanView{}, errors.New("empty plan")
	}
	view := PlanView{License: licenseLine(lic)}

	mainOpen := mainTagRe.FindStringIndex(planHTML)
	if mainOpen == nil {
		view.Pages = []PlanPage{{Blocks: parseSheetBlocks(planHTML)}}
		return view, nil
	}
	afterOpen := mainOpen[1]
	closeIdx := mainCloseRe.FindStringIndex(planHTML[afterOpen:])
	if closeIdx == nil {
		view.Pages = []PlanPage{{Blocks: parseSheetBlocks(planHTML)}}
		return view, nil
	}
	mainInner := strings.TrimSpace(planHTML[afterOpen : afterOpen+closeIdx[0]])
	view.Title = extractPlanTitle(mainInner)
	view.Pages, view.Chapters = buildPagesAndChapters(mainInner, view.Title)
	if len(view.Pages) == 0 {
		view.Pages = []PlanPage{{Blocks: parseSheetBlocks(mainInner)}}
		view.Chapters = []PlanChapter{{
			ID: "intro", Title: fallbackChapterTitle(view.Title), Group: 0,
			StartPage: 0, PageCount: 1,
		}}
	}
	return view, nil
}

func buildPagesAndChapters(mainInner, planTitle string) ([]PlanPage, []PlanChapter) {
	loc := sectionRe.FindAllStringIndex(mainInner, -1)
	var pages []PlanPage
	var chapters []PlanChapter
	pageIdx := 0

	appendSheets := func(id, title string, group int, sheets []string) {
		if len(sheets) == 0 {
			return
		}
		start := pageIdx
		for _, sheet := range sheets {
			blocks := parseSheetBlocks(unwrapPlanSheet(sheet))
			if len(blocks) == 0 {
				continue
			}
			pages = append(pages, PlanPage{Blocks: blocks})
			pageIdx++
		}
		count := pageIdx - start
		if count == 0 {
			return
		}
		if title == "" {
			title = id
		}
		chapters = append(chapters, PlanChapter{
			ID: id, Title: title, Group: group,
			StartPage: start, PageCount: count,
		})
	}

	if len(loc) == 0 {
		appendSheets("intro", fallbackChapterTitle(planTitle), 0,
			[]string{wrapPlanSheet(mainInner)})
		return pages, chapters
	}

	prefix := strings.TrimSpace(mainInner[:loc[0][0]])
	if prefix != "" {
		introTitle := fallbackChapterTitle(planTitle)
		appendSheets("intro", introTitle, 0,
			[]string{wrapPlanSheet(compactHero(prefix))})
	}

	// Plans with numbered headings (1.1, A.1) are paged by them. The others
	// keep the split by tables and articles.
	numbered := numberedHeadingRe.MatchString(mainInner)
	for _, span := range loc {
		section := mainInner[span[0]:span[1]]
		id := sectionID(section)
		title := normSpace(html.UnescapeString(sectionHeading(section)))
		group := planChapterGroup(id, section)
		if !numbered {
			appendSheets(id, title, group, segmentSection(section))
			continue
		}
		sectionPages := pagesByHeading(parseSheetBlocks(section))
		if len(sectionPages) == 0 {
			continue
		}
		chapters = append(chapters, PlanChapter{
			ID: id, Title: title, Group: group,
			StartPage: pageIdx, PageCount: len(sectionPages),
		})
		pages = append(pages, sectionPages...)
		pageIdx += len(sectionPages)
	}
	return pages, chapters
}

func fallbackChapterTitle(planTitle string) string {
	if t := strings.TrimSpace(planTitle); t != "" {
		return t
	}
	return "Úvod"
}

var sectionIDRe = regexp.MustCompile(`(?is)<section\b[^>]*\sid="([^"]+)"`)

func sectionID(section string) string {
	m := sectionIDRe.FindStringSubmatch(section)
	if len(m) < 2 {
		return "section"
	}
	return m[1]
}

// planChapterGroup picks a color ring (0–6) for the chapter rail.
func planChapterGroup(sectionID, section string) int {
	// 0 gray, 1 purple, 2 green, 3 yellow, 4 red, 5 brown, 6 violet
	switch sectionID {
	case "ucel", "piliere":
		return 1
	case "cviky", "rozvoj":
		return 2
	case "subezne", "dlzka", "pred":
		return 3
	case "treningy":
		return 4
	case "regeneracia", "vyziva", "vybavenie":
		return 5
	case "protokoly":
		return 6
	case "uvod-filozofia", "system-preverovania-vykonnosti-sportovca", "vstupna-diagnostika":
		return 1
	case "referencne-cviky":
		return 2
	case "zaklady-pripravy", "periodizacia", "personalizovany-plan":
		return 3
	case "silova-priprava", "silova-vytrvalost", "dynamika-vybuchnost", "kondicna-priprava", "styri-piliere":
		return 4
	case "mobilita-prevencia", "rozcvička-priprava", "podporna-priprava", "regeneracia-unava", "sportova-vyziva", "psychicka-priprava":
		return 5
	case "progres-vyhodnotenie", "sutazny-rezim", "zaverecne-testovanie", "priloha-testy", "priloha-ifbb", "priloha-cviky", "priloha-vyziva", "priloha-slovnik", "priloha-zaznamy":
		return 6
	default:
		if strings.Contains(section, "plan-table") || strings.Contains(section, "plan-wrap") {
			return 6
		}
		return 1
	}
}

func extractPlanTitle(mainInner string) string {
	loc := sectionRe.FindAllStringIndex(mainInner, -1)
	prefix := mainInner
	if len(loc) > 0 {
		prefix = mainInner[:loc[0][0]]
	}
	m := planH1Re.FindStringSubmatch(prefix)
	if len(m) < 2 {
		return ""
	}
	return normSpace(html.UnescapeString(stripTags(m[1])))
}

func unwrapPlanSheet(sheet string) string {
	const pre = `<article class="plan-sheet"><div class="plan-sheet-frame">`
	const suf = `</div></article>`
	sheet = strings.TrimSpace(sheet)
	if strings.HasPrefix(sheet, pre) && strings.HasSuffix(sheet, suf) {
		return sheet[len(pre) : len(sheet)-len(suf)]
	}
	return sheet
}

func parseSheetBlocks(fragment string) []PlanBlock {
	fragment = strings.TrimSpace(fragment)
	if fragment == "" {
		return nil
	}
	doc, err := html.Parse(strings.NewReader("<div id=\"fch-root\">" + fragment + "</div>"))
	if err != nil {
		return []PlanBlock{{Type: "paragraph", Text: stripTags(fragment)}}
	}
	root := findElementByID(doc, "fch-root")
	if root == nil {
		return nil
	}
	var blocks []PlanBlock
	for n := root.FirstChild; n != nil; n = n.NextSibling {
		blocks = append(blocks, collectBlocks(n)...)
	}
	return blocks
}

func collectBlocks(n *html.Node) []PlanBlock {
	if n == nil {
		return nil
	}
	if n.Type != html.ElementNode {
		return nil
	}
	switch n.Data {
	case "h1", "h2", "h3", "h4":
		block := PlanBlock{Type: "heading", Level: headingLevel(n.Data), Text: textContent(n)}
		if hasClass(n, "ai-change") {
			block.Highlight = true
		}
		return []PlanBlock{block}
	case "p":
		if hasClass(n, "plan-sheet-cont") {
			return []PlanBlock{{Type: "continuation", Text: textContent(n)}}
		}
		block := paragraphBlock(n, hasClass(n, "ai-change"))
		if block.Text == "" && len(block.Parts) == 0 {
			return nil
		}
		return []PlanBlock{block}
	case "table":
		return []PlanBlock{tableBlock(n)}
	case "ul", "ol":
		return listBlocks(n)
	case "figure":
		return figureBlocks(n)
	case "summary":
		return []PlanBlock{{Type: "heading", Level: minorHeadingLevel, Text: textContent(n)}}
	case "article":
		if isPlanCard(n) {
			return []PlanBlock{cardBlock(n)}
		}
		var out []PlanBlock
		for c := n.FirstChild; c != nil; c = c.NextSibling {
			out = append(out, collectBlocks(c)...)
		}
		return out
	case "header":
		var out []PlanBlock
		for c := n.FirstChild; c != nil; c = c.NextSibling {
			if c.Type == html.ElementNode && c.Data == "p" &&
				(hasClass(c, "font-label-caps") || hasClass(c, "text-primary")) {
				continue
			}
			out = append(out, collectBlocks(c)...)
		}
		return out
	case "div":
		if hasClass(n, "fill") {
			t := textContent(n)
			if t == "" {
				t = "—"
			}
			return []PlanBlock{{Type: "placeholder", Text: t}}
		}
		if hasClass(n, "plan-wrap") {
			for c := n.FirstChild; c != nil; c = c.NextSibling {
				if c.Type == html.ElementNode && c.Data == "table" {
					return []PlanBlock{tableBlock(c)}
				}
			}
		}
		var out []PlanBlock
		for c := n.FirstChild; c != nil; c = c.NextSibling {
			out = append(out, collectBlocks(c)...)
		}
		return out
	case "nav":
		return nil
	default:
		var out []PlanBlock
		for c := n.FirstChild; c != nil; c = c.NextSibling {
			out = append(out, collectBlocks(c)...)
		}
		return out
	}
}

func paragraphBlock(n *html.Node, wholeParagraphChange bool) PlanBlock {
	parts := inlineParts(n, wholeParagraphChange)
	if len(parts) == 1 && parts[0].Type == "text" {
		return PlanBlock{Type: "paragraph", Text: parts[0].Text}
	}
	return PlanBlock{Type: "paragraph", Parts: parts, Highlight: wholeParagraphChange}
}

func tableBlock(n *html.Node) PlanBlock {
	var columns []string
	var rows [][]string
	var thead, tbody *html.Node
	for c := n.FirstChild; c != nil; c = c.NextSibling {
		if c.Type != html.ElementNode {
			continue
		}
		switch c.Data {
		case "thead":
			thead = c
		case "tbody":
			tbody = c
		}
	}
	if thead != nil {
		for tr := thead.FirstChild; tr != nil; tr = tr.NextSibling {
			if tr.Type == html.ElementNode && tr.Data == "tr" {
				columns = rowCells(tr)
			}
		}
	}
	if tbody != nil {
		for tr := tbody.FirstChild; tr != nil; tr = tr.NextSibling {
			if tr.Type == html.ElementNode && tr.Data == "tr" {
				rows = append(rows, rowCells(tr))
			}
		}
	}
	return PlanBlock{Type: "table", Columns: columns, Rows: rows}
}

func rowCells(tr *html.Node) []string {
	var cells []string
	for c := tr.FirstChild; c != nil; c = c.NextSibling {
		if c.Type == html.ElementNode && (c.Data == "td" || c.Data == "th") {
			cells = append(cells, textContent(c))
		}
	}
	return cells
}

func cardBlock(n *html.Node) PlanBlock {
	title := ""
	var items []string
	for c := n.FirstChild; c != nil; c = c.NextSibling {
		if c.Type != html.ElementNode {
			continue
		}
		switch c.Data {
		case "h3", "h4":
			if title == "" {
				title = textContent(c)
			} else {
				items = append(items, textContent(c))
			}
		case "p", "div":
			if hasClass(c, "fill") {
				items = append(items, textContent(c))
			} else if t := strings.TrimSpace(textContent(c)); t != "" {
				items = append(items, t)
			}
		case "span":
			if hasClass(c, "font-label-caps") {
				items = append(items, textContent(c))
			}
		}
	}
	return PlanBlock{Type: "card", Title: title, Items: items}
}

func headingLevel(tag string) int {
	switch tag {
	case "h1":
		return 1
	case "h2":
		return 2
	case "h3":
		return 3
	default:
		return 4
	}
}

func findElementByID(doc *html.Node, id string) *html.Node {
	var walk func(*html.Node) *html.Node
	walk = func(n *html.Node) *html.Node {
		if n.Type == html.ElementNode {
			for _, a := range n.Attr {
				if a.Key == "id" && a.Val == id {
					return n
				}
			}
		}
		for c := n.FirstChild; c != nil; c = c.NextSibling {
			if found := walk(c); found != nil {
				return found
			}
		}
		return nil
	}
	return walk(doc)
}

func hasClass(n *html.Node, class string) bool {
	for _, a := range n.Attr {
		if a.Key != "class" {
			continue
		}
		for _, part := range strings.Fields(a.Val) {
			if part == class {
				return true
			}
		}
	}
	return false
}

// textContent is the visible text without icons, sources, and controls.
func textContent(n *html.Node) string {
	if n == nil {
		return ""
	}
	var b strings.Builder
	var walk func(*html.Node)
	walk = func(node *html.Node) {
		if node.Type == html.ElementNode {
			if isHiddenInPlan(node) || hasClass(node, "source") {
				return
			}
			if node.Data == "br" {
				b.WriteString(" ")
			}
			// "Tabuľka" + "Prehľad" are two labels side by side on the web.
			if hasClass(node, "plan-fold-tag") {
				defer b.WriteString(": ")
			}
		}
		if node.Type == html.TextNode {
			b.WriteString(node.Data)
		}
		for c := node.FirstChild; c != nil; c = c.NextSibling {
			walk(c)
		}
	}
	walk(n)
	return strings.TrimSpace(normSpace(b.String()))
}

func normSpace(s string) string {
	return strings.Join(strings.Fields(s), " ")
}
