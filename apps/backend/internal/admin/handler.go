package admin

import (
	"bytes"
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
	"html/template"
	"net/http"
	"strconv"
	"strings"
	"time"

	"fitness_challenge/backend/internal/accesspreview"
	"fitness_challenge/backend/internal/appupdate"
	"fitness_challenge/backend/internal/catalog"
	"fitness_challenge/backend/internal/deliveryproof"
	"fitness_challenge/backend/internal/devicestate"
	"fitness_challenge/backend/internal/entitlement"
	"fitness_challenge/backend/internal/gopay"
	"fitness_challenge/backend/internal/iap"
	"fitness_challenge/backend/internal/mail"
	"fitness_challenge/backend/internal/paymentsettings"
)

type Handler struct {
	Store        *Store
	DB           *sql.DB
	Updates      *appupdate.Service
	Access       *accesspreview.Service
	Catalog      *catalog.Service
	Entitlements *entitlement.Service
	Proof        *deliveryproof.Service
	Mail         mail.Sender
	Tmpl         *template.Template
	GoPay        *gopay.Registry
	PaySettings  *paymentsettings.Service
	GooglePlay   *iap.GooglePlay
	AppleStore   *iap.AppStoreClient
}

func (h *Handler) LoginForm(w http.ResponseWriter, r *http.Request) {
	_ = h.Tmpl.ExecuteTemplate(w, "login.html", map[string]any{"Error": ""})
}

func (h *Handler) LoginSubmit(w http.ResponseWriter, r *http.Request) {
	_ = r.ParseForm()
	adminID, err := h.Store.Authenticate(strings.TrimSpace(r.Form.Get("username")), r.Form.Get("password"))
	if err != nil {
		w.WriteHeader(http.StatusUnauthorized)
		_ = h.Tmpl.ExecuteTemplate(w, "login.html", map[string]any{"Error": "Invalid credentials"})
		return
	}
	cookie, _, err := h.Store.CreateSession(adminID, clientIP(r), r.UserAgent())
	if err != nil {
		http.Error(w, "session error", http.StatusInternalServerError)
		return
	}
	secure := r.TLS != nil || strings.EqualFold(r.Header.Get("X-Forwarded-Proto"), "https")
	http.SetCookie(w, &http.Cookie{
		Name: "__Host-fch_admin", Value: cookie, Path: "/", HttpOnly: true,
		Secure: true, SameSite: http.SameSiteStrictMode, MaxAge: int(sessionTTL.Seconds()),
	})
	http.SetCookie(w, &http.Cookie{
		Name: "fch_admin", Value: cookie, Path: "/", HttpOnly: true,
		Secure: secure, SameSite: http.SameSiteStrictMode, MaxAge: int(sessionTTL.Seconds()),
	})
	http.Redirect(w, r, "/admin", http.StatusSeeOther)
}

func (h *Handler) Logout(w http.ResponseWriter, r *http.Request) {
	if cookie := readSessionCookie(r); cookie != "" {
		h.Store.DeleteSession(cookie)
	}
	http.SetCookie(w, &http.Cookie{Name: "__Host-fch_admin", Value: "", Path: "/", MaxAge: -1})
	http.SetCookie(w, &http.Cookie{Name: "fch_admin", Value: "", Path: "/", MaxAge: -1})
	http.Redirect(w, r, "/admin/login", http.StatusSeeOther)
}

func (h *Handler) RequireAuth(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		cookie := readSessionCookie(r)
		if cookie == "" {
			http.Redirect(w, r, "/admin/login", http.StatusSeeOther)
			return
		}
		adminID, csrf, err := h.Store.Session(cookie)
		if err != nil {
			http.Redirect(w, r, "/admin/login", http.StatusSeeOther)
			return
		}
		next.ServeHTTP(w, r.WithContext(withAdmin(r.Context(), adminID, csrf)))
	})
}

func (h *Handler) Dashboard(w http.ResponseWriter, r *http.Request) {
	var accounts, devices, trainings int
	_ = h.DB.QueryRow(`SELECT COUNT(*) FROM accounts`).Scan(&accounts)
	_ = h.DB.QueryRow(`SELECT COUNT(*) FROM devices`).Scan(&devices)
	_ = h.DB.QueryRow(`SELECT COUNT(*) FROM trainings`).Scan(&trainings)
	versions, err := h.versionMix()
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	_ = h.Tmpl.ExecuteTemplate(w, "dashboard.html", map[string]any{
		"Accounts": accounts, "Devices": devices, "Trainings": trainings, "Versions": versions,
	})
}

func (h *Handler) Accounts(w http.ResponseWriter, r *http.Request) {
	list, err := h.listAccounts()
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	_ = h.Tmpl.ExecuteTemplate(w, "accounts.html", map[string]any{
		"Accounts": list, "SelectedID": "",
	})
}

func (h *Handler) AccountDetail(w http.ResponseWriter, r *http.Request) {
	h.renderAccount(w, r, r.PathValue("id"), "", "")
}

func (h *Handler) AccountDevice(w http.ResponseWriter, r *http.Request) {
	h.renderAccount(w, r, r.PathValue("id"), r.PathValue("deviceID"), "")
}

func (h *Handler) AccountDeviceTraining(w http.ResponseWriter, r *http.Request) {
	h.renderAccount(w, r, r.PathValue("id"), r.PathValue("deviceID"), r.PathValue("trainingID"))
}

func (h *Handler) AccountTraining(w http.ResponseWriter, r *http.Request) {
	h.renderAccount(w, r, r.PathValue("id"), "", r.PathValue("trainingID"))
}

func (h *Handler) Devices(w http.ResponseWriter, r *http.Request) {
	list, err := h.listDevices()
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	_ = h.Tmpl.ExecuteTemplate(w, "devices.html", map[string]any{
		"Devices": list, "SelectedID": "",
	})
}

func (h *Handler) DeviceDetail(w http.ResponseWriter, r *http.Request) {
	h.renderDevice(w, r, r.PathValue("id"), "")
}

func (h *Handler) DeviceTraining(w http.ResponseWriter, r *http.Request) {
	h.renderDevice(w, r, r.PathValue("id"), r.PathValue("trainingID"))
}

func (h *Handler) TrainingDetail(w http.ResponseWriter, r *http.Request) {
	item, _, _, err := h.training(r.PathValue("id"))
	if err == sql.ErrNoRows {
		http.NotFound(w, r)
		return
	}
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	http.Redirect(w, r, "/admin/devices/"+item.DeviceID+"/trainings/"+item.ID, http.StatusSeeOther)
}

func (h *Handler) renderDevice(w http.ResponseWriter, r *http.Request, id, trainingID string) {
	list, err := h.listDevices()
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	pane, err := h.devicePaneData(r.Context(), id, "/admin/devices/"+id+"/trainings", trainingID, "/admin/devices/"+id, csrfFrom(r))
	if err == sql.ErrNoRows {
		http.NotFound(w, r)
		return
	}
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	data := map[string]any{
		"Devices": list, "SelectedID": id,
		"Selected": pane["Selected"], "Onboarding": pane["Onboarding"],
		"Account":  pane["Account"],
		"Settings": pane["Settings"], "Trainings": pane["Trainings"],
		"AccessNow": pane["AccessNow"], "GlobalMode": h.globalMode(),
		"CSRF": csrfFrom(r), "AccessNext": "/admin/devices/" + id,
		"Narrow":             pane["Narrow"],
		"StrengthHeartChart": pane["StrengthHeartChart"], "StrengthHeartLegend": pane["StrengthHeartLegend"],
		"HasStrengthHeartChart": pane["HasStrengthHeartChart"],
	}
	if trainingID != "" {
		if err := h.attachTraining(r.Context(), data, trainingID, id, "/admin/devices/"+id); err != nil {
			if err == sql.ErrNoRows {
				http.NotFound(w, r)
				return
			}
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
	}
	_ = h.Tmpl.ExecuteTemplate(w, "devices.html", data)
}

func (h *Handler) renderAccount(w http.ResponseWriter, r *http.Request, id, deviceID, trainingID string) {
	list, err := h.listAccounts()
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	account, err := h.account(id)
	if err == sql.ErrNoRows {
		http.NotFound(w, r)
		return
	}
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	devices, err := h.devicesForAccount(id)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	if deviceID != "" && !ownsDevice(devices, deviceID) {
		http.NotFound(w, r)
		return
	}
	trainings, err := h.trainingsForAccount(id)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	if trainingID != "" {
		ok, err := h.trainingBelongsToAccount(trainingID, id)
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		if !ok {
			http.NotFound(w, r)
			return
		}
	}
	entitled, err := h.accountHasPremium(r.Context(), id)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	data := map[string]any{
		"Accounts": list, "SelectedID": id, "Selected": account,
		"Devices":    markDevices(devices, "/admin/accounts/"+id+"/devices", deviceID),
		"Trainings":  markTrainings(trainings, "/admin/accounts/"+id+"/trainings", trainingID),
		"AccessNow":  accessViewFrom(accesspreview.PictureOf("", account.AccessMode, h.globalMode(), entitled)),
		"GlobalMode": h.globalMode(),
		"CSRF":       csrfFrom(r),
		"AccessNext": "/admin/accounts/" + id,
	}
	if deviceID != "" {
		pane, err := h.devicePaneData(r.Context(), deviceID, "/admin/accounts/"+id+"/devices/"+deviceID+"/trainings", trainingID, "/admin/accounts/"+id+"/devices/"+deviceID, csrfFrom(r))
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		data["DevicePane"] = pane
	}
	if trainingID != "" {
		deviceHref := "/admin/accounts/" + id + "/devices/" + deviceID
		if err := h.attachTraining(r.Context(), data, trainingID, deviceID, deviceHref); err != nil {
			if err == sql.ErrNoRows {
				http.NotFound(w, r)
				return
			}
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		if deviceID == "" {
			if item, ok := data["Training"].(trainingView); ok {
				data["DeviceHref"] = "/admin/accounts/" + id + "/devices/" + item.DeviceID
			}
		}
	}
	_ = h.Tmpl.ExecuteTemplate(w, "accounts.html", data)
}

func (h *Handler) devicePaneData(ctx context.Context, deviceID, trainingBase, trainingID, accessNext, csrf string) (map[string]any, error) {
	device, err := h.device(deviceID)
	if err != nil {
		return nil, err
	}
	trainings, err := h.trainingsForDevice(deviceID)
	if err != nil {
		return nil, err
	}
	profile, err := h.onboarding(ctx, deviceID)
	if err != nil {
		return nil, err
	}
	account, err := h.deviceAccount(ctx, deviceID)
	if err != nil {
		return nil, err
	}
	var settingsUser sql.NullString
	_ = h.DB.QueryRowContext(ctx, `SELECT user_id FROM devices WHERE id = ?`, deviceID).Scan(&settingsUser)
	stored, saved, err := (&devicestate.Service{DB: h.DB}).LoadSettings(ctx, settingsUser.String)
	if err != nil {
		return nil, err
	}
	entitled, err := h.deviceHasPremium(ctx, deviceID)
	if err != nil {
		return nil, err
	}
	accountMode, err := h.accountMode(ctx, device.AccountID)
	if err != nil {
		return nil, err
	}
	chart, legend, err := h.strengthHeartProgression(deviceID, profile.Bounds)
	if err != nil {
		return nil, err
	}
	return map[string]any{
		"Selected": device, "Onboarding": profile, "Account": account, "Settings": settingsFrom(stored, saved),
		"Trainings":  markTrainings(trainings, trainingBase, trainingID),
		"Narrow":     trainingID != "",
		"AccessNow":  accessViewFrom(accesspreview.PictureOf(device.AccessMode, accountMode, h.globalMode(), entitled)),
		"GlobalMode": h.globalMode(),
		"CSRF":       csrf, "AccessNext": accessNext,
		"StrengthHeartChart": chart, "StrengthHeartLegend": legend,
		"HasStrengthHeartChart": chart != "",
	}, nil
}

type deviceAccount struct {
	ID    string
	Email string
}

func (h *Handler) deviceAccount(ctx context.Context, deviceID string) (deviceAccount, error) {
	userID, ok, err := (&devicestate.Service{DB: h.DB}).SignedInUserID(ctx, deviceID)
	if err != nil || !ok {
		return deviceAccount{}, err
	}
	var email string
	err = h.DB.QueryRowContext(ctx, `SELECT email FROM users WHERE id = ?`, userID).Scan(&email)
	if errors.Is(err, sql.ErrNoRows) {
		return deviceAccount{}, nil
	}
	if err != nil {
		return deviceAccount{}, err
	}
	return deviceAccount{ID: userID, Email: email}, nil
}

func (h *Handler) globalMode() string {
	if h.Access == nil {
		return accesspreview.Premium
	}
	return h.Access.Mode()
}

func (h *Handler) accountMode(ctx context.Context, accountID string) (string, error) {
	if accountID == "" {
		return "", nil
	}
	var mode string
	err := h.DB.QueryRowContext(ctx, `SELECT COALESCE(access_mode, '') FROM accounts WHERE id = ?`, accountID).Scan(&mode)
	if errors.Is(err, sql.ErrNoRows) {
		return "", nil
	}
	return mode, err
}

func (h *Handler) deviceHasPremium(ctx context.Context, deviceID string) (bool, error) {
	var has int
	err := h.DB.QueryRowContext(ctx, `
		SELECT EXISTS (
			SELECT 1
			FROM user_sessions s
			JOIN entitlements e ON e.status = 'active'
				AND e.entitlement_type IN ('premium', 'subscription', 'purchased_program')
				AND (e.valid_until IS NULL OR e.valid_until > UTC_TIMESTAMP(6))
				AND (
					e.user_id = s.user_id
					OR e.customer_id IN (SELECT id FROM customers WHERE user_id = s.user_id)
				)
			WHERE s.device_id = ? AND s.revoked_at IS NULL
		)`, deviceID).Scan(&has)
	return has == 1, err
}

func (h *Handler) accountHasPremium(ctx context.Context, accountID string) (bool, error) {
	var has int
	err := h.DB.QueryRowContext(ctx, `
		SELECT EXISTS (
			SELECT 1 FROM entitlements e
			WHERE e.status = 'active'
				AND e.entitlement_type IN ('premium', 'subscription', 'purchased_program')
				AND (e.valid_until IS NULL OR e.valid_until > UTC_TIMESTAMP(6))
				AND (
					e.user_id IN (
						SELECT u.id FROM users u
						JOIN accounts a ON a.email = u.email
						WHERE a.id = ? AND a.email IS NOT NULL AND a.email <> ''
					)
					OR e.user_id IN (
						SELECT s.user_id FROM user_sessions s
						JOIN devices d ON d.id = s.device_id
						WHERE d.account_id = ? AND s.revoked_at IS NULL AND s.user_id IS NOT NULL
					)
					OR e.customer_id IN (
						SELECT c.id FROM customers c
						WHERE c.user_id IN (
							SELECT u.id FROM users u
							JOIN accounts a ON a.email = u.email
							WHERE a.id = ? AND a.email IS NOT NULL AND a.email <> ''
						)
						OR c.user_id IN (
							SELECT s.user_id FROM user_sessions s
							JOIN devices d ON d.id = s.device_id
							WHERE d.account_id = ? AND s.revoked_at IS NULL AND s.user_id IS NOT NULL
						)
					)
				)
		)`, accountID, accountID, accountID, accountID).Scan(&has)
	return has == 1, err
}

func (h *Handler) attachTraining(ctx context.Context, data map[string]any, trainingID, deviceID, deviceHref string) error {
	item, chart, samples, err := h.training(trainingID)
	if err != nil {
		return err
	}
	if deviceID != "" && item.DeviceID != deviceID {
		return sql.ErrNoRows
	}
	profile, err := h.onboarding(ctx, item.DeviceID)
	if err != nil {
		return err
	}
	zones, err := profile.zonesJSON()
	if err != nil {
		return err
	}
	item.Zones = zoneLines(samples, profile.Bounds, item.duration)
	data["Training"] = item
	data["HasSamples"] = chart != ""
	data["Chart"] = chart
	data["Zones"] = zones
	data["Onboarding"] = profile
	data["DeviceHref"] = deviceHref
	return nil
}

func (h *Handler) trainingBelongsToAccount(trainingID, accountID string) (bool, error) {
	var one int
	err := h.DB.QueryRow(`
		SELECT 1 FROM trainings t
		WHERE t.id = ? AND (
			t.account_id = ? OR t.device_id IN (SELECT id FROM devices WHERE account_id = ?)
		)`, trainingID, accountID, accountID).Scan(&one)
	if err == sql.ErrNoRows {
		return false, nil
	}
	return err == nil, err
}

func ownsDevice(devices []deviceView, deviceID string) bool {
	for _, item := range devices {
		if item.ID == deviceID {
			return true
		}
	}
	return false
}

func markDevices(items []deviceView, base, selected string) []deviceView {
	for i := range items {
		items[i].Href = base + "/" + items[i].ID
		items[i].Selected = items[i].ID == selected
	}
	return items
}

func markTrainings(items []trainingView, base, selected string) []trainingView {
	for i := range items {
		items[i].Href = base + "/" + items[i].ID
		items[i].Selected = items[i].ID == selected && selected != ""
	}
	return items
}

func (h *Handler) AccessGet(w http.ResponseWriter, r *http.Request) {
	h.renderAccess(w, r, r.URL.Query().Get("saved") == "1")
}

func (h *Handler) DeviceAccessPost(w http.ResponseWriter, r *http.Request) {
	h.saveScope(w, r, func() error {
		return h.Access.SetDevice(r.Context(), r.PathValue("id"), r.Form.Get("mode"))
	}, "/admin/devices/"+r.PathValue("id"))
}

func (h *Handler) AccountAccessPost(w http.ResponseWriter, r *http.Request) {
	h.saveScope(w, r, func() error {
		return h.Access.SetAccount(r.Context(), r.PathValue("id"), r.Form.Get("mode"))
	}, "/admin/accounts/"+r.PathValue("id"))
}

func (h *Handler) UserAccessPost(w http.ResponseWriter, r *http.Request) {
	h.saveScope(w, r, func() error {
		return h.Access.SetUser(r.Context(), r.PathValue("id"), r.Form.Get("mode"))
	}, "/admin/users/"+r.PathValue("id"))
}

func (h *Handler) saveScope(w http.ResponseWriter, r *http.Request, save func() error, fallback string) {
	_ = r.ParseForm()
	if r.Form.Get("csrf") != csrfFrom(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	if err := save(); err != nil {
		if err == sql.ErrNoRows {
			http.NotFound(w, r)
			return
		}
		http.Error(w, "mode", http.StatusBadRequest)
		return
	}
	next := r.Form.Get("next")
	if !strings.HasPrefix(next, "/admin/") && next != "/admin" {
		next = fallback
	}
	http.Redirect(w, r, next, http.StatusSeeOther)
}

func (h *Handler) AccessPost(w http.ResponseWriter, r *http.Request) {
	_ = r.ParseForm()
	if r.Form.Get("csrf") != csrfFrom(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	if err := h.Access.Set(r.Context(), r.Form.Get("mode")); err != nil {
		http.Error(w, "mode", http.StatusBadRequest)
		return
	}
	h.audit(r, "access.mode", "access_preview", "1", map[string]string{"mode": r.Form.Get("mode")})
	http.Redirect(w, r, "/admin/access?saved=1", http.StatusSeeOther)
}

func (h *Handler) renderAccess(w http.ResponseWriter, r *http.Request, saved bool) {
	mode := accesspreview.Premium
	if h.Access != nil {
		mode = h.Access.Mode()
	}
	_ = h.Tmpl.ExecuteTemplate(w, "access.html", map[string]any{
		"Mode": mode, "CSRF": csrfFrom(r), "Saved": saved,
	})
}

func (h *Handler) AppVersionsGet(w http.ResponseWriter, r *http.Request) {
	platform := r.PathValue("platform")
	if platform != "android" && platform != "ios" {
		platform = ""
	}
	h.renderVersions(w, r, platform, "")
}

func (h *Handler) AppVersionsPost(w http.ResponseWriter, r *http.Request) {
	_ = r.ParseForm()
	if r.Form.Get("csrf") != csrfFrom(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	platform := r.Form.Get("platform")
	if platform != "android" && platform != "ios" {
		http.Error(w, "platform", http.StatusBadRequest)
		return
	}
	minBuild, _ := strconv.Atoi(r.Form.Get("min_supported_build"))
	latest, _ := strconv.Atoi(r.Form.Get("latest_build"))
	if minBuild < 0 || latest < 0 || latest < minBuild {
		http.Error(w, "latest_build must be >= min_supported_build", http.StatusBadRequest)
		return
	}
	version, err := appupdate.NormalizeLatestVersion(r.Form.Get("latest_version"))
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	url := strings.TrimSpace(r.Form.Get("update_url"))
	message := strings.TrimSpace(r.Form.Get("message"))
	if r.Form.Get("confirm") != "1" {
		blocked, err := h.Updates.CountBlocked(r.Context(), platform, minBuild)
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		_ = h.Tmpl.ExecuteTemplate(w, "app_versions_confirm.html", map[string]any{
			"Platform": platform, "Min": minBuild, "Latest": latest, "Version": version,
			"URL": url, "Message": message, "Blocked": blocked, "CSRF": csrfFrom(r),
		})
		return
	}
	if err := h.Updates.Set(r.Context(), platform, minBuild, latest, version, url, message, adminIDFrom(r)); err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	http.Redirect(w, r, "/admin/app-versions/"+platform, http.StatusSeeOther)
}

func (h *Handler) renderVersions(w http.ResponseWriter, r *http.Request, platform, flash string) {
	android := h.Updates.Policy("android")
	ios := h.Updates.Policy("ios")
	var selected any
	switch platform {
	case "android":
		selected = android
	case "ios":
		selected = ios
	}
	_ = h.Tmpl.ExecuteTemplate(w, "app_versions.html", map[string]any{
		"Android": android, "IOS": ios, "Selected": selected,
		"SelectedPlatform": platform, "CSRF": csrfFrom(r), "Flash": flash,
	})
}

type accountView struct {
	ID, Email, Name, Status, AccessMode, Created string
	Devices, Trainings                           int
}

type deviceView struct {
	ID, InstallationID, Environment, AccountID, Platform, Label, OS, Version, Status, AccessMode, LastSeen, Created string
	Trainings                                                                                                       int
	Href                                                                                                            string
	Selected                                                                                                        bool
}

type trainingView struct {
	ID, ClientID, DeviceID, AccountID, Name, Started, Ended, Duration, Deleted string
	Avg, Max, Samples                                                          string
	SampleTotal                                                                int
	Href                                                                       string
	Selected                                                                   bool
	Zones                                                                      []zoneLine
	Reps                                                                       []repLine
	duration                                                                   time.Duration
}

// heartRateChart is the payload for the same summary chart the app paints
// after a training: microseconds on the time axis, bpm on the trace.
type heartRateChart struct {
	Started int64            `json:"started"`
	Ended   int64            `json:"ended"`
	Samples []heartRatePoint `json:"samples"`
}

type heartRatePoint struct {
	T   int64 `json:"t"`
	BPM int   `json:"bpm"`
}

type versionView struct {
	Label string
	Count int
}

func (h *Handler) listAccounts() ([]accountView, error) {
	rows, err := h.DB.Query(`
		SELECT a.id, COALESCE(a.email, ''), COALESCE(a.display_name, ''), a.status, COALESCE(a.access_mode, ''), a.created_at,
			(SELECT COUNT(*) FROM devices d WHERE d.account_id = a.id),
			(SELECT COUNT(*) FROM trainings t
			 WHERE t.account_id = a.id
			    OR t.device_id IN (SELECT id FROM devices WHERE account_id = a.id))
		FROM accounts a
		ORDER BY a.created_at DESC
		LIMIT 200`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []accountView
	for rows.Next() {
		var item accountView
		var created time.Time
		if err := rows.Scan(&item.ID, &item.Email, &item.Name, &item.Status, &item.AccessMode, &created, &item.Devices, &item.Trainings); err != nil {
			return nil, err
		}
		item.Created = formatTime(created)
		if item.Email == "" {
			item.Email = "—"
		}
		if item.Name == "" {
			item.Name = item.ID[:8]
		}
		list = append(list, item)
	}
	return list, rows.Err()
}

func (h *Handler) account(id string) (accountView, error) {
	var item accountView
	var created time.Time
	err := h.DB.QueryRow(`
		SELECT a.id, COALESCE(a.email, ''), COALESCE(a.display_name, ''), a.status, COALESCE(a.access_mode, ''), a.created_at,
			(SELECT COUNT(*) FROM devices d WHERE d.account_id = a.id),
			(SELECT COUNT(*) FROM trainings t
			 WHERE t.account_id = a.id
			    OR t.device_id IN (SELECT id FROM devices WHERE account_id = a.id))
		FROM accounts a WHERE a.id = ?`, id).
		Scan(&item.ID, &item.Email, &item.Name, &item.Status, &item.AccessMode, &created, &item.Devices, &item.Trainings)
	item.Created = formatTime(created)
	return item, err
}

func (h *Handler) listDevices() ([]deviceView, error) {
	rows, err := h.DB.Query(`
		SELECT d.id, d.installation_id, COALESCE(d.environment, ''), COALESCE(d.account_id, ''), d.platform,
			COALESCE(NULLIF(CONCAT_WS(' ', d.manufacturer, d.model), ''), d.installation_id),
			COALESCE(d.os_version, ''), COALESCE(d.app_version, ''), d.app_build, d.status, COALESCE(d.access_mode, ''),
			d.last_seen_at, d.created_at,
			(SELECT COUNT(*) FROM trainings t WHERE t.device_id = d.id)
		FROM devices d
		ORDER BY d.last_seen_at DESC, d.created_at DESC
		LIMIT 200`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return scanDevices(rows)
}

func (h *Handler) devicesForAccount(accountID string) ([]deviceView, error) {
	rows, err := h.DB.Query(`
		SELECT d.id, d.installation_id, COALESCE(d.environment, ''), COALESCE(d.account_id, ''), d.platform,
			COALESCE(NULLIF(CONCAT_WS(' ', d.manufacturer, d.model), ''), d.installation_id),
			COALESCE(d.os_version, ''), COALESCE(d.app_version, ''), d.app_build, d.status, COALESCE(d.access_mode, ''),
			d.last_seen_at, d.created_at,
			(SELECT COUNT(*) FROM trainings t WHERE t.device_id = d.id)
		FROM devices d
		WHERE d.account_id = ?
		ORDER BY d.last_seen_at DESC`, accountID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return scanDevices(rows)
}

func scanDevices(rows *sql.Rows) ([]deviceView, error) {
	var list []deviceView
	for rows.Next() {
		var item deviceView
		var build sql.NullInt64
		var lastSeen sql.NullTime
		var created time.Time
		if err := rows.Scan(&item.ID, &item.InstallationID, &item.Environment, &item.AccountID, &item.Platform, &item.Label, &item.OS, &item.Version, &build, &item.Status, &item.AccessMode, &lastSeen, &created, &item.Trainings); err != nil {
			return nil, err
		}
		item.Version = versionLabel(item.Version, build)
		item.LastSeen = formatNullTime(lastSeen)
		item.Created = formatTime(created)
		list = append(list, item)
	}
	return list, rows.Err()
}

func (h *Handler) device(id string) (deviceView, error) {
	var item deviceView
	var build sql.NullInt64
	var lastSeen sql.NullTime
	var created time.Time
	err := h.DB.QueryRow(`
		SELECT d.id, d.installation_id, COALESCE(d.environment, ''), COALESCE(d.account_id, ''), d.platform,
			COALESCE(NULLIF(CONCAT_WS(' ', d.manufacturer, d.model), ''), d.installation_id),
			COALESCE(d.os_version, ''), COALESCE(d.app_version, ''), d.app_build, d.status, COALESCE(d.access_mode, ''),
			d.last_seen_at, d.created_at,
			(SELECT COUNT(*) FROM trainings t WHERE t.device_id = d.id)
		FROM devices d WHERE d.id = ?`, id).
		Scan(&item.ID, &item.InstallationID, &item.Environment, &item.AccountID, &item.Platform, &item.Label, &item.OS, &item.Version, &build, &item.Status, &item.AccessMode, &lastSeen, &created, &item.Trainings)
	item.Version = versionLabel(item.Version, build)
	item.LastSeen = formatNullTime(lastSeen)
	item.Created = formatTime(created)
	return item, err
}

func (h *Handler) trainingsForDevice(deviceID string) ([]trainingView, error) {
	return h.trainingList(`WHERE t.device_id = ? ORDER BY t.started_at DESC LIMIT 200`, deviceID)
}

func (h *Handler) trainingsForAccount(accountID string) ([]trainingView, error) {
	return h.trainingList(`
		WHERE t.account_id = ? OR t.device_id IN (SELECT id FROM devices WHERE account_id = ?)
		ORDER BY t.started_at DESC LIMIT 200`, accountID, accountID)
}

func (h *Handler) trainingList(where string, args ...any) ([]trainingView, error) {
	rows, err := h.DB.Query(`
		SELECT t.id, t.client_id, t.device_id, COALESCE(t.account_id, ''),
			t.started_at, t.ended_at, t.avg_bpm, t.max_bpm, t.sample_count, t.kind,
			COALESCE(t.cardio_mode, ''), t.deleted_at
		FROM trainings t `+where, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []trainingView
	for rows.Next() {
		item, err := scanTraining(rows)
		if err != nil {
			return nil, err
		}
		list = append(list, item)
	}
	return list, rows.Err()
}

func (h *Handler) training(id string) (trainingView, template.JS, []heartRatePoint, error) {
	var item trainingView
	var started, ended time.Time
	var avg, maxBPM sql.NullInt64
	var raw, repsRaw []byte
	var deletedAt sql.NullTime
	var kind, cardioMode string
	err := h.DB.QueryRow(`
		SELECT id, client_id, device_id, COALESCE(account_id, ''),
			started_at, ended_at, avg_bpm, max_bpm, sample_count, samples_json, reps_json, kind,
			COALESCE(cardio_mode, ''), deleted_at
		FROM trainings WHERE id = ?`, id).
		Scan(&item.ID, &item.ClientID, &item.DeviceID, &item.AccountID, &started, &ended, &avg, &maxBPM, &item.SampleTotal, &raw, &repsRaw, &kind, &cardioMode, &deletedAt)
	if err != nil {
		return trainingView{}, "", nil, err
	}
	item.Started = formatTime(started)
	item.Ended = formatTime(ended)
	item.duration = ended.Sub(started)
	item.Duration = formatDuration(item.duration)
	item.Avg = formatNullInt(avg)
	item.Max = formatNullInt(maxBPM)
	item.Samples = strconv.Itoa(item.SampleTotal)
	item.Name = trainingName(kind, cardioMode)
	item.Deleted = deletedLabel(deletedAt)
	item.Reps = repetitionLines(kind, repsRaw)
	chart, points, err := buildHeartRateChart(started, ended, raw)
	if err != nil {
		return item, "", nil, err
	}
	return item, chart, points, nil
}

func heartRateChartJSON(started, ended time.Time, raw []byte) (template.JS, error) {
	chart, _, err := buildHeartRateChart(started, ended, raw)
	return chart, err
}

func buildHeartRateChart(started, ended time.Time, raw []byte) (template.JS, []heartRatePoint, error) {
	if len(raw) == 0 {
		return "", nil, nil
	}
	var decoded []struct {
		At  string `json:"t"`
		BPM int    `json:"bpm"`
	}
	if err := json.Unmarshal(raw, &decoded); err != nil {
		return "", nil, err
	}
	points := make([]heartRatePoint, 0, len(decoded))
	for _, sample := range decoded {
		at, err := time.Parse(time.RFC3339Nano, sample.At)
		if err != nil {
			return "", nil, fmt.Errorf("sample time: %w", err)
		}
		points = append(points, heartRatePoint{T: at.UnixMicro(), BPM: sample.BPM})
	}
	if len(points) == 0 {
		return "", nil, nil
	}
	payload, err := json.Marshal(heartRateChart{
		Started: started.UnixMicro(),
		Ended:   ended.UnixMicro(),
		Samples: points,
	})
	if err != nil {
		return "", nil, err
	}
	var buf bytes.Buffer
	json.HTMLEscape(&buf, payload)
	return template.JS(buf.String()), points, nil
}

func (h *Handler) versionMix() ([]versionView, error) {
	rows, err := h.DB.Query(`
		SELECT COALESCE(app_version, ''), app_build, COUNT(*)
		FROM devices
		GROUP BY app_version, app_build
		ORDER BY COUNT(*) DESC, app_build DESC
		LIMIT 12`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var list []versionView
	for rows.Next() {
		var version string
		var build sql.NullInt64
		var count int
		if err := rows.Scan(&version, &build, &count); err != nil {
			return nil, err
		}
		list = append(list, versionView{Label: versionLabel(version, build), Count: count})
	}
	return list, rows.Err()
}

type trainingScanner interface {
	Scan(dest ...any) error
}

func scanTraining(row trainingScanner) (trainingView, error) {
	var item trainingView
	var started, ended time.Time
	var avg, maxBPM sql.NullInt64
	var samples int
	var kind, cardioMode string
	var deletedAt sql.NullTime
	err := row.Scan(&item.ID, &item.ClientID, &item.DeviceID, &item.AccountID, &started, &ended, &avg, &maxBPM, &samples, &kind, &cardioMode, &deletedAt)
	if err != nil {
		return trainingView{}, err
	}
	item.Started = formatTime(started)
	item.Ended = formatTime(ended)
	item.Duration = formatDuration(ended.Sub(started))
	item.Avg = formatNullInt(avg)
	item.Max = formatNullInt(maxBPM)
	item.Samples = strconv.Itoa(samples)
	item.SampleTotal = samples
	item.Name = trainingName(kind, cardioMode)
	item.Deleted = deletedLabel(deletedAt)
	return item, nil
}

func trainingName(kind, cardioMode string) string {
	switch kind {
	case "emom":
		return "EMOM"
	case "speedFit":
		return "Speed Fit"
	case "silver":
		return "Fitness Challenge Silver"
	case "bronze":
		return "Fitness Challenge Bronze"
	case "cardio", "lightCardio":
		switch cardioMode {
		case "sprint":
			return "Sprint intervals"
		case "steady":
			return "Tempo 70-80%"
		case "zone2":
			return "Z2 light"
		}
		if kind == "lightCardio" {
			return "Z2 light"
		}
		return "Cardio intervals"
	case "strength":
		return "Strength"
	default:
		return "Fitness Challenge Gold"
	}
}

func versionLabel(version string, build sql.NullInt64) string {
	if version == "" && !build.Valid {
		return "unknown"
	}
	if build.Valid {
		if version == "" {
			return fmt.Sprintf("build %d", build.Int64)
		}
		return fmt.Sprintf("%s (%d)", version, build.Int64)
	}
	return version
}

func formatTime(value time.Time) string {
	if value.IsZero() {
		return "—"
	}
	return value.UTC().Format("02.01.2006 15:04")
}

func formatNullTime(value sql.NullTime) string {
	if !value.Valid {
		return "—"
	}
	return formatTime(value.Time)
}

func deletedLabel(value sql.NullTime) string {
	if !value.Valid {
		return ""
	}
	return "Deleted on device"
}

func formatNullInt(value sql.NullInt64) string {
	if !value.Valid {
		return "—"
	}
	return strconv.FormatInt(value.Int64, 10)
}

func formatDuration(d time.Duration) string {
	if d < 0 {
		d = 0
	}
	d = d.Round(time.Second)
	hours := int(d / time.Hour)
	minutes := int(d%time.Hour) / int(time.Minute)
	seconds := int(d%time.Minute) / int(time.Second)
	if hours > 0 {
		return fmt.Sprintf("%dh %02dm", hours, minutes)
	}
	return fmt.Sprintf("%dm %02ds", minutes, seconds)
}

func csrfFrom(r *http.Request) string {
	if value, ok := r.Context().Value(ctxCSRF).(string); ok {
		return value
	}
	return ""
}

func adminIDFrom(r *http.Request) string {
	if value, ok := r.Context().Value(ctxAdminID).(string); ok {
		return value
	}
	return ""
}

func readSessionCookie(r *http.Request) string {
	if cookie, err := r.Cookie("__Host-fch_admin"); err == nil && cookie.Value != "" {
		return cookie.Value
	}
	if cookie, err := r.Cookie("fch_admin"); err == nil {
		return cookie.Value
	}
	return ""
}

func clientIP(r *http.Request) string {
	host := r.RemoteAddr
	if i := strings.LastIndex(host, ":"); i > 0 {
		return host[:i]
	}
	return host
}
