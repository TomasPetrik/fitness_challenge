# Register kontrolných modulov

Presne **osem** modulov. Stavy mení len používateľ výslovným pokynom (nie agent sám).

| # | Modul | Stav | Poznámka |
| ---: | --- | --- | --- |
| 1 | MASTER CONTROL | **ACTIVE** | Orchestrácia každého príkazu; obsahuje [PLANNING & CLARIFICATION](PLANNING.md) pred ostatnými modulmi |
| 2 | STRUCTURE CONTROL | **ACTIVE** | `docs/training-program/structure.md` (9 hlavných kapitol a prílohy A–F). HTML index je odvodený. |
| 3 | STYLE CONTROL | **DISABLED** | Konfigurácia: [STYLE_GUIDE.md](STYLE_GUIDE.md) |
| 4 | CONTEXT CONTROL | **ACTIVE** | Nadväznosť, duplicity, rozpory |
| 5 | SOURCE CONTROL | **ACTIVE** | Odborné tvrdenia, [SOURCE_INDEX.md](SOURCE_INDEX.md) |
| 6 | QUALITY CONTROL | **DISABLED** | Komplexné hodnotenie po dokončení obsahu |
| 7 | CHANGE CONTROL | **ACTIVE** | Zelené označenie + [CONTENT_CHANGELOG.md](CONTENT_CHANGELOG.md) |
| 8 | APPROVAL CONTROL | **DISABLED** | Bez povinného schvaľovania pred zápisom |

## Výsledky kontrol

| Status | Význam |
| --- | --- |
| PASS | Môžeš pokračovať |
| WARNING | Pokračuj, ale musíš upozorniť používateľa |
| FAIL | Nezapracuj problematickú časť; upozorni |

Agent **nesmie** označiť PASS bez vykonanej kontroly.

## Implementácia v projekte

Moduly nie sú samostatní agenti. Sú to **pomenované procesy** popísané v [WORKFLOW.md](WORKFLOW.md), vynucované pravidlami v `.cursor/rules/ai-control-system.mdc` a overené skriptmi v `tools/ai-control/`.