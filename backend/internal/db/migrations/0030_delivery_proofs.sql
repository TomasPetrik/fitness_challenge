-- +goose Up
CREATE TABLE delivery_proofs (
  id                            CHAR(36) CHARACTER SET ascii NOT NULL,
  order_id                      CHAR(36) CHARACTER SET ascii NOT NULL,
  order_number                  VARCHAR(64) NOT NULL,
  gopay_payment_id              VARCHAR(64) NULL,
  user_id                       CHAR(36) CHARACTER SET ascii NULL,
  buyer_first_name              VARCHAR(100) NULL,
  buyer_last_name               VARCHAR(100) NULL,
  buyer_email                   VARCHAR(255) NOT NULL,
  product_code                  VARCHAR(64) NOT NULL,
  product_name                  VARCHAR(200) NOT NULL,
  amount_minor                  INT UNSIGNED NOT NULL,
  currency                      CHAR(3) NOT NULL,
  ordered_at                    DATETIME(6) NOT NULL,
  checkout_ip                   VARCHAR(45) NULL,
  checkout_user_agent           VARCHAR(512) NULL,
  terms_accepted                TINYINT(1) NOT NULL,
  terms_version                 VARCHAR(32) NULL,
  digital_content_consent       TINYINT(1) NOT NULL,
  digital_content_consent_text  TEXT NOT NULL,
  consent_accepted_at           DATETIME(6) NOT NULL,
  paid_at                       DATETIME(6) NULL,
  payment_method                VARCHAR(32) NULL,
  gopay_state                   VARCHAR(32) NULL,
  retain_until                  DATETIME(6) NULL,
  created_at                    DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY delivery_proofs_order_uq (order_id),
  UNIQUE KEY delivery_proofs_gopay_uq (gopay_payment_id),
  KEY delivery_proofs_email_idx (buyer_email),
  KEY delivery_proofs_ordered_idx (ordered_at),
  KEY delivery_proofs_user_idx (user_id),
  CONSTRAINT delivery_proofs_order_fk FOREIGN KEY (order_id) REFERENCES orders (id),
  CONSTRAINT delivery_proofs_user_fk FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE SET NULL,
  CONSTRAINT delivery_proofs_consent_chk CHECK (digital_content_consent IN (0, 1)),
  CONSTRAINT delivery_proofs_terms_chk CHECK (terms_accepted IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE delivery_proof_events (
  id                  CHAR(36) CHARACTER SET ascii NOT NULL,
  delivery_proof_id   CHAR(36) CHARACTER SET ascii NOT NULL,
  event_type          VARCHAR(64) NOT NULL,
  occurred_at         DATETIME(6) NOT NULL,
  ip_address          VARCHAR(45) NULL,
  user_agent          VARCHAR(512) NULL,
  device_info         VARCHAR(255) NULL,
  metadata            JSON NULL,
  idempotency_key     VARCHAR(128) NOT NULL,
  created_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (id),
  UNIQUE KEY delivery_proof_events_idem_uq (delivery_proof_id, idempotency_key),
  KEY delivery_proof_events_proof_time_idx (delivery_proof_id, occurred_at),
  CONSTRAINT delivery_proof_events_proof_fk FOREIGN KEY (delivery_proof_id) REFERENCES delivery_proofs (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- +goose Down
DROP TABLE IF EXISTS delivery_proof_events;
DROP TABLE IF EXISTS delivery_proofs;