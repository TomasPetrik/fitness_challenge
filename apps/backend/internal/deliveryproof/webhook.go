package deliveryproof

import (
	"encoding/json"
	"io"
	"net/http"

	"fitness_challenge/backend/internal/httpapi"
)

// ResendWebhook handles Resend delivery notifications (email.delivered).
func (s *Service) ResendWebhook(w http.ResponseWriter, r *http.Request) {
	if s == nil || s.DB == nil {
		httpapi.WriteJSON(w, http.StatusServiceUnavailable, map[string]string{"status": "unconfigured"})
		return
	}
	var body struct {
		Type string `json:"type"`
		Data struct {
			EmailID string `json:"email_id"`
		} `json:"data"`
	}
	if err := json.NewDecoder(io.LimitReader(r.Body, 1<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	if body.Type == "email.delivered" && body.Data.EmailID != "" {
		_ = s.RecordConfirmationEmailDelivered(r.Context(), body.Data.EmailID)
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}