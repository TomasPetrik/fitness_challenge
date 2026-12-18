# Graphify v AI Control System

V zadaní sa používa názov **Graphiti**. V tomto repozitári je implementovaný **Graphify** — lokálna mapa kódu (Dart/Go). Viz [docs/graphify.md](../graphify.md).

## Hierarchia

1. `docs/training-program/structure.md` — oficiálna štruktúra programu (9 hlavných kapitol, prílohy A–F a metadáta).
2. `CONTENT_ARCHITECTURE.md` — postup zaraďovania, nie druhá štruktúra.
3. Projektové pravidlá a tento Control System — workflow.
4. **Graphify** — vzťahy v kóde (segmentácia HTML, `BuildPlanView`, Flutter reader).
7. Aktuálny text v HTML / JSON — obsah.
5. SOURCE CONTROL — overenie tvrdení.

Starší kontext v grafe **nesmie** prepisovať aktuálny obsah dokumentu. Pri rozpore upozorni a uprednostni dokument.

## Kedy použiť pri obsahu plánu

| Úloha | Graphify |
| --- | --- |
| Kam sa HTML segmentuje | `graphify outline apps/backend/internal/catalog/planview.go` |
| Ako app renderuje bloky | `graphify outline packages/flutter/fch_plan_reader/lib/src/training_plan_reader.dart` |
| Široký dotaz | `graphify query "PlanView training plan HTML"` |

## Nedostupnosť

Ak chýba `graphify-out/graph.json`:

- Oznam **WARNING** (obmedzená technická kontextová vrstva).
- Pokračuj v obsahových úlohách, ktoré nevyžadujú mapu kódu.
- Nepredstieraj výsledky graphify dotazov.

Obnova: `graphify update .` v koreni repa.