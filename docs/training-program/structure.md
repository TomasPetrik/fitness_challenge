# Oficiálna štruktúra: program PROFESIONÁL

Tento súbor je **jediný zdroj pravdy** pre názvy, poradie, číslovanie, stabilné `id` a redakčné metadáta hlavných kapitol a podkapitol programu PROFESIONÁL.

Metadáta (účel, očakávaný obsah, hranice, pravidlá zaraďovania, súvisiace časti, stav) sú interné. Do `plan-profesional-2.html` sa nekopírujú ako odborný text pre čitateľa.

Obsahová mapa na ne odkazuje a neopakuje ich: [`docs/ai-control-system/CONTENT_ARCHITECTURE.md`](../ai-control-system/CONTENT_ARCHITECTURE.md).
Adaptívna tvorba plánu: [`TRAINING_PLAN_BUILDER.md`](TRAINING_PLAN_BUILDER.md).
Odvodený HTML index: [`apps/marketing/plan-profesional-2.structure.md`](../../apps/marketing/plan-profesional-2.structure.md).

**Verzia štruktúry:** 4.4 (2026-12-20) — vstupné testovanie je kapitola 2, personalizovaný plán kapitola 3, disciplína kapitola 4, cviky kapitola 5, základy kapitola 6, piliere kapitola 7, štruktúra jednotky kapitola 8. Kapitoly 1 a 9 ostali. Predošlá verzia 4.3 (2026-12-18).
**Doplnok 2026-12-20:** pribudla podkapitola 2.2.3 (`vstupna-diagnostika-13`) a výstupné tabuľky 3.1.1–3.1.5 na výslovný pokyn.
**Doplnok 2026-12-20:** pribudla podkapitola 3.7.3 (`periodizacia-12`) na výslovný pokyn.
**Schválenie:** 9 hlavných kapitol a prílohy A–F (nahrádza verziu 3.0 s 11 kapitolami; tá zasa verziu 2.0 s 18 kapitolami)

Stav obsahu: `EXISTING` | `PARTIAL` | `NEEDS_CONTENT` | `NEEDS_REVIEW`.

Reštrukturalizácia 2026-12-16 neoznačuje presunutý ani novo zosúladený text triedou `ai-change`. Ďalšia obsahová úprava sa riadi [WORKFLOW.md](../ai-control-system/WORKFLOW.md).

---

## Hlavné kapitoly

| # | `id` | Názov |
| ---: | --- | --- |
| 1 | `uvod-filozofia` | Úvod a filozofia tréningového programu |
| 2 | `vstupna-diagnostika` | Vstupné testovanie a stanovenie tréningovej úrovne |
| 3 | `personalizovany-plan` | Personalizovaný tréningový plán PROFESIONÁL |
| 4 | `system-preverovania-vykonnosti-sportovca` | Fitness Challenge – športová disciplína |
| 5 | `referencne-cviky` | Referenčné cviky a technika ich prevedenia |
| 6 | `zaklady-pripravy` | Základy športového tréningu a riadenie záťaže |
| 7 | `styri-piliere` | Štyri hlavné piliere tréningového programu |
| 8 | `podporna-priprava` | Štruktúra tréningovej jednotky |
| 9 | `progres-vyhodnotenie` | Regenerácia a sledovanie progresu |
| A | `priloha-testy` | Príloha A – Testovacie protokoly a hodnotiace tabuľky |
| B | `priloha-ifbb` | Príloha B – Oficiálne technické pravidlá IFBB |
| C | `priloha-cviky` | Príloha C – Katalóg doplnkových cvikov |
| D | `priloha-vyziva` | Príloha D – Výživa a podpora športového výkonu |
| E | `priloha-slovnik` | Príloha E – Odborný slovník |
| F | `priloha-zaznamy` | Príloha F – Tréningové záznamy a pomocné tabuľky |

Kotva formulára je samotná sekcia `personalizovany-plan`. Štruktúra tréningovej jednotky je kapitola 8 (`podporna-priprava`). Regenerácia (`regeneracia-unava`) je v kapitole 9 spolu so sledovaním progresu, nie ako samostatná hlavná kapitola. Výživa nie je hlavná kapitola; obsah je príloha D (`sportova-vyziva-*` kotvy v HTML). Staršie `id`, ktoré už nie sú nadpismi, ostávajú v HTML ako prázdne kotvy, aby sa nerozbili odkazy: `uvod-filozofia-02`, `uvod-filozofia-05`, `system-preverovania-vykonnosti-sportovca-04`, `system-preverovania-vykonnosti-sportovca-05`, `system-preverovania-vykonnosti-sportovca-07`, `system-preverovania-vykonnosti-sportovca-08`, `system-preverovania-vykonnosti-sportovca-10`, `vstupna-diagnostika-02`, `psychicka-priprava-01`, `zaklady-pripravy-03`, `zaklady-pripravy-06`, `zaklady-pripravy-07`, `silova-vytrvalost-02`, `mobilita-prevencia`, `regeneracia-unava-06`, `sportova-vyziva-05`, `sportova-vyziva-08`, `periodizacia`, `psychicka-priprava`, `zaverecne-testovanie`.

Zachované `id` modulov a formulára, nie sú kapitoly: `sila`, `emom`, `kardio`, `speedfit`, `simulacia`, `plan-strength`, `plan-emom`, `plan-speed`, `plan-sim`, `plan-sprint`, `plan-tempo`.

---

## 1. Úvod a filozofia tréningového programu

- **id:** `uvod-filozofia`
- **Účel:** Usadiť program PROFESIONÁL: čo je, na ktorých štyroch pilieroch stojí a aká je hranica zodpovednosti.
- **Očakávaný obsah:** Predstavenie, štyri piliere bez opakovania, komplexný rozvoj, krátke použitie dokumentu a aplikácie, bezpečnosť.
- **Hranice:** Metodika cvikov je kapitola 5. Disciplína je kapitola 4. Rozvrh je kapitola 3. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého zmysel je prečo program existuje a ako k nemu pristupovať. Návod, ako cvičiť, ide do kapitoly 7 alebo 8.
- **Súvisiace:** 4, 5.1, 7, 3, F
- **Stav:** EXISTING

### 1.1 Predstavenie tréningového programu PROFESIONÁL

- **id:** `uvod-filozofia-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Predstavenie tréningového programu PROFESIONÁL.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 5. Disciplína je kapitola 4. Rozvrh je kapitola 3. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Predstavenie tréningového programu PROFESIONÁL“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

### 1.2 Štyri hlavné piliere fyzickej zdatnosti

- **id:** `uvod-filozofia-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Štyri hlavné piliere fyzickej zdatnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 5. Disciplína je kapitola 4. Rozvrh je kapitola 3. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Štyri hlavné piliere fyzickej zdatnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

### 1.3 Komplexný rozvoj a prepojenie pohybových schopností

- **id:** `uvod-filozofia-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Komplexný rozvoj a prepojenie pohybových schopností.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 5. Disciplína je kapitola 4. Rozvrh je kapitola 3. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Komplexný rozvoj a prepojenie pohybových schopností“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

### 1.4 Ako používať dokument a aplikáciu

- **id:** `uvod-filozofia-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Ako používať tréningový program a aplikáciu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 5. Disciplína je kapitola 4. Rozvrh je kapitola 3. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Ako používať tréningový program a aplikáciu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

### 1.5 Očakávania, zodpovednosť a bezpečnosť

- **id:** `uvod-filozofia-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 1: Očakávania, zodpovednosť a bezpečnosť.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika cvikov je kapitola 5. Disciplína je kapitola 4. Rozvrh je kapitola 3. Výživa je príloha D. Porovnanie iných športov je príloha F.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Očakávania, zodpovednosť a bezpečnosť“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 1
- **Stav:** EXISTING

## 2. Vstupné testovanie a stanovenie tréningovej úrovne

- **id:** `vstupna-diagnostika`
- **Účel:** Získať vstupné údaje o výkonnosti, stanoviť východiskové hodnoty a nastaviť záťaž pre plán v kapitole 3.
- **Očakávaný obsah:** Účel a anamnéza, silové 3–5RM a silová vytrvalosť (Gold cviky, EMOM), vyhodnotenie a záťaž pre kapitolu 3. Rozšírené protokoly sú príloha A.
- **Hranice:** Časový formát súťaže je kapitola 4.4. Priebežné sledovanie a záver programu sú kapitola 9. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v 3.1.
- **Pravidlá zaraďovania:** Text o vstupnom stave konkrétneho človeka. Opakovaný test v príprave nie je táto kapitola.
- **Súvisiace:** 4.4, 3, 9, A
- **Stav:** PARTIAL

### 2.1 Účel vstupného testovania

- **id:** `vstupna-diagnostika-01`
- **Účel:** Vysvetliť účel vstupného testovania a aké údaje sa získavajú pred programom PROFESIONÁL.
- **Očakávaný obsah:** Účel testovania, zoznam vstupných údajov o športovcovi, využitie pri príprave a záťaži.
- **Hranice:** Časový formát súťaže je kapitola 4.4. Priebežné sledovanie a záver programu sú kapitola 9. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v 3.1.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Účel vstupného testovania“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2, 3
- **Stav:** PASS

### 2.2 Testovanie výkonnosti a stanovenie vstupných hodnôt

- **id:** `vstupna-diagnostika-03`
- **Účel:** Opísať, čo sa testuje pred programom a aké typy vstupných výkonnostných hodnôt sa zaznamenávajú.
- **Očakávaný obsah:** Dve časti (3–5RM s odhadom 1RM a 80 %; silová vytrvalosť s delením podľa programu a samostatný overovací EMOM na cvik). Jednotné podmienky testu.
- **Hranice:** Časový formát súťaže je kapitola 4.4. Priebežné sledovanie a záver programu sú kapitola 9. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v 3.1.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Testovanie výkonnosti a stanovenie vstupných hodnôt“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2, 5, 7, 3, A
- **Stav:** PASS

#### 2.2.1 A. Testovanie maximálnej sily

- **id:** `vstupna-diagnostika-11`
- **Účel:** Protokol 3–5RM, odhad 1RM, 80 % záťaž a príklad pre zhyby, dipy, mŕtvy ťah a drep.
- **Očakávaný obsah:** Cviky, referenčná tabuľka percent 1RM, výpočty, príkladová tabuľka.
- **Hranice:** Časový formát súťaže je kapitola 4.4. Priebežné sledovanie a záver programu sú kapitola 9. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v 3.1.
- **Pravidlá zaraďovania:** Text o silovom vstupnom teste pod 2.2.
- **Súvisiace:** 8.2, 2.1
- **Stav:** PASS

#### 2.2.2 B. Testovanie silovej vytrvalosti

- **id:** `vstupna-diagnostika-12`
- **Účel:** Vstupné testy Gold cvikov a referenčné počty pre päťminútový EMOM.
- **Očakávaný obsah:** Tabuľka testov a deliteľov (pravidlo programu), príklad referencie, samostatný päťminútový overovací EMOM na každý cvik.
- **Hranice:** Časový formát súťaže je kapitola 4. Priebežné sledovanie je kapitola 9.
- **Pravidlá zaraďovania:** Text o silovo-vytrvalostnom vstupnom teste pod 2.2.
- **Súvisiace:** 8.2, 5, 2.2
- **Stav:** PASS

#### 2.2.3 C. Testovanie rýchlosti

- **id:** `vstupna-diagnostika-13`
- **Účel:** Vstupný test SpeedFIT ako východiskový čas na porovnanie v 9.10.
- **Očakávaný obsah:** Devil Press, Pull-Ups a Lunges po 10 technicky správnych opakovaní, meraný čas, jeden pokus po úplnom zotavení.
- **Hranice:** Súťažný formát SpeedFIT je kapitola 4.3. Dávka tréningu je 7.3.6. Záverečné porovnanie je 9.10.
- **Pravidlá zaraďovania:** Text o vstupnom teste rýchlosti pod 2.2.
- **Súvisiace:** 4.3, 2.2, 9.10
- **Stav:** EXISTING

### 2.3 Vyhodnotenie výsledkov a stanovenie východiskových hodnôt

- **id:** `vstupna-diagnostika-09`
- **Účel:** Prepojiť výsledky testu s úrovňou záťaže a zadaním do plánu v kapitole 3.
- **Očakávaný obsah:** Zhrnutie výsledkov, odrážky vyhodnotenia, nastavenie blokov, odkaz na kapitolu 3.
- **Hranice:** Časový formát súťaže je kapitola 4.4. Priebežné sledovanie a záver programu sú kapitola 9. Konkrétne maximá, ktoré menia tabuľky, sa zadávajú v 3.1.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Vyhodnotenie výsledkov a nastavenie tréningovej záťaže“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2, 3
- **Stav:** PASS

## 3. PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN PROFESIONÁL

- **id:** `personalizovany-plan`
- **Účel:** Byť praktickým jadrom programu: ako vznikne osobný plán, ako sa týždeň skladá, ako rastie záťaž a ako prejde do súťažnej prípravy.
- **Očakávaný obsah:** Charakteristika, tvorba, frekvencia, sedemdňový týždeň silovej fázy (dva varianty), komplexnej fázy a posledného mesiaca, moduly, fázy 1 až 4 a viac mesiacov, formulár maxím, použitie v aplikácii, simulácia 1:00 / 1:00 až 2:00 / 2:00 a súťažný režim.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text o tom, kedy sa práca v týždni robí, ako sa čísla posúvajú a ako vyzerá súťažné obdobie. Nové tréningové parametre sa nevymýšľajú.
- **Súvisiace:** 6, 7, 8, 9
- **Stav:** PARTIAL

### 3.1 Zostav si tréningový plán

- **id:** `periodizacia-09`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Prispôsobovanie plánu individuálnej výkonnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Prispôsobovanie plánu individuálnej výkonnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** NEEDS_CONTENT


#### 3.1.1 Silový tréning

- **id:** `personalizovany-plan-sila`
- **Účel:** Ukázať výstup kalkulačky pre silový tréning.
- **Očakávaný obsah:** Štart 80 % 1RM, týždenný rast, strop 90 %, odľahčenie každý štvrtý týždeň silovej fázy. Maximá idú ako 1RM alebo ako test 3–5RM.
- **Hranice:** Metodika sily je kapitola 7. Technika je kapitola 5.
- **Pravidlá zaraďovania:** Tabuľka silového výstupu pod 3.1.
- **Súvisiace:** 3.1, 7.1
- **Stav:** EXISTING

#### 3.1.2 EMOM

- **id:** `personalizovany-plan-emom`
- **Účel:** Ukázať výstup kalkulačky pre EMOM.
- **Očakávaný obsah:** Týždenné cviky a opakovania v poradí EMOM, dĺžka bloku a záťaž. Cviky pribúdajú ako v simulácii.
- **Hranice:** Metodika EMOM je 7.2.4.
- **Pravidlá zaraďovania:** Tabuľka EMOM výstupu pod 3.1.
- **Súvisiace:** 3.1, 7.2.4
- **Stav:** EXISTING

#### 3.1.3 Simulácia Gold

- **id:** `personalizovany-plan-sim`
- **Účel:** Ukázať týždennú simuláciu z kalkulačky.
- **Očakávaný obsah:** Počet cvikov 3 až 6, čas 1:00 / 1:00 až 2:00 / 2:00, pravidlá poradia.
- **Hranice:** Súťažný formát je kapitola 4. Pravidlá výberu cvikov sú aj v 3.9.1.
- **Pravidlá zaraďovania:** Tabuľka simulácie pod 3.1.
- **Súvisiace:** 3.1, 3.9.1
- **Stav:** EXISTING

#### 3.1.4 SpeedFIT

- **id:** `personalizovany-plan-speed`
- **Účel:** Ukázať týždenné počty SpeedFIT z kalkulačky.
- **Očakávaný obsah:** Devil Press / zhyby / výpady od 6/5/4 do 10/8/5.
- **Hranice:** Súťažný SpeedFIT je kapitola 4. Metodika je 7.3.
- **Pravidlá zaraďovania:** Tabuľka SpeedFIT výstupu pod 3.1.
- **Súvisiace:** 3.1, 7.3.6
- **Stav:** EXISTING

#### 3.1.5 Cardio

- **id:** `personalizovany-plan-cardio`
- **Účel:** Ukázať týždenné šprinty a tempo z kalkulačky.
- **Očakávaný obsah:** Šprintové okno 3:00 až 2:00 a tempo 15 až 30 s. Ľahké kardio v druhej zóne tabuľku nemá.
- **Hranice:** Metodika kondície je 7.4.
- **Pravidlá zaraďovania:** Tabuľky intervalov pod 3.1.
- **Súvisiace:** 3.1, 7.4.4
- **Stav:** EXISTING


### 3.2 Charakteristika individuálneho plánu a zodpovednosť športovca

- **id:** `periodizacia-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Charakteristika personalizovaného tréningového plánu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Charakteristika personalizovaného tréningového plánu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** PARTIAL

#### 3.2.1 Disciplína a návyky pri dodržaní plánu

- **id:** `psychicka-priprava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Disciplína a návyky pri dodržaní plánu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Disciplína a návyky pri dodržaní plánu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.2
- **Stav:** NEEDS_CONTENT

### 3.3 Tvorba individuálneho tréningového plánu

- **id:** `periodizacia-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Tvorba individuálneho tréningového plánu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tvorba individuálneho tréningového plánu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

### 3.4 Tréningový rozvrh a frekvencia

- **id:** `periodizacia-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Tréningový rozvrh a frekvencia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningový rozvrh a frekvencia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

### 3.5 Štruktúra tréningového týždňa

- **id:** `periodizacia-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Štruktúra tréningového týždňa.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Štruktúra tréningového týždňa“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** NEEDS_CONTENT

### 3.6 Zaradenie tréningových modulov

- **id:** `periodizacia-10`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Tréningové moduly a ich zaradenie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové moduly a ich zaradenie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

### 3.7 Progresia a periodizácia tréningového plánu

- **id:** `periodizacia-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Progresia tréningovej záťaže.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia tréningovej záťaže“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

#### 3.7.1 Tréningové fázy

- **id:** `periodizacia-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Tréningové fázy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové fázy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.7
- **Stav:** EXISTING

#### 3.7.2 Regulačné a odľahčovacie obdobia

- **id:** `periodizacia-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Regulačné a odľahčovacie obdobia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Regulačné a odľahčovacie obdobia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.7
- **Stav:** NEEDS_CONTENT

#### 3.7.3 Orientačný progres: kedy záťaž len udržiavaš

- **id:** `periodizacia-12`
- **Účel:** Povedať, že týždenné čísla sú orientačné a kedy záťaž len udržiavaš namiesto ďalšieho zvyšovania.
- **Očakávaný obsah:** Orientačný charakter tabuliek, spomalenie prírastkov, opakovanie predchádzajúceho týždňa, udržiavanie a zníženie na predošlú úroveň, prednosť intenzity pred objemom pri udržiavaní, súťažné čísla ako cieľ.
- **Hranice:** Odľahčovací týždeň ostáva v 3.7.2. Fázy prípravy ostávajú v 3.7.1. Týždenné tabuľky ostávajú v 3.1. Regenerácia ako princíp je kapitola 9.
- **Pravidlá zaraďovania:** Text o tom, kedy už záťaž nezvyšuješ a len ju držíš. Odľahčenie ako plánovaný týždeň patrí do 3.7.2.
- **Súvisiace:** 3.1, 3.7, 3.7.2
- **Stav:** EXISTING

### 3.8 Používanie plánu v mobilnej aplikácii

- **id:** `periodizacia-08`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Praktické používanie plánu v mobilnej aplikácii.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Praktické používanie plánu v mobilnej aplikácii“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** PARTIAL

### 3.9 Súťažná príprava a súťažný režim

- **id:** `sutazny-rezim`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Súťažná príprava a súťažný režim.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Súťažná príprava a súťažný režim“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

#### 3.9.1 Simulácia Fitness Challenge

- **id:** `periodizacia-11`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Postup simulácie Fitness Challenge.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Postup simulácie Fitness Challenge“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** EXISTING

#### 3.9.2 Špecifická príprava na súťaž

- **id:** `sutazny-rezim-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Špecifická príprava na Fitness Challenge.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Špecifická príprava na Fitness Challenge“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** EXISTING

##### 3.9.2.1 Charakter súťažného obdobia

- **id:** `sutazny-rezim-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Charakter súťažného obdobia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Charakter súťažného obdobia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** NEEDS_CONTENT

##### 3.9.2.2 Nácvik súťažných štandardov

- **id:** `sutazny-rezim-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Nácvik súťažných štandardov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Nácvik súťažných štandardov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** EXISTING

#### 3.9.3 Úprava tréningu pred súťažou

- **id:** `sutazny-rezim-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Úprava tréningu pred súťažou.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Úprava tréningu pred súťažou“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** EXISTING

#### 3.9.4 Súťažné tempo a rozloženie výkonu

- **id:** `sutazny-rezim-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Súťažné tempo a rozloženie výkonu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Súťažné tempo a rozloženie výkonu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** NEEDS_CONTENT

#### 3.9.5 Mentálna príprava, koncentrácia a zvládanie tlaku

- **id:** `psychicka-priprava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Koncentrácia a mentálna príprava.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Koncentrácia a mentálna príprava“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** NEEDS_CONTENT

##### 3.9.5.1 Stres a zvládanie tlaku

- **id:** `psychicka-priprava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Stres a zvládanie tlaku.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Stres a zvládanie tlaku“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** NEEDS_CONTENT

##### 3.9.5.2 Psychická odolnosť pri vysokointenzívnom výkone

- **id:** `psychicka-priprava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Psychická odolnosť pri vysokointenzívnom výkone.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Psychická odolnosť pri vysokointenzívnom výkone“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** NEEDS_CONTENT

#### 3.9.6 Príprava medzi disciplínami

- **id:** `sutazny-rezim-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Príprava medzi disciplínami.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Príprava medzi disciplínami“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** EXISTING

#### 3.9.7 Záverečná príprava a súťažný režim

- **id:** `sutazny-rezim-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 3: Záverečná príprava a súťažný režim.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Metodika piliera ostáva v kapitole 7. Technika je kapitola 5. Regenerácia ako princíp je kapitola 9. Formulár `#personalizovany-plan` ostáva v tejto kapitole, lebo naň počúva stránka.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Záverečná príprava a súťažný režim“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3.9
- **Stav:** EXISTING

## 4. Fitness Challenge – ŠPORTOVÁ DISCIPLÍNA

- **id:** `system-preverovania-vykonnosti-sportovca`
- **Účel:** Opísať Fitness Challenge Gold a SpeedFIT ako súťažné disciplíny a odlíšiť ich od tréningového režimu.
- **Očakávaný obsah:** Charakteristika, Gold, SpeedFIT, súťažné poradie, časové limity 2:00 / 2:00 a približne 22 minút, tréningový postup 1:00 / 1:00 až 2:00 / 2:00.
- **Hranice:** Technika platného opakovania je kapitola 5 a príloha B. Týždenná simulácia je kapitola 3.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text o formáte disciplíny a o rozdiele súťaže a tréningu. Prevedenie jedného cviku ide do kapitoly 5.
- **Súvisiace:** 5, 4.2, B
- **Stav:** PARTIAL

### 4.1 Charakteristika športovej disciplíny

- **id:** `system-preverovania-vykonnosti-sportovca-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: Charakteristika športovej disciplíny.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 5 a príloha B. Týždenná simulácia je kapitola 3.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Charakteristika športovej disciplíny“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 4
- **Stav:** EXISTING

### 4.2 Fitness Challenge Gold – silovo-vytrvalostná disciplína

- **id:** `system-preverovania-vykonnosti-sportovca-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: Fitness Challenge Gold – silovo-vytrvalostná disciplína.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 5 a príloha B. Týždenná simulácia je kapitola 3.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Fitness Challenge Gold – silovo-vytrvalostná disciplína“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 4
- **Stav:** EXISTING

### 4.3 SpeedFIT – rýchlostná disciplína

- **id:** `system-preverovania-vykonnosti-sportovca-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: SpeedFIT – rýchlostná disciplína.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 5 a príloha B. Týždenná simulácia je kapitola 3.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „SpeedFIT – rýchlostná disciplína“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 4
- **Stav:** EXISTING

### 4.4 Súťažný systém, poradie stanovíšť a časové limity

- **id:** `system-preverovania-vykonnosti-sportovca-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: Súťažný systém, poradie stanovíšť a časové limity.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 5 a príloha B. Týždenná simulácia je kapitola 3.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Súťažný systém, poradie stanovíšť a časové limity“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 4
- **Stav:** EXISTING

### 4.5 Súťažné pravidlá a formát disciplín

- **id:** `system-preverovania-vykonnosti-sportovca-09`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 4: Súťažné pravidlá a formát disciplín.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika platného opakovania je kapitola 5 a príloha B. Týždenná simulácia a rozdiel tréningového a súťažného režimu sú kapitola 3.9. Tréningový modul Speed Fit v aplikácii môže mať iné počty pokusov než súťažných desať.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Súťažné pravidlá a formát disciplín“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 4
- **Stav:** EXISTING

## 5. Referenčné cviky a technika ich prevedenia

- **id:** `referencne-cviky`
- **Účel:** Dať techniku šiestich referenčných cvikov a oficiálne štandardy IFBB bez zovšeobecnenia medzi cvikmi.
- **Očakávaný obsah:** Svalová tabuľka, šesť cvikov, obrazové placeholdery, štandardy IFBB, tréningové poradie.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorý určuje platné opakovanie alebo zapojené svaly. Organizácia stanovišť ostáva v kapitole 4.
- **Súvisiace:** 4.4, B
- **Stav:** PARTIAL

### 5.1 Prehľad referenčných cvikov a ich pohybových nárokov

- **id:** `referencne-cviky-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Súhrnná analýza zapojených svalových skupín.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Súhrnná analýza zapojených svalových skupín“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** EXISTING

### 5.2 Technika cvikov

- **id:** `referencne-cviky-08`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Technika cvikov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Technika cvikov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** EXISTING

#### 5.2.1 Pull-Ups – zhyby na hrazde

- **id:** `referencne-cviky-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Pull-Ups – zhyby na hrazde.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Pull-Ups – zhyby na hrazde“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5.2
- **Stav:** PARTIAL

#### 5.2.2 Kettlebell Squat & Pull – drep s kettlebellom a príťahom

- **id:** `referencne-cviky-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Kettlebell Squat & Pull – drep s kettlebellom a príťahom.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Kettlebell Squat & Pull – drep s kettlebellom a príťahom“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5.2
- **Stav:** PARTIAL

#### 5.2.3 Dips – kľuky na bradlách

- **id:** `referencne-cviky-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Dips – kľuky na bradlách.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Dips – kľuky na bradlách“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5.2
- **Stav:** PARTIAL

#### 5.2.4 Walking Lunges – chôdza vo výpadoch

- **id:** `referencne-cviky-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Walking Lunges – chôdza vo výpadoch.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Walking Lunges – chôdza vo výpadoch“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5.2
- **Stav:** PARTIAL

#### 5.2.5 Toes to Bar – zdvihy špičiek k hrazde

- **id:** `referencne-cviky-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Toes to Bar – zdvihy špičiek k hrazde.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Toes to Bar – zdvihy špičiek k hrazde“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5.2
- **Stav:** PARTIAL

#### 5.2.6 Devil Press – kombinovaný celotelový cvik s jednoručkami

- **id:** `referencne-cviky-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Devil Press – kombinovaný celotelový cvik s jednoručkami.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Devil Press – kombinovaný celotelový cvik s jednoručkami“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5.2
- **Stav:** PARTIAL

### 5.3 Súťažné technické štandardy IFBB

- **id:** `referencne-cviky-09`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Oficiálne technické štandardy IFBB.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Oficiálne technické štandardy IFBB“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** EXISTING

### 5.4 Poradie cvikov v tréningovej príprave

- **id:** `referencne-cviky-10`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 5: Poradie cvikov v tréningovej príprave.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažný formát a časy sú kapitola 4. Dávka modulu je kapitola 7. Pravidlá Pull-Ups a Dips o švihu sa neprenášajú na Toes to Bar.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Poradie cvikov v tréningovej príprave“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 5
- **Stav:** PARTIAL

## 6. Základy športového tréningu a riadenie záťaže

- **id:** `zaklady-pripravy`
- **Účel:** Ponechať len princípy potrebné na pochopenie záťaže: adaptáciu, parametre, RIR a RPE a energetické systémy.
- **Očakávaný obsah:** Úvod ku štyrom pilierom, princípy tréningu, adaptácia, parametre záťaže, intenzita a objem s odkazom na kapitoly 7 a 8, RIR a RPE. Energetické systémy až po zdroji v registri.
- **Hranice:** Dávka jedného piliera je kapitola 7. Fázy a týždeň sú kapitola 3. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorý vysvetľuje, čo je záťaž a ako sa riadi intenzita. Konkrétna séria cviku ide do piliera.
- **Súvisiace:** 7, 3
- **Stav:** PARTIAL

### 6.1 Základné princípy športového tréningu

- **id:** `zaklady-pripravy-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 6: Základné princípy športového tréningu.
- **Očakávaný obsah:** Účel tréningovej jednotky a princípy špecifickosti, postupného zvyšovania záťaže, individualizácie a pravidelnosti s regeneráciou.
- **Hranice:** Dávka jedného piliera je kapitola 7. Fázy a týždeň sú kapitola 3. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základné princípy športového tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** EXISTING

### 6.2 Adaptácia organizmu na tréning

- **id:** `zaklady-pripravy-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 6: Adaptácia organizmu na tréning.
- **Očakávaný obsah:** Tréning ako podnet, sledovanie vývoja výkonu a prehodnotenie záťaže pri hromadení únavy. Bez nových fyziologických citácií.
- **Hranice:** Dávka jedného piliera je kapitola 7. Fázy a týždeň sú kapitola 3. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Adaptácia organizmu na tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** EXISTING

### 6.3 Tréningová záťaž a jej riadenie

- **id:** `zaklady-pripravy-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 6: Tréningová záťaž a jej parametre.
- **Očakávaný obsah:** Definícia tréningovej záťaže a parametre intenzita, objem, frekvencia, oddych a hustota. Konkrétne dávky pilierov ostávajú v kapitole 7.
- **Hranice:** Dávka jedného piliera je kapitola 7. Fázy a týždeň sú kapitola 3. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningová záťaž a jej parametre“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** EXISTING

### Intenzita, objem, frekvencia a oddych

- **id:** `zaklady-pripravy-08`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 6: Intenzita, objem, frekvencia a oddych.
- **Očakávaný obsah:** Ako sa tieto parametre líšia pri sile, silovej vytrvalosti a kondícii. Konkrétne nastavenie je v kapitole 7, rozloženie týždňa v kapitole 3.
- **Hranice:** Dávka jedného piliera je kapitola 7. Fázy a týždeň sú kapitola 3. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text patrí do 4.3. Samostatný nadpis v pláne nie je. `id` ostáva ako kotva.
- **Súvisiace:** 6
- **Stav:** EXISTING

### 6.4 RIR a RPE – riadenie intenzity

- **id:** `silova-priprava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 6: RIR a RPE – riadenie intenzity.
- **Očakávaný obsah:** Význam RIR a RPE, príklady RIR 0–2 a odkaz na praktické použitie v kapitole 7.
- **Hranice:** Dávka jedného piliera je kapitola 7. Fázy a týždeň sú kapitola 3. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „RIR a RPE – riadenie intenzity“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** EXISTING

### 6.5 Energetické nároky Fitness Challenge – stručný prehľad

- **id:** `zaklady-pripravy-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 6: Energetické systémy a ich význam pri Fitness Challenge.
- **Očakávaný obsah:** Odklad výkladu, kým nie je vhodný zdroj v registri literatúry. Bez fyziologických tvrdení.
- **Hranice:** Dávka jedného piliera je kapitola 7. Fázy a týždeň sú kapitola 3. Nevymýšľať fyziológiu, kým nie je v registri zdrojov.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Energetické systémy a ich význam pri Fitness Challenge“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 6
- **Stav:** NEEDS_CONTENT

## 7. Štyri hlavné piliere tréningového programu

- **id:** `styri-piliere`
- **Účel:** Rozvinúť štyri piliere programu a ukázať, ako ich spúšťajú moduly SILA, EMOM, SpeedFIT a Cardio.
- **Očakávaný obsah:** Sila, silová vytrvalosť vrátane EMOM, rýchlosť a dynamika vrátane výbušnosti, kondičná vytrvalosť, prepojenie, moduly aplikácie. Konkrétne počty, ktoré v texte boli, ostávajú.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorý učí, ako rozvíjať jednu zo štyroch schopností alebo ako modul v aplikácii túto prácu spúšťa.
- **Súvisiace:** 5, 2, 3
- **Stav:** PARTIAL

### 7.1 Sila – metodika a tréningové využitie

- **id:** `silova-priprava`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Sila – metodika a tréningové využitie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Sila – metodika a tréningové využitie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** EXISTING

#### 7.1.1 Základy silového tréningu

- **id:** `silova-priprava-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Základy silového tréningu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy silového tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.1
- **Stav:** NEEDS_CONTENT

#### 7.1.2 Maximálna a relatívna sila

- **id:** `silova-priprava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Maximálna a relatívna sila.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Maximálna a relatívna sila“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.1
- **Stav:** EXISTING

#### 7.1.3 Metódy silového tréningu

- **id:** `silova-priprava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Metódy silového tréningu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Metódy silového tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.1
- **Stav:** NEEDS_CONTENT

#### 7.1.4 Tréningové parametre a dávkovanie

- **id:** `silova-priprava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Tréningové parametre a dávkovanie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové parametre a dávkovanie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.1
- **Stav:** EXISTING

#### 7.1.5 Výber a účel doplnkových silových cvičení

- **id:** `silova-priprava-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Výber a technika doplnkových silových cvičení.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Výber a technika doplnkových silových cvičení“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.1
- **Stav:** EXISTING

#### 7.1.6 Progresia a rozvoj sily

- **id:** `silova-priprava-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Progresia a rozvoj sily.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia a rozvoj sily“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.1
- **Stav:** EXISTING

### 7.2 Silová vytrvalosť – metodika a tréningové využitie

- **id:** `silova-vytrvalost`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Silová vytrvalosť – metodika a tréningové využitie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Silová vytrvalosť – metodika a tréningové využitie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** PARTIAL

#### 7.2.1 Základy silovej vytrvalosti

- **id:** `silova-vytrvalost-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Základy silovej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy silovej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.2
- **Stav:** NEEDS_CONTENT

#### 7.2.2 Metódy rozvoja silovej vytrvalosti

- **id:** `silova-vytrvalost-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Metódy rozvoja silovej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Metódy rozvoja silovej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.2
- **Stav:** NEEDS_CONTENT

#### 7.2.3 Intervalové a opakované zaťaženie

- **id:** `silova-vytrvalost-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Intervalové a opakované zaťaženie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Intervalové a opakované zaťaženie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.2
- **Stav:** EXISTING

#### 7.2.4 EMOM – metodika

- **id:** `silova-vytrvalost-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: EMOM – metodika.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „EMOM – metodika“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.2
- **Stav:** EXISTING

#### 7.2.5 Progresia silovej vytrvalosti

- **id:** `silova-vytrvalost-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Progresia silovej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia silovej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.2
- **Stav:** EXISTING

### 7.3 Rýchlosť a dynamika – metodika a tréningové využitie

- **id:** `dynamika-vybuchnost`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Rýchlosť a dynamika – metodika a tréningové využitie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Rýchlosť a dynamika – metodika a tréningové využitie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** PARTIAL

#### 7.3.1 Základy dynamiky a výbušnosti

- **id:** `dynamika-vybuchnost-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Základy dynamiky a výbušnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy dynamiky a výbušnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.3
- **Stav:** NEEDS_CONTENT

#### 7.3.2 Metódy rozvoja výbušnosti

- **id:** `dynamika-vybuchnost-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Metódy rozvoja výbušnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Metódy rozvoja výbušnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.3
- **Stav:** NEEDS_CONTENT

#### 7.3.3 Plyometrický tréning

- **id:** `dynamika-vybuchnost-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Plyometrický tréning.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Plyometrický tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.3
- **Stav:** NEEDS_CONTENT

#### 7.3.4 Rýchlostná a akceleračná príprava

- **id:** `dynamika-vybuchnost-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Rýchlostná a akceleračná príprava.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Rýchlostná a akceleračná príprava“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.3
- **Stav:** NEEDS_CONTENT

#### 7.3.5 Dynamické prevedenie referenčných pohybov

- **id:** `dynamika-vybuchnost-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Dynamické prevedenie referenčných pohybov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Dynamické prevedenie referenčných pohybov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.3
- **Stav:** NEEDS_CONTENT

#### 7.3.6 Progresia rýchlosti a dynamiky

- **id:** `dynamika-vybuchnost-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Progresia rýchlosti a dynamiky.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia rýchlosti a dynamiky“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.3
- **Stav:** EXISTING

### 7.4 Kondičná vytrvalosť – metodika a tréningové využitie

- **id:** `kondicna-priprava`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Kondičná vytrvalosť – metodika a tréningové využitie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Kondičná vytrvalosť – metodika a tréningové využitie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** EXISTING

#### 7.4.1 Základy kondičnej prípravy

- **id:** `kondicna-priprava-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Základy kondičnej prípravy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy kondičnej prípravy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.4
- **Stav:** EXISTING

#### 7.4.2 Aeróbny tréning

- **id:** `kondicna-priprava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Aeróbny tréning.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Aeróbny tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.4
- **Stav:** EXISTING

#### 7.4.3 Anaeróbna kapacita a energetické systémy

- **id:** `kondicna-priprava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Anaeróbna kapacita a vysokointenzívny tréning.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Anaeróbna kapacita a vysokointenzívny tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.4
- **Stav:** EXISTING

#### 7.4.4 Intervalový tréning

- **id:** `kondicna-priprava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Intervalový tréning.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Intervalový tréning“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.4
- **Stav:** EXISTING

#### 7.4.5 Riadenie kondičnej záťaže

- **id:** `kondicna-priprava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Riadenie kondičnej záťaže.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Riadenie kondičnej záťaže“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.4
- **Stav:** EXISTING

#### 7.4.6 Oddych medzi opakovanými úsekmi výkonu

- **id:** `kondicna-priprava-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Oddych medzi opakovanými úsekmi výkonu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Oddych medzi opakovanými úsekmi výkonu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.4
- **Stav:** EXISTING

### 7.5 Vzájomné prepájanie štyroch pilierov

- **id:** `styri-piliere-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Progresia a vzájomné prepájanie štyroch pilierov.
- **Očakávaný obsah:** Prepojenie štyroch pilierov a tabuľka typov práce presunutá z kapitoly 6.3 (sila, simulácia, EMOM, šprint, tempo, ľahké kardio).
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progresia a vzájomné prepájanie štyroch pilierov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** EXISTING

### 7.6 Tréningové moduly aplikácie

- **id:** `styri-piliere-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Tréningové moduly aplikácie: SILA, EMOM, SpeedFIT a Cardio.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové moduly aplikácie: SILA, EMOM, SpeedFIT a Cardio“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7
- **Stav:** EXISTING

#### 7.6.1 SILA

- **id:** `silova-priprava-08`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: SILA.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „SILA“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.6
- **Stav:** EXISTING

#### 7.6.2 EMOM

- **id:** `silova-vytrvalost-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: EMOM.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „EMOM“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.6
- **Stav:** EXISTING

#### 7.6.3 SpeedFIT

- **id:** `dynamika-vybuchnost-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: SpeedFIT.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „SpeedFIT“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.6
- **Stav:** EXISTING

#### 7.6.4 Cardio

- **id:** `kondicna-priprava-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 7: Cardio.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Technika cviku je kapitola 5. Deň v týždni je kapitola 3. Výbušnosť nie je piaty pilier. Energetické systémy sa neopakujú, ak sú v kapitole 6.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Cardio“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 2.6
- **Stav:** EXISTING


## 8. Štruktúra tréningovej jednotky

- **id:** `podporna-priprava`
- **Účel:** Zlúčiť rozcvičenie, mobilitu, stabilitu, koordináciu a kompenzáciu ako podporu výkonu.
- **Očakávaný obsah:** Rozcvičenie, mobilita, stabilita, aktivácia a kompenzácia, záver tréningu. Väzba na referenčné cviky.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text o príprave na jednotku a o pohybe, ktorý nie je hlavný pilier. Oddychová fáza medzi stanovišťami je kapitola 4.4.
- **Súvisiace:** 5, 3, 1.5
- **Stav:** PARTIAL

### Rozcvičenie a príprava na výkon

- **id:** `rozcvička-priprava`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Rozcvičenie a príprava na výkon. Kotva v HTML nie je číslovaný nadpis.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Rozcvičenie a príprava na výkon“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

### 8.1 Účel a princípy rozcvičenia

- **id:** `rozcvička-priprava-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Účel a princípy rozcvičenia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Účel a princípy rozcvičenia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

### 8.2 Všeobecné a špecifické rozcvičenie

- **id:** `rozcvička-priprava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Všeobecné a špecifické rozcvičenie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Všeobecné a špecifické rozcvičenie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** EXISTING

#### 8.2.1 Špecifické rozcvičenie

- **id:** `rozcvička-priprava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Špecifické rozcvičenie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Špecifické rozcvičenie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.2
- **Stav:** NEEDS_CONTENT

### 8.3 Príprava na Fitness Challenge

- **id:** `rozcvička-priprava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Príprava na Fitness Challenge.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Príprava na Fitness Challenge“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

### 8.4 Mobilita, flexibilita a stabilita

- **id:** `mobilita-prevencia-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Mobilita, flexibilita a stabilita.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Mobilita, flexibilita a stabilita“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

#### 8.4.1 Mobilita a stabilita pri referenčných cvikoch

- **id:** `mobilita-prevencia-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Mobilita a stabilita pri referenčných cvikoch.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Mobilita a stabilita pri referenčných cvikoch“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.4
- **Stav:** NEEDS_CONTENT

#### 8.4.2 Stabilita a koordinácia

- **id:** `mobilita-prevencia-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Stabilita a koordinácia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Stabilita a koordinácia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.4
- **Stav:** NEEDS_CONTENT

### 8.5 Aktivácia, koordinácia a kompenzačné cvičenia

- **id:** `mobilita-prevencia-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Aktivácia, koordinácia a kompenzačné cvičenia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Aktivácia, koordinácia a kompenzačné cvičenia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** EXISTING

### 8.6 Záverečná časť tréningu

- **id:** `rozcvička-priprava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Záverečná časť tréningu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Záverečná časť tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 8
- **Stav:** NEEDS_CONTENT

### 8.7 Bezpečnostné zásady a obmedzenia kompenzačných cvičení

- **id:** `mobilita-prevencia-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 8: Bezpečnostné zásady a obmedzenia kompenzačných cvičení.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Program negarantuje predchádzanie zraneniam. Technický štandard opakovania je kapitola 5. Regenerácia po dni je kapitola 9.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Bezpečnostné zásady a obmedzenia kompenzačných cvičení“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 7.5
- **Stav:** PARTIAL

## 9. Regenerácia a sledovanie progresu

- **id:** `progres-vyhodnotenie`
- **Účel:** Spojiť regeneráciu medzi dňami a sledovanie progresu. Úprava plánu sa tu nepredpisuje, len sa posúdi, či je potrebná.
- **Očakávaný obsah:** Regenerácia, spánok, únava, metódy, grafy objemu, tepu a `pulseDrop`, plnenie plánu, referenčné cviky, záverečný test, porovnanie, ďalšie obdobie.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Pravidlá zmeny plánu sú kapitola 3. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text o zotavení a o tom, čo sa z tréningu berie do grafu a ako sa záver porovná so vstupom.
- **Súvisiace:** 6, 3, A
- **Stav:** PARTIAL

### Regenerácia a riadenie únavy

- **id:** `regeneracia-unava`
- **Účel:** Vysvetliť regeneráciu, spánok, únavu a rozdiel medzi regeneráciou dňa a oddychovou fázou medzi stanovišťami.
- **Očakávaný obsah:** Základy, spánok, monitorovanie, metódy, riadenie tréningovej a súťažnej únavy vrátane ľahkého kardia a masáže v cykle.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 3. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 4.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text o zotavení organizmu a o znakoch únavy. Kedy ktorý deň voľna padne, je kapitola 3.
- **Súvisiace:** 4.4, 3, 9
- **Stav:** PARTIAL

### 9.1 Základy regenerácie

- **id:** `regeneracia-unava-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Základy regenerácie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 3. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 4.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy regenerácie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** NEEDS_CONTENT

### 9.2 Spánok a odpočinok

- **id:** `regeneracia-unava-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Spánok a odpočinok.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 3. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 4.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Spánok a odpočinok“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** NEEDS_CONTENT

### 9.3 Monitorovanie únavy

- **id:** `regeneracia-unava-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Monitorovanie únavy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 3. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 4.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Monitorovanie únavy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** NEEDS_CONTENT

### 9.4 Regeneračné metódy

- **id:** `regeneracia-unava-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Regeneračné metódy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 3. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 4.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Regeneračné metódy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

### 9.5 Riadenie tréningovej a súťažnej únavy

- **id:** `regeneracia-unava-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Riadenie tréningovej a súťažnej únavy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozvrh voľna a frekvencia sú kapitola 3. Dve minúty medzi stanovišťami sú oddychová fáza v kapitole 4.4, nie táto kapitola.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Riadenie tréningovej a súťažnej únavy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 3
- **Stav:** EXISTING

### 9.6 Priebežné sledovanie tréningov v aplikácii

- **id:** `progres-vyhodnotenie-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Priebežné sledovanie tréningov v aplikácii.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Priebežné sledovanie tréningov v aplikácii“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** EXISTING

### 9.7 Vyhodnotenie tréningovej záťaže a plnenia plánu

- **id:** `progres-vyhodnotenie-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Vyhodnotenie tréningovej záťaže a intenzity.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Vyhodnotenie tréningovej záťaže a intenzity“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** EXISTING

#### 9.7.1 Plnenie tréningového plánu

- **id:** `progres-vyhodnotenie-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Plnenie tréningového plánu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Plnenie tréningového plánu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.2
- **Stav:** NEEDS_CONTENT

### 9.8 Sledovanie výkonnosti v referenčných cvikoch

- **id:** `progres-vyhodnotenie-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Sledovanie výkonnosti v referenčných cvikoch.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Sledovanie výkonnosti v referenčných cvikoch“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** EXISTING

### 9.9 Záverečné testovanie

- **id:** `zaverecne-testovanie-01`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Záverečné testovanie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Záverečné testovanie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** EXISTING

#### 9.9.1 Záverečné testovanie šiestich referenčných cvikov

- **id:** `zaverecne-testovanie-02`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Záverečné testovanie šiestich referenčných cvikov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Záverečné testovanie šiestich referenčných cvikov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.4
- **Stav:** EXISTING

### 9.10 Porovnanie so vstupnou diagnostikou

- **id:** `zaverecne-testovanie-03`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Porovnanie so vstupnou diagnostikou.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Porovnanie so vstupnou diagnostikou“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

### 9.11 Vyhodnotenie progresu a ďalšie odporúčania

- **id:** `zaverecne-testovanie-04`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Vyhodnotenie progresu a ďalšie tréningové odporúčania.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Vyhodnotenie progresu a ďalšie tréningové odporúčania“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### 9.11.1 Identifikácia zostávajúcich rezerv

- **id:** `zaverecne-testovanie-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Identifikácia zostávajúcich rezerv.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Identifikácia zostávajúcich rezerv“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

#### 9.11.2 Progres jednotlivých pohybových schopností

- **id:** `progres-vyhodnotenie-05`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Progres jednotlivých pohybových schopností.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Progres jednotlivých pohybových schopností“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

#### 9.11.3 Telesná kompozícia – voliteľné hodnotenie

- **id:** `progres-vyhodnotenie-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Telesná kompozícia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Telesná kompozícia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

#### 9.11.4 Odporúčania pre ďalšie tréningové obdobie

- **id:** `zaverecne-testovanie-06`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Odporúčania pre ďalšie tréningové obdobie.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Odporúčania pre ďalšie tréningové obdobie“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

#### 9.11.5 Kedy výsledky hovoria o úprave plánu

- **id:** `progres-vyhodnotenie-07`
- **Účel:** Rozvinúť túto časť v rámci kapitoly 9: Úprava plánu podľa dosiahnutých výsledkov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Meranie robí aplikácia. Kapitola vysvetľuje čítanie. Vstupný postup je kapitola 2 a príloha A. Kapitola nevymýšľa nové meranie.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Úprava plánu podľa dosiahnutých výsledkov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9.6
- **Stav:** NEEDS_CONTENT

## Príloha A – Testovacie protokoly a hodnotiace tabuľky

- **id:** `priloha-testy`
- **Účel:** Podržať rozsiahle testovacie protokoly mimo krátkej kapitoly 2.
- **Očakávaný obsah:** Referenčné hodnoty a hodnotenie štyroch schopností. Zatiaľ placeholdery.
- **Hranice:** Krátky vstupný postup je kapitola 2. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Normy a dlhé protokoly. Osobné maximum človeka je 2.2.1 alebo 3.1.
- **Súvisiace:** 6, 9
- **Stav:** NEEDS_CONTENT

### A.1 Referenčné hodnoty a výkonnostné parametre

- **id:** `vstupna-diagnostika-04`
- **Účel:** Rozvinúť túto časť v rámci prílohy A: Referenčné hodnoty a výkonnostné parametre.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 2. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Referenčné hodnoty a výkonnostné parametre“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

### A.2 Hodnotenie sily a relatívnej sily

- **id:** `vstupna-diagnostika-05`
- **Účel:** Rozvinúť túto časť v rámci prílohy A: Hodnotenie sily a relatívnej sily.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 2. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hodnotenie sily a relatívnej sily“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

### A.3 Hodnotenie silovej vytrvalosti

- **id:** `vstupna-diagnostika-06`
- **Účel:** Rozvinúť túto časť v rámci prílohy A: Hodnotenie silovej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 2. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hodnotenie silovej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

### A.4 Hodnotenie rýchlosti a dynamiky

- **id:** `vstupna-diagnostika-07`
- **Účel:** Rozvinúť túto časť v rámci prílohy A: Hodnotenie rýchlosti a dynamiky.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 2. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hodnotenie rýchlosti a dynamiky“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

### A.5 Hodnotenie kondičnej vytrvalosti

- **id:** `vstupna-diagnostika-08`
- **Účel:** Rozvinúť túto časť v rámci prílohy A: Hodnotenie kondičnej vytrvalosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Krátky vstupný postup je kapitola 2. Záverečné porovnanie je príloha D.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hodnotenie kondičnej vytrvalosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** A
- **Stav:** NEEDS_CONTENT

## Príloha B – Oficiálne technické pravidlá IFBB

- **id:** `priloha-ifbb`
- **Účel:** Mať odkazy na oficiálne technické pravidlá IFBB pri štandardoch v kapitole 5.
- **Očakávaný obsah:** Tri oficiálne dokumenty a veta, že sa pravidlá medzi cvikmi nezovšeobecňujú.
- **Hranice:** Opis prevedenia cviku ostáva v kapitole 5.2. Súťažný čas je kapitola 4.
- **Pravidlá zaraďovania:** Odkaz na oficiálny dokument. Parafráza, ktorá zjednotí švih všetkých cvikov, sem nepatrí.
- **Súvisiace:** 5.3, 4
- **Stav:** EXISTING

### B.1 Oficiálne dokumenty IFBB

- **id:** `priloha-ifbb-01`
- **Účel:** Rozvinúť túto časť v rámci prílohy B: Oficiálne dokumenty IFBB.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Opis prevedenia cviku ostáva v kapitole 5.2. Súťažný čas je kapitola 4.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Oficiálne dokumenty IFBB“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** B
- **Stav:** EXISTING

## Príloha C – Katalóg doplnkových cvikov

- **id:** `priloha-cviky`
- **Účel:** Mať miesto pre katalóg doplnkových cvikov, keď bude zadaný.
- **Očakávaný obsah:** Placeholder. Náhrada mŕtveho ťahu drepom ostáva v 7.1.5.
- **Hranice:** Súťažných šesť cvikov je kapitola 5.
- **Pravidlá zaraďovania:** Doplnkový cvik mimo šiestich referenčných. Kým zoznam nie je, nevymýšľa sa.
- **Súvisiace:** 2.1, 5
- **Stav:** NEEDS_CONTENT

### C.1 Katalóg doplnkových cvikov

- **id:** `priloha-cviky-01`
- **Účel:** Rozvinúť túto časť v rámci prílohy C: Katalóg doplnkových cvikov.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Súťažných šesť cvikov je kapitola 5.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Katalóg doplnkových cvikov“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** C
- **Stav:** NEEDS_CONTENT

## Príloha D – Výživa a podpora športového výkonu

- **id:** `priloha-vyziva`
- **Účel:** Mať miesto pre rozsiahle tabuľky živín a suplementácie.
- **Očakávaný obsah:** Placeholder. Dávky sa nevymýšľajú.
- **Hranice:** Výklad výživy je v tejto prílohe. V kapitole 9 môže zostať len veta, ktorá patrí k regenerácii a odkáže sem. Existujúci text v HTML sa touto vetou nepresúva.
- **Pravidlá zaraďovania:** Tabuľka, dlhý prehľad suplementov alebo výklad jedla, pitia a doplnkov. Do kapitoly 9 patrí len regeneračná zmienka s odkazom.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

### Výživa a podpora športového výkonu

- **id:** `sportova-vyziva`
- **Účel:** Dať praktickú výživu, ktorá podporuje výkon a regeneráciu, bez učebnicového rozsahu.
- **Očakávaný obsah:** Makroživiny, hydratácia, jedlo pred tréningom a po ňom, suplementácia, telesná kompozícia. Dávky sa nedopĺňajú, kým nie sú zadané.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 7. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text o jedle, pití a doplnkoch v službe tréningu. Protokol testu sem nepatrí.
- **Súvisiace:** 3, 9, D
- **Stav:** PARTIAL

#### D.1 Základy športovej výživy

- **id:** `sportova-vyziva-01`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Základy športovej výživy.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 7. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Základy športovej výživy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.2 Bielkoviny, sacharidy a tuky

- **id:** `sportova-vyziva-02`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Bielkoviny, sacharidy a tuky.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 7. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Bielkoviny, sacharidy a tuky“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.3 Hydratácia

- **id:** `sportova-vyziva-03`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Hydratácia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 7. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Hydratácia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.4 Výživa pred tréningom a po tréningu

- **id:** `sportova-vyziva-04`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Výživa pred tréningom a po tréningu.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 7. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Výživa pred tréningom a po tréningu“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.5 Suplementácia

- **id:** `sportova-vyziva-06`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Suplementácia.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 7. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Suplementácia“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** NEEDS_CONTENT

#### D.6 Telesná kompozícia a úprava telesnej hmotnosti

- **id:** `sportova-vyziva-07`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Telesná kompozícia a úprava telesnej hmotnosti.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Rozšírené tabuľky sú príloha D. Tréningová dávka je kapitola 7. Sľub o zložení tela sem nepatrí.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Telesná kompozícia a úprava telesnej hmotnosti“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** 9
- **Stav:** PARTIAL


#### D.7 Rozšírené tabuľky a suplementácia

- **id:** `priloha-vyziva-01`
- **Účel:** Rozvinúť túto časť v rámci prílohy D: Rozšírené tabuľky a suplementácia.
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
- **Súvisiace:** 2, 4
- **Stav:** NEEDS_CONTENT

### E.1 Odborný slovník

- **id:** `priloha-slovnik-01`
- **Účel:** Rozvinúť túto časť v rámci prílohy E: Odborný slovník.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Výklad schopnosti ostáva v kapitole, kde sa trénuje.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Odborný slovník“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** E
- **Stav:** NEEDS_CONTENT

## Príloha F – Tréningové záznamy a pomocné tabuľky

- **id:** `priloha-zaznamy`
- **Účel:** Podržať pomocnú porovnávaciu tabuľku športov a miesto pre tréningové záznamy.
- **Očakávaný obsah:** Porovnanie dôrazu HYROX, CrossFit, trojboja, vzpierania, Gold a SpeedFIT. Záznamy zatiaľ placeholder, lebo zápis robí aplikácia.
- **Hranice:** Tabuľka je orientačné odborné hodnotenie, nie laboratórne meranie. Disciplína Gold a SpeedFIT je kapitola 4.
- **Pravidlá zaraďovania:** Pomocná tabuľka, ktorá by v úvode zdržala. Súťažné pravidlo sem nepatrí.
- **Súvisiace:** 1.3, 4
- **Stav:** PARTIAL

### F.1 Porovnanie dôrazu športov a disciplín

- **id:** `priloha-zaznamy-01`
- **Účel:** Rozvinúť túto časť v rámci prílohy F: Porovnanie dôrazu športov a disciplín.
- **Očakávaný obsah:** Obsah, ktorý pri reštrukturalizácii 2026-12-16 ostal pri tomto `id`, vrátane pôvodných čísel, tabuliek a placeholderov CONTENT_NEEDED.
- **Hranice:** Tabuľka je orientačné odborné hodnotenie, nie laboratórne meranie. Disciplína Gold a SpeedFIT je kapitola 4.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Porovnanie dôrazu športov a disciplín“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** F
- **Stav:** EXISTING

### F.2 Tréningové záznamy

- **id:** `priloha-zaznamy-02`
- **Účel:** Rozvinúť túto časť v rámci prílohy F: Tréningové záznamy.
- **Očakávaný obsah:** Tabuľka záznamu vstupného testu: dátum, hmotnosť, 3–5RM, maximá, overovací EMOM a čas SpeedFIT.
- **Hranice:** Tabuľka je orientačné odborné hodnotenie, nie laboratórne meranie. Disciplína Gold a SpeedFIT je kapitola 4.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „Tréningové záznamy“. Ak učí inú oficiálnu podkapitolu, ide tam a tu ostane odkaz.
- **Súvisiace:** F
- **Stav:** EXISTING
