-- +goose Up
ALTER TABLE trainings
  ADD COLUMN reps_json JSON NULL AFTER deleted_at;

-- +goose Down
ALTER TABLE trainings
  DROP COLUMN reps_json;
