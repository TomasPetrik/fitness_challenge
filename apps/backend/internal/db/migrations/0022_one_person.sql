-- +goose Up
CREATE TABLE IF NOT EXISTS user_emails (
  user_id            CHAR(36) CHARACTER SET ascii NOT NULL,
  email              VARCHAR(255) NOT NULL,
  email_normalized   VARCHAR(255) NOT NULL,
  created_at         DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (email_normalized),
  KEY user_emails_user_idx (user_id),
  CONSTRAINT user_emails_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

ALTER TABLE customers DROP FOREIGN KEY customers_user_fk;
ALTER TABLE customers DROP INDEX customers_user_uq;
CREATE INDEX customers_user_idx ON customers (user_id);
ALTER TABLE customers ADD CONSTRAINT customers_user_fk FOREIGN KEY (user_id) REFERENCES users (id);

ALTER TABLE devices
  ADD COLUMN user_id CHAR(36) CHARACTER SET ascii NULL AFTER account_id,
  ADD KEY devices_user_idx (user_id),
  ADD CONSTRAINT devices_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE SET NULL;

INSERT INTO users (id, email, email_normalized, status)
SELECT UUID(), c.email, c.email_normalized, 'active'
FROM customers c
LEFT JOIN users u ON u.email_normalized = c.email_normalized
WHERE u.id IS NULL;

INSERT IGNORE INTO user_emails (user_id, email, email_normalized)
SELECT id, email, email_normalized FROM users;

UPDATE customers c
JOIN users u ON u.email_normalized = c.email_normalized
SET c.user_id = u.id
WHERE c.user_id IS NULL;

UPDATE entitlements e
JOIN customers c ON c.id = e.customer_id
SET e.user_id = c.user_id
WHERE e.user_id IS NULL AND c.user_id IS NOT NULL;

UPDATE devices d
JOIN user_sessions s ON s.revoked_at IS NULL AND s.device_id = d.installation_id
SET d.user_id = s.user_id
WHERE d.user_id IS NULL;

UPDATE devices d
JOIN user_sessions s ON s.revoked_at IS NULL AND s.device_id = d.id
SET d.user_id = s.user_id
WHERE d.user_id IS NULL;

-- +goose Down
ALTER TABLE devices DROP FOREIGN KEY devices_user_fk;
ALTER TABLE devices DROP INDEX devices_user_idx;
ALTER TABLE devices DROP COLUMN user_id;
ALTER TABLE customers DROP FOREIGN KEY customers_user_fk;
ALTER TABLE customers DROP INDEX customers_user_idx;
CREATE UNIQUE INDEX customers_user_uq ON customers (user_id);
ALTER TABLE customers ADD CONSTRAINT customers_user_fk FOREIGN KEY (user_id) REFERENCES users (id);
DROP TABLE user_emails;
