# PLANNING & CLARIFICATION MODE

**Nie je deviaty modul.** Je to povinná fáza **MASTER CONTROL**, ktorá beží **po** [CONTENT MAPPING](CONTENT_MAPPING.md) a **pred** STRUCTURE / CONTEXT / SOURCE a pred akýmkoľvek zapracovaním.

## Účel

Posúdiť, či je zadanie jednoznačné a či realizácia nie je v rozpore s:

- centrálnou štruktúrou (`docs/training-program/structure.md`, 9 hlavných kapitol a prílohy A–F),
- existujúcim obsahom (HTML, referencia, relevantné `docs/`),
- predchádzajúcimi rozhodnutiami (`CONTENT_CHANGELOG.md`, štruktúra changelog),
- odbornými informáciami a [SOURCE_INDEX.md](SOURCE_INDEX.md),
- pravidlami Control System,
- technickou architektúrou (segmentácia, app, API — graphify podľa potreby),
- súvisiacimi kapitolami a tréningovými modulmi v produkte.

Ak je nejasnosť, konflikt, významný dopad alebo viac rozumných riešení → **najskôr konzultuj** používateľa.

## Kedy sa musí agent opýtať

Povinne, keď:

1. Nie je jednoznačné, do ktorej kapitoly patrí obsah.
2. Existujú dve alebo viac vhodných možností.
3. Požiadavka je v rozpore so štruktúrou.
4. Požiadavka je v rozpore s existujúcim obsahom.
5. Zmena môže ovplyvniť viacero ďalších kapitol.
6. Nie je jasný rozsah úpravy.
7. Existuje odborný rozpor alebo neistota.
8. Požiadavka môže vyžadovať zmenu funkcionality aplikácie / API.
9. Riziko odstránenia alebo prepísania dôležitého obsahu.
10. Rozhodnutie môže zásadne ovplyvniť budúcu koncepciu programu.

## Spôsob konzultácie

Nestačí len „existuje problém“. Agent musí:

1. Stručne vysvetliť, čo zistil.
2. Pomenovať konkrétny konflikt alebo nejasnosť.
3. Uviesť možné dôsledky variantov.
4. Navrhnúť odporúčané riešenie.
5. Predložiť zrozumiteľné možnosti (ideálne cez `AskQuestion`, max. logické skupiny otázok).
6. **Počkať na rozhodnutie** pred zapracovaním — ak išlo o významný konflikt.

Nepýtaj sa na to, čo je jednoznačne v projekte alebo sa dá spoľahlivo zistiť bez guesswork.

## Plán realizácie

Pri väčšej alebo komplexnej požiadavke pred realizáciou stručný plán:

| Položka | Obsah |
| --- | --- |
| Cieľ | Čo má vzniknúť |
| Kapitoly | `id` / názvy |
| Rozsah | Čo áno / nie |
| Postup | Kroky po schválení |
| Dopady | Ďalšie sekcie, app, docs |
| Moduly | Ktoré kontroly budú potrebné |
| Riziká | Stručne |

Pri jednoduchej jednoznačnej požiadavke postačí 2–4 vety, nie formalita.

## Potvrdenie

- **Významný konflikt / potreba rozhodnutia** → žiadne zapracovanie do súborov, kým používateľ neodpovie.
- Po rozhodnutí aktualizuj plán a pokračuj workflowom (STRUCTURE → …).
- Toto **nie je** APPROVAL CONTROL (ten zostáva DISABLED).
- **Jednoznačná, bezpečná požiadavka** v súlade s pravidlami → pokračuj bez dodatočného potvrdenia.

## Zákaz svojvoľného rozhodovania

Pri zásadných konfliktoch agent **nesmie** vybrať variant len aby „dokončil úlohu“. Nesmie obchádzať štruktúru, obsahové rozhodnutia ani odborné FAIL. Ak nevie spoľahlivo rozhodnúť → opýta sa.

## Výstup fázy (pre používateľa)

Krátko označ:

- `PLANNING: CLEAR` — pokračuje sa do STRUCTURE CONTROL, alebo
- `PLANNING: NEEDS_DECISION` — čaká sa na odpoveď (s možnosťami), alebo
- `PLANNING: PLAN_READY` — pri väčšej úlohe: plán + či treba potvrdenie.

Tento výstup patrí do záverečného súhrnu spolu s výsledkami modulov.