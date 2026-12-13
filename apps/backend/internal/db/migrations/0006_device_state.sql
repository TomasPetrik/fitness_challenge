-- +goose Up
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

CREATE TABLE device_settings (
  device_id      CHAR(36) CHARACTER SET ascii NOT NULL,
  theme          VARCHAR(8) NULL,
  units          VARCHAR(16) NULL,
  language_code  VARCHAR(8) NULL,
  language_set   TINYINT(1) NOT NULL DEFAULT 0,
  sound          TINYINT(1) NULL,
  vibrate        TINYINT(1) NULL,
  lead_seconds   TINYINT UNSIGNED NULL,
  updated_at     DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (device_id),
  CONSTRAINT device_settings_device_fk FOREIGN KEY (device_id) REFERENCES devices (id),
  CONSTRAINT device_settings_theme_chk CHECK (theme IS NULL OR theme IN ('light', 'dark')),
  CONSTRAINT device_settings_units_chk CHECK (units IS NULL OR units IN ('metric', 'imperial')),
  CONSTRAINT device_settings_language_chk CHECK (
    language_code IS NULL OR language_code IN ('en', 'sk', 'ru', 'ar')
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- +goose Down
DROP TABLE IF EXISTS device_settings;
DROP TABLE IF EXISTS device_profiles;
