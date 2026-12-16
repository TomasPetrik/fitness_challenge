# Odvodený HTML index: Plán pre profesionálov (v2)

Tento súbor **nie je** zdroj pravdy. Pri rozpore platí [`docs/training-program/structure.md`](../../docs/training-program/structure.md).

Úloha súboru: technické `id` sekcií v `plan-profesional-2.html`, poradie a pravidlá HTML. Názvy a metadáta sa odtiaľ nepreberajú.

Obsahová mapa: [`docs/ai-control-system/CONTENT_ARCHITECTURE.md`](../../docs/ai-control-system/CONTENT_ARCHITECTURE.md).

---

## Aktívne sekcie (verzia 3.0)

Poradie `<section>` v HTML musí byť toto. `id` sedí s `href` v obsahu a s kapitolou v čítači (`PlanChapter.id`). Zdroj pravdy je `structure.md` verzia 3.0.

| # | `id` | Kotva v HTML |
| ---: | --- | --- |
| 1 | `uvod-filozofia` | `section` |
| 2 | `system-preverovania-vykonnosti-sportovca` | `section` |
| 3 | `referencne-cviky` | `section` |
| 4 | `vstupna-diagnostika` | `section` |
| 5 | `zaklady-pripravy` | `section` |
| 6 | `styri-piliere` | `section` |
| 7 | `podporna-priprava` | `section` |
| 8 | `regeneracia-unava` | `section` |
| 9 | `sportova-vyziva` | `section` |
| 10 | `personalizovany-plan` | `section`; formulár ostáva v tejto sekcii |
| 11 | `progres-vyhodnotenie` | `section` |
| A | `priloha-testy` | `section` |
| B | `priloha-ifbb` | `section` |
| C | `priloha-cviky` | `section` |
| D | `priloha-vyziva` | `section` |
| E | `priloha-slovnik` | `section` |
| F | `priloha-zaznamy` | `section` |

Podkapitoly sú `h3` s `id` z `structure.md`. Tretia úroveň (napr. `3.2.1`–`3.2.6`, `6.1.1`, `10.9.1`) je tiež `h3` s `id`; v navigácii obsahu je vnorená pod podkapitolou s kratším číslom. Poradie `h3` v sekcii musí zodpovedať číslovaniu v nadpise.

Piliere `silova-priprava`, `silova-vytrvalost`, `dynamika-vybuchnost` a `kondicna-priprava` sú `h3` v kapitole 6, nie samostatné sekcie. `sutazny-rezim` je `h3` v kapitole 10.

### Pravidlá HTML

1. Novú sekciu najprv doplniť do `structure.md`, potom sem ako odvodený riadok, potom do HTML.
2. `id` sekcie je `a-z`, pomlčky a v prípade rozcvičky znak `č`, zhodné s odkazom v obsahu.
3. Odsek: `font-body-lg text-body-lg text-on-surface-variant` pri bežnom texte, alebo bez triedy, ak tak vznikol presun. Tabuľka: `font-body-md text-body-md` v bunkách, obal `div.plan-wrap`, `table.plan-table`.
4. `h2`: `font-headline-sm text-headline-sm uppercase text-on-surface`. `h3`: `font-headline-sm text-headline-sm uppercase`.
5. Nový text: trieda `ai-change`. Presunutý pôvodný text sa ňou neoznačuje.
6. `span.app-chip` s ikonou play pre modul v aplikácii.
7. `plan-profesional.html` sa nepoužíva ako zdroj textu.

Zachované `id` modulov a formulára, nie sú kapitoly: `sila`, `emom`, `kardio`, `speedfit`, `simulacia`, `personalizovany-plan`, `plan-strength`, `plan-emom`, `plan-speed`, `plan-sim`.

---

## Historická mapa 12 sekcií

Nasledujúce `id` **nie sú** v aktuálnom HTML. Text bol presunutý ešte pred verziou 3.0. Uvádzajú sa len preto, aby staré odkazy boli dohľadateľné.

| `id` | Pôvodný nadpis |
| --- | --- |
| `ucel` | Na čo tento plán je |
| `piliere` | Šesť pilierov |
| `cviky` | Šesť cvikov |
| `rozvoj` | Ako sa piliere rozvíjajú |
| `subezne` | Ako trénovať všetko naraz |
| `dlzka` | Dĺžka prípravy |
| `pred` | Pred tréningom |
| `treningy` | Tréningy |
| `regeneracia` | Regenerácia po tréningoch |
| `vyziva` | Doplnky výživy |
| `vybavenie` | Vybavenie |
| `protokoly` | Príklady protokolov |

Skupina farby v čítači pre aktuálne sekcie je v `planChapterGroup` v `apps/backend/internal/catalog/planview.go`. Historické `id` ostávajú v tom istom prepínači, lebo starší súbor `plan-profesional.html` ich ešte používa.

---

## Changelog

| Dátum | Zmena |
| --- | --- |
| 2026-12-16 | Odvodený index 11 kapitol a príloh A–F podľa `structure.md` 3.0. |
| 2026-12-15 | Súbor je odvodený index 18 sekcií. Prestáva byť zdroj pravdy. |
| 2026-12-15 | Predchádzajúca mapa 12 sekcií a neskôr 16 kapitol. Nahradená odkazom na `structure.md`. |
