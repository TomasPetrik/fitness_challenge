-- +goose Up
UPDATE products SET
  description = 'Ak v jednom kuse dáš aspoň okolo 10 zhybov a 15 dipov. Pokročilá úroveň sa pri mužoch pohybuje okolo 15+ zhybov a 25+ dipov. Plán zvyšuje intenzitu a dĺžku cvičení, až po dvojminútový test.'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';

-- +goose Down
UPDATE products SET
  description = 'Ideálne, ak v jednom kuse dáš aspoň okolo 10 zhybov a 15 dipov. Pokročilá úroveň sa pri mužoch pohybuje okolo 15–20 zhybov a 20–25 dipov. Plán pridáva únavu a dlhšiu prácu, až po dvojminútový test.'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';
