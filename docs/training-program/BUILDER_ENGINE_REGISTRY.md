# TRAINING PLAN BUILDER — register engine modulov (A–H)

Toto **nie sú** kontrolné moduly AI Control System (MASTER, STRUCTURE, …).  
Sú to **logické enginy** adaptívnej tvorby plánu. Implementácia môže byť proces v Cursor agentovi + neskôr kód v appke/API.

| Engine | Názov | Úloha |
| ---: | --- | --- |
| **A** | ANALYSIS ENGINE | Rozbor požiadavky pred otázkami → interný profil |
| **B** | INTERACTIVE QUESTION ENGINE | Adaptívny rozhovor (oblasti A–I podľa relevance) |
| **C** | ANSWER ANALYSIS ENGINE | Spracovanie odpovede, konflikty, aktualizácia profilu |
| **D** | READINESS ENGINE | Pripravenosť podľa **častí plánu**, nie jedno % |
| **E** | PLAN GENERATION ENGINE | Postupná tvorba obsahu → správne kapitoly |
| **F** | TRAINING MODULE INTEGRATION | SILA, EMOM, SpeedFIT, Cardio, Gold/Silver/Bronze |
| **G** | CALENDAR AND SCHEDULING ENGINE | Rozvrh dní (spec `plan-scheduler.md`; kapitola 10.4 a 10.8) |
| **H** | PLAN ADAPTATION ENGINE | Reakcia na zmeny výsledkov, času, cieľov |

## Väzba na generovanie obsahu

Keď engine **E** zapisuje text do programu, platí workflow:

MASTER → CONTENT MAPPING → PLANNING → STRUCTURE → CONTEXT → SOURCE → zapracovanie → CHANGE.

Enginy A–D bežia **pred** zápisom. F/G/H môžu vyžadovať zápis alebo sync do API (budúca implementácia).

## Stav

| Engine | Stav v repozitári (2026-12-15) |
| --- | --- |
| A–E (agent) | Špecifikované; proces v [TRAINING_PLAN_BUILDER.md](TRAINING_PLAN_BUILDER.md) |
| F | Dátový tvar: `TrainingPlans` (Flutter), `user_onboarding`, sync API |
| G | Zadanie: [plan-scheduler.md](../../apps/marketing/plan-scheduler.md); **bez implementácie kalendára** |
| H | Špecifikované; závisí od histórie tréningov + plánov na zariadení / serveri |