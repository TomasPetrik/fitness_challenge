-- +goose Up
ALTER TABLE products
  ADD COLUMN card_label VARCHAR(80) NULL AFTER description,
  ADD COLUMN subtitle VARCHAR(200) NULL AFTER card_label,
  ADD COLUMN point_1 VARCHAR(200) NULL AFTER subtitle,
  ADD COLUMN point_2 VARCHAR(200) NULL AFTER point_1,
  ADD COLUMN point_3 VARCHAR(200) NULL AFTER point_2,
  ADD COLUMN price_suffix VARCHAR(40) NULL AFTER point_3,
  ADD COLUMN button_label VARCHAR(80) NULL AFTER price_suffix,
  ADD COLUMN footnote VARCHAR(300) NULL AFTER button_label,
  ADD COLUMN is_featured TINYINT(1) NOT NULL DEFAULT 0 AFTER footnote,
  ADD COLUMN sort_order INT NOT NULL DEFAULT 0 AFTER is_featured,
  ADD CONSTRAINT products_featured_chk CHECK (is_featured IN (0, 1));

UPDATE products SET
  name = 'ZAČIATOČNÍK',
  description = 'Ideálne, ak ešte nespravíš 1 čistý zhyb alebo 1 dip. Čistý zhyb je z vystretých rúk až po bradu nad hrazdu, dip z vystretých rúk dole aspoň po lakte. Plán ťa dostane k prvému opakovaniu.',
  card_label = 'ÚROVEŇ 01',
  subtitle = 'Ešte bez prvého opakovania',
  point_1 = 'Základy drepu, tlaku a ťahu',
  point_2 = 'Pripravené na 3 tréningy týždenne',
  point_3 = 'Inštruktážne video knižnice',
  price_suffix = '/ jednorazovo',
  button_label = 'KÚPIŤ PLÁN',
  footnote = 'Po zaplatení a overení e-mailu v appke je premium natrvalo.',
  is_featured = 0,
  sort_order = 1
WHERE id = '01a23b76-bb8e-7160-896f-170f6c3958df';

UPDATE products SET
  name = 'POKROČILÝ',
  description = 'Ideálne, ak dáš aspoň 1 čistý zhyb a 1 dip, ale ešte nie dlhú sériu. Bežná stredná úroveň je pri mužoch okolo 8–12 zhybov a 10–15 dipov v jednom kuse, pri ženách zhruba polovica. Plán ťa k tej sérii dovedie.',
  card_label = 'ÚROVEŇ 02',
  subtitle = 'Už máš prvé opakovania',
  point_1 = 'Progresívna lineárna periodizácia',
  point_2 = 'Komplexné testovanie 1RM maxím',
  point_3 = 'Regeneračné a dychové protokoly',
  price_suffix = '/ jednorazovo',
  button_label = 'KÚPIŤ PLÁN',
  footnote = 'Po zaplatení a overení e-mailu v appke je premium natrvalo.',
  is_featured = 1,
  sort_order = 2
WHERE id = '01a2390c-d897-7ccb-9f3b-081c23f74ac7';

INSERT INTO products (
  id, name, description, card_label, subtitle, point_1, point_2, point_3,
  price_suffix, button_label, footnote, price_minor, currency, includes_premium,
  is_featured, is_active, sort_order
)
SELECT
  '01a2f3c0-7c11-7a11-9c01-000000000049',
  'PROFESSIONAL',
  'Ideálne, ak v jednom kuse dáš aspoň okolo 10 zhybov a 15 dipov. Pokročilá úroveň sa pri mužoch pohybuje okolo 15–20 zhybov a 20–25 dipov. Plán pridáva únavu a dlhšiu prácu, až po dvojminútový test.',
  'ÚROVEŇ 03',
  'Sériu už udržíš',
  'Vlnová špecializácia a mikropeaking',
  'Metabolická optimalizácia pred pretekmi',
  'Osobná konzultácia k logike plánu',
  '/ jednorazovo',
  'KÚPIŤ PLÁN',
  'Po zaplatení a overení e-mailu v appke je premium natrvalo.',
  4900, 'EUR', 1, 0, 1, 3
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = 'PROFESSIONAL');

-- +goose Down
ALTER TABLE products DROP CHECK products_featured_chk;
ALTER TABLE products
  DROP COLUMN sort_order,
  DROP COLUMN is_featured,
  DROP COLUMN footnote,
  DROP COLUMN button_label,
  DROP COLUMN price_suffix,
  DROP COLUMN point_3,
  DROP COLUMN point_2,
  DROP COLUMN point_1,
  DROP COLUMN subtitle,
  DROP COLUMN card_label;
DELETE FROM products WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';
