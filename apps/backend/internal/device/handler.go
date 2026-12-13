package device

import (
	"context"
	"encoding/json"
	"net/http"
	"strconv"
	"strings"

	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

type registerBody struct {
	InstallationID   string `json:"installation_id"`
	DeviceIdentifier string `json:"device_identifier"`
	Platform         string `json:"platform"`
	Environment      string `json:"environment"`
	Device           struct {
		Manufacturer string `json:"manufacturer"`
		Model        string `json:"model"`
		OSVersion    string `json:"os_version"`
	} `json:"device"`
	App struct {
		Version string `json:"version"`
		Build   string `json:"build"`
	} `json:"app"`
}

func (h *Handler) Register(w http.ResponseWriter, r *http.Request) {
	var body registerBody
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	build, _ := strconv.Atoi(strings.TrimSpace(body.App.Build))
	if value, ok := r.Context().Value(httpapi.CtxBuild).(int); ok && value > 0 {
		build = value
	}
	version := strings.TrimSpace(body.App.Version)
	if value, ok := r.Context().Value(httpapi.CtxVersion).(string); ok && value != "" {
		version = value
	}
	platform := body.Platform
	if value, ok := r.Context().Value(httpapi.CtxPlatform).(string); ok && value != "" {
		platform = value
	}
	bearer := strings.TrimSpace(strings.TrimPrefix(r.Header.Get("Authorization"), "Bearer "))
	result, err := h.Service.Register(r.Context(), RegisterRequest{
		InstallationID:   body.InstallationID,
		DeviceIdentifier: body.DeviceIdentifier,
		Platform:         platform,
		Environment:      body.Environment,
		Manufacturer:     body.Device.Manufacturer,
		Model:            body.Device.Model,
		OSVersion:        body.Device.OSVersion,
		AppVersion:       version,
		AppBuild:         build,
		BearerToken:      bearer,
	})
	if err != nil {
		switch err.Error() {
		case "device_blocked":
			httpapi.WriteError(w, http.StatusForbidden, "device_blocked", "device blocked")
		case "invalid platform", "invalid installation_id", "invalid environment":
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", err.Error())
		default:
			httpapi.WriteError(w, http.StatusInternalServerError, "internal", "registration failed")
		}
		return
	}
	status := http.StatusOK
	if result.Created {
		status = http.StatusCreated
	}
	httpapi.WriteJSON(w, status, result)
}

func AuthMiddleware(svc *Service) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			bearer := strings.TrimSpace(strings.TrimPrefix(r.Header.Get("Authorization"), "Bearer "))
			identity, err := svc.Authenticate(r.Context(), bearer)
			if err != nil {
				code := err.Error()
				status := http.StatusUnauthorized
				if code == "device_blocked" {
					status = http.StatusForbidden
				}
				if code != "invalid_token" && code != "device_blocked" {
					httpapi.WriteError(w, http.StatusInternalServerError, "internal", "authentication failed")
					return
				}
				httpapi.WriteError(w, status, code, "unauthorized")
				return
			}
			build, _ := r.Context().Value(httpapi.CtxBuild).(int)
			version, _ := r.Context().Value(httpapi.CtxVersion).(string)
			svc.TouchSeen(r.Context(), identity.ID, build, version)
			ctx := context.WithValue(r.Context(), httpapi.CtxDeviceID, identity.ID)
			ctx = context.WithValue(ctx, httpapi.CtxAccountID, identity.AccountID)
			ctx = context.WithValue(ctx, httpapi.CtxUserID, identity.UserID)
			next.ServeHTTP(w, r.WithContext(ctx))
		})
	}
}
