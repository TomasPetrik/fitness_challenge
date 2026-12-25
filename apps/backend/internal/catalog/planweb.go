package catalog

import (
	"html"
	"strings"
)

// PlanWebLink switches the language of the buyer's web copy.
type PlanWebLink struct {
	Label string
	URL   string
}

const planWebStyle = `
<meta name="robots" content="noindex, nofollow">
<style data-fch-plan-web>
.fch-license {
  padding: 8px 12px; overflow-wrap: anywhere; text-align: center;
  font-family: "Plus Jakarta Sans", system-ui, sans-serif;
  font-size: 12px; line-height: 16px; letter-spacing: 0.05em;
  color: #d8c3ad; background: #121826;
  border: 1px solid rgba(83, 68, 52, 0.45);
}
.fch-license a { margin-left: 12px; color: #ffc174; text-decoration: underline; }
@media print { .fch-license a { display: none; } }
</style>
`

// PersonalizePlanForWeb marks the program with its buyer for reading in a web
// browser: above the text, at the start of every chapter and below the text.
func PersonalizePlanForWeb(planHTML string, lic PlanLicensee, links ...PlanWebLink) string {
	line := html.EscapeString(licenseLine(lic))
	bar := `<div class="fch-license">` + line + `</div>`
	var top strings.Builder
	top.WriteString(`<div class="fch-license">` + line)
	for _, link := range links {
		top.WriteString(`<a href="` + html.EscapeString(link.URL) + `">` + html.EscapeString(link.Label) + `</a>`)
	}
	top.WriteString(`</div>`)

	out := strings.TrimSpace(planHTML)
	if open := mainTagRe.FindStringIndex(out); open != nil {
		content := out[open[1]:]
		end := len(content)
		if closing := mainCloseRe.FindStringIndex(content); closing != nil {
			end = closing[0]
		}
		body := sectionRe.ReplaceAllStringFunc(content[:end], func(section string) string {
			tagEnd := strings.Index(section, ">") + 1
			return section[:tagEnd] + bar + section[tagEnd:]
		})
		out = out[:open[1]] + top.String() + body + bar + content[end:]
	} else {
		out = top.String() + out + bar
	}
	if head := strings.Index(strings.ToLower(out), "</head>"); head >= 0 {
		return out[:head] + planWebStyle + out[head:]
	}
	return planWebStyle + out
}
