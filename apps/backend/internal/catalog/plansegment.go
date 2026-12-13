package catalog

import (
	"regexp"
	"strings"
)

const (
	planTableRowsPerSheet = 5
	planArticlesPerSheet  = 2
)

var (
	planWrapBlock   = regexp.MustCompile(`(?is)<div class="plan-wrap[^"]*"[^>]*>.*?</table>\s*</div>`)
	tbodyRe         = regexp.MustCompile(`(?is)<tbody>(.*?)</tbody>`)
	trRe            = regexp.MustCompile(`(?is)<tr[^>]*>.*?</tr>`)
	articleRe       = regexp.MustCompile(`(?is)<article\b[^>]*>.*?</article>`)
	articleWithIDRe = regexp.MustCompile(`(?is)<article\s+id="[^"]+"[^>]*>.*?</article>`)
)

func segmentMainIntoSheets(mainInner string) []string {
	loc := sectionRe.FindAllStringIndex(mainInner, -1)
	var sheets []string
	if len(loc) == 0 {
		return []string{wrapPlanSheet(mainInner)}
	}
	prefix := strings.TrimSpace(mainInner[:loc[0][0]])
	if prefix != "" {
		sheets = append(sheets, wrapPlanSheet(compactHero(prefix)))
	}
	for _, span := range loc {
		section := mainInner[span[0]:span[1]]
		sheets = append(sheets, segmentSection(section)...)
	}
	return sheets
}

func segmentSection(section string) []string {
	if strings.Contains(section, "plan-wrap") || strings.Contains(section, `class="plan-table"`) {
		return segmentByPlanWrapBlocks(section)
	}
	if arts := articleWithIDRe.FindAllString(section, -1); len(arts) > 0 {
		return segmentIDArticles(section, arts)
	}
	if n := articleRe.FindAllString(section, -1); len(n) >= 3 {
		return segmentArticleSection(section, planArticlesPerSheet)
	}
	if len(section) > 4500 {
		return segmentArticleSection(section, 1)
	}
	return []string{wrapPlanSheet(section)}
}

func segmentIDArticles(section string, arts []string) []string {
	intro := strings.TrimSpace(articleWithIDRe.ReplaceAllString(section, ""))
	heading := sectionHeading(section)
	var out []string
	first := true
	for _, art := range arts {
		chunks := []string{art}
		if len(art) > 4200 {
			if split := articleBodyChunks(art, 1); len(split) > 0 {
				chunks = split
			}
		}
		for ci, chunk := range chunks {
			var b strings.Builder
			if first && ci == 0 {
				b.WriteString(intro)
				first = false
			} else if ci == 0 && heading != "" {
				b.WriteString(planSheetContinuation(heading))
			} else if ci > 0 && heading != "" {
				b.WriteString(planSheetContinuation(heading))
			}
			b.WriteString(chunk)
			out = append(out, wrapPlanSheet(b.String()))
		}
	}
	if len(out) == 0 {
		return []string{wrapPlanSheet(section)}
	}
	return out
}

func segmentByPlanWrapBlocks(section string) []string {
	heading := sectionHeading(section)
	locs := planWrapBlock.FindAllStringIndex(section, -1)
	if len(locs) == 0 {
		return []string{wrapPlanSheet(section)}
	}
	var out []string
	cursor := 0
	for _, blockLoc := range locs {
		preamble := strings.TrimSpace(section[cursor:blockLoc[0]])
		block := section[blockLoc[0]:blockLoc[1]]
		cursor = blockLoc[1]
		chunks := splitTableBlock(block, planTableRowsPerSheet)
		for ci, chunk := range chunks {
			var b strings.Builder
			if preamble != "" && ci == 0 {
				b.WriteString(preamble)
			} else if len(out) > 0 && (ci > 0 || preamble == "") {
				if heading != "" {
					b.WriteString(planSheetContinuation(heading))
				}
			}
			b.WriteString(chunk)
			out = append(out, wrapPlanSheet(b.String()))
		}
	}
	if tail := trimSectionTail(section[cursor:]); tail != "" {
		out = append(out, wrapPlanSheet(tail))
	}
	if len(out) == 0 {
		return []string{wrapPlanSheet(section)}
	}
	return out
}

func planSheetContinuation(heading string) string {
	return `<p class="font-label-caps text-label-caps text-primary uppercase tracking-widest plan-sheet-cont">` +
		heading + ` · pokračovanie</p>`
}

func splitTableBlock(block string, rowsPerPage int) []string {
	loc := tbodyRe.FindStringSubmatchIndex(block)
	if loc == nil {
		return []string{block}
	}
	tbodyInner := block[loc[2]:loc[3]]
	rows := trRe.FindAllString(tbodyInner, -1)
	if len(rows) <= rowsPerPage {
		return []string{block}
	}
	prefix := block[:loc[0]] + "<tbody>"
	suffix := "</tbody>" + block[loc[1]:]
	var chunks []string
	for i := 0; i < len(rows); i += rowsPerPage {
		end := i + rowsPerPage
		if end > len(rows) {
			end = len(rows)
		}
		var b strings.Builder
		b.WriteString(prefix)
		for _, row := range rows[i:end] {
			b.WriteString(row)
		}
		b.WriteString(suffix)
		chunks = append(chunks, b.String())
	}
	return chunks
}

func segmentArticleSection(section string, perPage int) []string {
	chunks := articleBodyChunks(section, perPage)
	if len(chunks) == 0 {
		return []string{wrapPlanSheet(section)}
	}
	out := make([]string, len(chunks))
	for i, ch := range chunks {
		out[i] = wrapPlanSheet(ch)
	}
	return out
}

func articleBodyChunks(section string, perPage int) []string {
	articles := articleRe.FindAllString(section, -1)
	if len(articles) == 0 {
		return nil
	}
	intro := strings.TrimSpace(articleRe.ReplaceAllString(section, ""))
	heading := sectionHeading(section)
	var out []string
	first := true
	for i := 0; i < len(articles); i += perPage {
		end := i + perPage
		if end > len(articles) {
			end = len(articles)
		}
		var b strings.Builder
		if first {
			b.WriteString(intro)
			first = false
		} else if heading != "" {
			b.WriteString(planSheetContinuation(heading))
		}
		for _, a := range articles[i:end] {
			b.WriteString(a)
		}
		out = append(out, b.String())
	}
	return out
}

func sectionHeading(section string) string {
	m := regexp.MustCompile(`(?is)<h2[^>]*>(.*?)</h2>`).FindStringSubmatch(section)
	if len(m) < 2 {
		return ""
	}
	return strings.TrimSpace(stripTags(m[1]))
}

func stripTags(s string) string {
	return regexp.MustCompile(`(?is)<[^>]+>`).ReplaceAllString(s, "")
}

func compactHero(prefix string) string {
	// Drop in-page TOC on sheet 1 — sections are separate pages in the app.
	return regexp.MustCompile(`(?is)<nav class="toc[^"]*"[^>]*>.*?</nav>`).ReplaceAllString(prefix, "")
}

func wrapPlanSheet(inner string) string {
	return `<article class="plan-sheet"><div class="plan-sheet-frame">` + inner + `</div></article>`
}

func trimSectionTail(tail string) string {
	tail = strings.TrimSpace(tail)
	tail = regexp.MustCompile(`(?is)</section>\s*$`).ReplaceAllString(tail, "")
	return strings.TrimSpace(tail)
}