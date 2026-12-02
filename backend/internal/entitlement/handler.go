package entitlement

import (
	"net/http"

	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

func (h *Handler) Mine(w http.ResponseWriter, r *http.Request, userID string) {
	summary, err := h.Service.ForUser(r.Context(), userID)
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, summary)
}
