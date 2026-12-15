# TRAINING PLAN BUILDER — produktové rozhodnutia

Záznam rozhodnutí používateľa (2026-12-15). Má prednosť pred staršími „Plan Mode“ otázkami v [BUILDER_IMPLEMENTATION_MAP.md](BUILDER_IMPLEMENTATION_MAP.md).

## 1. Kde žije finálny text plánu

| Vrstva | Súbor | Úloha |
| --- | --- | --- |
| **Jediný výstupný dokument pre čitateľa** | [`apps/marketing/plan-profesional-2.html`](../../apps/marketing/plan-profesional-2.html) | Všetok vygenerovaný / doplnený obsah personalizovaného plánu |
| Fyzické umiestnenie v HTML | [`apps/marketing/plan-profesional-2.structure.md`](../../apps/marketing/plan-profesional-2.structure.md) | `id` sekcií, poradie — STRUCTURE CONTROL pri zápise |
| Logická architektúra (16 kapitol) | [`structure.md`](structure.md) + [`CONTENT_ARCHITECTURE.md`](../ai-control-system/CONTENT_ARCHITECTURE.md) | CONTENT MAPPING — kam téma patrí konceptuálne |

**Pravidlo:** Engine **E** vždy zapisuje do `plan-profesional-2.html` (trieda `ai-change` + changelog). Nepísať paralelné „programové“ MD súbory pre finálny plán.

**Zákaz zdroja:** `apps/marketing/plan-profesional.html` sa nepoužíva. Obsah v2 vzniká od nuly (prázdny HTML + sekcie v `plan-profesional-2.structure.md` + fakty zo session).

Mapovanie 16 kapitol → sekcie v2: [`CONTENT_ARCHITECTURE_PLAN_PROFESIONAL_V2_LEGACY.md`](../ai-control-system/CONTENT_ARCHITECTURE_PLAN_PROFESIONAL_V2_LEGACY.md) a CONTENT MAPPING krok.

## 2. Priebežný výkon — aplikácia (kap. 14)

Sledovanie výkonu **nie je súčasťou Builder HTML** — už je v mobilnej appke:

| Metrika | Kód | UI |
| --- | --- | --- |
| Objem sily (kg × opakovania) | `ProgressMeasure.strengthVolume` | Progres / grafy |
| Objem EMOM | `ProgressMeasure.emomVolume` | rovnako |
| Priemerný tep session | `ProgressMeasure.averageHeart` | rovnako |
| Pokles pulzu medzi sériami / effortmi | `ProgressMeasure.pulseDrop`, `sessionHeart`, `intervalHeart` | rovnako |

Zdroj dát: [`apps/mobile/lib/features/progression/domain/training_progress.dart`](../../apps/mobile/lib/features/progression/domain/training_progress.dart), UI [`progression_page.dart`](../../apps/mobile/lib/features/progression/presentation/pages/progression_page.dart).

**Kap. 14 v pláne** = metodika: ako čítať grafy, čo znamená trend objemu a poklesu pulzu, kedy reagovať úpravou plánu (odkaz na engine **H**). Builder **nevymýšľa** nový systém merania.

## 3. Režim tvorby cez Cursor

**Rozsah:** fáza **1** — výhradne Cursor agent; **nie** samostatná Builder app ani povinné API relácie v DB (session JSON v repozitári stačí).

### Povinný priebeh pri príkaze na plán

1. Načítaj AI Control + [TRAINING_PLAN_BUILDER.md](TRAINING_PLAN_BUILDER.md).
2. **MASTER** → **CONTENT MAPPING** → **PLANNING** (pri nejasnostiach otázka na teba).
3. Enginy **A → D**: analýza, adaptívne otázky (**B**), spracovanie odpovedí (**C**), readiness (**D**).
4. Pri každom zápise textu do HTML: **STRUCTURE → CONTEXT → SOURCE → zápis → CHANGE** (ako [WORKFLOW.md](../ai-control-system/WORKFLOW.md)).
5. Kontrolné stavy **PASS / WARNING / FAIL** v odpovedi; pri **FAIL** danú časť nezapísať.

Otázky kladie agent; odpovedáš ty (AskQuestion alebo voľný text).

### Voľné doplnenia mimo otázok

Kedykoľvek môžeš napísať vlastný pokyn (napr. „dopln do regenerácie masážu“, „uprav týždeň 3“):

- Agent to spracuje ako **adhoc_directive** v builder session (mimo fronty otázok).
- Stále platí **celý workflow** pred zápisom do HTML.
- Ak doplnenie mení skôr zadané fakty, spustí sa kontrola **H** (ovplyvnené časti plánu) a prípadná oprava alebo upozornenie.

Po adhoc pokyne agent stručne potvrdí zámčer a buď pokračuje v otázkach, alebo rovno mapuje a plánuje zápis.