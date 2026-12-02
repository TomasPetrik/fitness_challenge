-- +goose Up
CREATE TABLE users (
  id                  CHAR(36) CHARACTER SET ascii NOT NULL,
  email               VARCHAR(255) NOT NULL,
  email_normalized    VARCHAR(255) NOT NULL,
  email_verified_at   DATETIME(6) NULL,
  password_hash       VARCHAR(255) NULL,
  status              VARCHAR(16) NOT NULL DEFAULT 'active',
  created_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  last_login_at       DATETIME(6) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY users_email_normalized_uq (email_normalized),
  CONSTRAINT users_status_chk CHECK (status IN ('active', 'blocked'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE customers (
  id                  CHAR(36) CHARACTER SET ascii NOT NULL,
  email               VARCHAR(255) NOT NULL,
  email_normalized    VARCHAR(255) NOT NULL,
  user_id             CHAR(36) CHARACTER SET ascii NULL,
  created_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY customers_email_normalized_uq (email_normalized),
  UNIQUE KEY customers_user_uq (user_id),
  CONSTRAINT customers_user_fk FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE user_profiles (
  id            CHAR(36) CHARACTER SET ascii NOT NULL,
  user_id       CHAR(36) CHARACTER SET ascii NOT NULL,
  full_name     VARCHAR(100) NULL,
  image_path    VARCHAR(500) NULL,
  created_at    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY user_profiles_user_uq (user_id),
  CONSTRAINT user_profiles_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE otp_challenges (
  id                  CHAR(36) CHARACTER SET ascii NOT NULL,
  email_normalized    VARCHAR(255) NOT NULL,
  code_hash           VARCHAR(255) NOT NULL,
  purpose             VARCHAR(32) NOT NULL,
  attempts            INT UNSIGNED NOT NULL DEFAULT 0,
  max_attempts        INT UNSIGNED NOT NULL DEFAULT 5,
  created_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  expires_at          DATETIME(6) NOT NULL,
  consumed_at         DATETIME(6) NULL,
  ip_address          VARCHAR(45) NULL,
  PRIMARY KEY (id),
  KEY otp_challenges_email_idx (email_normalized, created_at),
  CONSTRAINT otp_challenges_purpose_chk CHECK (purpose IN ('login', 'purchase_link', 'password_reset'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE user_sessions (
  id                    CHAR(36) CHARACTER SET ascii NOT NULL,
  user_id               CHAR(36) CHARACTER SET ascii NOT NULL,
  family_id             CHAR(36) CHARACTER SET ascii NOT NULL,
  refresh_token_hash    BINARY(32) NOT NULL,
  device_id             VARCHAR(64) NULL,
  device_name           VARCHAR(100) NULL,
  platform              VARCHAR(16) NULL,
  ip_address            VARCHAR(45) NULL,
  user_agent            VARCHAR(255) NULL,
  created_at            DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  last_used_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  expires_at            DATETIME(6) NOT NULL,
  revoked_at            DATETIME(6) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY user_sessions_token_uq (refresh_token_hash),
  KEY user_sessions_user_idx (user_id),
  KEY user_sessions_family_idx (family_id),
  CONSTRAINT user_sessions_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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

CREATE TABLE products (
  id                  CHAR(36) CHARACTER SET ascii NOT NULL,
  name                VARCHAR(200) NOT NULL,
  description         TEXT NULL,
  price_minor         INT UNSIGNED NOT NULL,
  currency            CHAR(3) NOT NULL DEFAULT 'EUR',
  pdf_path            VARCHAR(500) NULL,
  image_path          VARCHAR(500) NULL,
  includes_premium    TINYINT(1) NOT NULL DEFAULT 0,
  is_active           TINYINT(1) NOT NULL DEFAULT 0,
  created_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  CONSTRAINT products_premium_chk CHECK (includes_premium IN (0, 1)),
  CONSTRAINT products_active_chk CHECK (is_active IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE orders (
  id                            CHAR(36) CHARACTER SET ascii NOT NULL,
  customer_id                   CHAR(36) CHARACTER SET ascii NOT NULL,
  product_id                    CHAR(36) CHARACTER SET ascii NOT NULL,
  email                         VARCHAR(255) NOT NULL,
  amount_minor                  INT UNSIGNED NOT NULL,
  currency                      CHAR(3) NOT NULL,
  payment_provider              VARCHAR(16) NOT NULL DEFAULT 'gopay',
  payment_provider_reference    VARCHAR(64) NULL,
  payment_status                VARCHAR(32) NOT NULL DEFAULT 'pending',
  created_at                    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  paid_at                       DATETIME(6) NULL,
  updated_at                    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY orders_provider_reference_uq (payment_provider, payment_provider_reference),
  KEY orders_customer_idx (customer_id),
  CONSTRAINT orders_customer_fk FOREIGN KEY (customer_id) REFERENCES customers (id),
  CONSTRAINT orders_product_fk FOREIGN KEY (product_id) REFERENCES products (id),
  CONSTRAINT orders_status_chk CHECK (payment_status IN (
    'pending', 'paid', 'canceled', 'timeout', 'refunded', 'partially_refunded'
  ))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE entitlements (
  id                    CHAR(36) CHARACTER SET ascii NOT NULL,
  user_id               CHAR(36) CHARACTER SET ascii NULL,
  customer_id           CHAR(36) CHARACTER SET ascii NOT NULL,
  product_id            CHAR(36) CHARACTER SET ascii NULL,
  order_id              CHAR(36) CHARACTER SET ascii NULL,
  entitlement_type      VARCHAR(32) NOT NULL,
  status                VARCHAR(16) NOT NULL DEFAULT 'active',
  valid_from            DATETIME(6) NOT NULL,
  valid_until           DATETIME(6) NULL,
  source                VARCHAR(16) NOT NULL,
  external_reference    VARCHAR(128) NULL,
  created_at            DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at            DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY entitlements_order_type_uq (order_id, entitlement_type),
  UNIQUE KEY entitlements_source_reference_uq (source, external_reference),
  KEY entitlements_user_idx (user_id),
  KEY entitlements_customer_idx (customer_id),
  CONSTRAINT entitlements_user_fk FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT entitlements_customer_fk FOREIGN KEY (customer_id) REFERENCES customers (id),
  CONSTRAINT entitlements_product_fk FOREIGN KEY (product_id) REFERENCES products (id),
  CONSTRAINT entitlements_order_fk FOREIGN KEY (order_id) REFERENCES orders (id),
  CONSTRAINT entitlements_type_chk CHECK (entitlement_type IN ('purchased_program', 'premium', 'subscription')),
  CONSTRAINT entitlements_status_chk CHECK (status IN ('active', 'revoked', 'expired', 'refunded')),
  CONSTRAINT entitlements_source_chk CHECK (source IN ('gopay', 'apple', 'google', 'admin'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE payment_events (
  id                    CHAR(36) CHARACTER SET ascii NOT NULL,
  provider              VARCHAR(16) NOT NULL,
  external_event_id     VARCHAR(128) NOT NULL,
  order_id              CHAR(36) CHARACTER SET ascii NULL,
  event_type            VARCHAR(64) NOT NULL,
  processing_status     VARCHAR(16) NOT NULL DEFAULT 'pending',
  payload_reference     VARCHAR(255) NULL,
  created_at            DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  processed_at          DATETIME(6) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY payment_events_external_uq (provider, external_event_id),
  KEY payment_events_order_idx (order_id),
  CONSTRAINT payment_events_order_fk FOREIGN KEY (order_id) REFERENCES orders (id),
  CONSTRAINT payment_events_status_chk CHECK (processing_status IN ('pending', 'processed', 'failed'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE audit_logs (
  id            CHAR(36) CHARACTER SET ascii NOT NULL,
  user_id       CHAR(36) CHARACTER SET ascii NULL,
  admin_id      CHAR(36) CHARACTER SET ascii NULL,
  action        VARCHAR(64) NOT NULL,
  entity_type   VARCHAR(64) NOT NULL,
  entity_id     VARCHAR(64) NULL,
  ip_address    VARCHAR(45) NULL,
  metadata      JSON NULL,
  created_at    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  KEY audit_logs_user_idx (user_id),
  KEY audit_logs_entity_idx (entity_type, entity_id),
  CONSTRAINT audit_logs_user_fk FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT audit_logs_admin_fk FOREIGN KEY (admin_id) REFERENCES admins (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- +goose Down
DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS payment_events;
DROP TABLE IF EXISTS entitlements;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS password_resets;
DROP TABLE IF EXISTS user_sessions;
DROP TABLE IF EXISTS otp_challenges;
DROP TABLE IF EXISTS user_profiles;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS users;
