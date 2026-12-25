package catalog

import (
	"net/http"

	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

func (h *Handler) List(w http.ResponseWriter, r *http.Request) {
	list, err := h.Service.Active(r.Context())
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]any{"products": list})
}
