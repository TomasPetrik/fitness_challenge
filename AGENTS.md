# Agent — Fitness Challenge repozitár

Tento súbor je **vstupný bod** pre každého nového Cursor Agenta. Nepredpokladaj pamäť z predchádzajúcich chatov.

## 1. Typ úlohy

| Úloha | Čo načítať |
| --- | --- |
| **Tvorba / úprava obsahu tréningového programu** (plán, kapitoly, odborný text) | [docs/ai-control-system/README.md](docs/ai-control-system/README.md) → povinná inicializácia nižšie |
| **Adaptívna tvorba personalizovaného plánu** (diagnostika, rozhovor, generovanie) | [docs/training-program/TRAINING_PLAN_BUILDER.md](docs/training-program/TRAINING_PLAN_BUILDER.md) + pravidlo `.cursor/rules/training-plan-builder.mdc` |
| Kód appky, API, infra | [.cursor/rules/](.cursor/rules/) + [docs/graphify.md](docs/graphify.md) |
| UI „podľa dizajnu“ | [.cursor/rules/design-reference.mdc](.cursor/rules/design-reference.mdc) |

## 2. Povinná inicializácia (obsah programu)

Pred **prvou** zmenou obsahu tréningového programu vykonaj:

1. Prečítaj [MODULE_REGISTRY.md](docs/ai-control-system/MODULE_REGISTRY.md) — stavy modulov.
2. Oficiálna štruktúra programu: `docs/training-program/structure.md` (+ [STRUCTURE.md](docs/ai-control-system/STRUCTURE.md)). Odvodený HTML index: `apps/marketing/plan-profesional-2.structure.md`.
3. Obsahová mapa: [CONTENT_ARCHITECTURE.md](docs/ai-control-system/CONTENT_ARCHITECTURE.md). Rámec programu: [PROGRAM_CONCEPT.md](docs/ai-control-system/PROGRAM_CONCEPT.md). Pojmy: [TERMINOLOGY.md](docs/ai-control-system/TERMINOLOGY.md).
4. Prečítaj [WORKFLOW_RULES.md](docs/ai-control-system/WORKFLOW_RULES.md) → [WORKFLOW.md](docs/ai-control-system/WORKFLOW.md), [CONTENT_MAPPING.md](docs/ai-control-system/CONTENT_MAPPING.md), [PLANNING.md](docs/ai-control-system/PLANNING.md).
5. Prečítaj [CONTENT_RULES.md](docs/ai-control-system/CONTENT_RULES.md) — zelené označenie a rozsah súborov.
6. Spusti validátor: `tools/ai-control/validate.sh` (musí skončiť úspešne; overí zhodu architektúry so štruktúrou).
7. Ak existuje `graphify-out/graph.json`, pre prieskum kódu plánu použi graphify podľa [.cursor/rules/graphify.mdc](.cursor/rules/graphify.mdc).

V odpovedi používateľovi po inicializácii uveď skratku: cesta k štruktúre, aktívne moduly, výsledok `validate.sh`.

## 3. Graphify (nie Graphiti)

Projekt používa lokálny **Graphify** (mapa kódu). V zadaní sa občas spomína „Graphiti“ — myslí sa tým táto integrácia. Podrobnosti: [GRAPHIFY.md](docs/ai-control-system/GRAPHIFY.md).

Platí pre každého agenta a model (Claude, Grok, Composer):

- `graphify` spúšťaj z koreňa repozitára. Graf je len jeden, v `graphify-out/`. Nevytváraj ďalšie v podpriečinkoch.
- **Go:** fungujú všetky príkazy.
- **Dart:** spoľahlivé sú `def`, `outline`, `explain` a `callers` (doplní ich `ripgrep`). `importers`, `callees`, `chain` a `tests` väzby medzi súbormi nepoznajú. Prázdny výsledok neznamená, že väzba neexistuje, over ju cez `rg`.

## 4. Overiteľnosť

| Kontrola | Mechanizmus |
| --- | --- |
| Pravidlá načítané | Cursor `alwaysApply` + tento `AGENTS.md` |
| Štruktúra programu | `docs/training-program/structure.md` (9 hlavných kapitol a prílohy A–F). `plan-profesional-2.structure.md` je odvodený HTML index |
| Moduly | `docs/ai-control-system/MODULE_REGISTRY.md` |
| Technická konzistencia | `tools/ai-control/validate.sh`. Go testy čítača sú v `apps/backend/internal/catalog/` a spúšťa ich `tools/ai-control/run_tests.sh`. |

## 5. Čo sa nesmie (obsah programu)

Bez **výslovného pokynu** používateľa:

- meniť hlavné sekcie / kapitoly v centrálnom dokumente štruktúry,
- brať iný HTML súbor ako text plánu. Jediný plán je `apps/marketing/plan-profesional-2.html`,
- spúšťať deaktivované moduly (STYLE, QUALITY, APPROVAL),
- vymýšľať vedecké zdroje alebo citácie.

Plný zoznam: [CONTENT_RULES.md](docs/ai-control-system/CONTENT_RULES.md).

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

Rules:
- When graphify-out/graph.json exists, use the graph before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. For a precise structural lookup, run a terse `file:line` command — `graphify def NAME`, `graphify callers NAME` / `graphify callees NAME` (add `--depth 3` for callers of callers), `graphify chain FROM TO`, `graphify importers FILE`, `graphify tests NAME`, or `graphify outline FILE`; `callers` already cross-checks with rg, so do not grep again to confirm. Use `graphify query "<question>"` for a broad question about how a feature spans files. Read raw files only for the lines these commands point to. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- Dirty graphify-out/ files are expected after hooks or incremental updates; dirty graph files are not a reason to skip graphify. Only skip graphify if the task is about stale or incorrect graph output, or the user explicitly says not to use it.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
