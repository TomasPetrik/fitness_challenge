# Zosúladenie štruktúry a obsahovej architektúry

**Status:** Nahradené — SSOT je `docs/training-program/structure.md` (rozhodnutie: replace, 2026-12-15).

## Aktívny oficiálny dokument štruktúry (v projekte dnes)

| Položka | Hodnota |
| --- | --- |
| Súbor | `apps/marketing/plan-profesional-2.structure.md` |
| Produkt | Plán pre profesionálov (v2) |
| Hlavných sekcií | 12 (`ucel` … `protokoly`) + `intro` |

**CONTENT MAPPING** pre tento produkt musí používať:  
[`CONTENT_ARCHITECTURE.md`](CONTENT_ARCHITECTURE.md) (mapovanie na 12 sekcií).

## Návrh: personalizovaný tréningový program (16+ kapitol)

| Položka | Hodnota |
| --- | --- |
| Súbor návrhu | [`CONTENT_ARCHITECTURE_PERSONALIZED_DRAFT.md`](CONTENT_ARCHITECTURE_PERSONALIZED_DRAFT.md) |
| Verzia | 1.0 – návrh |
| Hlavných kapitol v návrhu | 16 (úvod … záverečné testovanie; v paste chýba dokončenie od 13.4) |
| Oficiálna štruktúra v repozitári | **Zatiaľ neexistuje** ako SSOT MD |

Podľa hierarchie Control Systemu **nesmie** byť 16-kapitolová architektúra automaticky oficiálna, kým nevznikne (na tvoj pokyn) nový dokument štruktúry s názvami, poradím a hierarchiou.

## Hrubý krížový prehľad (16 → 12) — nie automatické presuny

| Návrh kap. | Tematicky blízko (plán v2) | Poznámka |
| ---: | --- | --- |
| 1 Úvod a filozofia | `intro`, `ucel` | čiastočne |
| 2 Vstupná diagnostika | — | skôr app / onboarding, nie v HTML pláne v2 |
| 3 Základy prípravy | `piliere`, `rozvoj` | teória vs pilier |
| 4 Periodizácia | `dlzka`, `subezne`, `protokoly` | |
| 5 Sila | `treningy` Sila, `protokoly` sila | |
| 6 Dynamika | Speed Fit, protokoly Gold | |
| 7 Kondícia / EMOM / Cardio | `treningy` EMOM, Kardio | |
| 8 Mobilita / prevencia | `pred`, pilier Aktivácia | |
| 9 Rozcvička | `pred` | |
| 10 Regenerácia | `regeneracia`, pilier Regenerácia | |
| 11 Výživa | `vyziva` (v pláne hlavne doplnky) | širší scope v návrhu |
| 12 Psychická príprava | — | v pláne v2 nie je |
| 13 Personalizovaný plán | `subezne`, `dlzka`, `plan-scheduler.md` | kalendár = produktová špecifikácia |
| 14–16 | (v paste chýbajú) | doplniť po rozhodnutí |

## Čo treba rozhodnúť

1. Či je **nový** oficiálny dokument štruktúry pre 16-kapitolový program (a kde bude žiť).
2. Či **plán pre profesionálov v2** ostáva samostatný SSOT s existujúcou `CONTENT_ARCHITECTURE.md`.
3. Dokončenie návrhu (paste skončil v **13.4**; chýbajú kap. 13.4–13.x, 14, 15, 16).