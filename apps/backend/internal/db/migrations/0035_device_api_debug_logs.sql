-- +goose Up
CREATE TABLE device_api_log_batches (
  id           CHAR(36) CHARACTER SET ascii NOT NULL,
  device_id    CHAR(36) CHARACTER SET ascii NOT NULL,
  platform     VARCHAR(16) NULL,
  app_version  VARCHAR(32) NULL,
  app_build    INT UNSIGNED NULL,
  entry_count  INT UNSIGNED NOT NULL,
  entries      JSON NOT NULL,
  created_at   DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  KEY device_api_log_batches_device_created (device_id, created_at),
  CONSTRAINT device_api_log_batches_device_fk
    FOREIGN KEY (device_id) REFERENCES devices (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- +goose Down
DROP TABLE IF EXISTS device_api_log_batches;