package training

import (
	"encoding/json"
	"net/http"
	"time"

	"fitness_challenge/backend/internal/httpapi"
)

type Handler struct {
	Service *Service
}

type sampleBody struct {
	At  string `json:"t"`
	BPM int    `json:"bpm"`
}

type recordBody struct {
	ID        string          `json:"id"`
	StartedAt string          `json:"started_at"`
	EndedAt   string          `json:"ended_at"`
	Deleted   bool            `json:"deleted"`
	Reps      json.RawMessage `json:"exercise_reps"`
	Kind      string          `json:"kind"`
	Samples   []sampleBody    `json:"samples"`
}

type batchBody struct {
	Trainings []recordBody `json:"trainings"`
}

func (h *Handler) List(w http.ResponseWriter, r *http.Request) {
	deviceID, _ := r.Context().Value(httpapi.CtxDeviceID).(string)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
		return
	}
	list, err := h.Service.List(r.Context(), deviceID)
	if err != nil {
		httpapi.WriteError(w, http.StatusInternalServerError, "internal", "could not load trainings")
		return
	}
	payload := make([]map[string]any, 0, len(list))
	for _, item := range list {
		var deletedAt any
		if item.DeletedAt.Valid {
			deletedAt = item.DeletedAt.Time.UTC().Format(time.RFC3339Nano)
		}
		payload = append(payload, map[string]any{
			"id":            item.ClientID,
			"started_at":    item.StartedAt.UTC().Format(time.RFC3339Nano),
			"ended_at":      item.EndedAt.UTC().Format(time.RFC3339Nano),
			"deleted_at":    deletedAt,
			"exercise_reps": json.RawMessage(item.Reps),
			"kind":          item.Kind,
			"samples":       json.RawMessage(item.Samples),
		})
	}
	httpapi.WriteJSON(w, http.StatusOK, map[string]any{"trainings": payload})
}

func (h *Handler) Save(w http.ResponseWriter, r *http.Request) {
	deviceID, _ := r.Context().Value(httpapi.CtxDeviceID).(string)
	accountID, _ := r.Context().Value(httpapi.CtxAccountID).(string)
	if deviceID == "" {
		httpapi.WriteError(w, http.StatusUnauthorized, "invalid_token", "unauthorized")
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
		records = append(records, Record{
			ClientID:  item.ID,
			StartedAt: started,
			EndedAt:   ended,
			Deleted:   item.Deleted,
			Reps:      item.Reps,
			Kind:      item.Kind,
			Samples:   samples,
		})
	}
	saved, err := h.Service.Save(r.Context(), deviceID, accountID, records)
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
	httpapi.WriteJSON(w, http.StatusOK, map[string]int{"saved": saved})
}
