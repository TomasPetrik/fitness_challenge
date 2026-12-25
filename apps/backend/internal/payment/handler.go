package payment

import (
	"encoding/json"
	"io"
	"net/http"
	"os"
	"strconv"

	"strings"

	"fitness_challenge/backend/internal/deliveryproof"
	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

func (h *Handler) Create(w http.ResponseWriter, r *http.Request) {
	raw, err := io.ReadAll(io.LimitReader(r.Body, 1<<20))
	if err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	if err := rejectCustomerGoPayHints(raw); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", err.Error())
		return
	}
	var body struct {
		ProductID string `json:"product_id"`
		Email     string `json:"customer_email"`
		FirstName string `json:"customer_first_name"`
		LastName  string `json:"customer_last_name"`
		ReturnURL string `json:"return_url"`
		Consent   bool   `json:"digital_content_consent"`
		ConsentText string `json:"digital_content_consent_text"`
		TermsAccepted bool `json:"terms_accepted"`
		TermsVersion  string `json:"terms_version"`
	}
	if err := json.Unmarshal(raw, &body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	termsAccepted := body.TermsAccepted
	if !termsAccepted && body.Consent {
		// Checkout checkbox covers VOP reference + digital delivery consent.
		termsAccepted = true
	}
	checkout := CheckoutContext{
		IP: httpapi.ClientIP(r), UserAgent: r.UserAgent(),
		BuyerFirstName: body.FirstName, BuyerLastName: body.LastName,
		TermsAccepted: termsAccepted, TermsVersion: body.TermsVersion,
		DigitalContentConsentText: body.ConsentText,
	}
	if strings.TrimSpace(checkout.DigitalContentConsentText) == "" {
		checkout.DigitalContentConsentText = deliveryproof.DefaultDigitalContentConsentText
	}
	created, err := h.Service.Create(r.Context(), body.ProductID, body.Email, body.ReturnURL, body.Consent, checkout)
	if err != nil {
		if err.Error() == "gopay not configured" {
			httpapi.WriteError(w, http.StatusServiceUnavailable, "gopay_unconfigured", "payments are not configured")
			return
		}
		if err.Error() == "invalid email" || err.Error() == "invalid return url" || err.Error() == "product unavailable" || err.Error() == "digital content consent required" || err.Error() == "terms acceptance required" {
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", err.Error())
			return
		}
		httpapi.WriteError(w, http.StatusBadGateway, "gopay_failed", "payment could not be created")
		return
	}
	httpapi.WriteJSON(w, http.StatusCreated, created)
}

func (h *Handler) Webhook(w http.ResponseWriter, r *http.Request) {
	id := r.URL.Query().Get("id")
	if id == "" {
		_ = r.ParseForm()
		id = r.Form.Get("id")
	}
	if _, err := strconv.ParseInt(id, 10, 64); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "missing payment id")
		return
	}
	if err := h.Service.HandleNotification(r.Context(), id); err != nil {
		if err.Error() == "invalid payment" {
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "missing payment id")
			return
		}
		httpapi.WriteError(w, http.StatusBadGateway, "gopay_failed", "payment could not be verified")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (h *Handler) CheckoutConfig(w http.ResponseWriter, r *http.Request) {
	httpapi.WriteJSON(w, http.StatusOK, h.Service.CheckoutPublicConfig())
}

func (h *Handler) ReturnStatus(w http.ResponseWriter, r *http.Request) {
	id := r.URL.Query().Get("id")
	status, err := h.Service.ReturnStatus(r.Context(), id)
	if err != nil {
		httpapi.WriteError(w, http.StatusNotFound, "not_found", "payment status is not available")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, status)
}

func (h *Handler) Download(w http.ResponseWriter, r *http.Request) {
	file, name, err := h.Service.OpenPDF(r.Context(), r.PathValue("id"), r.URL.Query().Get("exp"), r.URL.Query().Get("sig"))
	if err != nil {
		status := http.StatusForbidden
		if os.IsNotExist(err) {
			status = http.StatusNotFound
		}
		httpapi.WriteError(w, status, "unavailable", "download is not available")
		return
	}
	defer file.Close()
	w.Header().Set("Content-Type", "application/pdf")
	w.Header().Set("Content-Disposition", "attachment; filename=\""+name+"\"")
	_, _ = io.Copy(w, file)
}

// Program shows the bought program to anyone with the personal link.
func (h *Handler) Program(w http.ResponseWriter, r *http.Request) {
	header := w.Header()
	header.Set("Cache-Control", "private, no-store")
	header.Set("Referrer-Policy", "no-referrer")
	header.Set("X-Robots-Tag", "noindex, nofollow")
	orderID := r.PathValue("id")
	program, err := h.Service.ProgramForOrder(r.Context(), orderID, r.URL.Query().Get("sig"), r.URL.Query().Get("lang"))
	if err != nil {
		httpapi.WriteError(w, http.StatusForbidden, "unavailable", "program is not available")
		return
	}
	h.Service.RecordProgramOpened(r.Context(), orderID, program.ProductID, httpapi.ClientIP(r), r.UserAgent())
	header.Set("Content-Type", "text/html; charset=utf-8")
	_, _ = io.WriteString(w, program.HTML)
}

func (h *Handler) ProgramPDF(w http.ResponseWriter, r *http.Request, userID string) {
	productID := r.PathValue("productID")
	h.Service.RecordPlanAccess(r.Context(), userID, productID, httpapi.ClientIP(r), r.UserAgent())
	file, name, err := h.Service.OpenForUser(r.Context(), userID, productID)
	if err != nil {
		status := http.StatusForbidden
		if os.IsNotExist(err) {
			status = http.StatusNotFound
		}
		httpapi.WriteError(w, status, "unavailable", "download is not available")
		return
	}
	defer file.Close()
	w.Header().Set("Content-Type", "application/pdf")
	w.Header().Set("Content-Disposition", "attachment; filename=\""+name+"\"")
	_, _ = io.Copy(w, file)
}

func (h *Handler) ProgramPlan(w http.ResponseWriter, r *http.Request, userID string) {
	productID := r.PathValue("productID")
	h.Service.RecordPlanAccess(r.Context(), userID, productID, httpapi.ClientIP(r), r.UserAgent())
	view, err := h.Service.PlanViewForUser(r.Context(), userID, productID)
	if err != nil {
		httpapi.WriteError(w, http.StatusForbidden, "unavailable", "plan is not available")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, view)
}
