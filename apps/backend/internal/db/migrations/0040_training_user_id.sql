-- +goose Up
ALTER TABLE trainings
  ADD COLUMN user_id CHAR(36) CHARACTER SET ascii NULL AFTER account_id,
  ADD KEY trainings_user_idx (user_id),
  ADD CONSTRAINT trainings_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE SET NULL;

UPDATE trainings t
INNER JOIN accounts a ON a.id = t.account_id
INNER JOIN customers c ON c.email = a.email
SET t.user_id = c.user_id
WHERE t.user_id IS NULL AND t.account_id IS NOT NULL AND c.user_id IS NOT NULL;

-- +goose Down
ALTER TABLE trainings
  DROP FOREIGN KEY trainings_user_fk,
  DROP KEY trainings_user_idx,
  DROP COLUMN user_id;