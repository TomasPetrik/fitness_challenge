package admin

import (
	"html"
	"net/http"
	"net/url"
	"strings"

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
	h.renderMail(w, r, r.URL.Query().Get("sent") == "1", "", "", "", "")
}

func (h *Handler) MailPost(w http.ResponseWriter, r *http.Request) {
	if !h.csrfOK(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	to := r.Form.Get("to")
	subject := strings.TrimSpace(r.Form.Get("subject"))
	text := strings.TrimSpace(r.Form.Get("text"))
	normalized, err := auth.NormalizeEmail(to)
	if err != nil {
		h.renderMail(w, r, false, "Enter a valid email address.", to, subject, text)
		return
	}
	if subject == "" || len(subject) > 200 || strings.ContainsAny(subject, "\r\n") {
		h.renderMail(w, r, false, "The subject needs 1 to 200 characters on one line.", normalized, subject, text)
		return
	}
	if text == "" || len(text) > 8000 {
		h.renderMail(w, r, false, "The message needs 1 to 8000 characters.", normalized, subject, text)
		return
	}
	if h.Mail == nil {
		h.renderMail(w, r, false, "Mail is not configured.", normalized, subject, text)
		return
	}
	msg := mail.Manual(subject, text)
	msg.To = normalized
	if err := h.Mail.Send(r.Context(), msg); err != nil {
		h.renderMail(w, r, false, "The message was not sent. The reason is in the list.", normalized, subject, text)
		return
	}
	http.Redirect(w, r, "/admin/mail?sent=1", http.StatusSeeOther)
}

func (h *Handler) renderMail(w http.ResponseWriter, r *http.Request, sent bool, flash, to, subject, text string) {
	store := mail.Store{DB: h.DB}
	summary, summaryErr := store.Summary(r.Context())
	query := strings.TrimSpace(r.URL.Query().Get("q"))
	recent, listErr := store.Recent(r.Context(), query, 50)
	loadErr := ""
	if summaryErr != nil || listErr != nil {
		loadErr = "The mail log is not available yet."
	}
	selectedID := strings.TrimSpace(r.URL.Query().Get("id"))
	if sent && selectedID == "" && len(recent) > 0 {
		selectedID = recent[0].ID
	}
	var open LoggedView
	rows := make([]mailRow, 0, len(recent))
	for _, item := range recent {
		selected := item.ID == selectedID
		rows = append(rows, mailRow{
			ID:        item.ID,
			Href:      mailHref(item.ID, query),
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
		"Sent":     summary.Sent,
		"SentWeek": summary.SentWeek,
		"Failed":   summary.Failed,
		"Codes":    codes,
		"Messages": rows,
		"Open":     open,
		"HasOpen":  open.HTML != "",
		"Query":    query,
		"CSRF":     csrfFrom(r),
		"SentOK":   sent,
		"Flash":    flash,
		"LoadErr":  loadErr,
		"To":       to,
		"Subject":  subject,
		"Text":     text,
		"Preview":  mail.VerificationCode(mail.PreviewCode, 5).HTML,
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

func mailHref(id, query string) string {
	values := url.Values{}
	if id != "" {
		values.Set("id", id)
	}
	if query != "" {
		values.Set("q", query)
	}
	return "/admin/mail?" + values.Encode()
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
