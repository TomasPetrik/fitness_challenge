package apidebuglog

import (
	"encoding/json"
	"net/http"
	"strings"
	"time"

	"fitness_challenge/backend/internal/httpapi"
)

const maxUploadBytes = 4 << 20

type Handler struct {
	Store *Store
}

type uploadBody struct {
	Entries []Entry `json:"entries"`
}

func (h *Handler) Upload(w http.ResponseWriter, r *http.Request) {
	deviceID, _ := r.Context().Value(httpapi.CtxDeviceID).(string)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	ok, err := h.Store.DeviceDevOK(r.Context(), deviceID)
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not verify device")
		return
	}
	if !ok {
		httpapi.WriteError(w, http.StatusForbidden, "forbidden", "dev devices only")
		return
	}
	var body uploadBody
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, maxUploadBytes)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	if len(body.Entries) == 0 {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "entries required")
		return
	}
	if len(body.Entries) > 500 {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "too many entries")
		return
	}
	for i := range body.Entries {
		entry := &body.Entries[i]
		entry.Method = strings.ToUpper(strings.TrimSpace(entry.Method))
		entry.Path = strings.TrimSpace(entry.Path)
		if entry.Method == "" || entry.Path == "" {
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid entry")
			return
		}
		if entry.Timestamp.IsZero() {
			entry.Timestamp = time.Now().UTC()
		}
	}
	platform, _ := r.Context().Value(httpapi.CtxPlatform).(string)
	version, _ := r.Context().Value(httpapi.CtxVersion).(string)
	build, _ := r.Context().Value(httpapi.CtxBuild).(int)
	id, err := h.Store.InsertBatch(r.Context(), deviceID, platform, version, build, body.Entries)
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not store log")
		return
	}
	httpapi.WriteJSON(w, http.StatusCreated, map[string]string{"id": id})
}

func (h *Handler) DeleteMine(w http.ResponseWriter, r *http.Request) {
	deviceID, _ := r.Context().Value(httpapi.CtxDeviceID).(string)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	ok, err := h.Store.DeviceDevOK(r.Context(), deviceID)
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not verify device")
		return
	}
	if !ok {
		httpapi.WriteError(w, http.StatusForbidden, "forbidden", "dev devices only")
		return
	}
	if err := h.Store.DeleteForDevice(r.Context(), deviceID); err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not delete logs")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}