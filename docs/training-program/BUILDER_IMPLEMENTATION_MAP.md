# TRAINING PLAN BUILDER — mapa existujúceho projektu

Výstup fázy analýzy pred programovaním (§14 zadania).

## Dokumenty a pravidlá

| Súbor | Úloha |
| --- | --- |
| `docs/training-program/structure.md` | SSOT 9 hlavných kapitol a príloh A–F, metadáta podkapitol |
| `docs/ai-control-system/CONTENT_ARCHITECTURE.md` | Postup zaraďovania, odkazuje na SSOT |
| `docs/ai-control-system/*` | Workflow, mapping, planning, changelog |
| `apps/marketing/plan-scheduler.md` | Kalendár (G) — spec |
| `apps/marketing/plan-profesional-2.structure.md` | Odvodený HTML index, nie zdroj pravdy |

## Tréningové moduly (F)

| Modul | Kód | Persistencia |
| --- | --- | --- |
| Sila | `apps/mobile/.../strength_plan.dart` | `TrainingPlans` JSON sync |
| EMOM | `emom_plan.dart` | rovnako |
| Cardio / intervaly | `cardio_plan.dart`, `interval_plan.dart` | gold/silver/bronze v `intervals` map |
| Speed Fit | `TrainingKind.speedFit` | session restore v `training_session_page.dart` |

Sync: `training_plan_sync.dart`, API `PUT /api/v1/training-plans`.

## Onboarding / profil (A, B oblasť A)

| Vrstva | Detail |
| --- | --- |
| App | onboarding UI → `entry_flow.dart`, l10n |
| Server | `user_onboarding` (age, sex, standards[], weight, resting BPM) — `devicestate.Profile` |
| Admin | `onboarding.go` — zobrazenie, zóny tepu |

**Medzera:** Builder potrebuje bohatší profil (cieľ, história, obmedzenia) — zatiaľ **iba v builder session JSON**, nie v DB.

## Obsah plánu (E)

Rozhodnutie: [BUILDER_PRODUCT_DECISIONS.md](BUILDER_PRODUCT_DECISIONS.md).

| Kanál | Mechanizmus |
| --- | --- |
| Finálny text | **`plan-profesional-2.html`** — jediný výstup; `ai-change`, CONTENT_CHANGELOG |
| Štruktúra sekcií | `structure.md`; HTML index je odvodený |
| Logické kapitoly | `structure.md` → mapping pred zápisom |
| Native čítanie | `catalog.BuildPlanView` (Go) — segmenty z toho istého HTML |

## Progres v appke (kap. 11, engine H)

| Súbor | Čo |
| --- | --- |
| `features/progression/domain/training_progress.dart` | `strengthVolume`, `emomVolume`, `pulseDrop`, `averageHeart`, … |
| `features/progression/presentation/pages/progression_page.dart` | Grafy a porovnanie session |

Plán v HTML popisuje **interpretáciu**; meranie je v appke.

## Kalendár (G)

**Neimplementované** podľa `plan-scheduler.md`. Žiadny `calendar` package v mobile z grep — engine G je zatiaľ **proces + session `calendar_draft`**.

## Graphify

`docs/graphify.md`, `graphify-out/graph.json` — mapa Flutter ↔ Go. Builder ho používa pri otázkach na integráciu, nie na obsahové kapitoly.

## Návrh nových komponentov (fáza 2+)

| Komponent | Účel |
| --- | --- |
| `training_plan_builder_sessions` (DB) alebo rozšírenie `user_onboarding` | perzistencia B–D |
| `program_instances` | jedna bežiaca inštancia plánu na účte |
| `scheduled_workouts` | G — kalendár |
| API handler Builder | nie paralelný katalóg plánov |

## Mapovanie výstupov E → kapitoly

| # výstup E | `structure.md` |
| --- | --- |
| Profil | `vstupna-diagnostika` 4.1, `uvod-filozofia` |
| Ciele | `uvod-filozofia`, kapitola 8 (`personalizovany-plan`) |
| Diagnostika | kapitola 4, protokoly príloha A |
| Referencie | kapitola 3, `system-preverovania-vykonnosti-sportovca` |
| Výkonnostné požiadavky | 5, kapitola 5 |
| Dĺžka / fázy | `periodizacia-02` v 8.6.1 |
| Periodizácia | kapitola 8 |
| Tréningové jednotky | kapitola 6 a 8.4 |
| Moduly | 5.6.1, 5.2.4, 5.6.3, 5.4 |
| Intenzita/objem/frekvencia | 4.3, 5.1, 8.3, 8.6 |
| Regenerácia | kapitola 9 |
| Testy | 7.2, kapitola 9; časový formát súťaže je 2.4 |
| Kalendár | 8.4 a 8.8 |
| Progres | kapitola 9 |
| Záverečné testy | kapitola 9 |

## Otvorené (Plan Mode)

1. **Kalendár** — jedna tabuľka vs. rozšírenie sync modelu (engine G; spec `plan-scheduler.md`).

Vyriešené: finálny text → `plan-profesional-2.html`; progres → appka; Builder → Cursor + kontroly + adhoc doplnenia ([BUILDER_PRODUCT_DECISIONS.md](BUILDER_PRODUCT_DECISIONS.md)).