# Audit riadiaceho systému programu PROFESIONÁL

**Dátum:** 2026-12-18  
**Fáza:** 1 z 5. Toto je zistenie, nie úprava systému.  
**Rozsah:** AI Control System, Cursor pravidlá, štruktúra programu, odvodený HTML index, validátory. Text `plan-profesional-2.html` sa v tejto fáze neprepisoval. Oficiálne PDF IFBB sa v tejto fáze znova nečítalo.

## Čo je teraz zdroj pravdy

Aktuálne rozloženie, ktoré sa zhoduje v hlavičke `docs/training-program/structure.md` (verzia **4.2**), v tabuľke hlavných kapitol, v `CONTENT_ARCHITECTURE.md` 4.2 a v `apps/marketing/plan-profesional-2.structure.md`:

| # | `id` | Názov |
| --- | --- | --- |
| 1 | `uvod-filozofia` | Úvod a filozofia tréningového programu |
| 2 | `system-preverovania-vykonnosti-sportovca` | Fitness Challenge – športová disciplína |
| 3 | `referencne-cviky` | Referenčné cviky a technika ich prevedenia |
| 4 | `zaklady-pripravy` | Základy športového tréningu a riadenie záťaže |
| 5 | `vstupna-diagnostika` | Vstupné testovanie a stanovenie tréningovej úrovne |
| 6 | `styri-piliere` | Štyri hlavné piliere |
| 7 | `podporna-priprava` | Štruktúra tréningovej jednotky |
| 8 | `personalizovany-plan` | Personalizovaný tréningový plán |
| 9 | `progres-vyhodnotenie` | Regenerácia a sledovanie progresu |
| A–F | `priloha-*` | Testy, IFBB, cviky, výživa, slovník, záznamy |

`validate.sh` našiel **150** jedinečných `id` v `structure.md` a všetky sú v HTML. Poradie 15 sekcií HTML stráži `structure_guard_test.sh`.

Koniec `structure.md` a `RESTRUCTURE_MAP_18_TO_9.md` opisujú ešte verziu **4.0** (podpora v kapitole 8, regenerácia ako kapitola 7). To je hlavný rozpor. Podrobnosti sú v `SYSTEM_CONFLICTS.md`.

## Aktívne dokumenty

| Dokument | Úloha dnes | Stav |
| --- | --- | --- |
| `AGENTS.md` | Vstup agenta | Aktívny. Odkaz na `go test` v `tools/ai-control/` je nepresný. |
| `docs/training-program/structure.md` | Jediný zdroj kapitol, `id` a metadát | Aktívny, verzia 4.2. Vnútorný rozpor so záverečnou tabuľkou 4.0. |
| `CONTENT_ARCHITECTURE.md` | Postup zaraďovania | Aktívny, verzia 4.2, sedí s tabuľkou kapitol. |
| `CONTENT_MAPPING.md` | Výstup SINGLE / MULTIPLE / OUT_OF_SCOPE / RELOCATE | Aktívny. |
| `CONTENT_RULES.md` | Zápis, `ai-change`, rozsah súborov | Aktívny. |
| `WORKFLOW.md` | Poradie fáz | Aktívny, veta o verzii 4.0 a podpore v kapitole 8 je zastaraná. |
| `WORKFLOW_RULES.md` | Smerovník na WORKFLOW | Aktívny, takmer prázdny. |
| `PLANNING.md` | Konzultácia pred zápisom | Aktívny, sedí s 9 kapitolami. |
| `MODULE_REGISTRY.md` | 8 modulov | Aktívny. STYLE, QUALITY, APPROVAL sú DISABLED. |
| `SOURCE_INDEX.md` | Register zdrojov | Aktívny, formát je tenší, než audit žiada. Záznam o 24 minútach je zastaraný voči HTML. |
| `TERMINOLOGY.md` | Odkazy na pojmy | Aktívny, nie je slovník pojmov. |
| `STYLE_GUIDE.md` | Rezerva pre vypnutý STYLE | Aktívny ako rezervný súbor. |
| `GRAPHIFY.md` | Mapa kódu pri obsahu | Aktívny. `graphify-out/graph.json` existuje. |
| `USAGE.md` | Návod pre nové okno | Aktívny, príklad `piliere` je starý názov. |
| `apps/marketing/plan-profesional-2.structure.md` | Odvodený index sekcií | Aktívny, verzia 4.2. |
| `apps/marketing/plan-profesional-2.html` | Text pre čitateľa | Aktívny. |
| `TRAINING_PLAN_BUILDER.md` + `BUILDER_*.md` | Adaptívna tvorba plánu | Aktívny. Stále píše „kapitoly 1–11“. |
| `.cursor/rules/ai-control-system.mdc` | Bootstrap obsahu, `alwaysApply` | Aktívny. Text obmedzuje kroky na obsah plánu. |
| `.cursor/rules/training-plan-builder.mdc` | Builder, nie `alwaysApply` | Aktívny. Odkaz na kapitolu 11. |
| `.cursor/rules/product-domain.mdc` | Doména fitness.petrixon.com | Aktívny, mimo metodiky plánu. |
| `.cursor/rules/deploy-backend.mdc` | Deploy API | Aktívny, mimo metodiky plánu. |
| `.cursor/rules/design-reference.mdc` | UI podľa Stitch | Aktívny. Názov „Speed Fit“ je názov obrazovky. |
| `.cursor/rules/graphify.mdc` | Prieskum kódu | Aktívny. |
| `docs/02-discipliny.md` | Produktový opis disciplíny | 22 minút je tu explicitne. Nie je kapitola plánu. |
| `docs/03-treningovy-system.md` | Metodika modulov v aplikácii | Nie je kapitola plánu. |

## Podporné dokumenty

| Dokument | Úloha |
| --- | --- |
| `CONTENT_CHANGELOG.md` | História zápisov. Záznamy o 11 a 18 kapitolách sú história, nie pokyn. |
| `STRUCTURE.md` | Krátky odkaz na `structure.md`. Hierarchiu neopakuje celú. |
| `STRUCTURE_ALIGNMENT.md` | Jedna stavová veta. Stále hovorí verzia 4.0 z 16. 12. |
| `README.md` v AI Control | Rozcestník. Legacy súbory v tabuľke nespomína. |
| `tools/ai-control/validate.sh` | Súbory, 9 kapitol, 150 `id` v HTML, stavy modulov, nadpisy KAPITOLA 1–9. |
| `tools/ai-control/structure_guard_test.sh` | Poradie `section id` v HTML. |
| `tools/ai-control/run_tests.sh` | Validácia, guard, `go test` v `apps/backend/internal/catalog/`. |
| `apps/backend/internal/catalog/planview_ai_change_test.go` | Zelené zvýraznenie v čítači. |
| `docs/graphify.md` | Ako sa mapa kódu používa. |

## Historické dokumenty

| Dokument | Čo opisuje | Označenie |
| --- | --- | --- |
| `CONTENT_ARCHITECTURE_CHAPTERS_1-13.md` | Návrh v1.0, kapitoly 1–13 | Archív v úvode. Odkaz na verziu 4.0, nie 4.2. |
| `CONTENT_ARCHITECTURE_CH13-16.md` | Starý personalizovaný plán ako kapitola 13 | Archív. Vnútri je hierarchia, ktorá už neplatí. |
| `CONTENT_ARCHITECTURE_PLAN_PROFESIONAL_V2_LEGACY.md` | 12-sekciová mapa exportu | Archív. Prvá tabuľka stále dáva `plan-profesional-2.structure.md` nad seba ako zdroj pravdy. |
| `RESTRUCTURE_MAP_18_TO_9.md` | Presun 18 → 9 vo verzii 4.0 | Bez slova LEGACY v titulku. Ciele kapitol 4, 5, 7 a 12 nesedia s 4.2. |
| `docs/training-program/backups/2026-12-16-pred-deviatkapitolovou/` | Verzia 3.0, 11 kapitol | Záloha. |
| `docs/training-program/backups/2026-12-16-pred-restrukturalizaciou/` | Verzia 2.0, 18 kapitol | Záloha. |
| `tools/ai-control/migrate_structure_v4.py` | Jednorazová migrácia | Nie je bežiaci validátor. |
| `apps/marketing/plan-profesional.html` | Starší plán | Pravidlá ho zakazujú ako zdroj textu v2. |

## Chýbajúce dokumenty

| Súbor | Zistenie |
| --- | --- |
| `METHODOLOGY_DECISIONS.md` | Nie je. Rozhodnutia (22 minút, delenie EMOM, 80 % 1RM, päťminútový overovací EMOM) sú roztrúsené v `SOURCE_INDEX.md`, `structure.md` a `docs/02`–`docs/03`. |
| `EVIDENCE_REGISTER.md` | Nie je. Samostatný register zatiaľ nie je potrebný. `SOURCE_INDEX.md` stačí rozšíriť. |
| Agent Skills `scientific-verification`, `methodology-audit`, `training-methodology`, `chapter-editor` | V repozitári nie sú. |
| Trvalý zápis schválenej koncepcie (pokročilý športovec, štyri piliere ≠ moduly, kategórie dôkazov A–F) | V riadiacich súboroch nie je na jednom mieste. Žije v zadaní tejto úlohy. |

## Nefunkčné a zavádzajúce odkazy

- `USAGE.md` príklad „sekcia `piliere`“ — také `id` kapitoly nie je. Moduly majú kotvy `sila`, `emom`, `kardio`, `speedfit`.
- `STYLE_GUIDE.md` odkazuje na sekciu „Pravidlá overenia pred vložením obsahu“ v odvodenom indexe. Tá sekcia v `plan-profesional-2.structure.md` nie je.
- `AGENTS.md` uvádza `go test` v `tools/ai-control/`. Go testy sú v `apps/backend/internal/catalog/`. `run_tests.sh` ich volá správne.
- Metadáta v `structure.md` majú **9** odkazov „Súvisiace: … 11“. Kapitola 11 v štruktúre 4.2 nie je. Grafy objemu a `pulseDrop` sú v účele kapitoly 9.
- Účely desiatich podkapitol číslovaných v kapitole 8 hovoria „v rámci kapitoly 9“.
- Účel `priloha-cviky-01` hovorí „kapitoly B“. Účel `priloha-slovnik-01` hovorí „kapitoly D“. Účely F.1 a F.2 hovoria „kapitoly E“.
- `CONTENT_ARCHITECTURE.md` pravidlo 8: priebežný test v príprave je 2.4. Podkapitola 2.4 je súťažný systém a časové limity.
- Nadpis 2.5 je „Súťažné pravidlá a formát disciplín“. Účel toho istého `id` hovorí „Tréningový a súťažný režim“.

## Duplicity pravidiel

Rovnaká hierarchia dokumentov je v `CONTENT_ARCHITECTURE.md`, `CONTENT_RULES.md`, `STRUCTURE.md`, `GRAPHIFY.md` a `STRUCTURE_ALIGNMENT.md`. Pri 4.2 sa rozchádzajú len tam, kde niektorý súbor ostal na 4.0.

`WORKFLOW_RULES.md` nepridáva pravidlo, len odkazuje na `WORKFLOW.md`.

`ai-control-system.mdc` opakuje bootstrap z `AGENTS.md`. To je úmyselné (pravidlo sa načíta vždy). Text hovorí, že pri čistom Go/Flutter/API tieto kroky kódu nebránia.

## Číslovanie a kotvy v `structure.md`

- 150 `id`, žiadne duplicity, všetky v HTML.
- Kapitola 7 používa `#####` a `######` (12 nadpisov). Ostatné podkapitoly sú `###` / `####`. Workflow očakáva `###` a `####`.
- Bez čísla: `Intenzita, objem, frekvencia a oddych` (`zaklady-pripravy-08`, pravidlo hovorí, že samostatný nadpis v pláne nie je), `Regenerácia a riadenie únavy` (`regeneracia-unava`), `Výživa a podpora športového výkonu` (`sportova-vyziva`).
- Poradie v 8.9: `8.9.2.1` je pred `8.9.2`, `8.9.2.2` je až za `8.9.3`.
- Poradie v 9.11: `9.11.4` je pred `9.11.2`.
- Príloha D má dve položky `D.1` (`sportova-vyziva-01` a `priloha-vyziva-01`).
- 128 účelov je šablóna „Rozvinúť túto časť…“. 121 očakávaných obsahov je šablóna „obsah, ktorý pri reštrukturalizácii ostal pri tomto id“. Mapovanie podľa významu je pri týchto blokoch slabé.
- Prázdne staré kotvy sú vymenované v úvode `structure.md` a v HTML ostávajú. To sedí s pravidlom nemazať kotvy.

## 22 minút a zdroje

- `docs/02-discipliny.md`, účel kapitoly 2 v `structure.md`, HTML a `SOURCE_INDEX.md` počítajú **22 minút** (6 × 2 práce + 5 × 2 prestávok).
- Rozhodnutie 18. 12. 2026: v programe je všade 22 minút. Register už neopisuje druhé počítanie.
- Záznamy v `CONTENT_CHANGELOG.md` o staršej vete ostávajú ako história úpravy.

Register zdrojov poctivo poznamenáva, že niektoré strany ACSM a PubMed sa pri zápise nečítali celé. Stavy VERIFIED / PARTIALLY VERIFIED / INDIRECT EVIDENCE / UNVERIFIED / PRACTICAL METHODOLOGY / NEEDS SOURCE v registri nie sú.

## Piliere a moduly

Kapitola 6 má piliere 6.1–6.4, prepojenie 6.5 a moduly aplikácie 6.6 (SILA, EMOM, SpeedFIT, Cardio). Architektúra EMOM radí do 6.2 aj 6.6 a Cardio do 6.4 aj 6.6. Výslovná veta „modul nie je pilier“ v pravidlách nie je.

Terminológia sa rozchádza v tvare: `SpeedFIT` v štruktúre, `Speed Fit` v `docs/02`, v `TERMINOLOGY.md` a v dizajnovom pravidle (názov obrazovky).

## Validácia v tejto fáze

| Kontrola | Výsledok |
| --- | --- |
| `tools/ai-control/validate.sh` | PASS. Graf `graphify-out/graph.json` je prítomný. |
| `tools/ai-control/structure_guard_test.sh` | PASS |
| `go test ./internal/catalog/ -run 'AIChange\|BuildPlanViewProfessional'` | PASS |
| Zhoda verzie 4.2 vo všetkých riadiacich vetách | Neoverená skriptom. Ručne FAIL (pozri rozpory). |
| Čítanie oficiálneho PDF IFBB | Nevykonané |
| Prepis HTML plánu | Nevykonaný |

Validátor neskúša verziu 4.2, odkazy na kapitolu 11, úroveň nadpisov ani súlad `SOURCE_INDEX` s HTML. PASS preto neznamená, že riadiace texty sú zosúladené.

## Čo sa v tejto fáze nemenilo

Štruktúra, HTML, dávky, výpočty, Cursor pravidlá, skills a legacy súbory ostali. Nové sú len tento audit, `SYSTEM_CONFLICTS.md` a `SYSTEM_CONSOLIDATION_PLAN.md`.
