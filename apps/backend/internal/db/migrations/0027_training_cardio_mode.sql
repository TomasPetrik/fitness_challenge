-- +goose Up
ALTER TABLE trainings
  ADD COLUMN cardio_mode VARCHAR(16) NULL AFTER kind,
  ADD CONSTRAINT trainings_cardio_mode_chk CHECK (
    cardio_mode IS NULL OR cardio_mode IN ('sprint', 'steady', 'zone2')
  );

-- +goose Down
ALTER TABLE trainings
  DROP CHECK trainings_cardio_mode_chk,
  DROP COLUMN cardio_mode;
