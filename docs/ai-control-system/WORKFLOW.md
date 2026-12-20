# Workflow spracovania požiadavky

Platí pre každú požiadavku na doplnenie alebo úpravu obsahu tréningového programu (súbory podľa [CONTENT_RULES.md](CONTENT_RULES.md)).

Záväzné poradie:

| # | Fáza |
| ---: | --- |
| 1 | MASTER CONTROL — analýza príkazu |
| 2 | [CONTENT MAPPING](CONTENT_MAPPING.md) — kapitola a podkapitola podľa metadát v [`structure.md`](../training-program/structure.md) |
| 3 | [PLANNING & CLARIFICATION](PLANNING.md) — konflikty, plán, konzultácia |
| 4 | STRUCTURE CONTROL |
| 5 | CONTEXT CONTROL |
| 6 | SOURCE CONTROL |
| 7 | Zapracovanie alebo premiestnenie obsahu |
| 8 | CHANGE CONTROL |
| 9 | Záverečná kontrola a výstup |

Deaktivované moduly: STYLE, QUALITY, APPROVAL — nevykonávať.

### TRAINING PLAN BUILDER (enginy A–H)

Keď obsah vzniká z **adaptívnej tvorby plánu** ([TRAINING_PLAN_BUILDER.md](../training-program/TRAINING_PLAN_BUILDER.md)):

- Fázy **A–D** (analýza, otázky, odpovede, readiness) prebiehajú **pred** krokom 7; stav v `builder-sessions/*.json`.
- Pri kroku 2 mapuj podľa **9 hlavných kapitol a príloh A–F** v [`structure.md`](../training-program/structure.md), verzia 4.4. Kapitola 2 je vstupné testovanie, kapitola 3 je personalizovaný plán, kapitola 7 sú piliere, kapitola 8 je štruktúra tréningovej jednotky. Kapitola 9 spája regeneráciu a progres. Výživa je príloha D. Súbor `plan-profesional-2.structure.md` je len odvodený HTML index.
- Engine **E** spúšťa tento workflow pre každú časť, ktorú zapisuje. **FAIL** zastaví len danú časť, nie celú reláciu, pokiaľ nie je ohrozená bezpečnosť alebo konzistentnosť závislých častí. V takom prípade zastav aj tie časti a povedz prečo. Ostatné časti môžu pokračovať.

---

## 1 — MASTER CONTROL

Prijatie príkazu, pochopenie cieľa, rozsahu, dotknutých súborov. Okamžite nasleduje CONTENT MAPPING.

## 2 — CONTENT MAPPING

Automaticky podľa [CONTENT_MAPPING.md](CONTENT_MAPPING.md). Číta účel, očakávaný obsah, hranice, pravidlá zaraďovania a súvisiace kapitoly v `structure.md`. Výstup: `SINGLE` | `MULTIPLE` | `OUT_OF_SCOPE` | `RELOCATE`.

## 3 — PLANNING & CLARIFICATION

Po mape: plán, konflikty, otázky. Významný konflikt → čakať na odpoveď pred krokom 4. Jednoznačné zaradenie otázku nevyvolá.

## 4 — STRUCTURE CONTROL

Načíta `docs/training-program/structure.md`: 9 hlavných kapitol a prílohy A–F, poradie, stabilné `id`, hierarchia, odkazy, duplicity a súlad s HTML.

**Hierarchia v HTML pláne**

| Úroveň | HTML | Číslovanie | `id` v `structure.md` |
| --- | --- | --- | --- |
| Kapitola | `h2` v `<section id="…">` | 1–9 | id kapitoly |
| Príloha | `h2` v `<section id="priloha-…">` | A–F | id prílohy |
| Podkapitola | `h3` | napr. 2.1, 3.2, 5.1 | stabilné `id` |
| Podpodkapitola | `h3` (vnorená v obsahu) | napr. 3.2.1, 5.1.1, 8.9.1 | ten istý `h3` + `id`; v `structure.md` ako `####` |

Skupinová podkapitola (napr. **3.2 Technika cvikov**) má vlastné `id` (`referencne-cviky-08`). Nasledujúce nadpisy `3.2.1`–`3.2.6` sú tretia úroveň a v obsahu plánu sa zobrazujú vnorené pod 3.2. Každé `id` z metadát musí byť v HTML na príslušnom `h3`. Nadpis bez `id` sa v obsahu nekotví.

Nesúlad mapy a štruktúry → FAIL. Odvodený index HTML sa štruktúre prispôsobí, neautorizuje ju.

## 5 — CONTEXT CONTROL

Nadväznosť, duplicity medzi kapitolami, rozpor odborných vysvetlení, terminológia, väzba Fitness Challenge na referenčné cviky, väzba diagnostiky na plán, väzba modulov na ciele programu.

## 6 — SOURCE CONTROL

Odborné tvrdenia, [SOURCE_INDEX.md](SOURCE_INDEX.md). Osobitne pravidlá IFBB, štandardy cvikov, metodika testovania, rozvoj pohybových schopností, fyziologické adaptácie, výživa a zdravie. Neoverené tvrdenie tak označ. Nevymýšľať citáciu.

### Ako sa zdroj ukáže čitateľovi

Keď odsek stojí na zdroji, ktorý má adresu na webe:

1. Do odseku nepatrí holá adresa ani veta „Zdroj: …“.
2. Na koniec odseku patrí žltý štítok s textom `zdroj`.
3. Klik na štítok otvorí popup ukotvený pri štítku. V popupe je názov zdroja.
4. Klik na zdroj v popupe otvorí jeho odkaz na webe. Viac zdrojov k jednému odseku je jeden štítok a v popupe jeden riadok na zdroj.
7. Adresa musí byť tá istá ako v [SOURCE_INDEX.md](SOURCE_INDEX.md). Vymyslený zdroj je FAIL a štítok sa nevloží.

Zápis v HTML je v [CONTENT_RULES.md](CONTENT_RULES.md). Pri kroku 7 sa použije tento zápis. Pri kroku 9 sa skontroluje, že štítok, popup aj odkaz sedia.

## 7 — Zapracovanie / presun

`plan-profesional-2.html`. Presun podľa mapy. Pôvodné znenie sa pri presune neprepisuje.

## 8 — CHANGE CONTROL

`ai-change` len na nový alebo prepísaný text. Presun pôvodného textu nie je automaticky nový text. [CONTENT_CHANGELOG.md](CONTENT_CHANGELOG.md) eviduje pôvodné miesto, nové miesto, typ, dôvod, dotknuté `id`.

Reštrukturalizácia schválená 16. 12. 2026 (verzia štruktúry 4.0; predtým medzikrok 3.0 s 11 kapitolami) triedu `ai-change` nevkladá, ani na vety, ktoré pri zlúčení vznikli ako odkaz. Ďalšia úprava obsahu ju používa znova podľa [CONTENT_RULES.md](CONTENT_RULES.md).

## 9 — Výstup

Mapping + Planning + moduly PASS/WARNING/FAIL; zmenené kapitoly; changelog. Pojmy skontroluj podľa [TERMINOLOGY.md](TERMINOLOGY.md). Po úprave obsahu spusti `tools/ai-control/validate.sh`.
