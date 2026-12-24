-- +goose Up
-- Rows saved before user_id existed: tie them to whoever owns the device row now.
-- Logout stamping keeps shared phones from inheriting the next account's uploads.
UPDATE trainings t
INNER JOIN devices d ON d.id = t.device_id
SET t.user_id = d.user_id
WHERE t.user_id IS NULL AND d.user_id IS NOT NULL;

-- +goose Down
-- No-op; ownership cannot be inferred after clearing user_id.