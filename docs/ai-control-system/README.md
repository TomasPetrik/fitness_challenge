# AI Control System

Trvalý riadiaci systém pre tvorbu a úpravu **obsahu tréningového programu** v tomto repozitári. Pravidlá žijú v projekte, nie v histórii chatu.

## Dokumenty

| Súbor | Účel |
| --- | --- |
| [STRUCTURE.md](STRUCTURE.md) | Odkaz na jediný zdroj pravdy pre kapitoly plánu |
| [CONTENT_ARCHITECTURE.md](CONTENT_ARCHITECTURE.md) | Obsahové definície a tematické hranice |
| [CONTENT_MAPPING.md](CONTENT_MAPPING.md) | Automatické zaradenie obsahu (fáza MASTER) |
| [WORKFLOW_RULES.md](WORKFLOW_RULES.md) | Vstup do workflow |
| [MODULE_REGISTRY.md](MODULE_REGISTRY.md) | 8 modulov a stavy |
| [WORKFLOW.md](WORKFLOW.md) | Záväzné poradie spracovania príkazu |
| [PLANNING.md](PLANNING.md) | Plánovanie a konzultácia (fáza MASTER CONTROL) |
| [CONTENT_RULES.md](CONTENT_RULES.md) | Čo meniť, zelené označenie, ochrana |
| [CONTENT_CHANGELOG.md](CONTENT_CHANGELOG.md) | Evidencia zmien obsahu (AI) |
| [SOURCE_INDEX.md](SOURCE_INDEX.md) | Register odborných zdrojov |
| [TERMINOLOGY.md](TERMINOLOGY.md) | Terminológia a odkazy na `docs/` |
| [STYLE_GUIDE.md](STYLE_GUIDE.md) | Pripravené pre STYLE CONTROL (deaktivované) |
| [GRAPHIFY.md](GRAPHIFY.md) | Graphify v kontrolnom systéme |
| [USAGE.md](USAGE.md) | Návod pre nové kontextové okno |

## Technika

- Validácia: `tools/ai-control/validate.sh`
- Testy modulov (shell): `tools/ai-control/run_tests.sh`

## Hranica systému

Pre **adaptívnu tvorbu plánu** (rozhovor, diagnostika, enginy A–H): [TRAINING_PLAN_BUILDER.md](../training-program/TRAINING_PLAN_BUILDER.md).

Tento systém **nespravuje** celý monorepo. Produktová dokumentácia v `docs/01`–`08` je samostatná; oficiálna kapitolová štruktúra **plánu pre profesionálov v2** je len v `apps/marketing/plan-profesional-2.structure.md`.