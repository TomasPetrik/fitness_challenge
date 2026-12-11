-- +goose Up
ALTER TABLE products
  ADD COLUMN plan_slug VARCHAR(80) NULL AFTER footnote,
  ADD COLUMN plan_html MEDIUMTEXT NULL AFTER plan_slug;

CREATE UNIQUE INDEX products_plan_slug_uq ON products (plan_slug);

-- +goose Down
DROP INDEX products_plan_slug_uq ON products;
ALTER TABLE products
  DROP COLUMN plan_html,
  DROP COLUMN plan_slug;