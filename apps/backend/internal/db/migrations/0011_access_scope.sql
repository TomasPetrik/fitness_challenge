-- +goose Up
ALTER TABLE devices
  ADD COLUMN access_mode VARCHAR(16) NULL AFTER status;

ALTER TABLE devices
  ADD CONSTRAINT devices_access_mode_chk CHECK (access_mode IS NULL OR access_mode IN ('free', 'premium'));

ALTER TABLE accounts
  ADD COLUMN access_mode VARCHAR(16) NULL AFTER status;

ALTER TABLE accounts
  ADD CONSTRAINT accounts_access_mode_chk CHECK (access_mode IS NULL OR access_mode IN ('free', 'premium'));

-- The stored word used to mean the opposite. Free is now the open app.
-- Premium is now the app that shows the paywall and closes history.
UPDATE access_preview
SET mode = CASE mode
  WHEN 'free' THEN 'premium'
  WHEN 'premium' THEN 'free'
  ELSE mode
END
WHERE id = 1;

-- +goose Down
ALTER TABLE devices DROP CHECK devices_access_mode_chk;
ALTER TABLE devices DROP COLUMN access_mode;
ALTER TABLE accounts DROP CHECK accounts_access_mode_chk;
ALTER TABLE accounts DROP COLUMN access_mode;

UPDATE access_preview
SET mode = CASE mode
  WHEN 'free' THEN 'premium'
  WHEN 'premium' THEN 'free'
  ELSE mode
END
WHERE id = 1;
