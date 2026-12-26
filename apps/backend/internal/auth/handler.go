package auth

import (
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"strings"
	"time"

	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

type identityBody struct {
	Email      string `json:"email"`
	Password   string `json:"password"`
	Code       string `json:"code"`
	Purpose    string `json:"purpose"`
	Refresh    string `json:"refresh_token"`
	DeviceID   string `json:"device_id"`
	DeviceName string `json:"device_name"`
	Platform   string `json:"platform"`
	// AppLink is set by app versions that accept the code from the email button.
	AppLink bool `json:"app_link"`
}

func (h *Handler) Register(w http.ResponseWriter, r *http.Request) {
	if !h.ready(w) {
		return
	}
	body, ok := readBody(w, r)
	if !ok {
		return
	}
	err := h.Service.Register(r.Context(), body.Email, body.Password, httpapi.ClientIP(r))
	if writeAuthErr(w, err) {
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (h *Handler) Login(w http.ResponseWriter, r *http.Request) {
	if !h.ready(w) {
		return
	}
	body, ok := readBody(w, r)
	if !ok {
		return
	}
	tokens, err := h.Service.Login(r.Context(), body.Email, body.Password, body.session(r))
	if writeAuthErr(w, err) {
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, tokens)
}

func (h *Handler) RequestCode(w http.ResponseWriter, r *http.Request) {
	if !h.ready(w) {
		return
	}
	body, ok := readBody(w, r)
	if !ok {
		return
	}
	err := h.Service.RequestCode(r.Context(), body.Email, body.Purpose, httpapi.ClientIP(r), body.AppLink)
	if errors.Is(err, errInvalidEmail) {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid email")
		return
	}
	if errors.Is(err, errRateLimited) {
		httpapi.WriteError(w, http.StatusTooManyRequests, "rate_limited", "too many requests")
		return
	}
	if err != nil && !errors.Is(err, errNotConfigured) {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	if errors.Is(err, errNotConfigured) {
		writeAuthErr(w, err)
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (h *Handler) VerifyCode(w http.ResponseWriter, r *http.Request) {
	if !h.ready(w) {
		return
	}
	body, ok := readBody(w, r)
	if !ok {
		return
	}
	current := ""
	if strings.TrimSpace(body.Purpose) == "" || strings.TrimSpace(body.Purpose) == "purchase_link" {
		var authErr error
		current, authErr = h.optionalUserID(r)
		if authErr != nil {
			httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
			return
		}
	}
	tokens, err := h.Service.VerifyCode(r.Context(), body.Email, body.Code, body.Purpose, current, body.session(r))
	if writeAuthErr(w, err) {
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, tokens)
}

func (h *Handler) Refresh(w http.ResponseWriter, r *http.Request) {
	if !h.ready(w) {
		return
	}
	body, ok := readBody(w, r)
	if !ok {
		return
	}
	tokens, err := h.Service.Refresh(r.Context(), body.Refresh, httpapi.ClientIP(r))
	if writeAuthErr(w, err) {
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, tokens)
}

func (h *Handler) Logout(w http.ResponseWriter, r *http.Request) {
	claims, ok := h.claims(w, r)
	if !ok {
		return
	}
	if err := h.Service.Logout(r.Context(), claims.Subject, claims.SessionID); err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (h *Handler) LogoutAll(w http.ResponseWriter, r *http.Request) {
	claims, ok := h.claims(w, r)
	if !ok {
		return
	}
	if err := h.Service.LogoutAll(r.Context(), claims.Subject); err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (h *Handler) Me(w http.ResponseWriter, r *http.Request) {
	claims, ok := h.claims(w, r)
	if !ok {
		return
	}
	user, err := h.Service.Me(r.Context(), claims.Subject)
	if errors.Is(err, errNotFound) {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, user)
}

func (h *Handler) DeleteAccount(w http.ResponseWriter, r *http.Request) {
	claims, ok := h.claims(w, r)
	if !ok {
		return
	}
	err := h.Service.DeleteAccount(r.Context(), claims.Subject)
	if errors.Is(err, errNotFound) {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (h *Handler) Sessions(w http.ResponseWriter, r *http.Request) {
	claims, ok := h.claims(w, r)
	if !ok {
		return
	}
	list, err := h.Service.Sessions(r.Context(), claims.Subject, claims.SessionID)
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]any{"sessions": list})
}

func (h *Handler) DeleteSession(w http.ResponseWriter, r *http.Request) {
	claims, ok := h.claims(w, r)
	if !ok {
		return
	}
	err := h.Service.RevokeSession(r.Context(), claims.Subject, r.PathValue("id"))
	if errors.Is(err, errNotFound) {
		httpapi.WriteError(w, http.StatusNotFound, "not_found", "session not found")
		return
	}
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (h *Handler) ready(w http.ResponseWriter) bool {
	if h.Service != nil && h.Service.enabled() {
		return true
	}
	httpapi.WriteError(w, http.StatusServiceUnavailable, "auth_unconfigured", "authentication is not configured")
	return false
}

// ReleaseGuestDevice is called with the phone token after the app is a guest.
func (h *Handler) ReleaseGuestDevice(w http.ResponseWriter, r *http.Request) {
	if !h.ready(w) {
		return
	}
	deviceID, _ := r.Context().Value(httpapi.CtxDeviceID).(string)
	if strings.TrimSpace(deviceID) == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	if err := h.Service.ReleaseGuestDevice(r.Context(), deviceID); err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (h *Handler) UserID(w http.ResponseWriter, r *http.Request) (string, bool) {
	claims, ok := h.claims(w, r)
	if !ok {
		return "", false
	}
	return claims.Subject, true
}

// LiveUserID reads a user access token from X-User-Access-Token.
// Config uses this so a phone token cannot inherit the previous account.
func (h *Handler) LiveUserID(r *http.Request) string {
	if h.Service == nil || !h.Service.enabled() {
		return ""
	}
	raw := strings.TrimSpace(strings.TrimPrefix(r.Header.Get("X-User-Access-Token"), "Bearer "))
	if raw == "" {
		return ""
	}
	now := time.Now().UTC()
	claims, err := h.Service.Authenticate(raw, now)
	if err != nil {
		return ""
	}
	if err := h.Service.RequireLiveSession(r.Context(), claims.Subject, claims.SessionID, now); err != nil {
		return ""
	}
	return claims.Subject
}

func (h *Handler) claims(w http.ResponseWriter, r *http.Request) (accessClaims, bool) {
	if !h.ready(w) {
		return accessClaims{}, false
	}
	now := time.Now().UTC()
	raw := bearer(r)
	claims, err := h.Service.Authenticate(raw, now)
	if err != nil {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return accessClaims{}, false
	}
	err = h.Service.RequireLiveSession(r.Context(), claims.Subject, claims.SessionID, now)
	if errors.Is(err, errCredentials) {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return accessClaims{}, false
	}
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
		return accessClaims{}, false
	}
	return claims, true
}

func (b identityBody) session(r *http.Request) SessionInput {
	return SessionInput{
		DeviceID:   b.DeviceID,
		DeviceName: b.DeviceName,
		Platform:   b.Platform,
		IP:         httpapi.ClientIP(r),
		UserAgent:  r.UserAgent(),
	}
}

func readBody(w http.ResponseWriter, r *http.Request) (identityBody, bool) {
	var body identityBody
	dec := json.NewDecoder(io.LimitReader(r.Body, 1<<20))
	if err := dec.Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return identityBody{}, false
	}
	return body, true
}

func (h *Handler) optionalUserID(r *http.Request) (string, error) {
	raw := bearer(r)
	if raw == "" {
		return "", nil
	}
	now := time.Now().UTC()
	claims, err := h.Service.Authenticate(raw, now)
	if err != nil {
		return "", err
	}
	if err := h.Service.RequireLiveSession(r.Context(), claims.Subject, claims.SessionID, now); err != nil {
		return "", err
	}
	return claims.Subject, nil
}

func bearer(r *http.Request) string {
	return strings.TrimSpace(strings.TrimPrefix(r.Header.Get("Authorization"), "Bearer "))
}

func writeAuthErr(w http.ResponseWriter, err error) bool {
	if err == nil {
		return false
	}
	switch {
	case errors.Is(err, errInvalidEmail), errors.Is(err, errInvalidPassword):
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid request")
	case errors.Is(err, errCredentials), errors.Is(err, errInvalidCode):
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_credentials", "invalid credentials")
	case errors.Is(err, errExpiredCode):
		httpapi.WriteError(w, http.StatusUnauthorized, "expired_code", "code expired")
	case errors.Is(err, errTooManyAttempts):
		httpapi.WriteError(w, http.StatusUnauthorized, "too_many_attempts", "too many attempts")
	case errors.Is(err, errUnverified):
		httpapi.WriteError(w, http.StatusForbidden, "verification_required", "email verification required")
	case errors.Is(err, errBlocked):
		httpapi.WriteError(w, http.StatusForbidden, "account_blocked", "account blocked")
	case errors.Is(err, errLinkConflict):
		httpapi.WriteError(w, http.StatusConflict, "account_link_conflict", "account already linked")
	case errors.Is(err, errRateLimited):
		httpapi.WriteError(w, http.StatusTooManyRequests, "rate_limited", "too many requests")
	case errors.Is(err, errNotConfigured):
		httpapi.WriteError(w, http.StatusServiceUnavailable, "auth_unconfigured", "authentication is not configured")
	default:
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "internal error")
	}
	return true
}
