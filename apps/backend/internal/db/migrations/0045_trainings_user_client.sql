-- History rows are unique per account, not per phone.

-- +goose Up
ALTER TABLE trainings DROP FOREIGN KEY trainings_device_fk;
ALTER TABLE trainings DROP INDEX trainings_device_client_uq;
ALTER TABLE trainings MODIFY device_id CHAR(36) CHARACTER SET ascii NULL;
ALTER TABLE trainings
  ADD CONSTRAINT trainings_device_fk FOREIGN KEY (device_id) REFERENCES devices (id) ON DELETE SET NULL;
ALTER TABLE trainings
  ADD UNIQUE KEY trainings_user_client_uq (user_id, client_id);

-- +goose Down
ALTER TABLE trainings DROP FOREIGN KEY trainings_device_fk;
ALTER TABLE trainings DROP INDEX trainings_user_client_uq;
ALTER TABLE trainings MODIFY device_id CHAR(36) CHARACTER SET ascii NOT NULL;
ALTER TABLE trainings
  ADD CONSTRAINT trainings_device_fk FOREIGN KEY (device_id) REFERENCES devices (id);
ALTER TABLE trainings
  ADD UNIQUE KEY trainings_device_client_uq (device_id, client_id);
