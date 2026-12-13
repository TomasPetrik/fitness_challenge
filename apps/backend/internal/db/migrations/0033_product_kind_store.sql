-- +goose Up
ALTER TABLE products
  ADD COLUMN product_kind VARCHAR(16) NOT NULL DEFAULT 'plan' AFTER sort_order,
  ADD COLUMN subscription_period VARCHAR(8) NULL AFTER product_kind,
  ADD COLUMN upgrade_requires_product_id CHAR(36) CHARACTER SET ascii NULL AFTER subscription_period,
  ADD COLUMN apple_product_id VARCHAR(128) NULL AFTER upgrade_requires_product_id,
  ADD COLUMN google_product_id VARCHAR(128) NULL AFTER apple_product_id,
  ADD CONSTRAINT products_kind_chk CHECK (product_kind IN ('plan', 'upgrade', 'subscription')),
  ADD CONSTRAINT products_subscription_period_chk CHECK (
    subscription_period IS NULL OR subscription_period IN ('month', 'year')
  ),
  ADD CONSTRAINT products_upgrade_fk FOREIGN KEY (upgrade_requires_product_id) REFERENCES products (id);

UPDATE products SET product_kind = 'plan' WHERE product_kind = 'plan';

INSERT INTO products (
  id, name, description, card_label, subtitle, point_1, point_2, point_3,
  price_suffix, button_label, footnote, price_minor, currency, includes_premium,
  is_featured, is_active, sort_order, product_kind, subscription_period
)
SELECT
  '01a2f3c0-7c11-7a11-9c01-0000000000b1',
  'PREMIUM MESAČNE',
  'Knižnica tréningov, história a progres bez rozpisu tréningového plánu. Predplatné sa kupuje v appke.',
  'PREDPLATNÉ',
  'Mesačne',
  'Všetky typy tréningov v appke',
  'História, grafy a rekordy',
  'Bez rozpisu plánu po týždňoch',
  '/ mesiac',
  'PREDPLATIŤ',
  'Automatické obnovenie cez App Store alebo Google Play. Zrušiť v nastaveniach účtu v obchode.',
  799,
  'EUR',
  1,
  0,
  1,
  20,
  'subscription',
  'month'
WHERE NOT EXISTS (
  SELECT 1 FROM products WHERE id = '01a2f3c0-7c11-7a11-9c01-0000000000b1'
);

INSERT INTO products (
  id, name, description, card_label, subtitle, point_1, point_2, point_3,
  price_suffix, button_label, footnote, price_minor, currency, includes_premium,
  is_featured, is_active, sort_order, product_kind, subscription_period
)
SELECT
  '01a2f3c0-7c11-7a11-9c01-0000000000b2',
  'PREMIUM ROČNE',
  'Ročné predplatné — rovnaký obsah ako mesačné, nižšia cena za rok. Iba nákup v appke.',
  'PREDPLATNÉ',
  'Ročne',
  'Všetky typy tréningov v appke',
  'História, grafy a rekordy',
  'Bez rozpisu plánu po týždňoch',
  '/ rok',
  'PREDPLATIŤ',
  'Automatické obnovenie cez App Store alebo Google Play.',
  3999,
  'EUR',
  1,
  1,
  1,
  21,
  'subscription',
  'year'
WHERE NOT EXISTS (
  SELECT 1 FROM products WHERE id = '01a2f3c0-7c11-7a11-9c01-0000000000b2'
);

-- +goose Down
DELETE FROM products WHERE id IN (
  '01a2f3c0-7c11-7a11-9c01-0000000000b1',
  '01a2f3c0-7c11-7a11-9c01-0000000000b2'
);
ALTER TABLE products DROP FOREIGN KEY products_upgrade_fk;
ALTER TABLE products
  DROP CHECK products_subscription_period_chk,
  DROP CHECK products_kind_chk,
  DROP COLUMN google_product_id,
  DROP COLUMN apple_product_id,
  DROP COLUMN upgrade_requires_product_id,
  DROP COLUMN subscription_period,
  DROP COLUMN product_kind;