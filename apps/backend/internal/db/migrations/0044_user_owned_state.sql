-- User-owned settings, training setup, and history. A phone is only the
-- client that recorded a row; ownership is the account.

-- +goose Up
CREATE TABLE IF NOT EXISTS user_settings (
  user_id        CHAR(36) CHARACTER SET ascii NOT NULL,
  theme          VARCHAR(8) NULL,
  units          VARCHAR(16) NULL,
  language_code  VARCHAR(8) NULL,
  language_set   TINYINT(1) NOT NULL DEFAULT 0,
  sound          TINYINT(1) NULL,
  lead_seconds   TINYINT UNSIGNED NULL,
  straps_note    VARCHAR(500) NULL,
  updated_at     DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (user_id),
  CONSTRAINT user_settings_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT user_settings_theme_chk CHECK (theme IS NULL OR theme IN ('light', 'dark')),
  CONSTRAINT user_settings_units_chk CHECK (units IS NULL OR units IN ('metric', 'imperial')),
  CONSTRAINT user_settings_language_chk CHECK (
    language_code IS NULL OR language_code IN ('en', 'sk', 'ru', 'ar')
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO user_settings (
  user_id, theme, units, language_code, language_set, sound, lead_seconds, straps_note, updated_at
)
SELECT d.user_id, s.theme, s.units, s.language_code, s.language_set, s.sound, s.lead_seconds, s.straps_note, s.updated_at
FROM device_settings s
JOIN devices d ON d.id = s.device_id
JOIN (
  SELECT d2.user_id, MAX(s2.updated_at) AS updated_at
  FROM device_settings s2
  JOIN devices d2 ON d2.id = s2.device_id
  WHERE d2.user_id IS NOT NULL
  GROUP BY d2.user_id
) latest ON latest.user_id = d.user_id AND latest.updated_at = s.updated_at
WHERE d.user_id IS NOT NULL
ON DUPLICATE KEY UPDATE user_id = user_settings.user_id;

CREATE TABLE IF NOT EXISTS user_training_plans (
  user_id     CHAR(36) CHARACTER SET ascii NOT NULL,
  plans       JSON NOT NULL,
  updated_at  DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (user_id),
  CONSTRAINT user_training_plans_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO user_training_plans (user_id, plans, updated_at)
SELECT d.user_id, p.plans, p.updated_at
FROM device_training_plans p
JOIN devices d ON d.id = p.device_id
JOIN (
  SELECT d2.user_id, MAX(p2.updated_at) AS updated_at
  FROM device_training_plans p2
  JOIN devices d2 ON d2.id = p2.device_id
  WHERE d2.user_id IS NOT NULL
  GROUP BY d2.user_id
) latest ON latest.user_id = d.user_id AND latest.updated_at = p.updated_at
WHERE d.user_id IS NOT NULL
ON DUPLICATE KEY UPDATE user_id = user_training_plans.user_id;

UPDATE trainings t
JOIN devices d ON d.id = t.device_id
SET t.user_id = d.user_id
WHERE t.user_id IS NULL AND d.user_id IS NOT NULL;

DELETE t1 FROM trainings t1
INNER JOIN trainings t2
  ON t1.user_id = t2.user_id
 AND t1.client_id = t2.client_id
 AND t1.user_id IS NOT NULL
 AND (
   t1.updated_at < t2.updated_at
   OR (t1.updated_at = t2.updated_at AND t1.id < t2.id)
 );

-- +goose Down
DROP TABLE IF EXISTS user_training_plans;
DROP TABLE IF EXISTS user_settings;
