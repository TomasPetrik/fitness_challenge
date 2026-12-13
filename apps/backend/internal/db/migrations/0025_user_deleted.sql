-- +goose Up
ALTER TABLE users
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER last_login_at;

-- +goose Down
ALTER TABLE users DROP COLUMN deleted_at;
