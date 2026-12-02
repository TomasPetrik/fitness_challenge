-- +goose Up
CREATE TABLE access_preview (
  id          TINYINT NOT NULL,
  mode        VARCHAR(16) NOT NULL DEFAULT 'premium',
  updated_at  DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  CONSTRAINT access_preview_mode_chk CHECK (mode IN ('free', 'premium'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO access_preview (id, mode) VALUES (1, 'premium');

-- +goose Down
DROP TABLE IF EXISTS access_preview;
