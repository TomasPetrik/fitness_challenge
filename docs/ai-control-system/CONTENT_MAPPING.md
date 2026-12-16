# CONTENT MAPPING (fáza MASTER CONTROL)

**Nie je modul č. 9.** Povinná automatická fáza po analýze príkazu (MASTER) a **pred** [PLANNING & CLARIFICATION](PLANNING.md).

Zdroj definícií: [`docs/training-program/structure.md`](../training-program/structure.md) (účel, očakávaný obsah, hranice, pravidlá zaraďovania, súvisiace kapitoly, stav).  
[CONTENT_ARCHITECTURE.md](CONTENT_ARCHITECTURE.md) opisuje postup a na definície odkazuje. Neobsahuje druhú štruktúru.

## Kedy sa vykonáva

Pri každom príkaze na: nový obsah, rozšírenie kapitoly, nový tematický celok (v rámci existujúcej štruktúry), úpravu, premiestnenie, tréningový plán / rozpis v pláne, odborné vysvetlenie, praktický postup.

## Postup (10 krokov)

1. Analyzuj príkaz a extrahuj témy.
2. Hlavná téma.
3. Vedľajšie témy.
4. Nájdi podkapitolu v `structure.md` podľa významu: účel, hranice a pravidlá zaraďovania. Nestačí zhoda slova v názve.
5. Navrhni **hlavnú kapitolu** (`section id`).
6. Navrhni **podkapitolu** (`h3` s `id`) alebo **podpodkapitolu** (`####` v `structure.md`, v HTML `h3` s číslom `X.Y.Z`, vnorená pod `X.Y` v obsahu). Príklad: 3.2 Technika cvikov a 3.2.1–3.2.6.
7. Skontroluj súvisiace kapitoly (odkazy v architektúre).
8. Vyhľadaj duplicitu v `plan-profesional-2.html`. Súbor `plan-profesional.html` sa na mapovanie ani ako zdroj textu nepoužíva.
9. Rozhodni: **nový** | **rozšírenie** | **úprava** | **presun**.
10. Priprav návrh umiestnenia pre Planning a ďalšie kontroly.

## Výstup

| Stav | Význam |
| --- | --- |
| `MAPPING: SINGLE` | Jednoznačné miesto → ísť do Planning (bez otázky na kapitolu) |
| `MAPPING: MULTIPLE` | Viac možností → Planning konzultácia |
| `MAPPING: OUT_OF_SCOPE` | Nepasuje do štruktúry → potreba rozhodnutia / nová schválená podkapitola |
| `MAPPING: RELOCATE` | Obsah existuje na zlom mieste → postup presunu (nižšie) |

Výstup zapíš stručne do návrhu realizácie (Planning).

## Prepojenie s Planning

- Mapping **pred** finálnym plánom.
- Jednoznačné miesto → zaradiť do plánu bez dodatočnej otázky na kapitolu.
- Viac miest / mimo štruktúry → Planning musí konzultovať.
- Nová oficiálna kapitola alebo podkapitola → **iba** po tvojom výslovnom súhlase + update štruktúry + `CONTENT_ARCHITECTURE.md`.

Agent **nesmie** vytvoriť novú oficiálnu sekciu len preto, že nenašiel miesto.

## Automatické premiestnenie

Ak mapping odhalí obsah na nesprávnom mieste:

1. Pôvodné miesto.
2. Cieľ podľa architektúry.
3. Duplicita po presune?
4. Nadväznosť ostatného textu?
5. Významný presun alebo viac cieľov → konzultácia (Planning).

Po **potvrdení**:

- odstrániť starú kópiu (evidovať v changelogu ako `remove` alebo `relocate`),
- vložiť pôvodné znenie na správne miesto **bez** `ai-change`,
- `ai-change` dať len na novú vetu, ktorá pri presune vznikla (odkaz, poznámka), okrem reštrukturalizácie schválenej 16. 12. 2026, ktorá triedu nevkladá,
- **žiadne** dve rovnocenné kópie bez dôvodu.

## Nesúlad architektúry so štruktúrou

Pri inicializácii alebo po zmene štruktúry spusti `tools/ai-control/validate.sh`.  
Ak architektúra a štruktúra nesedia → **WARNING**, nepoužívaj mapu na automatický presun, kým sa nesynchronizuje.