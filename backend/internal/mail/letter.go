package mail

import (
	"fmt"
	"html"
	"strings"
)

// LetterFromEmail is shown in HTML footers; set from cfg.EmailFrom at API startup.
var LetterFromEmail = "verification@fitness.petrixon.com"

func letterHTML(title, preheader, lead, rows, note string) string {
	from := LetterFromEmail
	if from == "" {
		from = "verification@fitness.petrixon.com"
	}
	footer := "PETRIK FITNESS CHALLENGE · " + html.EscapeString(from)
	leadRow := ""
	if lead != "" {
		leadRow = `<tr><td style="background:#141922;padding:12px 28px 0;font-family:Arial,Helvetica,sans-serif;font-size:15px;line-height:22px;color:#B7C0D0;">` +
			html.EscapeString(lead) + `</td></tr>`
	}
	noteRow := `<tr><td style="background:#141922;padding:0 0 20px;border-radius:0 0 12px 12px;font-size:0;line-height:0;">&nbsp;</td></tr>`
	if note != "" {
		noteRow = `<tr><td style="background:#141922;padding:0 28px 28px;border-radius:0 0 12px 12px;font-family:Arial,Helvetica,sans-serif;font-size:13px;line-height:18px;color:#8E99A8;">` +
			html.EscapeString(note) + `</td></tr>`
	}
	return fmt.Sprintf(`<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>%s</title>
</head>
<body style="margin:0;padding:0;background:#0A0E17;">
<div style="display:none;font-size:1px;line-height:1px;max-height:0;max-width:0;opacity:0;overflow:hidden;">%s</div>
<table role="presentation" width="100%%" cellpadding="0" cellspacing="0" style="background:#0A0E17;">
<tr><td align="center" style="padding:32px 16px;">
<table role="presentation" width="100%%" cellpadding="0" cellspacing="0" style="max-width:440px;">
<tr><td style="height:4px;background:#F59E0B;border-radius:4px 4px 0 0;font-size:0;line-height:0;">&nbsp;</td></tr>
<tr><td style="background:#141922;padding:28px 28px 8px;font-family:Arial,Helvetica,sans-serif;">
<div style="font-size:11px;font-weight:700;letter-spacing:0.12em;color:#F59E0B;">PETRIK FITNESS CHALLENGE</div>
</td></tr>
<tr><td style="background:#141922;padding:8px 28px 0;font-family:Arial,Helvetica,sans-serif;font-size:26px;line-height:32px;font-weight:700;letter-spacing:0.02em;color:#F4F6FB;">%s</td></tr>
%s
%s
%s
<tr><td align="center" style="padding:16px 8px 0;font-family:Arial,Helvetica,sans-serif;font-size:12px;line-height:16px;color:#6B7280;">%s</td></tr>
</table>
</td></tr>
</table>
</body>
</html>`,
		html.EscapeString(title),
		html.EscapeString(preheader),
		html.EscapeString(title),
		leadRow,
		rows,
		noteRow,
		footer,
	)
}

func letterCode(code string) string {
	return `<tr><td align="center" style="background:#141922;padding:24px 28px;"><div style="background:#0A0E17;border-radius:8px;padding:18px 12px;font-family:Consolas,Menlo,Courier,monospace;font-size:34px;line-height:40px;font-weight:700;letter-spacing:8px;color:#FFC174;">` +
		html.EscapeString(code) + `</div></td></tr>`
}

func letterButton(href, label string) string {
	return `<tr><td align="center" style="background:#141922;padding:24px 28px;"><a href="` + html.EscapeString(href) + `" style="display:inline-block;background:#F59E0B;color:#472A00;font-family:Arial,Helvetica,sans-serif;font-size:14px;line-height:18px;font-weight:700;letter-spacing:0.06em;text-transform:uppercase;text-decoration:none;border-radius:8px;padding:14px 22px;">` +
		html.EscapeString(label) + `</a></td></tr>`
}

func letterFacts(pairs [][2]string) string {
	var b strings.Builder
	b.WriteString(`<tr><td style="background:#141922;padding:24px 28px 0;"><div style="background:#0A0E17;border-radius:8px;padding:16px 18px;font-family:Arial,Helvetica,sans-serif;">`)
	for i, pair := range pairs {
		if i > 0 {
			b.WriteString(`<div style="height:12px;font-size:0;line-height:0;">&nbsp;</div>`)
		}
		b.WriteString(`<div style="font-size:12px;font-weight:700;letter-spacing:0.14em;color:#8E99A8;">`)
		b.WriteString(html.EscapeString(strings.ToUpper(pair[0])))
		b.WriteString(`</div><div style="margin-top:4px;font-size:18px;line-height:24px;font-weight:700;color:#F4F6FB;">`)
		b.WriteString(html.EscapeString(pair[1]))
		b.WriteString(`</div>`)
	}
	b.WriteString(`</div></td></tr>`)
	return b.String()
}

func letterProse(text string) string {
	escaped := html.EscapeString(text)
	escaped = strings.ReplaceAll(escaped, "\n", "<br>\n")
	return `<tr><td style="background:#141922;padding:12px 28px 8px;font-family:Arial,Helvetica,sans-serif;font-size:15px;line-height:22px;color:#B7C0D0;">` +
		escaped + `</td></tr>`
}
