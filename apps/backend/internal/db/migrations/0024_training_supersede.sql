-- +goose Up
ALTER TABLE trainings
  ADD COLUMN superseded_at DATETIME(6) NULL AFTER deleted_at;

-- +goose Down
ALTER TABLE trainings DROP COLUMN superseded_at;
