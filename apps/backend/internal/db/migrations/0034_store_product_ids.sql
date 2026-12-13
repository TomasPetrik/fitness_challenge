-- +goose Up
-- Map Google Play / App Store SKU to catalog rows (IAP fáza D). IDs match Play Console setup 2026-03.
UPDATE products SET
  google_product_id = 'premium_monthly',
  apple_product_id = 'com.petrixon.fch.premium.month'
WHERE id = '01a2f3c0-7c11-7a11-9c01-0000000000b1';

UPDATE products SET
  google_product_id = 'premium_yearly',
  apple_product_id = 'com.petrixon.fch.premium.year'
WHERE id = '01a2f3c0-7c11-7a11-9c01-0000000000b2';

UPDATE products SET
  google_product_id = 'plan_beginner',
  apple_product_id = 'com.petrixon.fch.plan.beginner'
WHERE id = '01a23b76-bb8e-7160-896f-170f6c3958df';

UPDATE products SET
  google_product_id = 'plan_advanced',
  apple_product_id = 'com.petrixon.fch.plan.advanced'
WHERE id = '01a2390c-d897-7ccb-9f3b-081c23f74ac7';

UPDATE products SET
  google_product_id = 'plan_pro',
  apple_product_id = 'com.petrixon.fch.plan.pro'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';

-- +goose Down
UPDATE products SET google_product_id = NULL, apple_product_id = NULL
WHERE id IN (
  '01a2f3c0-7c11-7a11-9c01-0000000000b1',
  '01a2f3c0-7c11-7a11-9c01-0000000000b2',
  '01a23b76-bb8e-7160-896f-170f6c3958df',
  '01a2390c-d897-7ccb-9f3b-081c23f74ac7',
  '01a2f3c0-7c11-7a11-9c01-000000000049'
);