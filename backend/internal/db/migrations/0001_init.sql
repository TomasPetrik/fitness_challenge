-- +goose Up
CREATE TABLE accounts (
  id            CHAR(36) CHARACTER SET ascii NOT NULL,
  email         VARCHAR(255) NULL,
  display_name  VARCHAR(100) NULL,
  status        VARCHAR(16) NOT NULL DEFAULT 'active',
  created_at    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY accounts_email_uq (email),
  CONSTRAINT accounts_status_chk CHECK (status IN ('active', 'blocked'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE devices (
  id               CHAR(36) CHARACTER SET ascii NOT NULL,
  account_id       CHAR(36) CHARACTER SET ascii NULL,
  platform         VARCHAR(16) NOT NULL,
  installation_id  CHAR(36) CHARACTER SET ascii NOT NULL,
  identifier_hash  BINARY(32) NULL,
  token_hash       BINARY(32) NOT NULL,
  manufacturer     VARCHAR(100) NULL,
  model            VARCHAR(100) NULL,
  os_version       VARCHAR(50) NULL,
  app_version      VARCHAR(50) NULL,
  app_build        INT UNSIGNED NULL,
  status           VARCHAR(16) NOT NULL DEFAULT 'active',
  last_seen_at     DATETIME(6) NULL,
  created_at       DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at       DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY devices_installation_uq (installation_id),
  UNIQUE KEY devices_platform_identifier_uq (platform, identifier_hash),
  UNIQUE KEY devices_token_uq (token_hash),
  KEY devices_account_idx (account_id),
  CONSTRAINT devices_account_fk FOREIGN KEY (account_id) REFERENCES accounts (id),
  CONSTRAINT devices_platform_chk CHECK (platform IN ('android', 'ios')),
  CONSTRAINT devices_status_chk CHECK (status IN ('active', 'blocked'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE trainings (
  id            CHAR(36) CHARACTER SET ascii NOT NULL,
  client_id     VARCHAR(64) NOT NULL,
  device_id     CHAR(36) CHARACTER SET ascii NOT NULL,
  account_id    CHAR(36) CHARACTER SET ascii NULL,
  started_at    DATETIME(6) NOT NULL,
  ended_at      DATETIME(6) NOT NULL,
  avg_bpm       SMALLINT UNSIGNED NULL,
  max_bpm       SMALLINT UNSIGNED NULL,
  sample_count  INT UNSIGNED NOT NULL,
  samples_json  JSON NOT NULL,
  created_at    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY trainings_device_client_uq (device_id, client_id),
  KEY trainings_account_idx (account_id),
  KEY trainings_started_idx (started_at),
  CONSTRAINT trainings_device_fk FOREIGN KEY (device_id) REFERENCES devices (id),
  CONSTRAINT trainings_account_fk FOREIGN KEY (account_id) REFERENCES accounts (id),
  CONSTRAINT trainings_time_chk CHECK (ended_at >= started_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE admins (
  id             CHAR(36) CHARACTER SET ascii NOT NULL,
  username       VARCHAR(64) NOT NULL,
  password_hash  VARCHAR(255) NOT NULL,
  disabled_at    DATETIME(6) NULL,
  last_login_at  DATETIME(6) NULL,
  created_at     DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY admins_username_uq (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE admin_sessions (
  token_hash    BINARY(32) NOT NULL,
  admin_id      CHAR(36) CHARACTER SET ascii NOT NULL,
  csrf_token    CHAR(43) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  ip            VARCHAR(45) NULL,
  user_agent    VARCHAR(255) NULL,
  created_at    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  last_seen_at  DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  expires_at    DATETIME(6) NOT NULL,
  PRIMARY KEY (token_hash),
  KEY admin_sessions_admin_idx (admin_id),
  CONSTRAINT admin_sessions_admin_fk FOREIGN KEY (admin_id) REFERENCES admins (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE app_update_policies (
  platform             VARCHAR(16) NOT NULL,
  min_supported_build  INT UNSIGNED NOT NULL DEFAULT 0,
  latest_build         INT UNSIGNED NOT NULL DEFAULT 0,
  update_url           VARCHAR(500) NULL,
  message              VARCHAR(500) NULL,
  updated_by           CHAR(36) CHARACTER SET ascii NULL,
  updated_at           DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (platform),
  CONSTRAINT app_update_policies_platform_chk CHECK (platform IN ('android', 'ios')),
  CONSTRAINT app_update_policies_builds_chk CHECK (latest_build >= min_supported_build),
  CONSTRAINT app_update_policies_admin_fk FOREIGN KEY (updated_by) REFERENCES admins (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO app_update_policies (platform) VALUES ('android'), ('ios');

-- +goose Down
DROP TABLE IF EXISTS app_update_policies;
DROP TABLE IF EXISTS admin_sessions;
DROP TABLE IF EXISTS admins;
DROP TABLE IF EXISTS trainings;
DROP TABLE IF EXISTS devices;
DROP TABLE IF EXISTS accounts;
