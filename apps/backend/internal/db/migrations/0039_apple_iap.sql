-- Apple In-App Purchase ledger, notification idempotency, and catalog SKUs
-- supplied for App Store Connect. Web GoPay orders stay on the existing path.

-- +goose Up
UPDATE products SET apple_product_id = 'com.petrixon.fch.premium.monthly'
WHERE id = '01a2f3c0-7c11-7a11-9c01-0000000000b1';

UPDATE products SET apple_product_id = 'com.petrixon.fch.premium.yearly'
WHERE id = '01a2f3c0-7c11-7a11-9c01-0000000000b2';

UPDATE products SET apple_product_id = 'com.petrixon.fch.program1.lifetime'
WHERE id = '01a23b76-bb8e-7160-896f-170f6c3958df';

UPDATE products SET apple_product_id = 'com.petrixon.fch.program2.lifetime'
WHERE id = '01a2390c-d897-7ccb-9f3b-081c23f74ac7';

UPDATE products SET apple_product_id = 'com.petrixon.fch.program3.lifetime'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';

CREATE TABLE apple_transactions (
  id                         CHAR(36) CHARACTER SET ascii NOT NULL,
  user_id                    CHAR(36) CHARACTER SET ascii NULL,
  transaction_id             VARCHAR(64) CHARACTER SET ascii NOT NULL,
  original_transaction_id    VARCHAR(64) CHARACTER SET ascii NOT NULL,
  catalog_product_id         CHAR(36) CHARACTER SET ascii NULL,
  apple_product_id           VARCHAR(128) NOT NULL,
  product_type               VARCHAR(64) NOT NULL,
  environment                VARCHAR(16) NOT NULL,
  bundle_id                  VARCHAR(128) NOT NULL,
  app_account_token          CHAR(36) CHARACTER SET ascii NULL,
  purchase_at                DATETIME(6) NOT NULL,
  expires_at                 DATETIME(6) NULL,
  revoked_at                 DATETIME(6) NULL,
  signed_at                  DATETIME(6) NOT NULL,
  status                     VARCHAR(16) NOT NULL,
  created_at                 DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at                 DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY apple_transactions_tx_uq (transaction_id),
  KEY apple_transactions_original_idx (original_transaction_id),
  KEY apple_transactions_user_idx (user_id),
  CONSTRAINT apple_transactions_user_fk FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT apple_transactions_product_fk FOREIGN KEY (catalog_product_id) REFERENCES products (id),
  CONSTRAINT apple_transactions_status_chk CHECK (status IN ('active', 'expired', 'revoked', 'refunded')),
  CONSTRAINT apple_transactions_env_chk CHECK (environment IN ('Sandbox', 'Production'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE apple_subscriptions (
  original_transaction_id    VARCHAR(64) CHARACTER SET ascii NOT NULL,
  user_id                    CHAR(36) CHARACTER SET ascii NULL,
  catalog_product_id         CHAR(36) CHARACTER SET ascii NULL,
  apple_product_id           VARCHAR(128) NOT NULL,
  environment                VARCHAR(16) NOT NULL,
  status                     VARCHAR(32) NOT NULL,
  auto_renew                 TINYINT(1) NOT NULL DEFAULT 1,
  started_at                 DATETIME(6) NOT NULL,
  expires_at                 DATETIME(6) NULL,
  last_signed_at             DATETIME(6) NOT NULL,
  last_transaction_id        VARCHAR(64) CHARACTER SET ascii NOT NULL,
  created_at                 DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at                 DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (original_transaction_id),
  KEY apple_subscriptions_user_idx (user_id),
  CONSTRAINT apple_subscriptions_user_fk FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT apple_subscriptions_product_fk FOREIGN KEY (catalog_product_id) REFERENCES products (id),
  CONSTRAINT apple_subscriptions_status_chk CHECK (status IN (
    'active', 'expired', 'billing_retry', 'grace_period', 'revoked', 'refunded'
  )),
  CONSTRAINT apple_subscriptions_env_chk CHECK (environment IN ('Sandbox', 'Production')),
  CONSTRAINT apple_subscriptions_renew_chk CHECK (auto_renew IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE apple_notifications (
  notification_uuid          VARCHAR(64) CHARACTER SET ascii NOT NULL,
  notification_type          VARCHAR(64) NOT NULL,
  subtype                    VARCHAR(64) NULL,
  original_transaction_id    VARCHAR(64) CHARACTER SET ascii NULL,
  environment                VARCHAR(16) NULL,
  signed_at                  DATETIME(6) NULL,
  processing_status          VARCHAR(16) NOT NULL DEFAULT 'pending',
  created_at                 DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  processed_at               DATETIME(6) NULL,
  PRIMARY KEY (notification_uuid),
  CONSTRAINT apple_notifications_status_chk CHECK (processing_status IN ('pending', 'processed', 'failed', 'ignored'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- +goose Down
DROP TABLE IF EXISTS apple_notifications;
DROP TABLE IF EXISTS apple_subscriptions;
DROP TABLE IF EXISTS apple_transactions;

UPDATE products SET apple_product_id = 'com.petrixon.fch.premium.month'
WHERE id = '01a2f3c0-7c11-7a11-9c01-0000000000b1';

UPDATE products SET apple_product_id = 'com.petrixon.fch.premium.year'
WHERE id = '01a2f3c0-7c11-7a11-9c01-0000000000b2';

UPDATE products SET apple_product_id = 'com.petrixon.fch.plan.beginner'
WHERE id = '01a23b76-bb8e-7160-896f-170f6c3958df';

UPDATE products SET apple_product_id = 'com.petrixon.fch.plan.advanced'
WHERE id = '01a2390c-d897-7ccb-9f3b-081c23f74ac7';

UPDATE products SET apple_product_id = 'com.petrixon.fch.plan.pro'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';
