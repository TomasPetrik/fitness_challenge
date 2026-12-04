package admin

import (
	"net/http"
	"strings"

	"fitness_challenge/backend/internal/auth"
	"fitness_challenge/backend/internal/mail"
)

type mailRow struct {
	When      string
	Recipient string
	Subject   string
	Kind      string
	Status    string
	Error     string
	Provider  string
	Body      string
	Failed    bool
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
	recent, listErr := store.Recent(r.Context(), r.URL.Query().Get("q"), 50)
	loadErr := ""
	if summaryErr != nil || listErr != nil {
		loadErr = "The mail log is not available yet."
	}
	rows := make([]mailRow, 0, len(recent))
	for _, item := range recent {
		rows = append(rows, mailRow{
			When:      formatTime(item.Created),
			Recipient: item.Recipient,
			Subject:   item.Subject,
			Kind:      mailKindLabel(item.Kind),
			Status:    item.Status,
			Error:     item.Error,
			Provider:  item.Provider,
			Body:      item.Body,
			Failed:    item.Status == "failed",
		})
	}
	mix := make([]countRow, 0, len(summary.ByKind))
	for _, item := range summary.ByKind {
		mix = append(mix, countRow{
			Label: mailKindLabel(item.Kind) + " · " + item.Status,
			Count: item.Count,
		})
	}
	_ = h.Tmpl.ExecuteTemplate(w, "mail.html", map[string]any{
		"Sent":     summary.Sent,
		"SentWeek": summary.SentWeek,
		"Failed":   summary.Failed,
		"ByKind":   mix,
		"Messages": rows,
		"Query":    r.URL.Query().Get("q"),
		"CSRF":     csrfFrom(r),
		"SentOK":   sent,
		"Flash":    flash,
		"LoadErr":  loadErr,
		"To":       to,
		"Subject":  subject,
		"Text":     text,
	})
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
