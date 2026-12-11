package admin

import (
	"encoding/json"
	"net/http"
	"strings"
	"time"

	"fitness_challenge/backend/internal/deliveryproof"
)

func (h *Handler) DeliveryProofsList(w http.ResponseWriter, r *http.Request) {
	if h.Proof == nil {
		http.Error(w, "delivery proofs unavailable", http.StatusServiceUnavailable)
		return
	}
	q := strings.TrimSpace(r.URL.Query().Get("q"))
	from, until := parseProofDates(r)
	list, err := h.Proof.List(r.Context(), deliveryproof.ListFilter{
		Query: q, DateFrom: from, DateUntil: until, Limit: 100,
	})
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	_ = h.Tmpl.ExecuteTemplate(w, "delivery_proofs.html", map[string]any{
		"Proofs": list, "Query": q, "DateFrom": r.URL.Query().Get("from"), "DateUntil": r.URL.Query().Get("until"),
	})
}

func (h *Handler) DeliveryProofDetail(w http.ResponseWriter, r *http.Request) {
	if h.Proof == nil {
		http.Error(w, "delivery proofs unavailable", http.StatusServiceUnavailable)
		return
	}
	id := r.PathValue("id")
	proof, events, err := h.Proof.Get(r.Context(), id)
	if err != nil {
		http.Error(w, "not found", http.StatusNotFound)
		return
	}
	_ = h.Tmpl.ExecuteTemplate(w, "delivery_proof_detail.html", map[string]any{
		"Proof": proof, "Events": events,
	})
}

func (h *Handler) DeliveryProofExportJSON(w http.ResponseWriter, r *http.Request) {
	if h.Proof == nil {
		http.Error(w, "delivery proofs unavailable", http.StatusServiceUnavailable)
		return
	}
	bundle, err := h.Proof.ExportJSON(r.Context(), r.PathValue("id"))
	if err != nil {
		http.Error(w, "not found", http.StatusNotFound)
		return
	}
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.Header().Set("Content-Disposition", `attachment; filename="delivery-proof-`+bundle.Proof.OrderNumber+`.json"`)
	enc := json.NewEncoder(w)
	enc.SetIndent("", "  ")
	_ = enc.Encode(bundle)
}

func (h *Handler) DeliveryProofPrint(w http.ResponseWriter, r *http.Request) {
	if h.Proof == nil {
		http.Error(w, "delivery proofs unavailable", http.StatusServiceUnavailable)
		return
	}
	id := r.PathValue("id")
	proof, events, err := h.Proof.Get(r.Context(), id)
	if err != nil {
		http.Error(w, "not found", http.StatusNotFound)
		return
	}
	_ = h.Tmpl.ExecuteTemplate(w, "delivery_proof_print.html", map[string]any{
		"Proof": proof, "Events": events,
	})
}

func parseProofDates(r *http.Request) (*time.Time, *time.Time) {
	var from, until *time.Time
	if raw := strings.TrimSpace(r.URL.Query().Get("from")); raw != "" {
		if t, err := time.Parse("2006-01-02", raw); err == nil {
			utc := t.UTC()
			from = &utc
		}
	}
	if raw := strings.TrimSpace(r.URL.Query().Get("until")); raw != "" {
		if t, err := time.Parse("2006-01-02", raw); err == nil {
			end := t.Add(24 * time.Hour).UTC()
			until = &end
		}
	}
	return from, until
}