-- +goose Up
UPDATE products SET
  description = 'Ak ešte nespravíš 1 čistý zhyb alebo 1 dip. Čistý zhyb je z vystretých rúk až po bradu nad hrazdu, dip z vystretých rúk dole aspoň po lakte. Plán ťa dostane k prvému opakovaniu.',
  card_label = 'ÚROVEŇ ZAČIATOČNÍK',
  point_3 = 'Inštruktážne videa v programe a appke',
  footnote = 'Po zaplatení dostaneš odomknutú premium appku zdarma.'
WHERE id = '01a23b76-bb8e-7160-896f-170f6c3958df';

-- +goose Down
UPDATE products SET
  description = 'Ideálne, ak ešte nespravíš 1 čistý zhyb alebo 1 dip. Čistý zhyb je z vystretých rúk až po bradu nad hrazdu, dip z vystretých rúk dole aspoň po lakte. Plán ťa dostane k prvému opakovaniu.',
  card_label = 'ÚROVEŇ 01',
  point_3 = 'Inštruktážne video knižnice',
  footnote = 'Po zaplatení a overení e-mailu v appke je premium natrvalo.'
WHERE id = '01a23b76-bb8e-7160-896f-170f6c3958df';
