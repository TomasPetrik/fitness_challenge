# Workflow spracovania požiadavky

Platí pre každú požiadavku na doplnenie alebo úpravu obsahu tréningového programu (súbory podľa [CONTENT_RULES.md](CONTENT_RULES.md)).

Záväzné poradie:

| # | Fáza |
| ---: | --- |
| 1 | MASTER CONTROL — analýza príkazu |
| 2 | [CONTENT MAPPING](CONTENT_MAPPING.md) — kapitola / podkapitola podľa [CONTENT_ARCHITECTURE.md](CONTENT_ARCHITECTURE.md) |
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
- Pri kroku 2 mapuj podľa **16 kapitol** v [`structure.md`](../training-program/structure.md), nie len legacy `plan-profesional-2.structure.md`.
- Engine **E** spúšťa tento workflow pre každú časť, ktorú zapisuje; **FAIL** zastaví len danú časť, nie celú reláciu (pokračuj otázkami / inými časťami).

---

## 1 — MASTER CONTROL

Prijatie príkazu, pochopenie cieľa, rozsahu, dotknutých súborov. Okamžite nasleduje CONTENT MAPPING.

## 2 — CONTENT MAPPING

Automaticky podľa [CONTENT_MAPPING.md](CONTENT_MAPPING.md). Výstup: `SINGLE` | `MULTIPLE` | `OUT_OF_SCOPE` | `RELOCATE`.

## 3 — PLANNING & CLARIFICATION

Po mape: plán, konflikty, otázky. Významný konflikt → čakať na odpoveď pred krokom 4.

## 4 — STRUCTURE CONTROL

`plan-profesional-2.structure.md` — `id`, poradie, povolené podsekcie. Nesúlad mapy a štruktúry → FAIL.

## 5 — CONTEXT CONTROL

Nadväznosť, duplicity v HTML a referencii.

## 6 — SOURCE CONTROL

Odborné tvrdenia, [SOURCE_INDEX.md](SOURCE_INDEX.md).

## 7 — Zapracovanie / presun

`plan-profesional-2.html`; presun podľa CONTENT_MAPPING.

## 8 — CHANGE CONTROL

`ai-change`, [CONTENT_CHANGELOG.md](CONTENT_CHANGELOG.md).

## 9 — Výstup

Mapping + Planning + moduly PASS/WARNING/FAIL; zmenené kapitoly; changelog.