# Ako používať systém v novom kontextovom okne

1. Otvor projekt `fitness_challenge` v Cursor.
2. Nový Agent / nový chat — pravidlo `.cursor/rules/ai-control-system.mdc` sa načíta automaticky (`alwaysApply`).
3. Pre úpravu plánu napíš požiadavku normálne, napr.  
   „Do sekcie `piliere` dopíš pilier X podľa …“
4. Agent po analýze spustí **CONTENT MAPPING** (podľa `CONTENT_ARCHITECTURE.md`), potom **PLANNING**: pri nejasnostiach sa opýta skôr, než niečo zapíše.
5. Agent má na začiatku (alebo pred prvou zmenou obsahu):
   - prečítať `AGENTS.md` a `docs/ai-control-system/`,
   - spustiť `tools/ai-control/validate.sh`.
6. Po úprave skontroluj v `plan-profesional-2.html` zelené `ai-change` a záznam v `CONTENT_CHANGELOG.md`.
7. Pre náhľad na webe otvor HTML lokálne alebo cez marketing deploy; v appke po deployi API uvidíš zvýraznenie v čítači.

## Overenie, že agent systém rešpektoval

- V tool calloch: `validate.sh`, čítanie `docs/training-program/structure.md`.
- V odpovedi: Planning (`CLEAR` / `NEEDS_DECISION`) + moduly PASS/WARNING/FAIL.
- V súboroch: `ai-change`, changelog.

## Zmena stavu modulu

Výslovne napíš, napr. „Aktivuj STYLE CONTROL“ — agent upraví len `MODULE_REGISTRY.md` na tvoj pokyn.