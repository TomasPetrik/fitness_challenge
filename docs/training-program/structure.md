# Oficiálna štruktúra: program PROFESIONÁL

Tento súbor je **jediný zdroj pravdy** pre názvy, poradie, číslovanie, stabilné `id` a redakčné metadáta hlavných kapitol a podkapitol programu PROFESIONÁL.

Metadáta (účel, očakávaný obsah, hranice, pravidlá zaraďovania, súvisiace časti, stav) sú interné. Do `plan-profesional-2.html` sa nekopírujú ako odborný text pre čitateľa.

Obsahová mapa na ne odkazuje a neopakuje ich: [`docs/ai-control-system/CONTENT_ARCHITECTURE.md`](../ai-control-system/CONTENT_ARCHITECTURE.md).
Adaptívna tvorba plánu: [`TRAINING_PLAN_BUILDER.md`](TRAINING_PLAN_BUILDER.md).
Odvodený HTML index: [`apps/marketing/plan-profesional-2.structure.md`](../../apps/marketing/plan-profesional-2.structure.md).

**Verzia štruktúry:** 4.0 (2026-12-16)
**Schválenie:** 9 hlavných kapitol a prílohy A–F (nahrádza verziu 3.0 s 11 kapitolami; tá zasa verziu 2.0 s 18 kapitolami)

Stav obsahu: `EXISTING` | `PARTIAL` | `NEEDS_CONTENT` | `NEEDS_REVIEW`.

Reštrukturalizácia 2026-12-16 neoznačuje presunutý ani novo zosúladený text triedou `ai-change`. Ďalšia obsahová úprava sa riadi [WORKFLOW.md](../ai-control-system/WORKFLOW.md).

---

## Hlavné kapitoly

| # | `id` | Názov |
| ---: | --- | --- |
| 1 | `uvod-filozofia` | Úvod a filozofia tréningového programu |
| 2 | `system-preverovania-vykonnosti-sportovca` | Fitness Challenge – športová disciplína |
| 3 | `referencne-cviky` | Referenčné cviky a technika ich prevedenia |
| 4 | `vstupna-diagnostika` | Vstupné testovanie a stanovenie tréningovej úrovne |
| 5 | `zaklady-pripravy` | Základy športového tréningu a riadenie záťaže |
| 6 | `styri-piliere` | Štyri hlavné piliere tréningového programu |
| 7 | `regeneracia-unava` | Regenerácia a riadenie únavy |
| 8 | `personalizovany-plan` | Personalizovaný tréningový plán PROFESIONÁL |
| 9 | `progres-vyhodnotenie` | Sledovanie progresu a vyhodnotenie programu |
| A | `priloha-testy` | Príloha A – Testovacie protokoly a hodnotiace tabuľky |
| B | `priloha-ifbb` | Príloha B – Oficiálne technické pravidlá IFBB |
| C | `priloha-cviky` | Príloha C – Katalóg doplnkových cvikov |
| D | `priloha-vyziva` | Príloha D – Výživa a podpora športového výkonu |
| E | `priloha-slovnik` | Príloha E – Odborný slovník |
| F | `priloha-zaznamy` | Príloha F – Tréningové záznamy a pomocné tabuľky |

Kotva formulára je samotná sekcia `personalizovany-plan`. Podporná pohybová príprava nie je samostatná hlavná kapitola; metadáta `podporna-priprava` a podriadené `id` sú v kapitole 8. Výživa nie je hlavná kapitola; obsah je príloha D (`sportova-vyziva-*` kotvy v HTML). Staršie `id`, ktoré už nie sú nadpismi, ostávajú v HTML ako prázdne kotvy, aby sa nerozbili odkazy: `uvod-filozofia-02`, `uvod-filozofia-05`, `system-preverovania-vykonnosti-sportovca-04`, `system-preverovania-vykonnosti-sportovca-05`, `system-preverovania-vykonnosti-sportovca-07`, `system-preverovania-vykonnosti-sportovca-08`, `system-preverovania-vykonnosti-sportovca-10`, `vstupna-diagnostika-02`, `psychicka-priprava-01`, `zaklady-pripravy-03`, `zaklady-pripravy-06`, `zaklady-pripravy-07`, `silova-vytrvalost-02`, `mobilita-prevencia`, `regeneracia-unava-06`, `sportova-vyziva-05`, `sportova-vyziva-08`, `periodizacia`, `psychicka-priprava`, `zaverecne-testovanie`.

Zachované `id` modulov a formulára, nie sú kapitoly: `sila`, `emom`, `kardio`, `speedfit`, `simulacia`, `plan-strength`, `plan-emom`, `plan-speed`, `plan-sim`.

---

## 1. Úvod a filozofia tréningového programu

- **id:** `uvod-filozofia`
- **Účel:** Usadiť program PROFESIONÁL: čo je, na ktorých štyroch pilieroch stojí a aká je hranica zodpovednosti.
- **Očakávaný obsah:** Predstavenie, štyri piliere bez opakovania, komplexný rozvoj, krátke použitie dokumentu a aplikácie, bezpečnosť.
- **Hranice:** Metodika cvikov je kapitola 3. Disciplína je kapitola 2. Rozvrh je kapitola 8. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého zmysel je prečo program existuje a ako k nemu pristupovať. Návod, ako cvičiť, ide do kapitoly 6 alebo 8.
- **Súvisiace:** 2, 3.1, 6, 8, F
- **Stav:** EXISTING

### 1.1 Predstavenie tréningového programu PROFESIONÁL

- **id:** `uvod-filozofia-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Predstavenie tréningového programu PROFESIONÁL.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 3. Disciplína je kapitola 2. Rozvrh je kapitola 8. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Predstavenie tréningového programu PROFESIONÁL“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

### 1.2 Štyri hlavné piliere fyzickej zdatnosti

- **id:** `uvod-filozofia-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Štyri hlavné piliere fyzickej zdatnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 3. Disciplína je kapitola 2. Rozvrh je kapitola 8. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Štyri hlavné piliere fyzickej zdatnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

### 1.3 Komplexný rozvoj a prepojenie pohybových schopností

- **id:** `uvod-filozofia-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Komplexný rozvoj a prepojenie pohybových schopností.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 3. Disciplína je kapitola 2. Rozvrh je kapitola 8. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Komplexný rozvoj a prepojenie pohybových schopností“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

### 1.4 Ako používať tréningový program a aplikáciu

- **id:** `uvod-filozofia-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Ako používať tréningový program a aplikáciu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 3. Disciplína je kapitola 2. Rozvrh je kapitola 8. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Ako používať tréningový program a aplikáciu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

### 1.5 Očakávania, zodpovednosť a bezpečnosť

- **id:** `uvod-filozofia-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Očakávania, zodpovednosť a bezpečnosť.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 3. Disciplína je kapitola 2. Rozvrh je kapitola 8. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Očakávania, zodpovednosť a bezpečnosť“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

## 2. Fitness Challenge – ŠPORTOVÁ DISCIPLÍNA

- **id:** `system-preverovania-vykonnosti-sportovca`
- **Účel:** Opísať Fitness Challenge Gold a SpeedFIT ako súťažné disciplíny a odlíšiť ich od tréningového režimu.
- **Očakávaný obsah:** Charakteristika, Gold, SpeedFIT, súťažné poradie, časové limity 2:00 / 2:00 a približne 22 minút, tréningový postup 1:00 / 1:00 až 2:00 / 2:00.
- **Hranice:** Technika platného opakovania je kapitola 3 a príloha B. Týždenná simulácia je kapitola 8.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text o formáte disciplíny a o rozdiele súťaže a tréningu. Prevedenie jedného cviku ide do kapitoly 3.
- **Súvisiace:** 3, 10.9, B
- **Stav:** PARTIAL

### 2.1 Charakteristika športovej disciplíny

- **id:** `system-preverovania-vykonnosti-sportovca-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 2: Charakteristika športovej disciplíny.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 3 a príloha B. Týždenná simulácia je kapitola 8.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Charakteristika športovej disciplíny“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2
- **Stav:** EXISTING

### 2.2 Fitness Challenge Gold – silovo-vytrvalostná disciplína

- **id:** `system-preverovania-vykonnosti-sportovca-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 2: Fitness Challenge Gold – silovo-vytrvalostná disciplína.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 3 a príloha B. Týždenná simulácia je kapitola 8.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Fitness Challenge Gold – silovo-vytrvalostná disciplína“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2
- **Stav:** EXISTING

### 2.3 SpeedFIT – rýchlostná disciplína

- **id:** `system-preverovania-vykonnosti-sportovca-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 2: SpeedFIT – rýchlostná disciplína.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 3 a príloha B. Týždenná simulácia je kapitola 8.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „SpeedFIT – rýchlostná disciplína“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2
- **Stav:** EXISTING

### 2.4 Súťažný systém, poradie stanovíšť a časové limity

- **id:** `system-preverovania-vykonnosti-sportovca-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 2: Súťažný systém, poradie stanovíšť a časové limity.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 3 a príloha B. Týždenná simulácia je kapitola 8.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Súťažný systém, poradie stanovíšť a časové limity“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2
- **Stav:** EXISTING

### 2.5 Tréningový a súťažný režim

- **id:** `system-preverovania-vykonnosti-sportovca-09`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 2: Tréningový a súťažný režim.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 3 a príloha B. Týždenná simulácia je kapitola 8.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningový a súťažný režim“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2
- **Stav:** EXISTING

## 3. Referenčné cviky a technika ich prevedenia

- **id:** `referencne-cviky`
- **Účel:** Dať techniku šiestich referenčných cvikov a oficiálne štandardy IFBB bez zovšeobecnenia medzi cvikmi.
- **Očakávaný obsah:** Svalová tabuľka, šesť cvikov, obrazové placeholdery, štandardy IFBB, tréningové poradie.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorý určuje platné opakovanie alebo zapojené svaly. Organizácia stanovišť ostáva v kapitole 2.
- **Súvisiace:** 2.4, B
- **Stav:** PARTIAL

### 3.1 Súhrnná analýza zapojených svalových skupín

- **id:** `referencne-cviky-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Súhrnná analýza zapojených svalových skupín.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Súhrnná analýza zapojených svalových skupín“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

### 3.2 Technika cvikov

- **id:** `referencne-cviky-08`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Technika cvikov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Technika cvikov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

#### 3.2.1 Pull-Ups – zhyby na hrazde

- **id:** `referencne-cviky-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Pull-Ups – zhyby na hrazde.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Pull-Ups – zhyby na hrazde“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.2
- **Stav:** PARTIAL

#### 3.2.2 Kettlebell Squat & Pull – drep s kettlebellom a príťahom

- **id:** `referencne-cviky-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Kettlebell Squat & Pull – drep s kettlebellom a príťahom.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Kettlebell Squat & Pull – drep s kettlebellom a príťahom“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.2
- **Stav:** PARTIAL

#### 3.2.3 Dips – kľuky na bradlách

- **id:** `referencne-cviky-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Dips – kľuky na bradlách.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Dips – kľuky na bradlách“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.2
- **Stav:** PARTIAL

#### 3.2.4 Walking Lunges – chôdza vo výpadoch

- **id:** `referencne-cviky-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Walking Lunges – chôdza vo výpadoch.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Walking Lunges – chôdza vo výpadoch“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.2
- **Stav:** PARTIAL

#### 3.2.5 Toes to Bar – zdvihy špičiek k hrazde

- **id:** `referencne-cviky-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Toes to Bar – zdvihy špičiek k hrazde.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Toes to Bar – zdvihy špičiek k hrazde“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.2
- **Stav:** PARTIAL

#### 3.2.6 Devil Press – kombinovaný celotelový cvik s jednoručkami

- **id:** `referencne-cviky-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Devil Press – kombinovaný celotelový cvik s jednoručkami.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Devil Press – kombinovaný celotelový cvik s jednoručkami“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.2
- **Stav:** PARTIAL

### 3.3 Oficiálne technické štandardy IFBB

- **id:** `referencne-cviky-09`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Oficiálne technické štandardy IFBB.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Oficiálne technické štandardy IFBB“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

### 3.4 Poradie cvikov v tréningovej príprave

- **id:** `referencne-cviky-10`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Poradie cvikov v tréningovej príprave.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 2. Dávka modulu je kapitola 6. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Poradie cvikov v tréningovej príprave“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** PARTIAL

## 4. Vstupné testovanie a stanovenie tréningovej úrovne

- **id:** `vstupna-diagnostika`
- **Účel:** Získať vstupné údaje o výkonnosti, stanoviť východiskové hodnoty a nastaviť záťaž pre plán v kapitole 8.
- **Očakávaný obsah:** Účel a anamnéza, silové 3–5RM a silová vytrvalosť (Gold cviky, EMOM), vyhodnotenie a záťaž pre kapitolu 8. Rozšírené protokoly sú príloha A.
- **Hranice:** Priebežný tréningový test je kapitola 2.4. Záver programu je príloha D. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v 10.7.
- **Pravidlá zaraďovania:** Text o vstupnom stave konkrétneho človeka. Opakovaný test v príprave nie je táto kapitola.
- **Súvisiace:** 2.4, 8, 11, A
- **Stav:** PARTIAL

### 4.1 Účel vstupného testovania

- **id:** `vstupna-diagnostika-01`
- **Účel:** Vysvetliť účel vstupného testovania a aké údaje sa získavajú pred programom PROFESIONÁL.
- **Očakávaný obsah:** Účel testovania, zoznam vstupných údajov o športovcovi, využitie pri príprave a záťaži.
- **Hranice:** Priebežný tréningový test je kapitola 2.4. Záver programu je príloha D. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v 10.7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Účel vstupného testovania“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 4, 8
- **Stav:** PASS

### 4.2 Testovanie výkonnosti a stanovenie vstupných hodnôt

- **id:** `vstupna-diagnostika-03`
- **Účel:** Opísať, čo sa testuje pred programom a aké typy vstupných výkonnostných hodnôt sa zaznamenávajú.
- **Očakávaný obsah:** Dve časti (3–5RM s odhadom 1RM a 80 %; silová vytrvalosť s delením podľa programu a samostatný overovací EMOM na cvik). Jednotné podmienky testu.
- **Hranice:** Priebežný tréningový test je kapitola 2.4. Záver programu je príloha D. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v kapitole 8.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Testovanie výkonnosti a stanovenie vstupných hodnôt“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 4, 3, 6, 8, A
- **Stav:** PASS

#### 4.2.1 A. Testovanie maximálnej sily

- **id:** `vstupna-diagnostika-11`
- **Účel:** Protokol 3–5RM, odhad 1RM, 80 % záťaž a príklad pre zhyby, dipy, mŕtvy ťah a drep.
- **Očakávaný obsah:** Cviky, referenčná tabuľka percent 1RM, výpočty, príkladová tabuľka.
- **Hranice:** Priebežný tréningový test je kapitola 2.4. Záver programu je príloha D. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v kapitole 8.
- **Pravidlá zaraďovania:** Text o silovom vstupnom teste pod 4.2.
- **Súvisiace:** 4.2, 6.1
- **Stav:** PASS

#### 4.2.2 B. Testovanie silovej vytrvalosti

- **id:** `vstupna-diagnostika-12`
- **Účel:** Vstupné testy Gold cvikov a referenčné počty pre päťminútový EMOM.
- **Očakávaný obsah:** Tabuľka testov a deliteľov (pravidlo programu), príklad referencie, samostatný päťminútový overovací EMOM na každý cvik.
- **Hranice:** Priebežný tréningový test je kapitola 2.4. Súťažný formát je kapitola 2.
- **Pravidlá zaraďovania:** Text o silovo-vytrvalostnom vstupnom teste pod 4.2.
- **Súvisiace:** 4.2, 3, 6.2
- **Stav:** PASS

### 4.3 Vyhodnotenie výsledkov a nastavenie tréningovej záťaže

- **id:** `vstupna-diagnostika-09`
- **Účel:** Prepojiť výsledky testu s úrovňou záťaže a zadaním do plánu v kapitole 8.
- **Očakávaný obsah:** Zhrnutie výsledkov, odrážky vyhodnotenia, nastavenie blokov, odkaz na kapitolu 8.
- **Hranice:** Priebežný tréningový test je kapitola 2.4. Záver programu je príloha D. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v 10.7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Vyhodnotenie výsledkov a nastavenie tréningovej záťaže“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 4, 8
- **Stav:** PASS

## 5. Základy športového tréningu a riadenie záťaže

- **id:** `zaklady-pripravy`
- **Účel:** Ponechať len princípy potrebné na pochopenie záťaže: adaptáciu, parametre, RIR a RPE a energetické systémy.
- **Očakávaný obsah:** Princípy, adaptácia, tabuľka typov práce, intenzita a objem ako odkaz, RIR/RPE, energetické systémy len v rozsahu, ktorý je v zdrojoch.
- **Hranice:** Dávka jedného piliera je kapitola 6. Fázy a týždeň sú kapitola 8. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorý vysvetľuje, čo je záťaž a ako sa riadi intenzita. Konkrétna séria cviku ide do piliera.
- **Súvisiace:** 6, 8
- **Stav:** PARTIAL

### 5.1 Základné princípy športového tréningu

- **id:** `zaklady-pripravy-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: Základné princípy športového tréningu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Dávka jedného piliera je kapitola 6. Fázy a týždeň sú kapitola 8. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základné princípy športového tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** EXISTING

### 5.2 Adaptácia organizmu na tréning

- **id:** `zaklady-pripravy-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: Adaptácia organizmu na tréning.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Dávka jedného piliera je kapitola 6. Fázy a týždeň sú kapitola 8. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Adaptácia organizmu na tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** NEEDS_CONTENT

### 5.3 Tréningová záťaž a jej parametre

- **id:** `zaklady-pripravy-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: Tréningová záťaž a jej parametre.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Dávka jedného piliera je kapitola 6. Fázy a týždeň sú kapitola 8. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningová záťaž a jej parametre“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** EXISTING

### 5.4 Intenzita, objem, frekvencia a oddych

- **id:** `zaklady-pripravy-08`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: Intenzita, objem, frekvencia a oddych.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Dávka jedného piliera je kapitola 6. Fázy a týždeň sú kapitola 8. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Intenzita, objem, frekvencia a oddych“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** EXISTING

### 5.5 RIR a RPE – riadenie intenzity

- **id:** `silova-priprava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: RIR a RPE – riadenie intenzity.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Dávka jedného piliera je kapitola 6. Fázy a týždeň sú kapitola 8. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „RIR a RPE – riadenie intenzity“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** EXISTING

### 5.6 Energetické systémy a ich význam pri Fitness Challenge

- **id:** `zaklady-pripravy-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: Energetické systémy a ich význam pri Fitness Challenge.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Dávka jedného piliera je kapitola 6. Fázy a týždeň sú kapitola 8. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Energetické systémy a ich význam pri Fitness Challenge“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** NEEDS_CONTENT

## 6. Štyri hlavné piliere tréningového programu

- **id:** `styri-piliere`
- **Účel:** Rozvinúť štyri piliere programu a ukázať, ako ich spúšťajú moduly SILA, EMOM, SpeedFIT a Cardio.
- **Očakávaný obsah:** Sila, silová vytrvalosť vrátane EMOM, rýchlosť a dynamika vrátane výbušnosti, kondičná vytrvalosť, prepojenie, moduly aplikácie. Konkrétne počty, ktoré v texte boli, ostávajú.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorý učí, ako rozvíjať jednu zo štyroch schopností alebo ako modul v aplikácii túto prácu spúšťa.
- **Súvisiace:** 3, 5, 8
- **Stav:** PARTIAL

### 6.1 Sila – metodika a tréningové využitie

- **id:** `silova-priprava`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Sila – metodika a tréningové využitie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Sila – metodika a tréningové využitie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** EXISTING

#### 6.1.1 Základy silového tréningu

- **id:** `silova-priprava-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Základy silového tréningu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy silového tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.1
- **Stav:** NEEDS_CONTENT

#### 6.1.2 Maximálna a relatívna sila

- **id:** `silova-priprava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Maximálna a relatívna sila.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Maximálna a relatívna sila“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.1
- **Stav:** EXISTING

#### 6.1.3 Metódy silového tréningu

- **id:** `silova-priprava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Metódy silového tréningu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Metódy silového tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.1
- **Stav:** NEEDS_CONTENT

#### 6.1.4 Tréningové parametre a dávkovanie

- **id:** `silova-priprava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Tréningové parametre a dávkovanie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové parametre a dávkovanie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.1
- **Stav:** EXISTING

#### 6.1.5 Výber a technika doplnkových silových cvičení

- **id:** `silova-priprava-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Výber a technika doplnkových silových cvičení.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Výber a technika doplnkových silových cvičení“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.1
- **Stav:** EXISTING

#### 6.1.6 Progresia a rozvoj sily

- **id:** `silova-priprava-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Progresia a rozvoj sily.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia a rozvoj sily“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.1
- **Stav:** EXISTING

### 6.2 Silová vytrvalosť – metodika a tréningové využitie

- **id:** `silova-vytrvalost`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Silová vytrvalosť – metodika a tréningové využitie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Silová vytrvalosť – metodika a tréningové využitie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** PARTIAL

#### 6.2.1 Základy silovej vytrvalosti

- **id:** `silova-vytrvalost-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Základy silovej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy silovej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.2
- **Stav:** NEEDS_CONTENT

#### 6.2.2 Metódy rozvoja silovej vytrvalosti

- **id:** `silova-vytrvalost-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Metódy rozvoja silovej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Metódy rozvoja silovej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.2
- **Stav:** NEEDS_CONTENT

#### 6.2.3 Intervalové a opakované zaťaženie

- **id:** `silova-vytrvalost-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Intervalové a opakované zaťaženie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Intervalové a opakované zaťaženie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.2
- **Stav:** EXISTING

#### 6.2.4 EMOM – metodika

- **id:** `silova-vytrvalost-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: EMOM – metodika.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „EMOM – metodika“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.2
- **Stav:** EXISTING

#### 6.2.5 Progresia silovej vytrvalosti

- **id:** `silova-vytrvalost-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Progresia silovej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia silovej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.2
- **Stav:** EXISTING

### 6.3 Rýchlosť a dynamika – metodika a tréningové využitie

- **id:** `dynamika-vybuchnost`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Rýchlosť a dynamika – metodika a tréningové využitie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Rýchlosť a dynamika – metodika a tréningové využitie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** PARTIAL

#### 6.3.1 Základy dynamiky a výbušnosti

- **id:** `dynamika-vybuchnost-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Základy dynamiky a výbušnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy dynamiky a výbušnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.3
- **Stav:** NEEDS_CONTENT

#### 6.3.2 Metódy rozvoja výbušnosti

- **id:** `dynamika-vybuchnost-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Metódy rozvoja výbušnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Metódy rozvoja výbušnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.3
- **Stav:** NEEDS_CONTENT

#### 6.3.3 Plyometrický tréning

- **id:** `dynamika-vybuchnost-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Plyometrický tréning.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Plyometrický tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.3
- **Stav:** NEEDS_CONTENT

#### 6.3.4 Rýchlostná a akceleračná príprava

- **id:** `dynamika-vybuchnost-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Rýchlostná a akceleračná príprava.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Rýchlostná a akceleračná príprava“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.3
- **Stav:** NEEDS_CONTENT

#### 6.3.5 Dynamické prevedenie referenčných pohybov

- **id:** `dynamika-vybuchnost-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Dynamické prevedenie referenčných pohybov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Dynamické prevedenie referenčných pohybov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.3
- **Stav:** NEEDS_CONTENT

#### 6.3.6 Progresia rýchlosti a dynamiky

- **id:** `dynamika-vybuchnost-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Progresia rýchlosti a dynamiky.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia rýchlosti a dynamiky“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.3
- **Stav:** EXISTING

### 6.4 Kondičná vytrvalosť – metodika a tréningové využitie

- **id:** `kondicna-priprava`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Kondičná vytrvalosť – metodika a tréningové využitie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Kondičná vytrvalosť – metodika a tréningové využitie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** EXISTING

#### 6.4.1 Základy kondičnej prípravy

- **id:** `kondicna-priprava-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Základy kondičnej prípravy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy kondičnej prípravy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.4
- **Stav:** EXISTING

#### 6.4.2 Aeróbny tréning

- **id:** `kondicna-priprava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Aeróbny tréning.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Aeróbny tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.4
- **Stav:** EXISTING

#### 6.4.3 Anaeróbna kapacita a vysokointenzívny tréning

- **id:** `kondicna-priprava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Anaeróbna kapacita a vysokointenzívny tréning.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Anaeróbna kapacita a vysokointenzívny tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.4
- **Stav:** EXISTING

#### 6.4.4 Intervalový tréning

- **id:** `kondicna-priprava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Intervalový tréning.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Intervalový tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.4
- **Stav:** EXISTING

#### 6.4.5 Riadenie kondičnej záťaže

- **id:** `kondicna-priprava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Riadenie kondičnej záťaže.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Riadenie kondičnej záťaže“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.4
- **Stav:** EXISTING

#### 6.4.6 Oddych medzi opakovanými úsekmi výkonu

- **id:** `kondicna-priprava-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Oddych medzi opakovanými úsekmi výkonu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Oddych medzi opakovanými úsekmi výkonu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.4
- **Stav:** EXISTING

### 6.5 Progresia a vzájomné prepájanie štyroch pilierov

- **id:** `styri-piliere-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Progresia a vzájomné prepájanie štyroch pilierov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia a vzájomné prepájanie štyroch pilierov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** EXISTING

### 6.6 Tréningové moduly aplikácie: SILA, EMOM, SpeedFIT a Cardio

- **id:** `styri-piliere-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Tréningové moduly aplikácie: SILA, EMOM, SpeedFIT a Cardio.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové moduly aplikácie: SILA, EMOM, SpeedFIT a Cardio“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** EXISTING

#### 6.6.1 SILA

- **id:** `silova-priprava-08`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: SILA.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „SILA“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.6
- **Stav:** EXISTING

#### 6.6.2 EMOM

- **id:** `silova-vytrvalost-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: EMOM.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „EMOM“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.6
- **Stav:** EXISTING

#### 6.6.3 SpeedFIT

- **id:** `dynamika-vybuchnost-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: SpeedFIT.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „SpeedFIT“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.6
- **Stav:** EXISTING

#### 6.6.4 Cardio

- **id:** `kondicna-priprava-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Cardio.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 3. Deň v týždni je kapitola 8. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Cardio“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6.6
- **Stav:** EXISTING


## 7. Regenerácia a riadenie únavy

- **id:** `regeneracia-unava`
- **Účel:** Vysvetliť regeneráciu, spánok, únavu a rozdiel medzi regeneráciou dňa a oddychovou fázou medzi stanovišťami.
- **Očakávaný obsah:** Základy, spánok, monitorovanie, metódy, riadenie tréningovej a súťažnej únavy vrátane ľahkého kardia a masáže v cykle.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 8. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 2.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text o zotavení organizmu a o znakoch únavy. Kedy ktorý deň voľna padne, je kapitola 8.
- **Súvisiace:** 2.4, 8, 11
- **Stav:** PARTIAL

### 7.1 Základy regenerácie

- **id:** `regeneracia-unava-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Základy regenerácie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 8. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 2.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy regenerácie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

### 7.2 Spánok a odpočinok

- **id:** `regeneracia-unava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Spánok a odpočinok.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 8. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 2.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Spánok a odpočinok“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

### 7.3 Monitorovanie únavy

- **id:** `regeneracia-unava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Monitorovanie únavy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 8. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 2.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Monitorovanie únavy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

### 7.4 Regeneračné metódy

- **id:** `regeneracia-unava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Regeneračné metódy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 8. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 2.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Regeneračné metódy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** EXISTING

### 7.5 Riadenie tréningovej a súťažnej únavy

- **id:** `regeneracia-unava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Riadenie tréningovej a súťažnej únavy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 8. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 2.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Riadenie tréningovej a súťažnej únavy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** EXISTING


## 8. PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN PROFESIONÁL

- **id:** `personalizovany-plan`
- **Účel:** Byť praktickým jadrom programu: ako vznikne osobný plán, ako sa týždeň skladá, ako rastie záťaž a ako prejde do súťažnej prípravy.
- **Očakávaný obsah:** Charakteristika, tvorba, frekvencia, šesťdňový a štvordňový cyklus, moduly, fázy 1 až 4 a viac mesiacov, formulár maxím, použitie v aplikácii, simulácia 1:00 / 1:00 až 2:00 / 2:00 a súťažný režim.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text o tom, kedy sa práca v týždni robí, ako sa čísla posúvajú a ako vyzerá súťažné obdobie. Nové tréningové parametre sa nevymýšľajú.
- **Súvisiace:** 4, 6, 7, 9
- **Stav:** PARTIAL

### 8.1 Charakteristika personalizovaného tréningového plánu

- **id:** `periodizacia-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Charakteristika personalizovaného tréningového plánu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Charakteristika personalizovaného tréningového plánu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** PARTIAL

#### 8.1.1 Disciplína a návyky pri dodržaní plánu

- **id:** `psychicka-priprava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Disciplína a návyky pri dodržaní plánu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Disciplína a návyky pri dodržaní plánu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.1
- **Stav:** NEEDS_CONTENT

### 8.2 Tvorba individuálneho tréningového plánu

- **id:** `periodizacia-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Tvorba individuálneho tréningového plánu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tvorba individuálneho tréningového plánu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** EXISTING

### 8.3 Tréningový rozvrh a frekvencia

- **id:** `periodizacia-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Tréningový rozvrh a frekvencia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningový rozvrh a frekvencia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** EXISTING

### 8.4 Štruktúra tréningového týždňa

- **id:** `periodizacia-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Štruktúra tréningového týždňa.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Štruktúra tréningového týždňa“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

### 8.5 Tréningové moduly a ich zaradenie

- **id:** `periodizacia-10`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Tréningové moduly a ich zaradenie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové moduly a ich zaradenie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** EXISTING

### 8.6 Progresia tréningovej záťaže

- **id:** `periodizacia-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Progresia tréningovej záťaže.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia tréningovej záťaže“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** EXISTING

#### 8.6.1 Tréningové fázy

- **id:** `periodizacia-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Tréningové fázy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové fázy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.6
- **Stav:** EXISTING

#### 8.6.2 Regulačné a odľahčovacie obdobia

- **id:** `periodizacia-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Regulačné a odľahčovacie obdobia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Regulačné a odľahčovacie obdobia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.6
- **Stav:** NEEDS_CONTENT

### 8.7 Prispôsobovanie plánu individuálnej výkonnosti

- **id:** `periodizacia-09`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Prispôsobovanie plánu individuálnej výkonnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Prispôsobovanie plánu individuálnej výkonnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

### 8.8 Praktické používanie plánu v mobilnej aplikácii

- **id:** `periodizacia-08`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Praktické používanie plánu v mobilnej aplikácii.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Praktické používanie plánu v mobilnej aplikácii“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** PARTIAL

### Podporná pohybová príprava v tréningovej jednotke

- **id:** `podporna-priprava`
- **Účel:** Zlúčiť rozcvičenie, mobilitu, stabilitu, koordináciu a kompenzáciu ako podporu výkonu.
- **Očakávaný obsah:** Rozcvičenie, mobilita, stabilita, aktivácia a kompenzácia, záver tréningu. Väzba na referenčné cviky.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text o príprave na jednotku a o pohybe, ktorý nie je hlavný pilier. Oddychová fáza medzi stanovišťami je kapitola 2.4.
- **Súvisiace:** 3, 8, 1.5
- **Stav:** PARTIAL

##### Rozcvičenie a príprava na výkon

- **id:** `rozcvička-priprava`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Rozcvičenie a príprava na výkon.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Rozcvičenie a príprava na výkon“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** NEEDS_CONTENT

###### Účel a princípy rozcvičenia

- **id:** `rozcvička-priprava-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Účel a princípy rozcvičenia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Účel a princípy rozcvičenia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.1
- **Stav:** NEEDS_CONTENT

###### Všeobecné rozcvičenie

- **id:** `rozcvička-priprava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Všeobecné rozcvičenie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Všeobecné rozcvičenie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.1
- **Stav:** EXISTING

###### Špecifické rozcvičenie

- **id:** `rozcvička-priprava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Špecifické rozcvičenie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Špecifické rozcvičenie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.1
- **Stav:** NEEDS_CONTENT

###### Príprava na Fitness Challenge

- **id:** `rozcvička-priprava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Príprava na Fitness Challenge.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Príprava na Fitness Challenge“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.1
- **Stav:** NEEDS_CONTENT

##### Mobilita a flexibilita

- **id:** `mobilita-prevencia-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Mobilita a flexibilita.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Mobilita a flexibilita“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** NEEDS_CONTENT

###### Mobilita a stabilita pri referenčných cvikoch

- **id:** `mobilita-prevencia-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Mobilita a stabilita pri referenčných cvikoch.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Mobilita a stabilita pri referenčných cvikoch“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.2
- **Stav:** NEEDS_CONTENT

##### Stabilita a koordinácia

- **id:** `mobilita-prevencia-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Stabilita a koordinácia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Stabilita a koordinácia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** NEEDS_CONTENT

##### Aktivácia a kompenzačné cvičenia

- **id:** `mobilita-prevencia-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Aktivácia a kompenzačné cvičenia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Aktivácia a kompenzačné cvičenia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** EXISTING

###### Obmedzenia podpory, nie záruka predchádzania zraneniam

- **id:** `mobilita-prevencia-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Obmedzenia podpory, nie záruka predchádzania zraneniam.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Obmedzenia podpory, nie záruka predchádzania zraneniam“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.4
- **Stav:** PARTIAL

##### Záverečná časť tréningu

- **id:** `rozcvička-priprava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Záverečná časť tréningu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 3. Regenerácia po dni je kapitola 7.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Záverečná časť tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** NEEDS_CONTENT


### 8.9 Súťažná príprava a súťažný režim

- **id:** `sutazny-rezim`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Súťažná príprava a súťažný režim.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Súťažná príprava a súťažný režim“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** EXISTING

#### 8.9.1 Postup simulácie Fitness Challenge

- **id:** `periodizacia-11`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Postup simulácie Fitness Challenge.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Postup simulácie Fitness Challenge“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** EXISTING

#### 8.9.2 Charakter súťažného obdobia

- **id:** `sutazny-rezim-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Charakter súťažného obdobia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Charakter súťažného obdobia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** NEEDS_CONTENT

#### 8.9.3 Špecifická príprava na Fitness Challenge

- **id:** `sutazny-rezim-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Špecifická príprava na Fitness Challenge.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Špecifická príprava na Fitness Challenge“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** EXISTING

#### 8.9.4 Úprava tréningu pred súťažou

- **id:** `sutazny-rezim-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Úprava tréningu pred súťažou.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Úprava tréningu pred súťažou“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** EXISTING

#### 8.9.5 Nácvik súťažných štandardov

- **id:** `sutazny-rezim-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Nácvik súťažných štandardov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Nácvik súťažných štandardov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** EXISTING

#### 8.9.6 Súťažné tempo a rozloženie výkonu

- **id:** `sutazny-rezim-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Súťažné tempo a rozloženie výkonu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Súťažné tempo a rozloženie výkonu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** NEEDS_CONTENT

#### 8.9.7 Koncentrácia a mentálna príprava

- **id:** `psychicka-priprava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Koncentrácia a mentálna príprava.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Koncentrácia a mentálna príprava“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** NEEDS_CONTENT

#### 8.9.8 Stres a zvládanie tlaku

- **id:** `psychicka-priprava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Stres a zvládanie tlaku.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Stres a zvládanie tlaku“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** NEEDS_CONTENT

#### 8.9.9 Psychická odolnosť pri vysokointenzívnom výkone

- **id:** `psychicka-priprava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Psychická odolnosť pri vysokointenzívnom výkone.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Psychická odolnosť pri vysokointenzívnom výkone“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** NEEDS_CONTENT

#### 8.9.10 Príprava medzi disciplínami

- **id:** `sutazny-rezim-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Príprava medzi disciplínami.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Príprava medzi disciplínami“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** EXISTING

#### 8.9.11 Záverečná príprava a súťažný režim

- **id:** `sutazny-rezim-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Záverečná príprava a súťažný režim.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 6. Technika je kapitola 3. Regenerácia ako princíp je kapitola 7. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Záverečná príprava a súťažný režim“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8.9
- **Stav:** EXISTING

## 9. Sledovanie progresu a vyhodnotenie programu

- **id:** `progres-vyhodnotenie`
- **Účel:** Sledovať tréning v aplikácii a na konci ho porovnať so vstupom.
- **Očakávaný obsah:** Grafy objemu, tepu a `pulseDrop`, plnenie plánu, referenčné cviky, záverečný test, porovnanie, ďalšie obdobie.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text o tom, čo sa z tréningu berie do grafu a ako sa záver porovná so vstupom.
- **Súvisiace:** 4, 8, A
- **Stav:** PARTIAL

### 9.1 Priebežné sledovanie tréningov v aplikácii

- **id:** `progres-vyhodnotenie-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Priebežné sledovanie tréningov v aplikácii.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Priebežné sledovanie tréningov v aplikácii“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 11
- **Stav:** EXISTING

### 9.2 Vyhodnotenie tréningovej záťaže a intenzity

- **id:** `progres-vyhodnotenie-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Vyhodnotenie tréningovej záťaže a intenzity.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Vyhodnotenie tréningovej záťaže a intenzity“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 11
- **Stav:** EXISTING

#### 9.2.1 Plnenie tréningového plánu

- **id:** `progres-vyhodnotenie-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Plnenie tréningového plánu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Plnenie tréningového plánu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.2
- **Stav:** NEEDS_CONTENT

### 9.3 Sledovanie výkonnosti v referenčných cvikoch

- **id:** `progres-vyhodnotenie-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Sledovanie výkonnosti v referenčných cvikoch.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Sledovanie výkonnosti v referenčných cvikoch“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 11
- **Stav:** EXISTING

### 9.4 Záverečné testovanie

- **id:** `zaverecne-testovanie-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Záverečné testovanie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Záverečné testovanie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 11
- **Stav:** EXISTING

#### 9.4.1 Záverečné testovanie šiestich referenčných cvikov

- **id:** `zaverecne-testovanie-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Záverečné testovanie šiestich referenčných cvikov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Záverečné testovanie šiestich referenčných cvikov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.4
- **Stav:** EXISTING

### 9.5 Porovnanie so vstupnou diagnostikou

- **id:** `zaverecne-testovanie-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Porovnanie so vstupnou diagnostikou.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Porovnanie so vstupnou diagnostikou“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 11
- **Stav:** NEEDS_CONTENT

### 9.6 Vyhodnotenie progresu a ďalšie tréningové odporúčania

- **id:** `zaverecne-testovanie-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Vyhodnotenie progresu a ďalšie tréningové odporúčania.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Vyhodnotenie progresu a ďalšie tréningové odporúčania“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 11
- **Stav:** NEEDS_CONTENT

#### 9.6.1 Identifikácia zostávajúcich rezerv

- **id:** `zaverecne-testovanie-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Identifikácia zostávajúcich rezerv.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Identifikácia zostávajúcich rezerv“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

#### 9.6.2 Odporúčania pre ďalšie tréningové obdobie

- **id:** `zaverecne-testovanie-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Odporúčania pre ďalšie tréningové obdobie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Odporúčania pre ďalšie tréningové obdobie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

#### 9.6.3 Progres jednotlivých pohybových schopností

- **id:** `progres-vyhodnotenie-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Progres jednotlivých pohybových schopností.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progres jednotlivých pohybových schopností“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

#### 9.6.4 Telesná kompozícia

- **id:** `progres-vyhodnotenie-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Telesná kompozícia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Telesná kompozícia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

#### 9.6.5 Úprava plánu podľa dosiahnutých výsledkov

- **id:** `progres-vyhodnotenie-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Úprava plánu podľa dosiahnutých výsledkov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 4 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Úprava plánu podľa dosiahnutých výsledkov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

## Príloha A – Testovacie protokoly a hodnotiace tabuľky

- **id:** `priloha-testy`
- **Účel:** Podržať rozsiahle testovacie protokoly mimo krátkej kapitoly 4.
- **Očakávaný obsah:** Referenčné hodnoty a hodnotenie štyroch schopností. Zatiaľ placeholdery.
- **Hranice:** Krátky vstupný postup je kapitola 4. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Normy a dlhé protokoly. Osobné maximum človeka je 4.1 alebo 10.7.
- **Súvisiace:** 4, 11
- **Stav:** NEEDS_CONTENT

### A.1 Referenčné hodnoty a výkonnostné parametre

- **id:** `vstupna-diagnostika-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 11: Referenčné hodnoty a výkonnostné parametre.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 4. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Referenčné hodnoty a výkonnostné parametre“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

### A.2 Hodnotenie sily a relatívnej sily

- **id:** `vstupna-diagnostika-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 11: Hodnotenie sily a relatívnej sily.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 4. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hodnotenie sily a relatívnej sily“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

### A.3 Hodnotenie silovej vytrvalosti

- **id:** `vstupna-diagnostika-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 11: Hodnotenie silovej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 4. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hodnotenie silovej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

### A.4 Hodnotenie rýchlosti a dynamiky

- **id:** `vstupna-diagnostika-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 11: Hodnotenie rýchlosti a dynamiky.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 4. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hodnotenie rýchlosti a dynamiky“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

### A.5 Hodnotenie kondičnej vytrvalosti

- **id:** `vstupna-diagnostika-08`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 11: Hodnotenie kondičnej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 4. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hodnotenie kondičnej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

## Príloha B – Oficiálne technické pravidlá IFBB

- **id:** `priloha-ifbb`
- **Účel:** Mať odkazy na oficiálne technické pravidlá IFBB pri štandardoch v kapitole 3.
- **Očakávaný obsah:** Tri oficiálne dokumenty a veta, že sa pravidlá medzi cvikmi nezovšeobecňujú.
- **Hranice:** Opis prevedenia cviku ostáva v kapitole 3.2. Súťažný čas je kapitola 2.
- **Pravidlá zaraďovania:** Odkaz na oficiálny dokument. Parafráza, ktorá zjednotí švih všetkých cvikov, sem nepatrí.
- **Súvisiace:** 3.3, 2
- **Stav:** EXISTING

### B.1 Oficiálne dokumenty IFBB

- **id:** `priloha-ifbb-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly A: Oficiálne dokumenty IFBB.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Opis prevedenia cviku ostáva v kapitole 3.2. Súťažný čas je kapitola 2.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Oficiálne dokumenty IFBB“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** B
- **Stav:** EXISTING

## Príloha C – Katalóg doplnkových cvikov

- **id:** `priloha-cviky`
- **Účel:** Mať miesto pre katalóg doplnkových cvikov, keď bude zadaný.
- **Očakávaný obsah:** Placeholder. Náhrada mŕtveho ťahu drepom ostáva v 6.1.5.
- **Hranice:** Súťažných šesť cvikov je kapitola 3.
- **Pravidlá zaraďovania:** Doplnkový cvik mimo šiestich referenčných. Kým zoznam nie je, nevymýšľa sa.
- **Súvisiace:** 6.1, 3
- **Stav:** NEEDS_CONTENT

### C.1 Katalóg doplnkových cvikov

- **id:** `priloha-cviky-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly B: Katalóg doplnkových cvikov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažných šesť cvikov je kapitola 3.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Katalóg doplnkových cvikov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** C
- **Stav:** NEEDS_CONTENT

## Príloha D – Výživa a podpora športového výkonu

- **id:** `priloha-vyziva`
- **Účel:** Mať miesto pre rozsiahle tabuľky živín a suplementácie.
- **Očakávaný obsah:** Placeholder. Dávky sa nevymýšľajú.
- **Hranice:** Krátke praktické vety ostanú v kapitole 9.
- **Pravidlá zaraďovania:** Tabuľka alebo dlhý prehľad suplementov. Krátke odporúčanie ostáva v kapitole 9.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

### Výživa a podpora športového výkonu

- **id:** `sportova-vyziva`
- **Účel:** Dať praktickú výživu, ktorá podporuje výkon a regeneráciu, bez učebnicového rozsahu.
- **Očakávaný obsah:** Makroživiny, hydratácia, jedlo pred tréningom a po ňom, suplementácia, telesná kompozícia. Dávky sa nedopĺňajú, kým nie sú zadané.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 6. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text o jedle, pití a doplnkoch v službe tréningu. Protokol testu sem nepatrí.
- **Súvisiace:** 8, 8, D
- **Stav:** PARTIAL

#### D.1 Základy športovej výživy

- **id:** `sportova-vyziva-01`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Základy športovej výživy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 6. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy športovej výživy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.2 Bielkoviny, sacharidy a tuky

- **id:** `sportova-vyziva-02`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Bielkoviny, sacharidy a tuky.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 6. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Bielkoviny, sacharidy a tuky“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.3 Hydratácia

- **id:** `sportova-vyziva-03`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Hydratácia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 6. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hydratácia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.4 Výživa pred tréningom a po tréningu

- **id:** `sportova-vyziva-04`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Výživa pred tréningom a po tréningu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 6. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Výživa pred tréningom a po tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.5 Suplementácia

- **id:** `sportova-vyziva-06`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Suplementácia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 6. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Suplementácia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.6 Telesná kompozícia a úprava telesnej hmotnosti

- **id:** `sportova-vyziva-07`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Telesná kompozícia a úprava telesnej hmotnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 6. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Telesná kompozícia a úprava telesnej hmotnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** PARTIAL


### D.1 Rozšírené tabuľky a suplementácia

- **id:** `priloha-vyziva-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly C: Rozšírené tabuľky a suplementácia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátke praktické vety ostanú v kapitole 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Rozšírené tabuľky a suplementácia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** D
- **Stav:** NEEDS_CONTENT

## Príloha E – Odborný slovník

- **id:** `priloha-slovnik`
- **Účel:** Mať miesto pre odborný slovník programu.
- **Očakávaný obsah:** Placeholder. Jednotná terminológia, vrátane pojmu oddychová fáza, sa drží v celom dokumente.
- **Hranice:** Výklad schopnosti ostáva v kapitole, kde sa trénuje.
- **Pravidlá zaraďovania:** Heslo slovníka, nie nová metodika.
- **Súvisiace:** 5, 2
- **Stav:** NEEDS_CONTENT

### E.1 Odborný slovník

- **id:** `priloha-slovnik-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly D: Odborný slovník.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Výklad schopnosti ostáva v kapitole, kde sa trénuje.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Odborný slovník“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** E
- **Stav:** NEEDS_CONTENT

## Príloha F – Tréningové záznamy a pomocné tabuľky

- **id:** `priloha-zaznamy`
- **Účel:** Podržať pomocnú porovnávaciu tabuľku športov a miesto pre tréningové záznamy.
- **Očakávaný obsah:** Porovnanie dôrazu HYROX, CrossFit, trojboja, vzpierania, Gold a SpeedFIT. Záznamy zatiaľ placeholder, lebo zápis robí aplikácia.
- **Hranice:** Tabuľka je orientačné odborné hodnotenie, nie laboratórne meranie. Disciplína Gold a SpeedFIT je kapitola 2.
- **Pravidlá zaraďovania:** Pomocná tabuľka, ktorá by v úvode zdržala. Súťažné pravidlo sem nepatrí.
- **Súvisiace:** 1.3, 2, 11
- **Stav:** PARTIAL

### F.1 Porovnanie dôrazu športov a disciplín

- **id:** `priloha-zaznamy-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly E: Porovnanie dôrazu športov a disciplín.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Tabuľka je orientačné odborné hodnotenie, nie laboratórne meranie. Disciplína Gold a SpeedFIT je kapitola 2.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Porovnanie dôrazu športov a disciplín“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** F
- **Stav:** EXISTING

### F.2 Tréningové záznamy

- **id:** `priloha-zaznamy-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly E: Tréningové záznamy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Tabuľka je orientačné odborné hodnotenie, nie laboratórne meranie. Disciplína Gold a SpeedFIT je kapitola 2.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové záznamy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** F
- **Stav:** NEEDS_CONTENT

---

## Presun z verzie 2.0

| Pôvod | Nové miesto | Typ |
| --- | --- | --- |
| (pozri zálohu 2.0) | verzia 3.0, potom 4.0 | reštrukturalizácia |

| Verzia 3.0 (11 kapitol) | Verzia 4.0 (9 kapitol) | Typ |
| --- | --- | --- |
| Kapitola 7 podporná príprava | kapitola 8, vložená podpora jednotky | zrušenie hlavnej kapitoly, presun |
| Kapitola 9 výživa | príloha D | zrušenie hlavnej kapitoly, presun |
| Kapitola 8 regenerácia | kapitola 7 | prečíslovanie |
| Kapitola 10 plán | kapitola 8 | prečíslovanie |
| Kapitola 11 progres | kapitola 9 | prečíslovanie |

Pôvodné znenie pred verziou 4.0 je v `docs/training-program/backups/2026-12-16-pred-deviatkapitolovou/`.
Pred verziou 3.0: `docs/training-program/backups/2026-12-16-pred-restrukturalizaciou/`.
