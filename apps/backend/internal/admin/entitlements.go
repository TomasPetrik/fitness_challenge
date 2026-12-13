package admin

import (
	"database/sql"
	"errors"
	"net/http"
	"strings"
	"time"

	"fitness_challenge/backend/internal/auth"
	"fitness_challenge/backend/internal/entitlement"
	"fitness_challenge/backend/internal/httpapi"
)

func (h *Handler) EntitlementsGet(w http.ResponseWriter, r *http.Request) {
	h.renderEntitlements(w, r, "")
}

func (h *Handler) EntitlementGrant(w http.ResponseWriter, r *http.Request) {
	if err := r.ParseForm(); err != nil || r.Form.Get("csrf") != csrfFrom(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	email, err := auth.NormalizeEmail(r.Form.Get("email"))
	if err != nil {
		http.Error(w, "email", http.StatusBadRequest)
		return
	}
	var until *time.Time
	if raw := r.Form.Get("valid_until"); raw != "" {
		parsed, err := entitlement.ParseAdminUntil(raw)
		if err != nil {
			http.Error(w, "valid_until", http.StatusBadRequest)
			return
		}
		until = &parsed
	}
	entType := r.Form.Get("type")
	productID := r.Form.Get("product_id")
	if entType != "purchased_program" {
		productID = ""
	}
	_, err = h.Entitlements.Grant(r.Context(), entitlement.Grant{
		Email:      email,
		Type:       entType,
		ProductID:  productID,
		ValidUntil: until,
		Source:     "admin",
		AdminID:    adminIDFrom(r),
		IP:         httpapi.ClientIP(r),
	})
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	if entType == "purchased_program" && productID != "" {
		product, perr := h.Catalog.Get(r.Context(), productID)
		if perr == nil && product.IncludesPremium {
			_, err = h.Entitlements.Grant(r.Context(), entitlement.Grant{
				Email:      email,
				Type:       "premium",
				ProductID:  productID,
				ValidUntil: until,
				Source:     "admin",
				AdminID:    adminIDFrom(r),
				IP:         httpapi.ClientIP(r),
			})
			if err != nil {
				http.Error(w, err.Error(), http.StatusBadRequest)
				return
			}
		}
	}
	http.Redirect(w, r, adminNext(r, "/admin/entitlements"), http.StatusSeeOther)
}

func (h *Handler) EntitlementRevoke(w http.ResponseWriter, r *http.Request) {
	if err := r.ParseForm(); err != nil || r.Form.Get("csrf") != csrfFrom(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	err := h.Entitlements.Revoke(r.Context(), r.PathValue("id"), adminIDFrom(r), httpapi.ClientIP(r))
	if errors.Is(err, sql.ErrNoRows) {
		http.NotFound(w, r)
		return
	}
	if err != nil {
		http.Error(w, "could not revoke", http.StatusBadRequest)
		return
	}
	http.Redirect(w, r, adminNext(r, "/admin/entitlements"), http.StatusSeeOther)
}

func adminNext(r *http.Request, fallback string) string {
	next := r.Form.Get("next")
	if strings.HasPrefix(next, "/admin/") && !strings.Contains(next, "..") {
		return next
	}
	return fallback
}

func (h *Handler) renderEntitlements(w http.ResponseWriter, r *http.Request, flash string) {
	list, err := h.Entitlements.AdminList(r.Context())
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	products, err := h.Catalog.List(r.Context())
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	_ = h.Tmpl.ExecuteTemplate(w, "entitlements.html", map[string]any{
		"Entitlements": list,
		"Products":     products,
		"CSRF":         csrfFrom(r),
		"Flash":        flash,
	})
}
