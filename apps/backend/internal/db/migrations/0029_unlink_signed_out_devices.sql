-- A phone keeps the account only while a session is live. Onboarding stays
-- on the account. A device id left behind after sign-out must not carry it.

-- +goose Up
UPDATE devices d
SET d.user_id = NULL
WHERE d.user_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM user_sessions s
    WHERE s.revoked_at IS NULL
      AND s.expires_at > UTC_TIMESTAMP(6)
      AND s.user_id = d.user_id
      AND (s.device_id = d.id OR s.device_id = d.installation_id)
  );

-- +goose Down
SELECT 1;
