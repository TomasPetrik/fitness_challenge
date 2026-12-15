# CONTENT_ARCHITECTURE.md

# OBSAHOVÁ ARCHITEKTÚRA PROGRAMU PROFESIONÁL

**Verzia:** 2.0  
**Účel:** Povedať, ako sa obsah zaraďuje. Nie je druhá štruktúra.  
**Jediný zdroj pravdy:** [`docs/training-program/structure.md`](../training-program/structure.md) — 18 kapitol, podkapitoly, účel, očakávaný obsah, hranice, pravidlá zaraďovania, súvisiace časti, stav.

Tento súbor metadáta neopakuje. Pri rozpore platí `structure.md`.

Predchádzajúci 16-kapitolový text architektúry je v gite (commit pred migráciou na verziu 2.0). Súbory `CONTENT_ARCHITECTURE_CHAPTERS_1-13.md`, `CONTENT_ARCHITECTURE_CH13-16.md` a `CONTENT_ARCHITECTURE_PLAN_PROFESIONAL_V2_LEGACY.md` sú historické. Na zaraďovanie sa nepoužívajú.

---

# 1. ÚČEL DOKUMENTU

Každý nový text sa zaradí podľa polí v `structure.md`, nie podľa zhody názvu alebo jedného slova.

## 1.1 Hierarchia dokumentov

1. [`docs/training-program/structure.md`](../training-program/structure.md) — kapitoly, `id`, metadáta.
2. **Tento súbor** — postup zaraďovania. Definície neopakuje.
3. [CONTENT_MAPPING.md](CONTENT_MAPPING.md) — výstup `SINGLE` | `MULTIPLE` | `OUT_OF_SCOPE` | `RELOCATE`.
4. [WORKFLOW.md](WORKFLOW.md) a [PLANNING.md](PLANNING.md).
5. [CONTENT_RULES.md](CONTENT_RULES.md) — zápis a `ai-change`.
6. [SOURCE_INDEX.md](SOURCE_INDEX.md) a [TERMINOLOGY.md](TERMINOLOGY.md).
7. [`apps/marketing/plan-profesional-2.structure.md`](../../apps/marketing/plan-profesional-2.structure.md) — odvodený HTML index.
8. `plan-profesional-2.html` — text pre čitateľa.

## 1.2 Čo sa pri mapovaní číta

Pri každej podkapitole v `structure.md`:

- účel,
- očakávaný obsah,
- hranice (čo patrí inam),
- pravidlá zaraďovania (význam a kontext, nie samotné kľúčové slovo),
- súvisiace kapitoly,
- stav obsahu.

Hlavná téma ide na jedno miesto. Vedľajšia téma je odkaz, nie druhá kópia výkladu.

---

# 2. PRAVIDLÁ ZARAĎOVANIA

1. Analyzovať príkaz a oddeliť hlavnú tému od vedľajších.
2. Porovnať význam s účelom a hranicami, nie len s názvom.
3. Ak text učí dávku jedného modulu, ide do kapitoly modulu, aj keď používa referenčný cvik.
4. Ak text definuje platné opakovanie, ide do kapitoly 3, aj keď padlo slovo súťaž alebo test.
5. Ak text hovorí, kedy sa práca v týždni robí, ide do kapitoly 15.
6. Ak text porovnáva tréning a súťaž ako režim, ide do 2.7. Súťažné obdobie ide do kapitoly 17.
7. EMOM je kapitola 7. Interval na bicykli, vesle alebo v druhej zóne je kapitola 9.
8. Vstup konkrétneho človeka je kapitola 4. Priebežný test v príprave je 2.6. Záver programu je kapitola 18.
9. Pri dvoch rovnako vhodných podkapitolách je výstup `MULTIPLE` a Planning sa pýta.
10. Nová oficiálna kapitola alebo podkapitola len po výslovnom súhlase a úprave `structure.md`.

---

# 3. KAPITOLY

Každý riadok je odkaz. Plné metadáta sú v `structure.md` pri danom `id`.

# KAPITOLA 1 – ÚVOD A FILOZOFIA KOMPLEXNEJ FYZICKEJ ZDATNOSTI (`uvod-filozofia`)

Metadáta: `structure.md`, kapitola 1, `uvod-filozofia-01` až `uvod-filozofia-07`.

# KAPITOLA 2 – FITNESS CHALLENGE (`system-preverovania-vykonnosti-sportovca`)

Metadáta: `structure.md`, kapitola 2, `system-preverovania-vykonnosti-sportovca-01` až `08`.

# KAPITOLA 3 – REFERENČNÉ CVIKY (`referencne-cviky`)

Metadáta: `structure.md`, kapitola 3: `referencne-cviky-07` (3.1), `referencne-cviky-08` (3.2), `referencne-cviky-01`–`06` (3.2.1–3.2.6), `referencne-cviky-09` (3.3), `referencne-cviky-10` (3.4). Kapitola 2: podkapitoly `system-preverovania-vykonnosti-sportovca-01` až `-10`.

# KAPITOLA 4 – VSTUPNÁ DIAGNOSTIKA (`vstupna-diagnostika`)

Metadáta: `structure.md`, kapitola 4, `vstupna-diagnostika-01` až `09`.

# KAPITOLA 5 – ZÁKLADY PRÍPRAVY (`zaklady-pripravy`)

Metadáta: `structure.md`, kapitola 5, `zaklady-pripravy-01` až `07`.

# KAPITOLA 6 – SILOVÁ PRÍPRAVA (`silova-priprava`)

Metadáta: `structure.md`, kapitola 6, `silova-priprava-01` až `08`. Modul SILA je 6.8.

# KAPITOLA 7 – SILOVÁ VYTRVALOSŤ (`silova-vytrvalost`)

Metadáta: `structure.md`, kapitola 7, `silova-vytrvalost-01` až `07`. EMOM je 7.5 a 7.7.

# KAPITOLA 8 – RÝCHLOSŤ, DYNAMIKA A VÝBUŠNOSŤ (`dynamika-vybuchnost`)

Metadáta: `structure.md`, kapitola 8, `dynamika-vybuchnost-01` až `07`. Speed Fit je 8.6 a 8.7.

# KAPITOLA 9 – KONDIČNÁ PRÍPRAVA (`kondicna-priprava`)

Metadáta: `structure.md`, kapitola 9, `kondicna-priprava-01` až `07`. Cardio je 9.2 a 9.7. Intervaly sú 9.4.

# KAPITOLA 10 – MOBILITA, STABILITA A PREVENCIA (`mobilita-prevencia`)

Metadáta: `structure.md`, kapitola 10, `mobilita-prevencia-01` až `05`.

# KAPITOLA 11 – ROZCVIČENIE (`rozcvička-priprava`)

Metadáta: `structure.md`, kapitola 11, `rozcvička-priprava-01` až `05`.

# KAPITOLA 12 – REGENERÁCIA A ÚNAVA (`regeneracia-unava`)

Metadáta: `structure.md`, kapitola 12, `regeneracia-unava-01` až `06`.

# KAPITOLA 13 – ŠPORTOVÁ VÝŽIVA (`sportova-vyziva`)

Metadáta: `structure.md`, kapitola 13, `sportova-vyziva-01` až `08`.

# KAPITOLA 14 – PSYCHICKÁ PRÍPRAVA (`psychicka-priprava`)

Metadáta: `structure.md`, kapitola 14, `psychicka-priprava-01` až `05`.

# KAPITOLA 15 – PERIODIZÁCIA A PERSONALIZOVANÝ PLÁN (`periodizacia`)

Metadáta: `structure.md`, kapitola 15, `periodizacia-01` až `11`. Kotva `personalizovany-plan` je článok 15.6 až 15.11, nie samostatná kapitola.

# KAPITOLA 16 – SLEDOVANIE PROGRESU (`progres-vyhodnotenie`)

Metadáta: `structure.md`, kapitola 16, `progres-vyhodnotenie-01` až `07`.

# KAPITOLA 17 – SÚŤAŽNÁ PRÍPRAVA (`sutazny-rezim`)

Metadáta: `structure.md`, kapitola 17, `sutazny-rezim-01` až `07`.

# KAPITOLA 18 – ZÁVEREČNÉ TESTOVANIE (`zaverecne-testovanie`)

Metadáta: `structure.md`, kapitola 18, `zaverecne-testovanie-01` až `06`.

---

## Changelog

| Dátum | Zmena |
| --- | --- |
| 2026-12-15 | Verzia 2.0. Definície presunuté do `structure.md` (18 kapitol). Tento súbor je postup, nie druhá štruktúra. |
| 2026-12-15 | Verzia 1.0 opisovala 16 kapitol. Nahradená. |
