-- +goose Up
UPDATE products SET
  point_3 = 'Dvojminútový test na konci plánu'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049'
  AND point_3 = 'Osobná konzultácia k logike plánu';

-- +goose Down
UPDATE products SET
  point_3 = 'Osobná konzultácia k logike plánu'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049'
  AND point_3 = 'Dvojminútový test na konci plánu';
