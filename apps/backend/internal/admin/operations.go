package admin

import (
	"context"
	"database/sql"
	"encoding/json"
	"fmt"
	"net/http"
	"strings"
	"time"

	"fitness_challenge/backend/internal/accesspreview"
	"fitness_challenge/backend/internal/devicestate"
	"fitness_challenge/backend/internal/entitlement"

	"github.com/google/uuid"
)

type countRow struct {
	Label string
	Count int
}

type shopUser struct {
	ID         string
	Email      string
	Verified   bool
	LastLogin  string
	CustomerID string
	Deleted    bool
	DeletedAt  string
}

type shopOrder struct {
	ID        string
	Email     string
	Product   string
	Amount    string
	Currency  string
	Status    string
	Reference string
	UserID    string
	Sandbox   bool
}

type shopEvent struct {
	ID      string
	OrderID string
	State   string
	Status  string
	Email   string
	When    string
}

type catalogProduct struct {
	ID   string
	Name string
}

type shopEntitlement struct {
	ID      string
	Type    string
	Status  string
	Source  string
	Email   string
	Product string
	Until   string
	OrderID string
}

type shopDevice struct {
	ID    string
	Label string
	Mode  string
}

type shopSessionDevice struct {
	Key      string
	DeviceID string
	Label    string
	Platform string
	Count    int
}

type shopAudit struct {
	When   string
	Admin  string
	Action string
	Detail string
}

func (h *Handler) Operations(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	data := map[string]any{
		"NewUsers":       h.count(ctx, `SELECT COUNT(*) FROM users WHERE created_at >= UTC_TIMESTAMP(6) - INTERVAL 7 DAY`),
		"Unverified":     h.count(ctx, `SELECT COUNT(*) FROM users WHERE email_verified_at IS NULL`),
		"RecentLogins":   h.recentUsers(ctx),
		"UnlinkedPaid":   h.unlinkedPaid(ctx),
		"OrderCounts":    h.grouped(ctx, `SELECT payment_status, COUNT(*) FROM orders WHERE gopay_environment = 'production' OR payment_provider <> 'gopay' GROUP BY payment_status ORDER BY payment_status`),
		"EntitlementMix": h.grouped(ctx, `SELECT CONCAT(entitlement_type, ' · ', status), COUNT(*) FROM entitlements GROUP BY entitlement_type, status ORDER BY entitlement_type, status`),
		"FailedEvents":   h.count(ctx, `SELECT COUNT(*) FROM payment_events WHERE processing_status = 'failed'`),
		"FreeDevices":    h.count(ctx, `SELECT COUNT(*) FROM devices WHERE access_mode = 'free'`),
		"PremiumDevices": h.count(ctx, `SELECT COUNT(*) FROM devices WHERE access_mode = 'premium'`),
		"GlobalDevices":  h.count(ctx, `SELECT COUNT(*) FROM devices WHERE access_mode IS NULL`),
	}
	_ = h.Tmpl.ExecuteTemplate(w, "operations.html", data)
}

func (h *Handler) Orders(w http.ResponseWriter, r *http.Request) {
	rows, err := h.DB.QueryContext(r.Context(), `
		SELECT o.id, o.email, p.name, o.amount_minor, o.currency, o.payment_status,
			COALESCE(o.payment_provider_reference, ''), COALESCE(c.user_id, ''),
			o.gopay_environment = 'sandbox' AND o.payment_provider = 'gopay'
		FROM orders o
		JOIN products p ON p.id = o.product_id
		JOIN customers c ON c.id = o.customer_id
		ORDER BY o.created_at DESC
		LIMIT 100`)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	defer rows.Close()
	var list []shopOrder
	for rows.Next() {
		var item shopOrder
		var minor int
		if err := rows.Scan(&item.ID, &item.Email, &item.Product, &minor, &item.Currency, &item.Status, &item.Reference, &item.UserID, &item.Sandbox); err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		item.Amount = formatMinor(minor)
		list = append(list, item)
	}
	_ = h.Tmpl.ExecuteTemplate(w, "orders.html", map[string]any{"Orders": list})
}

func (h *Handler) Users(w http.ResponseWriter, r *http.Request) {
	_ = h.Tmpl.ExecuteTemplate(w, "users.html", map[string]any{
		"Users": h.listPeople(r.Context(), 200), "SelectedID": "",
	})
}

func (h *Handler) UserDetail(w http.ResponseWriter, r *http.Request) {
	h.renderUser(w, r, r.PathValue("id"), "")
}

func (h *Handler) UserTraining(w http.ResponseWriter, r *http.Request) {
	h.renderUser(w, r, r.PathValue("id"), r.PathValue("trainingID"))
}

func (h *Handler) RevokeUserSession(w http.ResponseWriter, r *http.Request) {
	if !h.csrfOK(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	id := r.PathValue("id")
	sessionID := r.PathValue("sessionID")
	_, err := h.DB.ExecContext(r.Context(), `
		UPDATE user_sessions SET revoked_at = UTC_TIMESTAMP(6)
		WHERE id = ? AND user_id = ? AND revoked_at IS NULL`, sessionID, id)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	h.audit(r, "session.revoke", "user_session", sessionID, map[string]string{"user_id": id})
	http.Redirect(w, r, "/admin/users/"+id, http.StatusSeeOther)
}

func (h *Handler) RevokeUserDeviceSessions(w http.ResponseWriter, r *http.Request) {
	if !h.csrfOK(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	userID := r.PathValue("id")
	deviceKey := strings.TrimSpace(r.FormValue("device_key"))
	query, args, err := revokeSessionsForDeviceKey(userID, deviceKey)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	if _, err := h.DB.ExecContext(r.Context(), query, args...); err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	h.audit(r, "session.revoke_device", "user", userID, map[string]string{"device_key": deviceKey})
	http.Redirect(w, r, "/admin/users/"+userID, http.StatusSeeOther)
}

func (h *Handler) RevokeUserSessions(w http.ResponseWriter, r *http.Request) {
	if !h.csrfOK(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	id := r.PathValue("id")
	_, err := h.DB.ExecContext(r.Context(), `
		UPDATE user_sessions SET revoked_at = UTC_TIMESTAMP(6)
		WHERE user_id = ? AND revoked_at IS NULL`, id)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	h.audit(r, "session.revoke_all", "user", id, nil)
	http.Redirect(w, r, "/admin/users/"+id, http.StatusSeeOther)
}

func (h *Handler) Security(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	_ = h.Tmpl.ExecuteTemplate(w, "security.html", map[string]any{
		"ExhaustedCodes":  h.count(ctx, `SELECT COUNT(*) FROM otp_challenges WHERE attempts >= max_attempts`),
		"RevokedFamilies": h.count(ctx, `SELECT COUNT(DISTINCT family_id) FROM user_sessions WHERE revoked_at IS NOT NULL`),
		"Blocked":         h.count(ctx, `SELECT COUNT(*) FROM users WHERE status = 'blocked'`),
		"Audit":           h.auditRows(ctx),
	})
}

func (h *Handler) renderUser(w http.ResponseWriter, r *http.Request, id, trainingID string) {
	ctx := r.Context()
	var email, status, accessMode string
	var verified sql.NullTime
	var last sql.NullTime
	var deleted sql.NullTime
	var created time.Time
	err := h.DB.QueryRowContext(ctx, `
		SELECT email, status, COALESCE(access_mode, ''), email_verified_at, last_login_at, created_at, deleted_at
		FROM users WHERE id = ?`, id).
		Scan(&email, &status, &accessMode, &verified, &last, &created, &deleted)
	if err == sql.ErrNoRows {
		http.NotFound(w, r)
		return
	}
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	var customerID string
	_ = h.DB.QueryRowContext(ctx, `SELECT id FROM customers WHERE user_id = ?`, id).Scan(&customerID)
	entitlements := h.userEntitlements(ctx, id)
	current, history := splitEntitlements(entitlements)
	savedProfile, profileOK, _ := (&devicestate.Service{DB: h.DB}).LoadUserProfile(ctx, id)
	trainings, _ := h.trainingsForUser(id)
	trainings = markTrainings(trainings, "/admin/users/"+id+"/trainings", trainingID)
	var seen sql.NullTime
	_ = h.DB.QueryRowContext(ctx, `SELECT MAX(last_seen_at) FROM devices WHERE user_id = ?`, id).Scan(&seen)
	var trainingCount int
	_ = h.DB.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM trainings t
		JOIN devices d ON d.id = t.device_id
		WHERE d.user_id = ?`, id).Scan(&trainingCount)
	_ = entitlements
	data := map[string]any{
		"Users": h.listPeople(ctx, 200), "SelectedID": id,
		"ID": id, "Email": email, "Status": status,
		"Verified": verified.Valid, "LastLogin": formatNullTime(last),
		"DeletedAt":  deletedWhen(deleted),
		"Former":     h.formerAccounts(ctx, id, email, deleted.Valid),
		"CustomerID": customerID, "Emails": h.userEmails(ctx, id), "CSRF": csrfFrom(r),
		"Orders":        h.userOrders(ctx, id),
		"CurrentOK":     current != nil,
		"Current":       currentValue(current),
		"History":       history,
		"Devices":       h.userDevices(ctx, id),
		"SessionDevices": h.userSessionDevices(ctx, id),
		"Products":      h.accountProducts(ctx),
		"AccessMode":    accessMode,
		"AccessNow":     accessViewFrom(accesspreview.PictureOf("", accessMode, h.globalMode(), current != nil)),
		"GlobalMode":    h.globalMode(),
		"Onboarding":    onboardingFrom(savedProfile, profileOK),
		"Plans":         h.accountTrainingPlans(ctx, id),
		"Trainings":     trainings,
		"TrainingCount": trainingCount,
		"Registered":    formatTime(created),
		"Seen":          formatNullTime(seen),
	}
	if trainingID != "" {
		deviceID, err := h.userTrainingDevice(ctx, id, trainingID)
		if err == sql.ErrNoRows {
			http.NotFound(w, r)
			return
		}
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		if err := h.attachTraining(ctx, data, trainingID, deviceID, "/admin/devices/"+deviceID); err != nil {
			if err == sql.ErrNoRows {
				http.NotFound(w, r)
				return
			}
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
	}
	_ = h.Tmpl.ExecuteTemplate(w, "users.html", data)
}

func splitEntitlements(list []shopEntitlement) (*shopEntitlement, []shopEntitlement) {
	var current *shopEntitlement
	history := []shopEntitlement{}
	for i := range list {
		if current == nil && list[i].Status == "active" {
			item := list[i]
			current = &item
			continue
		}
		history = append(history, list[i])
	}
	return current, history
}

func currentValue(item *shopEntitlement) shopEntitlement {
	if item == nil {
		return shopEntitlement{}
	}
	return *item
}

func (h *Handler) trainingsForUser(userID string) ([]trainingView, error) {
	list, err := h.trainingList(`
		WHERE t.device_id IN (SELECT id FROM devices WHERE user_id = ?)
		ORDER BY t.started_at DESC LIMIT 200`, userID)
	if err != nil {
		return nil, err
	}
	return list, nil
}

func (h *Handler) userTrainingDevice(ctx context.Context, userID, trainingID string) (string, error) {
	var deviceID string
	err := h.DB.QueryRowContext(ctx, `
		SELECT t.device_id
		FROM trainings t
		JOIN devices d ON d.id = t.device_id
		WHERE t.id = ? AND d.user_id = ?`, trainingID, userID).Scan(&deviceID)
	return deviceID, err
}

func (h *Handler) count(ctx context.Context, query string) int {
	var n int
	_ = h.DB.QueryRowContext(ctx, query).Scan(&n)
	return n
}

func (h *Handler) grouped(ctx context.Context, query string) []countRow {
	rows, err := h.DB.QueryContext(ctx, query)
	if err != nil {
		return nil
	}
	defer rows.Close()
	var list []countRow
	for rows.Next() {
		var item countRow
		if err := rows.Scan(&item.Label, &item.Count); err != nil {
			return list
		}
		list = append(list, item)
	}
	return list
}

func (h *Handler) recentUsers(ctx context.Context) []shopUser {
	return h.listPeople(ctx, 20)
}

func (h *Handler) listPeople(ctx context.Context, limit int) []shopUser {
	return h.people(ctx, `
		WHERE deleted_at IS NULL
		ORDER BY COALESCE(last_login_at, created_at) DESC LIMIT ?`, limit)
}

func (h *Handler) formerAccounts(ctx context.Context, id, email string, deleted bool) []shopUser {
	if deleted || email == "" {
		return nil
	}
	return h.people(ctx, `
		WHERE email = ? AND deleted_at IS NOT NULL AND id <> ?
		ORDER BY deleted_at DESC`, email, id)
}

func (h *Handler) people(ctx context.Context, where string, args ...any) []shopUser {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT id, email, email_verified_at IS NOT NULL, last_login_at, deleted_at
		FROM users `+where, args...)
	if err != nil {
		return nil
	}
	defer rows.Close()
	var list []shopUser
	for rows.Next() {
		var item shopUser
		var last, deleted sql.NullTime
		if err := rows.Scan(&item.ID, &item.Email, &item.Verified, &last, &deleted); err != nil {
			return list
		}
		item.LastLogin = formatNullTime(last)
		item.Deleted = deleted.Valid
		item.DeletedAt = deletedWhen(deleted)
		list = append(list, item)
	}
	return list
}

func deletedWhen(value sql.NullTime) string {
	if !value.Valid {
		return ""
	}
	return formatTime(value.Time)
}

func (h *Handler) unlinkedPaid(ctx context.Context) []shopUser {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT DISTINCT c.id, c.email
		FROM customers c
		JOIN orders o ON o.customer_id = c.id AND o.payment_status = 'paid'
		WHERE c.user_id IS NULL
		ORDER BY c.email
		LIMIT 50`)
	if err != nil {
		return nil
	}
	defer rows.Close()
	var list []shopUser
	for rows.Next() {
		var item shopUser
		if err := rows.Scan(&item.CustomerID, &item.Email); err != nil {
			return list
		}
		list = append(list, item)
	}
	return list
}

func (h *Handler) userOrders(ctx context.Context, userID string) []shopOrder {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT o.id, o.email, p.name, o.amount_minor, o.currency, o.payment_status,
			COALESCE(o.payment_provider_reference, '')
		FROM orders o
		JOIN products p ON p.id = o.product_id
		JOIN customers c ON c.id = o.customer_id
		WHERE c.user_id = ? OR o.email = (SELECT email FROM users WHERE id = ?)
		ORDER BY o.created_at DESC`, userID, userID)
	if err != nil {
		return nil
	}
	defer rows.Close()
	var list []shopOrder
	for rows.Next() {
		var item shopOrder
		var minor int
		if err := rows.Scan(&item.ID, &item.Email, &item.Product, &minor, &item.Currency, &item.Status, &item.Reference); err != nil {
			return list
		}
		item.Amount = formatMinor(minor)
		list = append(list, item)
	}
	return list
}

func (h *Handler) events(ctx context.Context, status string) []shopEvent {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT e.id, COALESCE(e.order_id, ''), e.event_type, e.processing_status,
			COALESCE(o.email, ''), e.processed_at
		FROM payment_events e
		LEFT JOIN orders o ON o.id = e.order_id
		WHERE e.processing_status = ?
		ORDER BY e.processed_at DESC
		LIMIT 40`, status)
	if err != nil {
		return nil
	}
	defer rows.Close()
	var list []shopEvent
	for rows.Next() {
		var item shopEvent
		var when sql.NullTime
		if err := rows.Scan(&item.ID, &item.OrderID, &item.State, &item.Status, &item.Email, &when); err != nil {
			return list
		}
		item.When = formatNullTime(when)
		list = append(list, item)
	}
	return list
}

func (h *Handler) accountProducts(ctx context.Context) []catalogProduct {
	if h.Catalog == nil {
		return nil
	}
	list, err := h.Catalog.List(ctx)
	if err != nil {
		return nil
	}
	out := make([]catalogProduct, 0, len(list))
	for _, item := range list {
		out = append(out, catalogProduct{ID: item.ID, Name: item.Name})
	}
	return out
}

func (h *Handler) userEntitlements(ctx context.Context, userID string) []shopEntitlement {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT e.id, e.entitlement_type, e.status, e.source, COALESCE(c.email, ''),
			COALESCE(p.name, ''), e.valid_until, COALESCE(e.order_id, '')
		FROM entitlements e
		JOIN customers c ON c.id = e.customer_id
		LEFT JOIN products p ON p.id = e.product_id
		WHERE e.user_id = ? OR e.customer_id IN (SELECT id FROM customers WHERE user_id = ?)
		ORDER BY e.created_at DESC
		LIMIT 80`, userID, userID)
	if err != nil {
		return nil
	}
	defer rows.Close()
	return scanEntitlements(rows)
}

func (h *Handler) refundedEntitlements(ctx context.Context) []shopEntitlement {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT e.id, e.entitlement_type, e.status, e.source, COALESCE(c.email, ''),
			COALESCE(p.name, ''), e.valid_until, COALESCE(e.order_id, '')
		FROM entitlements e
		JOIN customers c ON c.id = e.customer_id
		LEFT JOIN products p ON p.id = e.product_id
		WHERE e.status = 'refunded'
		ORDER BY e.created_at DESC
		LIMIT 80`)
	if err != nil {
		return nil
	}
	defer rows.Close()
	return scanEntitlements(rows)
}

func scanEntitlements(rows *sql.Rows) []shopEntitlement {
	var list []shopEntitlement
	for rows.Next() {
		var item shopEntitlement
		var until sql.NullTime
		if err := rows.Scan(&item.ID, &item.Type, &item.Status, &item.Source, &item.Email, &item.Product, &until, &item.OrderID); err != nil {
			return list
		}
		if until.Valid {
			item.Until = entitlement.FormatAdminUntil(until.Time)
		}
		list = append(list, item)
	}
	return list
}

func (h *Handler) userEmails(ctx context.Context, userID string) []string {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT email FROM user_emails WHERE user_id = ? ORDER BY created_at, email`, userID)
	if err != nil {
		return nil
	}
	defer rows.Close()
	var list []string
	for rows.Next() {
		var email string
		if err := rows.Scan(&email); err != nil {
			return list
		}
		list = append(list, email)
	}
	return list
}

func (h *Handler) userDevices(ctx context.Context, userID string) []shopDevice {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT d.id,
			COALESCE(NULLIF(TRIM(CONCAT(COALESCE(d.manufacturer, ''), ' ', COALESCE(d.model, ''))), ''), 'Phone'),
			COALESCE(d.access_mode, '')
		FROM devices d
		WHERE d.user_id = ?
		   OR d.id IN (
			SELECT device_id FROM user_sessions WHERE user_id = ? AND device_id IS NOT NULL
		) OR d.installation_id IN (
			SELECT device_id FROM user_sessions WHERE user_id = ? AND device_id IS NOT NULL
		)
		GROUP BY d.id, d.manufacturer, d.model, d.access_mode`, userID, userID, userID)
	if err != nil {
		return nil
	}
	defer rows.Close()
	var list []shopDevice
	for rows.Next() {
		var item shopDevice
		if err := rows.Scan(&item.ID, &item.Label, &item.Mode); err != nil {
			return list
		}
		if item.Mode == "" {
			item.Mode = "global"
		}
		list = append(list, item)
	}
	return list
}

func (h *Handler) userSessionDevices(ctx context.Context, userID string) []shopSessionDevice {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT COALESCE(device_id, ''), COALESCE(device_name, ''), COALESCE(platform, '')
		FROM user_sessions
		WHERE user_id = ? AND revoked_at IS NULL AND expires_at > UTC_TIMESTAMP(6)
		ORDER BY last_used_at DESC`, userID)
	if err != nil {
		return nil
	}
	defer rows.Close()
	groups := make(map[string]*shopSessionDevice)
	var order []string
	for rows.Next() {
		var deviceKey, name, platform string
		if err := rows.Scan(&deviceKey, &name, &platform); err != nil {
			return nil
		}
		formKey, deviceID, label := h.sessionDeviceGroup(ctx, deviceKey, name, platform)
		item, ok := groups[formKey]
		if !ok {
			item = &shopSessionDevice{
				Key:      formKey,
				DeviceID: deviceID,
				Label:    label,
				Platform: platform,
			}
			groups[formKey] = item
			order = append(order, formKey)
		}
		item.Count++
	}
	list := make([]shopSessionDevice, 0, len(order))
	for _, key := range order {
		list = append(list, *groups[key])
	}
	return list
}

func (h *Handler) sessionDeviceGroup(ctx context.Context, deviceKey, name, platform string) (formKey, deviceID, label string) {
	label = strings.TrimSpace(name)
	if label == "" {
		label = "This phone"
	}
	if deviceKey == "" {
		return "anon:" + strings.ToLower(name) + "|" + strings.ToLower(platform), "", label
	}
	var id, install string
	err := h.DB.QueryRowContext(ctx, `
		SELECT id, installation_id FROM devices WHERE id = ? OR installation_id = ? LIMIT 1`,
		deviceKey, deviceKey).Scan(&id, &install)
	if err == nil {
		formKey = "device:" + id
		deviceID = id
		var phone string
		_ = h.DB.QueryRowContext(ctx, `
			SELECT COALESCE(NULLIF(TRIM(CONCAT(COALESCE(manufacturer, ''), ' ', COALESCE(model, ''))), ''), 'Phone')
			FROM devices WHERE id = ?`, id).Scan(&phone)
		if phone != "" {
			label = phone
		}
		return formKey, deviceID, label
	}
	return "raw:" + deviceKey, "", label
}

func revokeSessionsForDeviceKey(userID, deviceKey string) (string, []any, error) {
	switch {
	case strings.HasPrefix(deviceKey, "device:"):
		id := strings.TrimPrefix(deviceKey, "device:")
		if id == "" {
			return "", nil, fmt.Errorf("invalid device_key")
		}
		return `
			UPDATE user_sessions SET revoked_at = UTC_TIMESTAMP(6)
			WHERE user_id = ? AND revoked_at IS NULL
				AND device_id IN (
					?, (
						SELECT installation_id FROM devices WHERE id = ? LIMIT 1
					)
				)`,
			[]any{userID, id, id}, nil
	case strings.HasPrefix(deviceKey, "raw:"):
		raw := strings.TrimPrefix(deviceKey, "raw:")
		if raw == "" {
			return "", nil, fmt.Errorf("invalid device_key")
		}
		return `
			UPDATE user_sessions SET revoked_at = UTC_TIMESTAMP(6)
			WHERE user_id = ? AND revoked_at IS NULL AND device_id = ?`,
			[]any{userID, raw}, nil
	case strings.HasPrefix(deviceKey, "anon:"):
		rest := strings.TrimPrefix(deviceKey, "anon:")
		name, platform, ok := strings.Cut(rest, "|")
		if !ok {
			return "", nil, fmt.Errorf("invalid device_key")
		}
		return `
			UPDATE user_sessions SET revoked_at = UTC_TIMESTAMP(6)
			WHERE user_id = ? AND revoked_at IS NULL
				AND (device_id IS NULL OR TRIM(device_id) = '')
				AND LOWER(COALESCE(device_name, '')) = ?
				AND LOWER(COALESCE(platform, '')) = ?`,
			[]any{userID, name, platform}, nil
	default:
		return "", nil, fmt.Errorf("invalid device_key")
	}
}

func (h *Handler) auditRows(ctx context.Context) []shopAudit {
	return h.auditQuery(ctx, `
		SELECT a.created_at, COALESCE(adm.username, ''), a.action, COALESCE(a.metadata, JSON_OBJECT())
		FROM audit_logs a
		LEFT JOIN admins adm ON adm.id = a.admin_id
		WHERE a.action IN ('product.price', 'product.premium', 'product.publish', 'access.mode', 'gopay.sandbox_flag', 'gopay.environment', 'entitlement.grant', 'entitlement.revoke', 'session.revoke', 'session.revoke_all')
		ORDER BY a.created_at DESC
		LIMIT 40`)
}

func (h *Handler) userAudit(ctx context.Context, userID string) []shopAudit {
	rows, err := h.DB.QueryContext(ctx, `
		SELECT a.created_at, COALESCE(adm.username, ''), a.action, COALESCE(a.metadata, JSON_OBJECT())
		FROM audit_logs a
		LEFT JOIN admins adm ON adm.id = a.admin_id
		WHERE a.entity_id = ?
		   OR JSON_UNQUOTE(JSON_EXTRACT(a.metadata, '$.user_id')) = ?
		   OR a.entity_id IN (
		     SELECT id FROM entitlements
		     WHERE user_id = ? OR customer_id IN (SELECT id FROM customers WHERE user_id = ?)
		   )
		ORDER BY a.created_at DESC
		LIMIT 20`, userID, userID, userID, userID)
	if err != nil {
		return nil
	}
	defer rows.Close()
	return scanAudit(rows)
}

func (h *Handler) auditQuery(ctx context.Context, query string) []shopAudit {
	rows, err := h.DB.QueryContext(ctx, query)
	if err != nil {
		return nil
	}
	defer rows.Close()
	return scanAudit(rows)
}

func scanAudit(rows *sql.Rows) []shopAudit {
	var list []shopAudit
	for rows.Next() {
		var item shopAudit
		var when time.Time
		var meta []byte
		if err := rows.Scan(&when, &item.Admin, &item.Action, &meta); err != nil {
			return list
		}
		item.When = formatTime(when)
		item.Detail = string(meta)
		list = append(list, item)
	}
	return list
}

func (h *Handler) audit(r *http.Request, action, entityType, entityID string, meta map[string]string) {
	raw, _ := json.Marshal(meta)
	var admin any
	if id := adminIDFrom(r); id != "" {
		admin = id
	}
	_, _ = h.DB.ExecContext(r.Context(), `
		INSERT INTO audit_logs (id, admin_id, action, entity_type, entity_id, ip_address, metadata, created_at)
		VALUES (?, ?, ?, ?, ?, ?, ?, UTC_TIMESTAMP(6))`,
		uuid.Must(uuid.NewV7()).String(), admin, action, entityType, entityID, clientIP(r), raw)
}

func (h *Handler) csrfOK(r *http.Request) bool {
	_ = r.ParseForm()
	return r.Form.Get("csrf") == csrfFrom(r)
}

func formatMinor(minor int) string {
	return sprintfMoney(minor)
}

func sprintfMoney(minor int) string {
	sign := ""
	if minor < 0 {
		sign = "-"
		minor = -minor
	}
	return sign + itoa(minor/100) + "." + two(minor%100)
}

func itoa(n int) string {
	if n == 0 {
		return "0"
	}
	var buf [16]byte
	i := len(buf)
	for n > 0 {
		i--
		buf[i] = byte('0' + n%10)
		n /= 10
	}
	return string(buf[i:])
}

func two(n int) string {
	return string([]byte{byte('0' + n/10), byte('0' + n%10)})
}
