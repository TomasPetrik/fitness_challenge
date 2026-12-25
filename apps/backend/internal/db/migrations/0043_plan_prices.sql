-- +goose Up
UPDATE products SET price_minor = 3999
WHERE id = '01a23b76-bb8e-7160-896f-170f6c3958df';

UPDATE products SET price_minor = 4999
WHERE id = '01a2390c-d897-7ccb-9f3b-081c23f74ac7';

UPDATE products SET price_minor = 6999
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';

-- +goose Down
UPDATE products SET price_minor = 2900
WHERE id = '01a23b76-bb8e-7160-896f-170f6c3958df';

UPDATE products SET price_minor = 3900
WHERE id = '01a2390c-d897-7ccb-9f3b-081c23f74ac7';

UPDATE products SET price_minor = 4900
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';