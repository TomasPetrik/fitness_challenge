package admin

import (
	"encoding/json"
	"io"
	"net/http"
	"strings"

	"fitness_challenge/backend/internal/catalog"
)

type planViewRequest struct {
	PlanHTML string `json:"plan_html"`
}

// ProductPlanView returns the in-app JSON plan (same segmentation as the Flutter reader).
func (h *Handler) ProductPlanView(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet && r.Method != http.MethodPost {
		http.Error(w, "method", http.StatusMethodNotAllowed)
		return
	}
	id := r.PathValue("id")
	planHTML := ""
	if r.Method == http.MethodPost {
		body, err := io.ReadAll(io.LimitReader(r.Body, 4<<20))
		if err != nil {
			http.Error(w, "body", http.StatusBadRequest)
			return
		}
		var req planViewRequest
		if len(body) > 0 {
			if err := json.Unmarshal(body, &req); err != nil {
				http.Error(w, "json", http.StatusBadRequest)
				return
			}
		}
		planHTML = strings.TrimSpace(req.PlanHTML)
	}
	if planHTML == "" {
		item, err := h.Catalog.Get(r.Context(), id)
		if err != nil {
			http.NotFound(w, r)
			return
		}
		planHTML = strings.TrimSpace(item.PlanHTML)
	}
	if planHTML == "" {
		http.Error(w, "empty plan", http.StatusBadRequest)
		return
	}
	view, err := catalog.BuildPlanView(planHTML, catalog.PlanLicensee{
		FirstName: "Preview",
		LastName:  "Console",
		Email:     "preview@console.local",
	})
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	_ = json.NewEncoder(w).Encode(view)
}