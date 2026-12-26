package training

import (
	"encoding/json"
	"log/slog"
	"net/http"
	"time"

	"fitness_challenge/backend/internal/httpapi"
)

func parseOmitSamples(raw string) bool {
	return raw == "1" || raw == "true"
}

type Handler struct {
	Service *Service
	UserID  func(http.ResponseWriter, *http.Request) (string, bool)
}

func (h *Handler) userID(w http.ResponseWriter, r *http.Request) (string, bool) {
	if h.UserID == nil {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return "", false
	}
	return h.UserID(w, r)
}

type sampleBody struct {
	At  string `json:"t"`
	BPM int    `json:"bpm"`
}

type recordBody struct {
	ID            string          `json:"id"`
	StartedAt     string          `json:"started_at"`
	EndedAt       string          `json:"ended_at"`
	BaseUpdatedAt string          `json:"base_updated_at,omitempty"`
	Deleted       bool            `json:"deleted"`
	Reps          json.RawMessage `json:"exercise_reps"`
	Weights       json.RawMessage `json:"exercise_weights"`
	Sets          json.RawMessage `json:"exercise_set_reps"`
	Spans         json.RawMessage `json:"effort_spans"`
	Moves         json.RawMessage `json:"exercise_moves"`
	Counts        json.RawMessage `json:"emom_counts"`
	Kind          string          `json:"kind"`
	CardioMode    string          `json:"cardio_mode"`
	Samples       []sampleBody    `json:"samples"`
}

type batchBody struct {
	Trainings []recordBody `json:"trainings"`
}

func (h *Handler) List(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.userID(w, r)
	if !ok {
		return
	}
	limit, err := parseLimit(r.URL.Query().Get("limit"))
	if err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid limit")
		return
	}
	cursor, err := DecodeCursor(r.URL.Query().Get("cursor"))
	if err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid cursor")
		return
	}
	omitSamples := parseOmitSamples(r.URL.Query().Get("omit_samples"))
	list, next, err := h.Service.List(r.Context(), userID, cursor, limit)
	if err != nil {
		slog.Error("list trainings", "err", err)
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not load trainings")
		return
	}
	payload := make([]map[string]any, 0, len(list))
	for _, item := range list {
		var deletedAt any
		if item.DeletedAt.Valid {
			deletedAt = item.DeletedAt.Time.UTC().Format(time.RFC3339Nano)
		}
		row := trainingJSON(item, deletedAt)
		row["sync_digest"] = TrainingSyncDigest(row)
		if omitSamples {
			row["samples"] = []any{}
		}
		payload = append(payload, row)
	}
	body := map[string]any{"trainings": payload}
	if limit > 0 {
		if next == "" {
			body["next_cursor"] = nil
		} else {
			body["next_cursor"] = next
		}
	}
	httpapi.WriteJSON(w, http.StatusOK, body)
}

func (h *Handler) Get(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.userID(w, r)
	if !ok {
		return
	}
	clientID := r.PathValue("clientID")
	if clientID == "" {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "missing id")
		return
	}
	item, err := h.Service.Get(r.Context(), userID, clientID)
	if err != nil {
		slog.Error("get training", "client_id", clientID, "err", err)
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not load training")
		return
	}
	if item == nil {
		httpapi.WriteError(w, http.StatusNotFound, "not_found", "training not found")
		return
	}
	var deletedAt any
	if item.DeletedAt.Valid {
		deletedAt = item.DeletedAt.Time.UTC().Format(time.RFC3339Nano)
	}
	row := trainingJSON(*item, deletedAt)
	row["sync_digest"] = TrainingSyncDigest(row)
	httpapi.WriteJSON(w, http.StatusOK, map[string]any{"training": row})
}

func trainingJSON(item Listed, deletedAt any) map[string]any {
	work, err := DecodeStored(item.Reps)
	if err != nil {
		slog.Error("decode training work", "client_id", item.ClientID, "err", err)
		work = Work{}
	}
	row := map[string]any{
		"id":            item.ClientID,
		"started_at":    item.StartedAt.UTC().Format(time.RFC3339Nano),
		"ended_at":      item.EndedAt.UTC().Format(time.RFC3339Nano),
		"updated_at":    item.UpdatedAt.UTC().Format(time.RFC3339Nano),
		"deleted_at":    deletedAt,
		"exercise_reps": jsonReps(work.Reps),
		"kind":          item.Kind,
		"samples":       json.RawMessage(item.Samples),
	}
	if item.CardioMode != "" {
		row["cardio_mode"] = item.CardioMode
	}
	if len(work.Weights) > 0 {
		row["exercise_weights"] = work.Weights
	}
	if len(work.Sets) > 0 {
		row["exercise_set_reps"] = work.Sets
	}
	if len(work.Spans) > 0 {
		row["effort_spans"] = work.Spans
	}
	if len(work.Moves) > 0 {
		row["exercise_moves"] = work.Moves
	}
	if len(work.Counts) > 0 {
		row["emom_counts"] = work.Counts
	}
	return row
}

func jsonReps(reps []*int) any {
	if reps == nil {
		return nil
	}
	return reps
}

func (h *Handler) Save(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.userID(w, r)
	if !ok {
		return
	}
	var body batchBody
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 8<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	records := make([]Record, 0, len(body.Trainings))
	for _, item := range body.Trainings {
		started, err1 := time.Parse(time.RFC3339Nano, item.StartedAt)
		if err1 != nil {
			started, err1 = time.Parse(time.RFC3339, item.StartedAt)
		}
		ended, err2 := time.Parse(time.RFC3339Nano, item.EndedAt)
		if err2 != nil {
			ended, err2 = time.Parse(time.RFC3339, item.EndedAt)
		}
		if err1 != nil || err2 != nil {
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_training", "invalid training time")
			return
		}
		samples := make([]Sample, 0, len(item.Samples))
		for _, sample := range item.Samples {
			at, err := time.Parse(time.RFC3339Nano, sample.At)
			if err != nil {
				at, err = time.Parse(time.RFC3339, sample.At)
			}
			if err != nil {
				httpapi.WriteError(w, http.StatusBadRequest, "invalid_training", "invalid sample time")
				return
			}
			samples = append(samples, Sample{At: at, BPM: sample.BPM})
		}
		work, err := ParseWork(item.Reps, item.Weights, item.Sets, item.Moves, item.Counts)
		if err != nil {
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_training", "invalid training")
			return
		}
		work.Spans, err = parseSpans(item.Spans)
		if err != nil || work.validate() != nil {
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_training", "invalid training")
			return
		}
		var baseUpdated time.Time
		if item.BaseUpdatedAt != "" {
			parsed, err := time.Parse(time.RFC3339Nano, item.BaseUpdatedAt)
			if err != nil {
				parsed, err = time.Parse(time.RFC3339, item.BaseUpdatedAt)
			}
			if err != nil {
				httpapi.WriteError(w, http.StatusBadRequest, "invalid_training", "invalid base_updated_at")
				return
			}
			baseUpdated = parsed.UTC()
		}
		records = append(records, Record{
			ClientID:      item.ID,
			StartedAt:     started,
			EndedAt:       ended,
			BaseUpdatedAt: baseUpdated,
			Deleted:       item.Deleted,
			Work:          work,
			Kind:          item.Kind,
			CardioMode:    item.CardioMode,
			Samples:       samples,
		})
	}
	report, err := h.Service.Save(r.Context(), userID, records)
	if err != nil {
		switch err.Error() {
		case "empty", "invalid_training":
			httpapi.WriteError(w, http.StatusBadRequest, "invalid_training", "invalid training")
		case "too_many", "too_many_samples":
			httpapi.WriteError(w, http.StatusRequestEntityTooLarge, err.Error(), "training payload is too large")
		default:
			httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not save trainings")
		}
		return
	}
	results := make([]map[string]any, 0, len(report.Results))
	for _, item := range report.Results {
		row := map[string]any{
			"id":         item.ClientID,
			"updated_at": item.UpdatedAt.Format(time.RFC3339Nano),
			"accepted":   item.Accepted,
		}
		results = append(results, row)
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]any{
		"saved":   report.Saved,
		"results": results,
	})
}

func (h *Handler) Supersede(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.userID(w, r)
	if !ok {
		return
	}
	var body struct {
		Keep []string `json:"keep_ids"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1<<20)).Decode(&body); err != nil {
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_request", "invalid json")
		return
	}
	if err := h.Service.Supersede(r.Context(), userID, body.Keep); err != nil {
		writeTrainingErr(w, err)
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]bool{"archived": true})
}

func (h *Handler) Restore(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.userID(w, r)
	if !ok {
		return
	}
	if err := h.Service.Restore(r.Context(), userID); err != nil {
		writeTrainingErr(w, err)
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]bool{"restored": true})
}

func (h *Handler) Archive(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.userID(w, r)
	if !ok {
		return
	}
	count, err := h.Service.ArchiveCount(r.Context(), userID)
	if err != nil {
		writeTrainingErr(w, err)
		return
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]int{"count": count})
}

func writeTrainingErr(w http.ResponseWriter, err error) {
	switch err.Error() {
	case "no_user":
		httpapi.WriteError(w, http.StatusConflict, "no_user", "sign in before changing history")
	case "invalid_training":
		httpapi.WriteError(w, http.StatusBadRequest, "invalid_training", "invalid training")
	default:
		slog.Error("training history", "err", err)
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not update history")
	}
}
