# Centrálna štruktúra tréningového programu

## Jediný zdroj pravdy

**Cesta:** [`docs/training-program/structure.md`](../training-program/structure.md) — **18 kapitol** programu PROFESIONÁL, vrátane účelu, hraníc a pravidiel zaraďovania.

**Odvodený HTML index:** [`apps/marketing/plan-profesional-2.structure.md`](../../apps/marketing/plan-profesional-2.structure.md). Nie je druhá štruktúra.

**Postup zaraďovania:** [CONTENT_ARCHITECTURE.md](CONTENT_ARCHITECTURE.md). Definície neopakuje.

## Súvisiace súbory

| Súbor | Vzťah |
| --- | --- |
| `apps/marketing/plan-profesional-2.html` | Text plánu v2 v 18 sekciách |
| `apps/marketing/plan-profesional.html` | Nepoužívať ako zdroj textu pre v2 |
| `docs/03-treningovy-system.md` | Metodika Fitness Challenge v aplikácii, nie kapitoly plánu |

## Ochrana

STRUCTURE CONTROL pri každej požiadavke znova načíta `docs/training-program/structure.md`.

Bez výslovného pokynu používateľa sa nepridáva, nemaže, nepresúva a nepremenúva hlavná kapitola ani oficiálna podkapitola.

Ak je zmena štruktúry potrebná, najprv sa upraví `structure.md` (changelog v tom súbore) a až potom HTML a odvodený index.
