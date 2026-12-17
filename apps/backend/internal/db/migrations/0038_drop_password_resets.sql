-- Password reset links are no longer sent. Sign-in uses a verification code.

-- +goose Up
DROP TABLE IF EXISTS password_resets;

-- +goose Down
CREATE TABLE password_resets (
  id            CHAR(36) CHARACTER SET ascii NOT NULL,
  user_id       CHAR(36) CHARACTER SET ascii NOT NULL,
  token_hash    BINARY(32) NOT NULL,
  created_at    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  expires_at    DATETIME(6) NOT NULL,
  consumed_at   DATETIME(6) NULL,
  ip_address    VARCHAR(45) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY password_resets_token_uq (token_hash),
  KEY password_resets_user_idx (user_id),
  CONSTRAINT password_resets_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
