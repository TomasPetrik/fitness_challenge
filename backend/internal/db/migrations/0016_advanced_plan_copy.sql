-- +goose Up
UPDATE products SET
  description = 'Ak dáš aspoň 1 čistý zhyb a 1 dip, ale ešte nie dlhú sériu. Bežná stredná úroveň je pri mužoch okolo 3–10 zhybov a 5–15 dipov v jednom kuse, pri ženách zhruba polovica. Plán ťa k takýmto potom dovedie.'
WHERE id = '01a2390c-d897-7ccb-9f3b-081c23f74ac7';

-- +goose Down
UPDATE products SET
  description = 'Ideálne, ak dáš aspoň 1 čistý zhyb a 1 dip, ale ešte nie dlhú sériu. Bežná stredná úroveň je pri mužoch okolo 8–12 zhybov a 10–15 dipov v jednom kuse, pri ženách zhruba polovica. Plán ťa k tej sérii dovedie.'
WHERE id = '01a2390c-d897-7ccb-9f3b-081c23f74ac7';
