# TRAINING PLAN BUILDER

Inteligentný systém analýzy, diagnostiky a automatickej tvorby **personalizovaných tréningových plánov** v projekte Fitness Challenge.

**Nie je paralelný program.** Využíva:

| Zdroj | Úloha |
| --- | --- |
| [`plan-profesional-2.html`](../../apps/marketing/plan-profesional-2.html) | **Finálny text plánu** (zápis z engine E) |
| [`structure.md`](structure.md) | Logické kapitoly 1–9 a prílohy A–F (mapovanie, metadáta) |
| [`../ai-control-system/CONTENT_ARCHITECTURE.md`](../ai-control-system/CONTENT_ARCHITECTURE.md) | Kam patrí obsah |
| [AI Control workflow](../ai-control-system/WORKFLOW.md) | Kontroly pri zápise |
| [plan-scheduler.md](../../apps/marketing/plan-scheduler.md) | Kalendár (engine G) |
| Graphify | Technické väzby kódu (nie Graphiti) |

Produktové rozhodnutia: [BUILDER_PRODUCT_DECISIONS.md](BUILDER_PRODUCT_DECISIONS.md).  
Enginy A–H: [BUILDER_ENGINE_REGISTRY.md](BUILDER_ENGINE_REGISTRY.md).

---

## 1. Hlavný cieľ

Na základe požiadavky, cieľov, vstupov, výkonu a možností postupne vytvoriť personalizovaný plán ako **adaptívny sprievodca**, nie statický dotazník.

Schopnosti: analýza → relevantné otázky → detekcia chýb/rozpory → pripravenosť po častiach → generovanie do správnych kapitol → adaptácia pri nových dátach.

---

## 2. Kedy spustiť Builder (Cursor)

Spusti, keď používateľ chce:

- vytvoriť / doplniť **personalizovaný tréningový program**,
- viesť **diagnostický rozhovor** pred plánom,
- generovať obsah naprieč kapitolami 1–9 a prílohami A–F,
- navrhnúť kalendár a moduly (v rozsahu spec).

Aj jedna malá zmena v `plan-profesional-2.html` prechádza kontrolný workflow; **plná diagnostika A–H** sa spúšťa pri tvorbe / prebudovaní **personalizovaného** plánu.

### Režim Cursor (záväzný)

Pozri [BUILDER_PRODUCT_DECISIONS.md §3](BUILDER_PRODUCT_DECISIONS.md#3-režim-tvorby-cez-cursor): kontrolné moduly pri každom zápise, adaptívne otázky, možnosť **adhoc** doplnení mimo otázok.

---

## 3. Tok enginov (A → H)

```text
Používateľova požiadavka
  → A ANALYSIS (profil požiadavky)
  → B QUESTIONS (adaptívne, oblasti A–I)
  → C ANSWER (po každej odpovedi)
  → D READINESS (po častiach)
  → E GENERATION (postupný zápis obsahu + workflow)
  → F MODULY (parametre SILA/EMOM/SpeedFIT/Cardio/G/S/B)
  → G KALENDÁR (keď sú dni + dĺžka; podľa plan-scheduler)
  → H ADAPTÁCIA (pri zmene odpovedí / výsledkov)
```

Medzi **E** a zápisom do súborov **vždy** CONTENT MAPPING + PLANNING + STRUCTURE + CONTEXT + SOURCE + CHANGE.

---

## 4. Modul A — ANALYSIS ENGINE

Pred prvou otázkou urči (interný `request_profile`):

1. Typ plánu. 2. Hlavný cieľ. 3. Pre koho. 4. Obdobie. 7. Schopnosti. 5. Obmedzenia. 6. Potrebné vstupy. 8. Potrebné testy. 9. Moduly app. 10. Relevantné kapitoly (`structure.md` + CONTENT_ARCHITECTURE).

Výstup ulož do [builder session](builder-sessions/README.md) (`request_profile`).

---

## 7. Modul B — INTERACTIVE QUESTION ENGINE

### Pravidlá

- Otázky z cieľa plánu; jasný účel; bez opakovania známych údajov.
- Nejasná odpoveď → doplňujúca otázka.
- Nerelevantné oblasti vynechať.
- Používateľ môže „neviem“ → `answer_quality: unknown`.
- Rozlišuj `confirmed` | `estimate` | `unknown`.

### Tematické oblasti (výber podľa relevance)

| Kód | Oblasť | Typické mapovanie kapitol |
| --- | --- | --- |
| A | Základný profil | 1, 4.1 |
| B | Hlavný cieľ | 1, 4.4 |
| C | Športové zameranie | 1.3, 2, 10.9 |
| D | Aktuálna výkonnosť | 4, 2.4 |
| E | Zdravotné obmedzenia | 1.5, 6.4 — **žiadna diagnostika; pri riziku odporučiť odborníka** |
| F | Tréningové možnosti | 10, 6 |
| G | Časové možnosti | 10.6, 10.3, 10.4 |
| H | Preferencie | 10.1, 10 |
| I | Regenerácia / režim | 8, 7 |

Jedna otázka naraz (AskQuestion v Cursor), pokiaľ nie je potrebná sada závislých odpovedí.

---

## 5. Modul C — ANSWER ANALYSIS ENGINE

Po každej odpovedi: uložiť fakt, kontrola úplnosti a konfliktov, či treba ďalšiu otázku, aktualizovať profil a readiness. Pri zmene starej odpovede → H: označ ovplyvnené artefakty.

---

## 6. Modul D — READINESS ENGINE

Stavy faktov: `confirmed` | `incomplete` | `estimate` | `unknown` | `conflict` | `needs_expert`.

Predvolené rezy: [`builder-readiness-slices.json`](builder-readiness-slices.json).

Pripravenosť **po rezaných** (príklad slice_id):

| slice_id | Label |
| --- | --- |
| `profile` | Vstupný profil |
| `goals` | Ciele |
| `performance_diag` | Výkonnostná diagnostika |
| `time` | Časové možnosti |
| `periodization` | Periodizácia |
| `modules` | Parametre modulov |
| `calendar` | Kalendár |
| `content_k*` | Konkrétna kapitola pri generovaní |

Status slice: `ready` | `partial` | `blocked` | `needs_verification`.  
**Zákaz:** nevymýšľať chýbajúce vstupy — označ `blocked` / `estimate` explicitne.

---

## 8. Modul E — PLAN GENERATION ENGINE

Generuj postupne podľa readiness. **Výstup = HTML** v [`plan-profesional-2.html`](../../apps/marketing/plan-profesional-2.html) v sekcii podľa [`structure.md`](structure.md). Súbor `plan-profesional-2.structure.md` je odvodený index `id`, nie rozhodnutie, kam text patrí. Záznam v session `generated_artifacts` má `target_file` vždy tento HTML.

Mapovanie výstupov E (15 bodov zo zadania) → kapitoly: pozri [BUILDER_IMPLEMENTATION_MAP.md](BUILDER_IMPLEMENTATION_MAP.md).

Pri každom zápise: workflow vrátane **CHANGE CONTROL** (`ai-change` len na nový text, CONTENT_CHANGELOG). **FAIL** jednej časti zastaví túto časť. Nezastaví celú reláciu, pokiaľ nie je ohrozená bezpečnosť alebo konzistentnosť častí, ktoré od nej závisia.

---

## 9. Modul F — TRAINING MODULE INTEGRATION

| Modul app | Kapitola | Dáta v projekte |
| --- | --- | --- |
| SILA | 5.6.1 | `StrengthPlan`, `TrainingPlans.strength` |
| EMOM | 5.2.4, 5.6.2 | `EmomPlan` |
| SpeedFIT | 5.3.6, 5.6.3 | `TrainingKind.speedFit` |
| Cardio | 5.4, 5.6.4 | `CardioSetup`, intervaly |
| Gold / Silver / Bronze | 2, 3, 10.9 | `IntervalPlan`, `TrainingKind` |

Oddel **referenčné** cviky (kapitola 5) a vstup (kapitola 2) od **plánovaných** hodnôt (session `training_modules`, Plán na mieru v appke) a od **dosiahnutých** (história tréningov / sync). Nikdy automaticky neprepisuj referenčný štandard výsledkom.

**Dosiahnuté v appke:** grafy progresu (objem, tep, `pulseDrop`) — kapitola 9 v pláne len vysvetľuje čítanie; dáta sú v appke ([BUILDER_PRODUCT_DECISIONS §2](BUILDER_PRODUCT_DECISIONS.md#2-priebežný-výkon--aplikácia-kap-14)).

---

## 10. Modul G — CALENDAR AND SCHEDULING ENGINE

Implementačná spec: [plan-scheduler.md](../../apps/marketing/plan-scheduler.md).  
Obsahová kapitola: **10.4 a 10.8**. Engine **neurčuje** obsah tréningových modulov — len dni, poradie slotov, regeneráciu, presuny.

---

## 11. Modul H — PLAN ADAPTATION ENGINE

Spúšť pri: nové testy, absolvované/zmeškané tréningy, zmena času/cieľa/regenerácie. Vyhodnoť dopad na fázy a ďalšie jednotky; referencie zachovaj.

---

## 12. Kontrolné moduly (pri zápise obsahu)

1. MASTER 2. CONTENT MAPPING 3. PLANNING 4. STRUCTURE 7. CONTEXT 5. SOURCE 6. Zápis 8. CHANGE 9. Súhrn.

STYLE / QUALITY / APPROVAL — DISABLED.

---

## 13. Perzistencia (Cursor)

- Schéma: [`builder-session.schema.json`](builder-session.schema.json)
- Adresár relácií: [`builder-sessions/`](builder-sessions/README.md) (voliteľne commitované; bez citlivých zdravotných detailov v gite bez súhlasu)
- Graphify: kontext pri väzbách na kód; autorita = dokumenty + session JSON

---

## 14. Používateľský zážitok (agent)

1. Stručne zhrň pochopenie požiadavky (A).  
2. Ukáž readiness tabuľku (D) ak je už čiastočne naplnená.  
3. Polož **jednu** najrelevantnejšiu otázku (B).  
4. Po odpovedi: čo si uložil (C), aktualizovaná readiness, ďalšia otázka alebo začiatok generovania časti (E).  
7. Bez zahltenia technikou; fázu vždy pomenovať (`questioning` | `generation` | …).

---

## 15. Implementácia — fázy (bez duplicity)

| Fáza | Rozsah | Stav |
| --- | --- | --- |
| **0** | Dokumentácia, schéma, pravidlá Cursor | **hotové v repozitári** |
| **1** | Cursor Builder (session JSON + zápis do `plan-profesional-2.html`) | **aktuálny rozsah** |
| **2** | API + DB pre session / plán na účte | mimo rozsahu, kým nie je výslovný pokyn |
| **3** | Kalendár v appke | spec `plan-scheduler.md` |
| **4** | Plná adaptácia H z histórie | čiastočne dáta existujú (sync) |

Detail mapovania kódu: [BUILDER_IMPLEMENTATION_MAP.md](BUILDER_IMPLEMENTATION_MAP.md).

---

## Základný princíp

**Používateľ definuje cieľ a dáva informácie. Systém riadi diagnostiku, vyhodnocuje potreby a vytvára plán podľa štruktúry a pravidiel projektu.**