package admin

import (
	"html"
	"net/http"
	"net/url"
	"strings"
	"unicode/utf8"

	"fitness_challenge/backend/internal/auth"
	"fitness_challenge/backend/internal/mail"
)

type mailRow struct {
	ID        string
	Href      string
	When      string
	Recipient string
	Subject   string
	Kind      string
	Status    string
	Error     string
	Provider  string
	Failed    bool
	Selected  bool
}

func (h *Handler) MailGet(w http.ResponseWriter, r *http.Request) {
	h.renderMail(w, r, r.URL.Query().Get("sent") == "1", "", mailDraft{})
}

func (h *Handler) MailPost(w http.ResponseWriter, r *http.Request) {
	if !h.csrfOK(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	draft := mailDraft{
		To:       r.Form.Get("to"),
		Subject:  strings.TrimSpace(r.Form.Get("subject")),
		Text:     strings.TrimSpace(r.Form.Get("text")),
		Template: mailTemplate(r.Form.Get("template")),
		Code:     r.Form.Get("code"),
	}
	normalized, err := auth.NormalizeEmail(draft.To)
	if err != nil {
		h.renderMail(w, r, false, "Enter a valid email address.", draft)
		return
	}
	draft.To = normalized
	var msg mail.Message
	switch draft.Template {
	case "otp":
		code, ok := normalizeManualCode(draft.Code)
		if !ok {
			h.renderMail(w, r, false, "The code needs 1 to 12 characters.", draft)
			return
		}
		draft.Code = code
		msg = mail.VerificationCode(code, 5)
	default:
		if draft.Subject == "" || len(draft.Subject) > 200 || strings.ContainsAny(draft.Subject, "\r\n") {
			h.renderMail(w, r, false, "The subject needs 1 to 200 characters on one line.", draft)
			return
		}
		if draft.Text == "" || len(draft.Text) > 8000 {
			h.renderMail(w, r, false, "The message needs 1 to 8000 characters.", draft)
			return
		}
		msg = mail.Manual(draft.Subject, draft.Text)
	}
	if h.Mail == nil {
		h.renderMail(w, r, false, "Mail is not configured.", draft)
		return
	}
	msg.To = normalized
	if err := h.Mail.Send(r.Context(), msg); err != nil {
		h.renderMail(w, r, false, "The message was not sent. The reason is in the list.", draft)
		return
	}
	http.Redirect(w, r, "/admin/mail?view=messages&sent=1", http.StatusSeeOther)
}

func (h *Handler) renderMail(w http.ResponseWriter, r *http.Request, sent bool, flash string, draft mailDraft) {
	store := mail.Store{DB: h.DB}
	summary, summaryErr := store.Summary(r.Context())
	query := strings.TrimSpace(r.URL.Query().Get("q"))
	recent, listErr := store.Recent(r.Context(), query, 50)
	loadErr := ""
	if summaryErr != nil || listErr != nil {
		loadErr = "The mail log is not available yet."
	}
	view := mailSection(r.URL.Query().Get("view"))
	templateName := draft.Template
	if templateName == "" {
		templateName = mailTemplate(r.URL.Query().Get("template"))
	}
	if draft.To == "" {
		draft.To = strings.TrimSpace(r.URL.Query().Get("to"))
	}
	codeInput := draft.Code
	if codeInput == "" {
		codeInput = r.URL.Query().Get("code")
	}
	previewCode := mail.PreviewCode
	if strings.TrimSpace(codeInput) != "" {
		if normalized, ok := normalizeManualCode(codeInput); ok {
			previewCode = normalized
			codeInput = normalized
		} else if flash == "" {
			flash = "The code needs 1 to 12 characters."
		}
	} else {
		codeInput = previewCode
	}
	if flash != "" && r.Method == http.MethodPost {
		view = "compose"
	}
	if sent {
		view = "messages"
	}
	if view == "preview" {
		templateName = previewTemplate(r.URL.Query().Get("template"))
	}
	webPlan, webEmail := webSample(r.URL.Query().Get("plan"), r.URL.Query().Get("email"))
	webPage := webPageID(r.URL.Query().Get("page"))
	preview := previewMessage(templateName, previewCode)
	selectedID := strings.TrimSpace(r.URL.Query().Get("id"))
	if sent && selectedID == "" && len(recent) > 0 {
		selectedID = recent[0].ID
	}
	shown := recent
	if view == "sent" || view == "failed" {
		shown = mailByStatus(recent, view)
	}
	var open LoggedView
	rows := make([]mailRow, 0, len(shown))
	for _, item := range shown {
		selected := item.ID == selectedID
		rows = append(rows, mailRow{
			ID:        item.ID,
			Href:      mailHref(view, item.ID, query),
			When:      formatTime(item.Created),
			Recipient: item.Recipient,
			Subject:   item.Subject,
			Kind:      mailKindLabel(item.Kind),
			Status:    item.Status,
			Error:     item.Error,
			Provider:  item.Provider,
			Failed:    item.Status == "failed",
			Selected:  selected,
		})
		if selected {
			open = LoggedView{
				When:      formatTime(item.Created),
				Recipient: item.Recipient,
				Subject:   item.Subject,
				Kind:      mailKindLabel(item.Kind),
				Status:    item.Status,
				Error:     item.Error,
				HTML:      mailFrame(item.Body),
			}
		}
	}
	codes := 0
	for _, item := range summary.ByKind {
		if item.Kind == mail.KindVerification && item.Status == "sent" {
			codes = item.Count
		}
	}
	_ = h.Tmpl.ExecuteTemplate(w, "mail.html", map[string]any{
		"EmailFrom":      mail.LetterFromEmail,
		"Sent":           summary.Sent,
		"SentWeek":       summary.SentWeek,
		"Failed":         summary.Failed,
		"Codes":          codes,
		"Messages":       rows,
		"Open":           open,
		"HasOpen":        open.HTML != "",
		"Query":          query,
		"CSRF":           csrfFrom(r),
		"SentOK":         sent,
		"Flash":          flash,
		"LoadErr":        loadErr,
		"View":           view,
		"ListHref":       mailHref(view, "", query),
		"Nav":            mailNav(view),
		"To":             draft.To,
		"Subject":        draft.Subject,
		"Text":           draft.Text,
		"Template":       templateName,
		"Code":           codeInput,
		"Preview":        preview.HTML,
		"PreviewSubject": preview.Subject,
		"WebPages":       webPages(webPage, webPlan, webEmail),
		"WebFrame":       webFrame(webPage, webPlan, webEmail),
		"WebPlan":        webPlan,
		"WebEmail":       webEmail,
		"WebPage":        webPage,
	})
}

type LoggedView struct {
	When      string
	Recipient string
	Subject   string
	Kind      string
	Status    string
	Error     string
	HTML      string
}

type mailNavItem struct {
	Label  string
	Href   string
	Active bool
	Create bool
}

type mailDraft struct {
	To       string
	Subject  string
	Text     string
	Template string
	Code     string
}

func mailTemplate(raw string) string {
	if strings.TrimSpace(raw) == "otp" {
		return "otp"
	}
	return "plain"
}

func previewTemplate(raw string) string {
	switch strings.TrimSpace(raw) {
	case "reset", "purchase", "plain":
		return strings.TrimSpace(raw)
	default:
		return "otp"
	}
}

func previewMessage(name, code string) mail.Message {
	switch name {
	case "reset":
		return mail.PasswordReset("https://fitness.petrixon.com/reset-password", 30)
	case "purchase":
		return mail.PurchaseReady("POKROČILÝ", "preview", "https://fitness.petrixon.com")
	case "plain":
		return mail.Manual("A note from PETRIK FITNESS CHALLENGE", "This is a plain message written in the console.")
	default:
		return mail.VerificationCode(code, 5)
	}
}

func normalizeManualCode(raw string) (string, bool) {
	raw = strings.Map(func(r rune) rune {
		if r == ' ' || r == '-' {
			return -1
		}
		return r
	}, strings.TrimSpace(raw))
	if raw == "" || utf8.RuneCountInString(raw) > 12 || strings.ContainsAny(raw, "\r\n<>") {
		return "", false
	}
	return raw, true
}

func mailSection(raw string) string {
	switch strings.TrimSpace(raw) {
	case "sent", "failed", "compose", "preview", "web":
		return strings.TrimSpace(raw)
	default:
		return "messages"
	}
}

func mailNav(active string) []mailNavItem {
	items := []mailNavItem{
		{Label: "Create new", Href: mailHref("compose", "", ""), Create: true},
		{Label: "Messages", Href: mailHref("messages", "", "")},
		{Label: "Sent", Href: mailHref("sent", "", "")},
		{Label: "Failed", Href: mailHref("failed", "", "")},
		{Label: "Templates", Href: mailHref("preview", "", "")},
		{Label: "Web", Href: mailHref("web", "", "")},
	}
	for i := range items {
		items[i].Active = (items[i].Create && active == "compose") || items[i].Href == mailHref(active, "", "")
	}
	return items
}

func mailByStatus(rows []mail.Logged, status string) []mail.Logged {
	out := make([]mail.Logged, 0, len(rows))
	for _, item := range rows {
		if item.Status == status {
			out = append(out, item)
		}
	}
	return out
}

func mailHref(view, id, query string) string {
	values := url.Values{}
	if view != "" {
		values.Set("view", view)
	}
	if id != "" {
		values.Set("id", id)
	}
	if query != "" {
		values.Set("q", query)
	}
	return "/admin/mail?" + values.Encode()
}

type webPageLink struct {
	ID     string
	Label  string
	Href   string
	Active bool
}

func webSample(plan, email string) (string, string) {
	plan = strings.TrimSpace(plan)
	email = strings.TrimSpace(email)
	if plan == "" || utf8.RuneCountInString(plan) > 80 || strings.ContainsAny(plan, "\r\n<>") {
		plan = "POKROČILÝ"
	}
	if email == "" || utf8.RuneCountInString(email) > 120 || strings.ContainsAny(email, "\r\n<> ") {
		email = "kupujuci@example.com"
	}
	return plan, email
}

func webPageID(raw string) string {
	switch strings.TrimSpace(raw) {
	case "created", "method", "authorized", "canceled", "timeout", "refunded", "partial", "mismatch":
		return strings.TrimSpace(raw)
	default:
		return "paid"
	}
}

func webPages(active, plan, email string) []webPageLink {
	items := []webPageLink{
		{ID: "created", Label: "Vytvorená"},
		{ID: "method", Label: "Spôsob platby"},
		{ID: "authorized", Label: "Predautorizácia"},
		{ID: "paid", Label: "Zaplatená"},
		{ID: "canceled", Label: "Zrušená"},
		{ID: "timeout", Label: "Čas vypršal"},
		{ID: "refunded", Label: "Vrátená"},
		{ID: "partial", Label: "Čiastočne vrátená"},
		{ID: "mismatch", Label: "Nesúlad sumy"},
	}
	for i := range items {
		items[i].Active = items[i].ID == active
		items[i].Href = webAdminHref(items[i].ID, plan, email)
	}
	return items
}

func webAdminHref(page, plan, email string) string {
	values := url.Values{}
	values.Set("view", "web")
	values.Set("page", page)
	values.Set("plan", plan)
	values.Set("email", email)
	return "/admin/mail?" + values.Encode()
}

func webFrame(page, plan, email string) string {
	values := url.Values{}
	values.Set("plan", plan)
	values.Set("email", email)
	values.Set("preview", page)
	return "/payment/success.html?" + values.Encode()
}

func mailFrame(body string) string {
	trimmed := strings.TrimSpace(body)
	if trimmed == "" {
		return mailNotice("This message was sent before its layout was saved.")
	}
	lower := strings.ToLower(trimmed)
	if strings.Contains(lower, "<html") || strings.HasPrefix(lower, "<!doctype") {
		return trimmed
	}
	return mailNotice(trimmed)
}

func mailNotice(text string) string {
	return `<!DOCTYPE html><html><body style="margin:0;padding:24px;background:#0A0E17;color:#DFE2EF;font-family:Arial,Helvetica,sans-serif;"><pre style="white-space:pre-wrap;font:inherit;">` +
		html.EscapeString(text) + `</pre></body></html>`
}

func mailKindLabel(kind string) string {
	switch kind {
	case mail.KindVerification:
		return "Verification code"
	case mail.KindPasswordReset:
		return "Password reset"
	case mail.KindPurchase:
		return "Training plan"
	case mail.KindManual:
		return "Manual"
	default:
		if kind == "" {
			return "Unknown"
		}
		return kind
	}
}
