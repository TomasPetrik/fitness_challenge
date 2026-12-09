-- Onboarding belongs to the account (user_onboarding). A phone without an
-- account keeps its own copy and the server stores none.

-- +goose Up
DROP TABLE IF EXISTS device_profiles;

-- +goose Down
CREATE TABLE device_profiles (
  device_id    CHAR(36) CHARACTER SET ascii NOT NULL,
  age_years    TINYINT UNSIGNED NOT NULL,
  sex          VARCHAR(8) NOT NULL,
  standards    JSON NOT NULL,
  weight_kg    SMALLINT UNSIGNED NULL,
  resting_bpm  SMALLINT UNSIGNED NULL,
  updated_at   DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (device_id),
  CONSTRAINT device_profiles_device_fk FOREIGN KEY (device_id) REFERENCES devices (id),
  CONSTRAINT device_profiles_sex_chk CHECK (sex IN ('male', 'female'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
