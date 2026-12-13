-- +goose Up
ALTER TABLE trainings
  ADD COLUMN kind VARCHAR(16) NOT NULL DEFAULT 'gold' AFTER client_id,
  ADD CONSTRAINT trainings_kind_chk CHECK (kind IN ('gold', 'emom'));

-- +goose Down
ALTER TABLE trainings
  DROP CHECK trainings_kind_chk,
  DROP COLUMN kind;
