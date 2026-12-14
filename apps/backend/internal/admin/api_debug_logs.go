package admin

import (
	"database/sql"
	"errors"
	"net/http"
	"strconv"
	"time"

	"fitness_challenge/backend/internal/apidebuglog"
)

func redirectAPIDebugLogs(w http.ResponseWriter, r *http.Request) {
	http.Redirect(w, r, "/admin/api-debug-logs", http.StatusSeeOther)
}

func (h *Handler) APIDebugLogs(w http.ResponseWriter, r *http.Request) {
	h.renderAPIDebugLogs(w, r, "", -1)
}

func (h *Handler) APIDebugLogDetail(w http.ResponseWriter, r *http.Request) {
	h.renderAPIDebugLogs(w, r, r.PathValue("id"), -1)
}

func (h *Handler) APIDebugLogEntryDetail(w http.ResponseWriter, r *http.Request) {
	index, err := strconv.Atoi(r.PathValue("index"))
	if err != nil || index < 0 {
		redirectAPIDebugLogs(w, r)
		return
	}
	h.renderAPIDebugLogs(w, r, r.PathValue("id"), index)
}

func (h *Handler) renderAPIDebugLogs(
	w http.ResponseWriter,
	r *http.Request,
	batchID string,
	entryIndex int,
) {
	store := &apidebuglog.Store{DB: h.DB}
	list, err := store.ListBatches(r.Context(), 80)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	batches := make([]map[string]any, 0, len(list))
	for _, batch := range list {
		batches = append(batches, map[string]any{
			"ID":          batch.ID,
			"DeviceID":    batch.DeviceID,
			"DeviceLabel": batch.DeviceLabel,
			"Platform":    batch.Platform,
			"Environment": batch.Environment,
			"Version":     apiDebugBatchVersion(batch),
			"EntryCount":  batch.EntryCount,
			"When":        formatAPILogTime(batch.CreatedAt),
		})
	}
	data := map[string]any{
		"Batches":         batches,
		"SelectedBatchID":   batchID,
		"SelectedEntryIndex": entryIndex,
		"CSRF":              csrfFrom(r),
	}
	if batchID == "" {
		_ = h.Tmpl.ExecuteTemplate(w, "api_debug_logs.html", data)
		return
	}
	batch, err := store.GetBatch(r.Context(), batchID)
	if errors.Is(err, sql.ErrNoRows) {
		redirectAPIDebugLogs(w, r)
		return
	}
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	entries := make([]map[string]any, 0, len(batch.Entries))
	for i, entry := range batch.Entries {
		status := "—"
		if entry.StatusCode != nil {
			status = strconv.Itoa(*entry.StatusCode)
		}
		entries = append(entries, map[string]any{
			"Index":        i,
			"Method":       entry.Method,
			"Path":         entry.Path,
			"Status":       status,
			"DurationMs":   entry.DurationMs,
			"ResponseSize": formatBodyBytes(entry.ResponseBodyBytes),
			"When":         formatAPILogTime(entry.Timestamp),
		})
	}
	data["BatchWhen"] = formatAPILogTime(batch.CreatedAt)
	data["DeviceID"] = batch.DeviceID
	data["DeviceLabel"] = batch.DeviceLabel
	data["Platform"] = batch.Platform
	data["Environment"] = batch.Environment
	data["Version"] = apiDebugBatchVersion(batch.BatchSummary)
	data["EntryCount"] = batch.EntryCount
	data["Entries"] = entries

	if entryIndex >= 0 {
		if entryIndex >= len(batch.Entries) {
			redirectAPIDebugLogs(w, r)
			return
		}
		entry := batch.Entries[entryIndex]
		status := "—"
		if entry.StatusCode != nil {
			status = strconv.Itoa(*entry.StatusCode)
		}
		data["Entry"] = map[string]any{
			"Method":       entry.Method,
			"Path":         entry.Path,
			"Status":       status,
			"DurationMs":   entry.DurationMs,
			"ResponseSize": formatBodyBytes(entry.ResponseBodyBytes),
			"When":         formatAPILogTime(entry.Timestamp),
			"RequestBody":  entry.RequestBody,
			"ResponseBody": entry.ResponseBody,
		}
	}
	_ = h.Tmpl.ExecuteTemplate(w, "api_debug_logs.html", data)
}

func formatAPILogTime(value time.Time) string {
	if value.IsZero() {
		return "—"
	}
	return value.UTC().Format("15:04:05")
}

func formatBodyBytes(bytes *int) string {
	if bytes == nil {
		return "—"
	}
	n := *bytes
	if n < 0 {
		return "—"
	}
	if n < 1024 {
		return strconv.Itoa(n) + " B"
	}
	if n < 1024*1024 {
		kb := float64(n) / 1024
		if kb < 10 {
			return strconv.FormatFloat(kb, 'f', 1, 64) + " KB"
		}
		return strconv.Itoa(int(kb+0.5)) + " KB"
	}
	mb := float64(n) / (1024 * 1024)
	return strconv.FormatFloat(mb, 'f', 1, 64) + " MB"
}

func apiDebugBatchVersion(batch apidebuglog.BatchSummary) string {
	version := batch.AppVersion
	if batch.AppBuild > 0 {
		version += " (" + strconv.Itoa(batch.AppBuild) + ")"
	}
	return version
}

func (h *Handler) APIDebugLogDelete(w http.ResponseWriter, r *http.Request) {
	_ = r.ParseForm()
	if r.Form.Get("csrf") != csrfFrom(r) {
		http.Error(w, "csrf", http.StatusForbidden)
		return
	}
	id := r.PathValue("id")
	store := &apidebuglog.Store{DB: h.DB}
	if err := store.DeleteBatch(r.Context(), id); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			http.NotFound(w, r)
			return
		}
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	h.audit(r, "api_debug_log.delete", "device_api_log_batch", id, nil)
	redirectAPIDebugLogs(w, r)
}