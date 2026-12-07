package admin

import (
	"context"
	"database/sql"
	"net/http"
	"strings"

	"fitness_challenge/backend/internal/auth"

	"github.com/google/uuid"
)

func (h *Handler) DeviceDelete(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	if !h.purgeReady(w, r, id) {
		return
	}
	device, err := h.device(id)
	if err == sql.ErrNoRows {
		http.NotFound(w, r)
		return
	}
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	if r.Form.Get("confirm") != "1" {
		h.renderPurgeConfirm(w, r, purgeConfirm{
			Kind:    "device",
			Label:   device.Label,
			Warning: "This removes the phone from the server, including its trainings, onboarding and settings. The next time the app opens, it registers as a new device. This cannot be undone.",
			Action:  "/admin/devices/" + id + "/delete",
			Back:    "/admin/devices/" + id,
		})
		return
	}
	if err := h.purgeDevice(r.Context(), id); err != nil {
		writePurgeErr(w, r, err)
		return
	}
	h.audit(r, "device.delete", "device", id, map[string]string{"label": device.Label})
	http.Redirect(w, r, "/admin/devices", http.StatusSeeOther)
}

func (h *Handler) AccountDelete(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	if !h.purgeReady(w, r, id) {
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
	label := account.Name
	if label == "" {
		label = account.Email
	}
	if label == "" {
		label = "Account"
	}
	if r.Form.Get("confirm") != "1" {
		h.renderPurgeConfirm(w, r, purgeConfirm{
			Kind:    "account",
			Label:   label,
			Warning: "This removes the account and every device on it, including trainings, onboarding and settings. Each of those phones registers as a new device the next time the app opens. This cannot be undone.",
			Action:  "/admin/accounts/" + id + "/delete",
			Back:    "/admin/accounts/" + id,
		})
		return
	}
	if err := h.purgeAccount(r.Context(), id); err != nil {
		writePurgeErr(w, r, err)
		return
	}
	h.audit(r, "account.delete", "account", id, map[string]string{"label": label})
	http.Redirect(w, r, "/admin/accounts", http.StatusSeeOther)
}

func (h *Handler) UserWipe(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	if !h.purgeReady(w, r, id) {
		return
	}
	email, err := h.userEmail(r.Context(), id)
	if err == sql.ErrNoRows {
		http.NotFound(w, r)
		return
	}
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	deleted, err := h.userDeleted(r.Context(), id)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	if deleted {
		http.Redirect(w, r, "/admin/users/"+id, http.StatusSeeOther)
		return
	}
	if r.Form.Get("confirm") != "1" {
		h.renderPurgeConfirm(w, r, purgeConfirm{
			Kind:    "account",
			Label:   email,
			Warning: "This removes phones, trainings and sign-ins. The emails and the purchase stay, so the next sign-in still has Premium and an empty history. This cannot be undone.",
			Action:  "/admin/users/" + id + "/wipe",
			Back:    "/admin/users/" + id,
		})
		return
	}
	if err := h.wipeUser(r.Context(), id); err != nil {
		writePurgeErr(w, r, err)
		return
	}
	h.audit(r, "user.wipe", "user", id, map[string]string{"email": email})
	http.Redirect(w, r, "/admin/users/"+id, http.StatusSeeOther)
}

func (h *Handler) UserDelete(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	if !h.purgeReady(w, r, id) {
		return
	}
	email, err := h.userEmail(r.Context(), id)
	if err == sql.ErrNoRows {
		http.NotFound(w, r)
		return
	}
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	if r.Form.Get("confirm") != "1" {
		h.renderPurgeConfirm(w, r, purgeConfirm{
			Kind:    "customer",
			Label:   email,
			Warning: "This marks the account deleted. The phone is signed out and no longer sees its history, onboarding or training settings. The account stays here, including its trainings. A later sign-in with the same email can turn Premium back on.",
			Action:  "/admin/users/" + id + "/delete",
			Back:    "/admin/users/" + id,
		})
		return
	}
	if err := (&auth.Service{DB: h.DB}).DeleteAccount(r.Context(), id); err != nil {
		writePurgeErr(w, r, err)
		return
	}
	h.audit(r, "user.delete", "user", id, map[string]string{"email": email})
	http.Redirect(w, r, "/admin/users/"+id, http.StatusSeeOther)
}

func (h *Handler) userDeleted(ctx context.Context, id string) (bool, error) {
	var deleted sql.NullTime
	err := h.DB.QueryRowContext(ctx, `SELECT deleted_at FROM users WHERE id = ?`, id).Scan(&deleted)
	if err != nil {
		return false, err
	}
	return deleted.Valid, nil
}

type purgeConfirm struct {
	Kind, Label, Warning, Action, Back string
}

func (h *Handler) renderPurgeConfirm(w http.ResponseWriter, r *http.Request, view purgeConfirm) {
	_ = h.Tmpl.ExecuteTemplate(w, "purge_confirm.html", map[string]any{
		"Kind": view.Kind, "Label": view.Label, "Warning": view.Warning,
		"Action": view.Action, "Back": view.Back, "CSRF": csrfFrom(r),
	})
}

func (h *Handler) purgeReady(w http.ResponseWriter, r *http.Request, id string) bool {
	if !validID(id) {
		http.NotFound(w, r)
		return false
	}
	if !h.csrfOK(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return false
	}
	return true
}

func writePurgeErr(w http.ResponseWriter, r *http.Request, err error) {
	if err == sql.ErrNoRows {
		http.NotFound(w, r)
		return
	}
	http.Error(w, err.Error(), http.StatusInternalServerError)
}

func validID(id string) bool {
	_, err := uuid.Parse(id)
	return err == nil
}

func (h *Handler) userEmail(ctx context.Context, id string) (string, error) {
	var email string
	err := h.DB.QueryRowContext(ctx, `SELECT email FROM users WHERE id = ?`, id).Scan(&email)
	return email, err
}

func (h *Handler) purgeDevice(ctx context.Context, id string) error {
	tx, err := h.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()
	if err := purgeDeviceTx(ctx, tx, id); err != nil {
		return err
	}
	return tx.Commit()
}

func (h *Handler) purgeAccount(ctx context.Context, id string) error {
	tx, err := h.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()
	var one string
	if err := tx.QueryRowContext(ctx, `SELECT id FROM accounts WHERE id = ?`, id).Scan(&one); err != nil {
		return err
	}
	ids, err := queryIDs(ctx, tx, `SELECT id FROM devices WHERE account_id = ?`, id)
	if err != nil {
		return err
	}
	for _, deviceID := range ids {
		if err := purgeDeviceTx(ctx, tx, deviceID); err != nil {
			return err
		}
	}
	if _, err := tx.ExecContext(ctx, `DELETE FROM trainings WHERE account_id = ?`, id); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `DELETE FROM accounts WHERE id = ?`, id); err != nil {
		return err
	}
	return tx.Commit()
}

func (h *Handler) wipeUser(ctx context.Context, id string) error {
	tx, err := h.DB.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()
	var one string
	if err := tx.QueryRowContext(ctx, `SELECT id FROM users WHERE id = ?`, id).Scan(&one); err != nil {
		return err
	}
	if err := purgeUserDevices(ctx, tx, id); err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `DELETE FROM user_sessions WHERE user_id = ?`, id); err != nil {
		return err
	}
	return tx.Commit()
}

func purgeUserDevices(ctx context.Context, tx *sql.Tx, id string) error {
	deviceIDs, err := queryIDs(ctx, tx, `
		SELECT id FROM devices
		WHERE user_id = ?
		   OR id IN (SELECT device_id FROM user_sessions WHERE user_id = ? AND device_id IS NOT NULL)
		   OR installation_id IN (SELECT device_id FROM user_sessions WHERE user_id = ? AND device_id IS NOT NULL)`,
		id, id, id)
	if err != nil {
		return err
	}
	for _, deviceID := range deviceIDs {
		if err := purgeDeviceTx(ctx, tx, deviceID); err != nil {
			return err
		}
	}
	return nil
}

func purgeDeviceTx(ctx context.Context, tx *sql.Tx, id string) error {
	var installationID string
	err := tx.QueryRowContext(ctx, `SELECT installation_id FROM devices WHERE id = ?`, id).Scan(&installationID)
	if err != nil {
		return err
	}
	if _, err := tx.ExecContext(ctx, `
		UPDATE user_sessions SET device_id = NULL WHERE device_id IN (?, ?)`, id, installationID); err != nil {
		return err
	}
	for _, query := range []string{
		`DELETE FROM trainings WHERE device_id = ?`,
		`DELETE FROM device_profiles WHERE device_id = ?`,
		`DELETE FROM device_settings WHERE device_id = ?`,
		`DELETE FROM device_training_plans WHERE device_id = ?`,
		`DELETE FROM devices WHERE id = ?`,
	} {
		if _, err := tx.ExecContext(ctx, query, id); err != nil {
			return err
		}
	}
	return nil
}

func inMarks(n int) string {
	return strings.TrimRight(strings.Repeat("?,", n), ",")
}

func queryIDs(ctx context.Context, tx *sql.Tx, query string, args ...any) ([]string, error) {
	rows, err := tx.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var ids []string
	for rows.Next() {
		var id string
		if err := rows.Scan(&id); err != nil {
			return nil, err
		}
		if id != "" {
			ids = append(ids, id)
		}
	}
	return ids, rows.Err()
}
