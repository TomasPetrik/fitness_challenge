package iap

import (
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"strings"

	"fitness_challenge/backend/internal/httpapi"
)

type appleVerifyBody struct {
	ProductID         string `json:"product_id"`
	SignedTransaction string `json:"signed_transaction"`
}

type appleSyncBody struct {
	SignedTransactions []string `json:"signed_transactions"`
}

type appleNotificationBody struct {
	SignedPayload string `json:"signedPayload"`
}

func (h *Handler) VerifyApple(w http.ResponseWriter, r *http.Request, userID string) {
	if h.Service == nil {
		httpapi.WriteError(w, http.StatusServiceUnavailable, "unavailable", "purchases unavailable")
		return
	}
	var body appleVerifyBody
	if err := json.NewDecoder(io.LimitReader(r.Body, 1<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	summary, err := h.Service.ConfirmApple(
		r.Context(),
		userID,
		strings.TrimSpace(body.ProductID),
		strings.TrimSpace(body.SignedTransaction),
		httpapi.ClientIP(r),
	)
	writeAppleResult(w, summary, err)
}

func (h *Handler) SyncApple(w http.ResponseWriter, r *http.Request, userID string) {
	if h.Service == nil {
		httpapi.WriteError(w, http.StatusServiceUnavailable, "unavailable", "purchases unavailable")
		return
	}
	var body appleSyncBody
	if err := json.NewDecoder(io.LimitReader(r.Body, 1<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	summary, err := h.Service.SyncApple(r.Context(), userID, body.SignedTransactions, httpapi.ClientIP(r))
	writeAppleResult(w, summary, err)
}

func (h *Handler) AppleNotification(w http.ResponseWriter, r *http.Request) {
	if h.Service == nil {
		httpapi.WriteError(w, http.StatusServiceUnavailable, "unavailable", "purchases unavailable")
		return
	}
	var body appleNotificationBody
	if err := json.NewDecoder(io.LimitReader(r.Body, 1<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	if strings.TrimSpace(body.SignedPayload) == "" {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "signedPayload required")
		return
	}
	if err := h.Service.HandleAppleNotification(r.Context(), body.SignedPayload); err != nil {
		if errors.Is(err, errAppleNotConfigured) {
			httpapi.WriteError(w, http.StatusServiceUnavailable, "unavailable", err.Error())
			return
		}
		if errors.Is(err, errAppleTxInvalid) ||
			errors.Is(err, errAppleBundleMismatch) ||
			errors.Is(err, errAppleEnvMismatch) ||
			strings.Contains(err.Error(), "apple jws") {
			httpapi.WriteError(w, http.StatusBadRequest, "purchase_invalid", "could not verify notification")
			return
		}
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "notification could not be processed")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func writeAppleResult(w http.ResponseWriter, summary any, err error) {
	if err == nil {
		httpapi.WriteJSON(w, http.StatusOK, summary)
		return
	}
	if errors.Is(err, errPurchaseLinkedElsewhere) {
		httpapi.WriteError(w, http.StatusConflict, "purchase_linked_elsewhere", "purchase linked elsewhere")
		return
	}
	if errors.Is(err, errAppleNotConfigured) {
		httpapi.WriteError(w, http.StatusServiceUnavailable, "unavailable", err.Error())
		return
	}
	switch err.Error() {
	case "product not found", "product not sold on app store", "product kind not purchasable in app",
		"account email not found":
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", err.Error())
		return
	}
	if errors.Is(err, errAppleTxInvalid) ||
		errors.Is(err, errAppleBundleMismatch) ||
		errors.Is(err, errAppleEnvMismatch) ||
		errors.Is(err, errAppleProductMismatch) ||
		errors.Is(err, errAppleTransactionNotFound) {
		httpapi.WriteError(w, http.StatusBadRequest, "purchase_invalid", "could not verify purchase")
		return
	}
	httpapi.WriteError(w, http.StatusBadRequest, "purchase_invalid", "could not verify purchase")
}
