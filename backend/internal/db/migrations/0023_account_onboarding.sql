-- +goose Up
CREATE TABLE user_onboarding (
  user_id      CHAR(36) CHARACTER SET ascii NOT NULL,
  age_years    TINYINT UNSIGNED NOT NULL,
  sex          VARCHAR(8) NOT NULL,
  standards    JSON NOT NULL,
  weight_kg    SMALLINT UNSIGNED NULL,
  resting_bpm  SMALLINT UNSIGNED NULL,
  updated_at   DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (user_id),
  CONSTRAINT user_onboarding_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT user_onboarding_sex_chk CHECK (sex IN ('male', 'female'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

ALTER TABLE users
  ADD COLUMN access_mode VARCHAR(16) NULL AFTER status,
  ADD CONSTRAINT users_access_mode_chk CHECK (access_mode IS NULL OR access_mode IN ('free', 'premium'));

INSERT INTO user_onboarding (user_id, age_years, sex, standards, weight_kg, resting_bpm)
SELECT d.user_id, p.age_years, p.sex, p.standards, p.weight_kg, p.resting_bpm
FROM device_profiles p
JOIN devices d ON d.id = p.device_id
JOIN (
  SELECT d2.user_id, MAX(p2.updated_at) AS updated_at
  FROM device_profiles p2
  JOIN devices d2 ON d2.id = p2.device_id
  WHERE d2.user_id IS NOT NULL
  GROUP BY d2.user_id
) latest ON latest.user_id = d.user_id AND latest.updated_at = p.updated_at
WHERE d.user_id IS NOT NULL
ON DUPLICATE KEY UPDATE user_id = user_onboarding.user_id;

INSERT INTO device_profiles (device_id, age_years, sex, standards, weight_kg, resting_bpm)
SELECT d.id, u.age_years, u.sex, u.standards, u.weight_kg, u.resting_bpm
FROM devices d
JOIN user_onboarding u ON u.user_id = d.user_id
ON DUPLICATE KEY UPDATE
  age_years = VALUES(age_years),
  sex = VALUES(sex),
  standards = VALUES(standards),
  weight_kg = VALUES(weight_kg),
  resting_bpm = VALUES(resting_bpm);

-- +goose Down
ALTER TABLE users DROP CHECK users_access_mode_chk;
ALTER TABLE users DROP COLUMN access_mode;
DROP TABLE user_onboarding;
