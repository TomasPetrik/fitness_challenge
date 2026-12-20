# CONTENT_ARCHITECTURE.md

# OBSAHOVÁ ARCHITEKTÚRA PROGRAMU PROFESIONÁL

**Verzia:** 4.4  
**Účel:** Povedať, ako sa obsah zaraďuje. Nie je druhá štruktúra.  
**Jediný zdroj pravdy:** [`docs/training-program/structure.md`](../training-program/structure.md) — 9 hlavných kapitol a prílohy A–F, podkapitoly, účel, očakávaný obsah, hranice, pravidlá zaraďovania, súvisiace časti, stav.

Tento súbor metadáta neopakuje. Pri rozpore platí `structure.md`. Staršie znenia architektúry sú len v histórii gitu.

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
3. Ak text učí dávku jedného modulu, ide do kapitoly 7, aj keď používa referenčný cvik.
4. Ak text definuje platné opakovanie, ide do kapitoly 5, aj keď padlo slovo súťaž alebo test. Pravidlá cvikov sa nezovšeobecňujú.
7. Ak text hovorí, kedy sa práca v týždni robí, ide do kapitoly 3.
5. Súťažné pravidlá a formát disciplíny idú do kapitoly 4, najmä 4.5. Praktická príprava na súťaž ide do kapitoly 3.9.
6. EMOM je 7.2 a 7.6. Interval na bicykli, vesle alebo v druhej zóne je 7.4. Stručný energetický rámec je 6.5. Podrobnejší výklad aeróbnych a anaeróbnych nárokov má miesto v 7.4.3 a čaká na zdroj v registri.
8. Vstup konkrétneho človeka je kapitola 2. Časový formát súťaže je 4.4. Frekvencia testu, priebežné sledovanie a záver programu sú kapitola 9. Úprava plánu podľa výsledkov sa predpisuje v kapitole 3. Kapitola 9 len povie, či je úprava potrebná.
9. Rozcvičenie, mobilita, stabilita, kompenzácia a záver jednotky idú do kapitoly 8 (`podporna-priprava` a podriadené `id`).
10. Výživa, hydratácia, suplementácia a telesná kompozícia idú do prílohy D ako doplnkový obsah. V hlavnom dokumente môže zostať len stručná zmienka s odkazom na prílohu.
11. Pri dvoch rovnako vhodných podkapitolách je výstup `MULTIPLE` a Planning sa pýta.
12. Nová oficiálna kapitola alebo podkapitola len po výslovnom súhlase a úprave `structure.md`.
13. Pilier (7.1–7.4) je fyzická schopnosť. Modul aplikácie (7.6: SILA, EMOM, SpeedFIT, Cardio) je nástroj. Jeden modul môže rozvíjať viac pilierov a jeden pilier viac modulov. Priradenie jeden modul = jeden pilier sa nerobí, pokiaľ to metodika v `METHODOLOGY_DECISIONS.md` výslovne nehovorí.

---

# 3. KAPITOLY

Každý riadok je odkaz. Plné metadáta sú v `structure.md` pri danom `id`.

# KAPITOLA 1 – ÚVOD A FILOZOFIA TRÉNINGOVÉHO PROGRAMU (`uvod-filozofia`)

Metadáta: `structure.md`, kapitola 1, `uvod-filozofia-01`, `uvod-filozofia-03`, `uvod-filozofia-04`, `uvod-filozofia-06`, `uvod-filozofia-07`.

# KAPITOLA 2 – VSTUPNÉ TESTOVANIE (`vstupna-diagnostika`)

Metadáta: `structure.md`, kapitola 2, `vstupna-diagnostika-01`, `-03`, `-11`, `-12`, `-13`, `-09`. Protokoly sú príloha A. Kotva `psychicka-priprava-01` je prázdna.

# KAPITOLA 3 – PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN (`personalizovany-plan`)

Metadáta: `structure.md`, kapitola 3, `periodizacia-09` (3.1) a výstupy `personalizovany-plan-sila` až `-cardio` (3.1.1–3.1.5), `periodizacia-01` až `-12` a súťažná príprava `sutazny-rezim`. Sekcia `personalizovany-plan` je kapitola, nie vnorený článok. Formulár ostáva v 3.1. Metodika pilierov sa tu neopakuje.

# KAPITOLA 4 – FITNESS CHALLENGE (`system-preverovania-vykonnosti-sportovca`)

Metadáta: `structure.md`, kapitola 4, `system-preverovania-vykonnosti-sportovca-01`, `-02`, `-03`, `-06`, `-09`.

# KAPITOLA 5 – REFERENČNÉ CVIKY (`referencne-cviky`)

Metadáta: `structure.md`, kapitola 5: `referencne-cviky-07` (5.1), `referencne-cviky-08` (5.2), `referencne-cviky-01`–`06` (5.2.1–5.2.6), `referencne-cviky-09` (5.3), `referencne-cviky-10` (5.4). Oficiálne dokumenty sú aj príloha B.

# KAPITOLA 6 – ZÁKLADY TRÉNINGU A ZÁŤAŽ (`zaklady-pripravy`)

Metadáta: `structure.md`, kapitola 6, `zaklady-pripravy-01`, `-02`, `-04`, `-08`, `-05` a RIR/RPE `silova-priprava-05`.

# KAPITOLA 7 – ŠTYRI PILIÉRE (`styri-piliere`)

Metadáta: `structure.md`, kapitola 7. Sila `silova-priprava`, silová vytrvalosť `silova-vytrvalost`, rýchlosť a dynamika `dynamika-vybuchnost`, kondícia `kondicna-priprava`, prepojenie `styri-piliere-05`, moduly `styri-piliere-06`. EMOM je 7.2.4. SpeedFIT modul je 7.6.3. Cardio je 7.4 a 7.6.4.

# KAPITOLA 8 – ŠTRUKTÚRA TRÉNINGOVEJ JEDNOTKY (`podporna-priprava`)

Metadáta: `structure.md`, kapitola 8, `rozcvička-priprava`, `rozcvička-priprava-01` až `-05`, `mobilita-prevencia-01` až `-05`.

# KAPITOLA 9 – REGENERÁCIA A SLEDOVANIE PROGRESU (`progres-vyhodnotenie`)

Metadáta: `structure.md`, kapitola 9. Regenerácia `regeneracia-unava` a `regeneracia-unava-01` až `-05`. Progres `progres-vyhodnotenie-01` až `-07` a záverečné testovanie `zaverecne-testovanie-01` až `-06`.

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
| 2026-12-20 | Verzia 4.4. Diagnostika je kapitola 2, plán kapitola 3. Piliere sú kapitola 7, jednotka kapitola 8. |
| 2026-12-18 | Verzia 4.2. Kapitola 6 je štruktúra tréningovej jednotky. Kapitola 9 spája regeneráciu a progres. |
| 2026-12-16 | Verzia 4.0. Deväť hlavných kapitol; podporná príprava v kapitole 8; výživa len príloha D. |
| 2026-12-16 | Verzia 3.0. Postup zaraďovania sedí s 11 kapitolami a prílohami A–F. |
| 2026-12-15 | Verzia 2.0. Definície presunuté do `structure.md` (18 kapitol). Tento súbor je postup, nie druhá štruktúra. |
| 2026-12-15 | Verzia 1.0 opisovala 16 kapitol. Nahradená. |