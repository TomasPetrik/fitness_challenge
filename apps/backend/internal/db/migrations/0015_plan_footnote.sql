-- +goose Up
UPDATE products SET
  footnote = 'Po zaplatení dostaneš odomknutú premium appku zdarma.'
WHERE footnote = 'Po zaplatení a overení e-mailu v appke je premium natrvalo.';

-- +goose Down
UPDATE products SET
  footnote = 'Po zaplatení a overení e-mailu v appke je premium natrvalo.'
WHERE id IN (
  '01a2390c-d897-7ccb-9f3b-081c23f74ac7',
  '01a2f3c0-7c11-7a11-9c01-000000000049'
);
