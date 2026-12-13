-- +goose Up
ALTER TABLE trainings
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER samples_json;

-- +goose Down
ALTER TABLE trainings
  DROP COLUMN deleted_at;
