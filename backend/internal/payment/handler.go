package payment

import (
	"encoding/json"
	"io"
	"net/http"
	"os"
	"strconv"

	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

func (h *Handler) Create(w http.ResponseWriter, r *http.Request) {
	var body struct {
		ProductID string `json:"product_id"`
		Email     string `json:"customer_email"`
		ReturnURL string `json:"return_url"`
		Consent   bool   `json:"digital_content_consent"`
	}
	if err := json.NewDecoder(io.LimitReader(r.Body, 1<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	created, err := h.Service.Create(r.Context(), body.ProductID, body.Email, body.ReturnURL, body.Consent)
	if err != nil {
		if err.Error() == "gopay not configured" {
			httpapi.WriteError(w, http.StatusServiceUnavailable, "gopay_unconfigured", "payments are not configured")
			return
		}
		if err.Error() == "invalid email" || err.Error() == "invalid return url" || err.Error() == "product unavailable" || err.Error() == "digital content consent required" {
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
		httpapi.WriteError(w, http.StatusBadGateway, "gopay_failed", "payment could not be verified")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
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

func (h *Handler) ProgramPDF(w http.ResponseWriter, r *http.Request, userID string) {
	file, name, err := h.Service.OpenForUser(r.Context(), userID, r.PathValue("productID"))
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
