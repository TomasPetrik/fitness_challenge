-- +goose Up
UPDATE products SET
  point_2 = 'Metabolická príprava pred pretekmi'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049'
  AND point_2 = 'Metabolická optimalizácia pred pretekmi';

-- +goose Down
UPDATE products SET
  point_2 = 'Metabolická optimalizácia pred pretekmi'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049'
  AND point_2 = 'Metabolická príprava pred pretekmi';
