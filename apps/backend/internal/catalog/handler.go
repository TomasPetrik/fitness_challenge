package catalog

import (
	"database/sql"
	"errors"
	"net/http"
	"strings"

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

func (h *Handler) PlanPage(w http.ResponseWriter, r *http.Request) {
	slug, err := NormalizePlanSlug(r.PathValue("slug"))
	if err != nil || slug == "" {
		http.NotFound(w, r)
		return
	}
	item, err := h.Service.GetByPlanSlug(r.Context(), slug)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			http.NotFound(w, r)
			return
		}
		http.Error(w, "internal error", http.StatusInternalServerError)
		return
	}
	html := strings.TrimSpace(item.PlanHTML)
	if html == "" {
		http.NotFound(w, r)
		return
	}
	rendered, err := h.Service.RenderPlanHTML(html)
	if err != nil {
		http.Error(w, "internal error", http.StatusInternalServerError)
		return
	}
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	_, _ = w.Write([]byte(rendered))
}
