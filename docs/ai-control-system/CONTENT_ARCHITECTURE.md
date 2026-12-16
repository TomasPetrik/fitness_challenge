# CONTENT_ARCHITECTURE.md

# OBSAHOVÁ ARCHITEKTÚRA PROGRAMU PROFESIONÁL

**Verzia:** 4.0  
**Účel:** Povedať, ako sa obsah zaraďuje. Nie je druhá štruktúra.  
**Jediný zdroj pravdy:** [`docs/training-program/structure.md`](../training-program/structure.md) — 9 hlavných kapitol a prílohy A–F, podkapitoly, účel, očakávaný obsah, hranice, pravidlá zaraďovania, súvisiace časti, stav.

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
3. Ak text učí dávku jedného modulu, ide do kapitoly 6, aj keď používa referenčný cvik.
4. Ak text definuje platné opakovanie, ide do kapitoly 3, aj keď padlo slovo súťaž alebo test. Pravidlá cvikov sa nezovšeobecňujú.
5. Ak text hovorí, kedy sa práca v týždni robí, ide do kapitoly 8.
6. Ak text porovnáva tréning a súťaž ako režim, ide do 2.5. Súťažné obdobie ide do kapitoly 8.9.
7. EMOM je 6.2 a 6.6. Interval na bicykli, vesle alebo v druhej zóne je 6.4.
8. Vstup konkrétneho človeka je kapitola 4. Priebežný test v príprave je 2.4. Záver programu je kapitola 9.
9. Podporná pohybová príprava (rozcvičenie, mobilita, stabilita, kompenzácia, záver jednotky) ide do kapitoly 8 (`podporna-priprava` a podriadené `id`), nie do samostatnej hlavnej kapitoly.
10. Výživa, hydratácia, suplementácia a telesná kompozícia idú do prílohy D. V hlavnom dokumente môže zostať len stručná zmienka s odkazom na prílohu.
11. Pri dvoch rovnako vhodných podkapitolách je výstup `MULTIPLE` a Planning sa pýta.
12. Nová oficiálna kapitola alebo podkapitola len po výslovnom súhlase a úprave `structure.md`.

---

# 3. KAPITOLY

Každý riadok je odkaz. Plné metadáta sú v `structure.md` pri danom `id`.

# KAPITOLA 1 – ÚVOD A FILOZOFIA TRÉNINGOVÉHO PROGRAMU (`uvod-filozofia`)

Metadáta: `structure.md`, kapitola 1, `uvod-filozofia-01`, `uvod-filozofia-03`, `uvod-filozofia-04`, `uvod-filozofia-06`, `uvod-filozofia-07`.

# KAPITOLA 2 – FITNESS CHALLENGE (`system-preverovania-vykonnosti-sportovca`)

Metadáta: `structure.md`, kapitola 2, `system-preverovania-vykonnosti-sportovca-01`, `-02`, `-03`, `-06`, `-09`.

# KAPITOLA 3 – REFERENČNÉ CVIKY (`referencne-cviky`)

Metadáta: `structure.md`, kapitola 3: `referencne-cviky-07` (3.1), `referencne-cviky-08` (3.2), `referencne-cviky-01`–`06` (3.2.1–3.2.6), `referencne-cviky-09` (3.3), `referencne-cviky-10` (3.4). Oficiálne dokumenty sú aj príloha B.

# KAPITOLA 4 – VSTUPNÉ TESTOVANIE (`vstupna-diagnostika`)

Metadáta: `structure.md`, kapitola 4, `vstupna-diagnostika-01`, `-03`, `-11`, `-12`, `-09`. Protokoly sú príloha A. Kotva `psychicka-priprava-01` je prázdna (bývalá 4.4).

# KAPITOLA 5 – ZÁKLADY TRÉNINGU A ZÁŤAŽ (`zaklady-pripravy`)

Metadáta: `structure.md`, kapitola 5, `zaklady-pripravy-01`, `-02`, `-04`, `-08`, `-05` a RIR/RPE `silova-priprava-05`.

# KAPITOLA 6 – ŠTYRI PILIÉRE (`styri-piliere`)

Metadáta: `structure.md`, kapitola 6. Sila `silova-priprava`, silová vytrvalosť `silova-vytrvalost`, rýchlosť a dynamika `dynamika-vybuchnost`, kondícia `kondicna-priprava`, prepojenie `styri-piliere-05`, moduly `styri-piliere-06`. EMOM je 6.2.4. SpeedFIT modul je 6.6.3. Cardio je 6.4 a 6.6.4.

# KAPITOLA 7 – REGENERÁCIA A ÚNAVA (`regeneracia-unava`)

Metadáta: `structure.md`, kapitola 7, `regeneracia-unava-01` až `-05`.

# KAPITOLA 8 – PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN (`personalizovany-plan`)

Metadáta: `structure.md`, kapitola 8, `periodizacia-01` až `-11` a súťažná príprava `sutazny-rezim`. Podporná pohybová príprava `podporna-priprava`, `rozcvička-priprava`, `mobilita-prevencia-*`. Sekcia `personalizovany-plan` je kapitola, nie vnorený článok. Formulár ostáva v 8.7.

# KAPITOLA 9 – SLEDOVANIE PROGRESU A VYHODNOTENIE (`progres-vyhodnotenie`)

Metadáta: `structure.md`, kapitola 9, `progres-vyhodnotenie-01` až `-07` a záverečné testovanie `zaverecne-testovanie-01` až `-06`.

# PRÍLOHA A – TESTOVACIE PROTOKOLY (`priloha-testy`)

Metadáta: `structure.md`, `vstupna-diagnostika-04` až `-08`.

# PRÍLOHA B – PRAVIDLÁ IFBB (`priloha-ifbb`)

Metadáta: `structure.md`, `priloha-ifbb-01`.

# PRÍLOHA C – DOPLNKOVÉ CVIKY (`priloha-cviky`)

Metadáta: `structure.md`, `priloha-cviky-01`.

# PRÍLOHA D – VÝŽIVA A PODPORA VÝKONU (`priloha-vyziva`)

Metadáta: `structure.md`, `sportova-vyziva`, `sportova-vyziva-01` až `-07`, `priloha-vyziva-01`.

# PRÍLOHA E – SLOVNÍK (`priloha-slovnik`)

Metadáta: `structure.md`, `priloha-slovnik-01`.

# PRÍLOHA F – ZÁZNAMY A POMOCNÉ TABUĽKY (`priloha-zaznamy`)

Metadáta: `structure.md`, `priloha-zaznamy-01` a `-02`.

---

## Changelog

| Dátum | Zmena |
| --- | --- |
| 2026-12-16 | Verzia 4.0. Deväť hlavných kapitol; podporná príprava v kapitole 8; výživa len príloha D. |
| 2026-12-16 | Verzia 3.0. Postup zaraďovania sedí s 11 kapitolami a prílohami A–F. |
| 2026-12-15 | Verzia 2.0. Definície presunuté do `structure.md` (18 kapitol). Tento súbor je postup, nie druhá štruktúra. |
| 2026-12-15 | Verzia 1.0 opisovala 16 kapitol. Nahradená. |