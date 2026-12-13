-- +goose Up
CREATE TABLE device_training_plans (
  device_id   CHAR(36) CHARACTER SET ascii NOT NULL,
  plans       JSON NOT NULL,
  updated_at  DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (device_id),
  CONSTRAINT device_training_plans_device_fk FOREIGN KEY (device_id) REFERENCES devices (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- +goose Down
DROP TABLE IF EXISTS device_training_plans;
