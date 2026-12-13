package catalog

import (
	"html"
	"regexp"
	"strings"
)

// PlanLicensee is shown on every page of the in-app plan view.
type PlanLicensee struct {
	FirstName string
	LastName  string
	Email     string
	UserID    string
}

var (
	mainTagRe   = regexp.MustCompile(`(?is)<main[^>]*>`)
	mainCloseRe = regexp.MustCompile(`(?i)</main>`)
	sectionRe   = regexp.MustCompile(`(?is)<section\b[^>]*>.*?</section>`)
)

const planAppStyle = `
<style data-fch-plan-app>
html.fch-plan-app {
  height: 100%; margin: 0; overflow: hidden; overflow-x: hidden !important;
  width: 100%; max-width: 100%; background: #0a0e17;
}
html.fch-plan-app body {
  height: 100%; margin: 0; overflow: hidden; overflow-x: hidden !important;
  width: 100%; max-width: 100%; background: #0a0e17;
}
.fch-plan-reader {
  height: 100vh; height: 100dvh;
  width: 100%; max-width: 100%;
  overflow-x: hidden !important; overflow-y: auto;
  scroll-snap-type: y mandatory;
  -webkit-overflow-scrolling: touch;
  background: #0a0e17;
}
.fch-plan-page {
  height: 100vh; height: 100dvh;
  min-height: 100vh; min-height: 100dvh;
  max-height: 100vh; max-height: 100dvh;
  width: 100%; max-width: 100%;
  scroll-snap-align: start;
  scroll-snap-stop: always;
  display: flex; flex-direction: column;
  box-sizing: border-box;
  overflow: hidden;
  overflow-x: hidden !important;
}
.fch-license {
  flex: none;
  max-width: 100%;
  overflow-wrap: anywhere;
  padding: 8px 12px;
  font-family: "Plus Jakarta Sans", system-ui, sans-serif;
  font-size: 10px; line-height: 14px;
  letter-spacing: 0.05em;
  text-align: center;
  color: #d8c3ad;
  background: #121826;
  border-bottom: 1px solid rgba(83, 68, 52, 0.45);
}
.fch-plan-page > .fch-license:last-child {
  border-bottom: none;
  border-top: 1px solid rgba(83, 68, 52, 0.45);
}
.fch-plan-page-body {
  flex: 1 1 auto;
  min-height: 0;
  width: 100%; max-width: 100%;
  overflow: hidden;
  overflow-x: hidden !important;
  display: flex;
  align-items: stretch;
  justify-content: center;
  background: #0a0e17;
}
.plan-sheet {
  flex: 1 1 auto;
  width: 100%;
  max-width: 40rem;
  margin: 0 auto;
  min-height: 0;
  display: flex;
  box-sizing: border-box;
}
.plan-sheet-frame {
  flex: 1;
  min-height: 0;
  min-width: 0;
  width: 100%; max-width: 100%;
  overflow: hidden;
  overflow-x: hidden !important;
  padding: 10px 14px 12px;
  box-sizing: border-box;
  font-size: 13px;
  line-height: 1.45;
  color: #dfe2f0;
}
.plan-sheet-frame table,
.plan-sheet-frame img,
.plan-sheet-frame pre { max-width: 100%; }
.plan-sheet-frame .font-headline-lg { font-size: 1.35rem !important; line-height: 1.25 !important; }
.plan-sheet-frame .font-headline-sm { font-size: .95rem !important; line-height: 1.2 !important; }
.plan-sheet-frame .font-body-lg { font-size: 13px !important; line-height: 1.45 !important; }
.plan-sheet-frame .gap-space-xl { gap: .75rem !important; }
.plan-sheet-frame .gap-space-lg { gap: .65rem !important; }
.plan-sheet-frame .gap-space-md { gap: .5rem !important; }
.plan-sheet-frame .p-space-lg { padding: .65rem !important; }
.plan-sheet-frame .plan-table {
  min-width: 0 !important; width: 100% !important;
  table-layout: fixed;
  font-size: 11px; line-height: 1.35;
}
.plan-sheet-frame .plan-table th,
.plan-sheet-frame .plan-table td {
  padding: .35rem .4rem !important;
  overflow-wrap: anywhere;
  word-break: break-word;
}
.plan-sheet-frame .plan-wrap {
  margin-top: .35rem;
  max-width: 100%;
  overflow-x: hidden !important;
}
.plan-sheet-frame .flex, .plan-sheet-frame .grid { min-width: 0; }
.plan-sheet-frame [class*="max-w-"] { max-width: 100% !important; }
.plan-sheet-cont { margin: 0 0 .5rem; font-size: 10px !important; }
.plan-sheet-frame .grid { gap: .5rem !important; }
body > header { display: none !important; }
.plan-sheet-frame header > p.font-label-caps.text-primary:first-child,
.plan-sheet-frame header > p.text-primary:first-child { display: none !important; }
</style>
`

// PersonalizePlanForApp paginates plan content and stamps license lines (in-app only).
func PersonalizePlanForApp(planHTML string, lic PlanLicensee) string {
	planHTML = strings.TrimSpace(planHTML)
	if planHTML == "" {
		return ""
	}
	line := html.EscapeString(licenseLine(lic))
	licenseBar := `<div class="fch-license">` + line + `</div>`

	mainOpen := mainTagRe.FindStringIndex(planHTML)
	if mainOpen == nil {
		return markPlanAppHTML(injectPlanAppShell(wrapReader(licenseBar, planHTML)))
	}
	afterOpen := mainOpen[1]
	closeIdx := mainCloseRe.FindStringIndex(planHTML[afterOpen:])
	if closeIdx == nil {
		return markPlanAppHTML(injectPlanAppShell(wrapReader(licenseBar, planHTML)))
	}
	mainInner := strings.TrimSpace(planHTML[afterOpen : afterOpen+closeIdx[0]])
	closeEnd := afterOpen + closeIdx[1]
	sheets := segmentMainIntoSheets(mainInner)
	var body strings.Builder
	body.WriteString(`<div class="fch-plan-reader">`)
	for _, chunk := range sheets {
		body.WriteString(`<div class="fch-plan-page">`)
		body.WriteString(licenseBar)
		body.WriteString(`<div class="fch-plan-page-body">`)
		body.WriteString(chunk)
		body.WriteString(`</div>`)
		body.WriteString(licenseBar)
		body.WriteString(`</div>`)
	}
	body.WriteString(`</div>`)
	replacement := body.String()
	out := planHTML[:mainOpen[0]] + replacement + planHTML[closeEnd:]
	out = injectPlanAppShell(out)
	out = hideSiteFooter(out)
	out = markPlanAppHTML(out)
	return out
}

func injectPlanAppShell(doc string) string {
	if strings.Contains(doc, "data-fch-plan-app") {
		return doc
	}
	lower := strings.ToLower(doc)
	if idx := strings.Index(lower, "</head>"); idx >= 0 {
		return doc[:idx] + planAppStyle + doc[idx:]
	}
	return planAppStyle + doc
}

func hideSiteFooter(doc string) string {
	lower := strings.ToLower(doc)
	i := strings.LastIndex(lower, "<footer")
	if i < 0 {
		return doc
	}
	return doc[:i] + `<footer hidden class="fch-site-footer"` + doc[i+len("<footer"):]
}

func markPlanAppHTML(doc string) string {
	re := regexp.MustCompile(`(?i)<html(\s[^>]*)?>`)
	return re.ReplaceAllStringFunc(doc, func(tag string) string {
		if strings.Contains(strings.ToLower(tag), "fch-plan-app") {
			return tag
		}
		if strings.HasSuffix(tag, ">") && len(tag) > 6 {
			return strings.TrimSuffix(tag, ">") + ` class="fch-plan-app">`
		}
		return `<html class="fch-plan-app">`
	})
}

func wrapReader(licenseBar, content string) string {
	var b strings.Builder
	b.WriteString(`<div class="fch-plan-reader"><div class="fch-plan-page">`)
	b.WriteString(licenseBar)
	b.WriteString(`<div class="fch-plan-page-body">`)
	b.WriteString(content)
	b.WriteString(`</div>`)
	b.WriteString(licenseBar)
	b.WriteString(`</div></div>`)
	return b.String()
}

func licenseLine(lic PlanLicensee) string {
	name := strings.TrimSpace(strings.TrimSpace(lic.FirstName) + " " + strings.TrimSpace(lic.LastName))
	email := strings.TrimSpace(lic.Email)
	const prefix = "Licencované pre "
	switch {
	case name != "" && email != "":
		return prefix + name + ", " + email
	case name != "":
		return prefix + name
	case email != "":
		return prefix + email
	default:
		return strings.TrimSpace(prefix)
	}
}