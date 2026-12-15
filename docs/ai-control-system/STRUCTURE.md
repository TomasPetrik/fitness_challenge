# Centrálna štruktúra tréningového programu

## Jediný zdroj pravdy

**Cesta (program):** [`docs/training-program/structure.md`](../training-program/structure.md) — **16 kapitol**, personalizovaný tréningový program.

**Legacy (HTML Plán profesionál v2):** `apps/marketing/plan-profesional-2.structure.md` — 12 sekcií exportu do `plan-profesional-2.html`.

Obsahové definície: [CONTENT_ARCHITECTURE.md](CONTENT_ARCHITECTURE.md). Krížové mapovanie: [STRUCTURE_ALIGNMENT.md](STRUCTURE_ALIGNMENT.md).

## Súvisiace súbory (nie alternatívna štruktúra)

| Súbor | Vzťah |
| --- | --- |
| `apps/marketing/plan-profesional-2.html` | Obsah podľa štruktúry v2 |
| `apps/marketing/plan-profesional.html` | Nepoužívať pri tvorbe `plan-profesional-2.html` |
| `docs/03-treningovy-system.md` | Metodika Fitness Challenge (app), **nie** kapitoly plánu |
| `docs/README.md` | Index produktových poznámok |

## Hlavné sekcie (z registra štruktúry)

Poradie a `id` musí zodpovedať aktuálnemu obsahu `plan-profesional-2.structure.md`. Prehľad kapitol (stav k 2026-12-15):

| # | `id` | Názov (h2) |
| ---: | --- | --- |
| — | `intro` | Úvodný blok (header, nie `<section>`) |
| 1 | `ucel` | Na čo tento plán je |
| 2 | `piliere` | Šesť pilierov |
| 3 | `cviky` | Šesť cvikov v každej úrovni |
| 4 | `rozvoj` | Ako sa jednotlivé piliere rozvíjajú |
| 5 | `subezne` | Ako trénovať všetko naraz |
| 6 | `dlzka` | Dĺžka prípravy |
| 7 | `pred` | Pred tréningom |
| 8 | `treningy` | Tréningy |
| 9 | `regeneracia` | Regenerácia po tréningoch |
| 10 | `vyziva` | Doplnky výživy |
| 11 | `vybavenie` | Vybavenie pri cvičení |
| 12 | `protokoly` | Príklady protokolov |

Podsekcie (`h3`, tabuľky, články) sú definované v centrálnom súbore pri každej sekcii.

## Ochrana

STRUCTURE CONTROL pri každej požiadavke **načíta znova** `plan-profesional-2.structure.md`.

Bez výslovného pokynu používateľa zakázané: pridávanie/mazanie/presúvanie/premenovanie hlavných sekcií (`id` v tabuľke vyššie), spájanie alebo delenie týchto kapitol.

Ak je potrebná zmena štruktúry, najprv úprava `plan-profesional-2.structure.md` (changelog v tom súbore) a výslovný súhlas používateľa.