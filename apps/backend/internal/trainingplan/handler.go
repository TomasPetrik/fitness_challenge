package trainingplan

import (
	"encoding/json"
	"log/slog"
	"net/http"

	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

func (h *Handler) Get(w http.ResponseWriter, r *http.Request) {
	deviceID := deviceID(r)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	plans, ok, err := h.Service.Load(r.Context(), deviceID)
	if err != nil {
		slog.Error("load training plans", "err", err)
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not load training plans")
		return
	}
	var body any
	if ok {
		body = plans
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]any{"plans": body})
}

func (h *Handler) Put(w http.ResponseWriter, r *http.Request) {
	deviceID := deviceID(r)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	var body struct {
		Plans json.RawMessage `json:"plans"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1<<16)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	patch, err := DecodePlans(body.Plans)
	if err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_plans", "invalid plans")
		return
	}
	if err := h.Service.Save(r.Context(), deviceID, patch); err != nil {
		slog.Error("save training plans", "err", err)
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not save training plans")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]bool{"saved": true})
}

func deviceID(r *http.Request) string {
	id, _ := r.Context().Value(httpapi.CtxDeviceID).(string)
	return id
}
