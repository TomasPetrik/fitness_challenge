-- +goose Up
CREATE TABLE payment_settings (
  id                        TINYINT NOT NULL,
  sandbox_payments_enabled  TINYINT(1) NOT NULL DEFAULT 0,
  create_environment        VARCHAR(16) NOT NULL DEFAULT 'production',
  updated_at                DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  CONSTRAINT payment_settings_create_env_chk CHECK (create_environment IN ('production', 'sandbox')),
  CONSTRAINT payment_settings_sandbox_flag_chk CHECK (sandbox_payments_enabled IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO payment_settings (id, sandbox_payments_enabled, create_environment)
VALUES (1, 0, 'production');

ALTER TABLE orders
  ADD COLUMN gopay_environment VARCHAR(16) NOT NULL DEFAULT 'production' AFTER payment_provider,
  ADD CONSTRAINT orders_gopay_environment_chk CHECK (gopay_environment IN ('production', 'sandbox'));

ALTER TABLE orders DROP INDEX orders_provider_reference_uq;

ALTER TABLE orders
  ADD UNIQUE KEY orders_provider_reference_env_uq (payment_provider, payment_provider_reference, gopay_environment);

-- +goose Down
ALTER TABLE orders DROP INDEX orders_provider_reference_env_uq;

ALTER TABLE orders
  ADD UNIQUE KEY orders_provider_reference_uq (payment_provider, payment_provider_reference);

ALTER TABLE orders DROP CHECK orders_gopay_environment_chk;

ALTER TABLE orders DROP COLUMN gopay_environment;

DROP TABLE IF EXISTS payment_settings;