package devicestate

import (
	"encoding/json"
	"log/slog"
	"net/http"

	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

type profileBody struct {
	AgeYears   int      `json:"age_years"`
	Sex        string   `json:"sex"`
	Standards  []string `json:"standards"`
	WeightKg   *int     `json:"weight_kg"`
	RestingBpm *int     `json:"resting_bpm"`
}

type profileRequest struct {
	Profile     profileBody `json:"profile"`
	ReplaceUser bool        `json:"replace_user"`
}

type settingsRequest struct {
	Settings json.RawMessage `json:"settings"`
}

func (h *Handler) GetProfile(w http.ResponseWriter, r *http.Request) {
	deviceID := deviceID(r)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	profile, source, err := h.Service.LoadProfileSource(r.Context(), deviceID)
	if err != nil {
		slog.Error("load profile", "err", err)
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not load profile")
		return
	}
	var body any
	if source != "none" {
		body = profile.JSON()
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]any{"profile": body, "source": source})
}

func (h *Handler) PutProfile(w http.ResponseWriter, r *http.Request) {
	deviceID := deviceID(r)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	var body profileRequest
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	err := h.Service.SaveProfile(r.Context(), deviceID, Profile{
		AgeYears:   body.Profile.AgeYears,
		Sex:        body.Profile.Sex,
		Standards:  body.Profile.Standards,
		WeightKg:   body.Profile.WeightKg,
		RestingBpm: body.Profile.RestingBpm,
	}, body.ReplaceUser)
	if err != nil {
		if err.Error() == "invalid_profile" {
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_profile", "invalid profile")
			return
		}
		slog.Error("save profile", "err", err)
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not save profile")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]bool{"saved": true})
}

func (h *Handler) GetSettings(w http.ResponseWriter, r *http.Request) {
	deviceID := deviceID(r)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	settings, ok, err := h.Service.LoadSettings(r.Context(), deviceID)
	if err != nil {
		slog.Error("load settings", "err", err)
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not load settings")
		return
	}
	var body any
	if ok {
		if encoded := settings.JSON(); len(encoded) > 0 {
			body = encoded
		}
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]any{"settings": body})
}

func (h *Handler) PutSettings(w http.ResponseWriter, r *http.Request) {
	deviceID := deviceID(r)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	var body settingsRequest
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	patch, err := DecodeSettingsPatch(body.Settings)
	if err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_settings", "invalid settings")
		return
	}
	if err := h.Service.SaveSettings(r.Context(), deviceID, patch); err != nil {
		if err.Error() == "invalid_settings" {
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_settings", "invalid settings")
			return
		}
		slog.Error("save settings", "err", err)
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not save settings")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]bool{"saved": true})
}

func deviceID(r *http.Request) string {
	id, _ := r.Context().Value(httpapi.CtxDeviceID).(string)
	return id
}
