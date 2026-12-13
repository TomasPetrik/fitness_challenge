-- +goose Up
ALTER TABLE app_update_policies
  ADD COLUMN latest_version VARCHAR(32) NOT NULL DEFAULT '' AFTER latest_build;

-- +goose Down
ALTER TABLE app_update_policies DROP COLUMN latest_version;
