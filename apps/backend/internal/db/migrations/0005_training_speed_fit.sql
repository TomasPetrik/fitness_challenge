-- +goose Up
ALTER TABLE trainings DROP CHECK trainings_kind_chk;
ALTER TABLE trainings
  ADD CONSTRAINT trainings_kind_chk CHECK (kind IN ('gold', 'emom', 'speedFit'));

-- +goose Down
ALTER TABLE trainings DROP CHECK trainings_kind_chk;
ALTER TABLE trainings
  ADD CONSTRAINT trainings_kind_chk CHECK (kind IN ('gold', 'emom'));
