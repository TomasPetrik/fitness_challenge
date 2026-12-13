-- +goose Up
ALTER TABLE devices
  ADD COLUMN environment VARCHAR(16) NULL AFTER platform;

ALTER TABLE devices
  ADD CONSTRAINT devices_environment_chk CHECK (
    environment IS NULL OR environment IN ('dev', 'prod')
  );

ALTER TABLE device_settings
  ADD COLUMN straps_note VARCHAR(500) NULL;

-- +goose Down
ALTER TABLE device_settings DROP COLUMN straps_note;
ALTER TABLE devices DROP CHECK devices_environment_chk;
ALTER TABLE devices DROP COLUMN environment;
