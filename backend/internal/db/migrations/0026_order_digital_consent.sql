-- +goose Up
ALTER TABLE orders
  ADD COLUMN digital_content_consent TINYINT(1) NULL AFTER payment_status,
  ADD COLUMN digital_content_consent_at DATETIME(6) NULL AFTER digital_content_consent,
  ADD CONSTRAINT orders_digital_consent_chk CHECK (
    digital_content_consent IS NULL
    OR (digital_content_consent = 1 AND digital_content_consent_at IS NOT NULL)
  );

-- +goose Down
ALTER TABLE orders DROP CHECK orders_digital_consent_chk;
ALTER TABLE orders
  DROP COLUMN digital_content_consent_at,
  DROP COLUMN digital_content_consent;
