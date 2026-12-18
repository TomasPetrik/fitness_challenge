---
name: scientific-verification
description: Overí odborné tvrdenie programu PROFESIONÁL voči SOURCE_INDEX a zdroju. Použi, keď používateľ žiada overiť tvrdenie, citáciu, štúdiu alebo stav VERIFIED.
disable-model-invocation: true
---

# Overenie tvrdenia

Rámec je `docs/ai-control-system/PROGRAM_CONCEPT.md`. Register je `SOURCE_INDEX.md`. Workflow je `WORKFLOW.md`, fáza SOURCE.

## Vstup

Veta z plánu alebo nové tvrdenie a kapitola (`id`).

## Postup

1. Nájdi položku v registri. Keď chýba, stav je NEEDS SOURCE.
2. Prečítaj uvedené miesto zdroja. Abstrakt nie je celá štúdia.
3. Priraď stav: VERIFIED, PARTIALLY VERIFIED, INDIRECT EVIDENCE, UNVERIFIED, PRACTICAL METHODOLOGY alebo NEEDS SOURCE.
4. Pri prenose z iného športu doplň päť bodov z `PROGRAM_CONCEPT.md`.
5. Zapíš alebo uprav položku registra len skutočným odkazom.

## Výstup

ID položky, stav, čo zdroj podporuje, čo nepodporuje, či sa veta v pláne môže takto nechať. Kapitolu nepíš.
