# Centrálna štruktúra tréningového programu

## Jediný zdroj pravdy

**Cesta:** [`docs/training-program/structure.md`](../training-program/structure.md) — **9 hlavných kapitol a prílohy A–F** programu PROFESIONÁL, vrátane účelu, hraníc a pravidiel zaraďovania.

**Odvodený HTML index:** [`apps/marketing/plan-profesional-2.structure.md`](../../apps/marketing/plan-profesional-2.structure.md). Nie je druhá štruktúra.

**Postup zaraďovania:** [CONTENT_ARCHITECTURE.md](CONTENT_ARCHITECTURE.md). Definície neopakuje.

## Súvisiace súbory

| Súbor | Vzťah |
| --- | --- |
| `apps/marketing/plan-profesional-2.html` | Text plánu v2 v 9 hlavných kapitolách a prílohách A–F |
| `apps/marketing/plan-profesional.html` | Nepoužívať ako zdroj textu pre v2 |
| `docs/03-treningovy-system.md` | Metodika Fitness Challenge v aplikácii, nie kapitoly plánu |

## Ochrana

STRUCTURE CONTROL pri každej požiadavke znova načíta `docs/training-program/structure.md`.

Bez výslovného pokynu používateľa sa nepridáva, nemaže, nepresúva a nepremenúva hlavná kapitola ani oficiálna podkapitola. Tretia úroveň (`####` v `structure.md`, `h3` s číslom `X.Y.Z` v HTML) platí tam, kde je v metadátach zavedená (napr. kapitola 3, technika cvikov).

Podkapitoly sú `###` s `**id:**`. Podpodkapitoly sú `####` s vlastným `**id:**`; v HTML sú tiež `h3`, poradím hneď pod rodičovskou podkapitolou.

Ak je zmena štruktúry potrebná, najprv sa upraví `structure.md` (changelog v tom súbore) a až potom HTML a odvodený index.
