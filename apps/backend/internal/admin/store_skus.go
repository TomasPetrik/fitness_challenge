package admin

import (
	"net/http"

	"fitness_challenge/backend/internal/httpapi"
)

func (h *Handler) ProductStoreSKUs(w http.ResponseWriter, r *http.Request) {
	switch r.URL.Query().Get("store") {
	case "google":
		if h.GooglePlay == nil {
			httpapi.WriteJSON(w, http.StatusServiceUnavailable, map[string]string{
				"error": "Google Play API is not configured on the server",
			})
			return
		}
		skus, err := h.GooglePlay.ListGoogleSKUs(r.Context())
		if err != nil {
			httpapi.WriteJSON(w, http.StatusBadGateway, map[string]string{"error": err.Error()})
			return
		}
		httpapi.WriteJSON(w, http.StatusOK, map[string]any{"skus": skus})
	case "apple":
		if h.AppleStore == nil {
			httpapi.WriteJSON(w, http.StatusServiceUnavailable, map[string]string{
				"error": "App Store Connect API is not configured on the server",
			})
			return
		}
		skus, err := h.AppleStore.ListAppleSKUs(r.Context())
		if err != nil {
			httpapi.WriteJSON(w, http.StatusBadGateway, map[string]string{"error": err.Error()})
			return
		}
		httpapi.WriteJSON(w, http.StatusOK, map[string]any{"skus": skus})
	default:
		http.Error(w, "store must be google or apple", http.StatusBadRequest)
	}
}