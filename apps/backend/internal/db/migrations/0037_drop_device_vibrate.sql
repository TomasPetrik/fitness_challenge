-- Timer vibration is no longer a setting.

-- +goose Up
ALTER TABLE device_settings DROP COLUMN vibrate;

-- +goose Down
ALTER TABLE device_settings
  ADD COLUMN vibrate TINYINT(1) NULL AFTER sound;
