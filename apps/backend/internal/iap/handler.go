package iap

import (
	"encoding/json"
	"errors"
	"net/http"
	"strings"

	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

type googleVerifyBody struct {
	ProductID     string `json:"product_id"`
	PurchaseToken string `json:"purchase_token"`
}

func (h *Handler) VerifyGoogle(w http.ResponseWriter, r *http.Request, userID string) {
	if h.Service == nil {
		httpapi.WriteError(w, http.StatusServiceUnavailable, "unavailable", "purchases unavailable")
		return
	}
	var body googleVerifyBody
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	body.ProductID = strings.TrimSpace(body.ProductID)
	summary, err := h.Service.ConfirmGoogle(
		r.Context(),
		userID,
		body.ProductID,
		body.PurchaseToken,
		httpapi.ClientIP(r),
	)
	if err != nil {
		if errors.Is(err, errPurchaseLinkedElsewhere) {
			httpapi.WriteError(w, http.StatusConflict, "purchase_linked_elsewhere", "purchase linked elsewhere")
			return
		}
		switch err.Error() {
		case "product not found", "product not sold on google play", "product kind not purchasable in app",
			"purchase token required", "account email not found":
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", err.Error())
			return
		case "google play verify not configured", "google play client unavailable":
			httpapi.WriteError(w, http.StatusServiceUnavailable, "unavailable", err.Error())
			return
		default:
			if strings.Contains(err.Error(), "subscription") ||
				strings.Contains(err.Error(), "product not purchased") ||
				strings.Contains(err.Error(), "expired") {
				httpapi.WriteError(w, http.StatusBadRequest, "purchase_invalid", err.Error())
				return
			}
			httpapi.WriteError(w, http.StatusBadRequest, "purchase_invalid", "could not verify purchase")
		}
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, summary)
}
