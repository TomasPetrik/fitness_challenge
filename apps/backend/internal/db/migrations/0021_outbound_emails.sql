-- +goose Up
CREATE TABLE outbound_emails (
  id              CHAR(36) CHARACTER SET ascii NOT NULL,
  created_at      DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  recipient       VARCHAR(255) NOT NULL,
  subject         VARCHAR(255) NOT NULL,
  kind            VARCHAR(32) NOT NULL,
  status          VARCHAR(16) NOT NULL,
  error_message   VARCHAR(500) NULL,
  provider        VARCHAR(16) NOT NULL,
  body            TEXT NULL,
  PRIMARY KEY (id),
  KEY outbound_emails_created_idx (created_at),
  KEY outbound_emails_recipient_idx (recipient),
  CONSTRAINT outbound_emails_status_chk CHECK (status IN ('sent', 'failed'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- +goose Down
DROP TABLE outbound_emails;
