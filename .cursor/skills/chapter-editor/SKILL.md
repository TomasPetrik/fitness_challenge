---
name: chapter-editor
description: Redakcia jednej podkapitoly plánu PROFESIONÁL. Použi, keď používateľ žiada upraviť text jednej kapitoly alebo podkapitoly v plan-profesional-2.html.
disable-model-invocation: true
---

# Redakcia kapitoly

Jedna podkapitola. Hromadný štýl celého plánu nerob. STYLE CONTROL je vypnutý.

## Postup

1. `structure.md`: `id`, účel, hranice. Číslo kapitoly meň len v tejto podkapitole, ak nesedí s nadpisom.
2. `TERMINOLOGY.md` pre pojmy v odseku.
3. Workflow z `WORKFLOW.md`: mapping, planning, structure, context, source, zápis, change.
4. Novú vetu označ `ai-change` podľa `CONTENT_RULES.md`. Pred touto úpravou zlož staré `ai-change` v HTML.
5. Záznam do `CONTENT_CHANGELOG.md`. `validate.sh`.

## Výstup

`id`, čo pribudlo, stav modulov, či pribudol zdroj.
