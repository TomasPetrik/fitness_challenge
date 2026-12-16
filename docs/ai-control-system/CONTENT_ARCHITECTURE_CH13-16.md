
---

> **Archív.** Nie je zdroj pravdy. Platí [`docs/training-program/structure.md`](../training-program/structure.md), verzia 4.0, 9 hlavných kapitol a prílohy A–F. Tento archív opisuje staršie členenie. Tento súbor sa pri CONTENT MAPPING nepoužíva.

# KAPITOLA 13 – HLAVNÝ PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN (`personalizovany-plan`)

## Hlavný účel kapitoly

Praktické jadro programu: prepojenie diagnostiky, cieľov a referenčných hodnôt do individuálneho plánu a kalendára (vrátane [`plan-scheduler.md`](../../apps/marketing/plan-scheduler.md)).

## 13.1 Tvorba individuálneho tréningového plánu

**Účel:** Vysvetliť tvorbu personalizovaného programu.  
**Témy:** vstupné hodnoty, ciele, priority, úroveň, metódy, náročnosť, horizont.  
**Hranice:** všeobecná teória → kap. 3; periodizácia → kap. 4.  
**Automatické zaraďovanie:** konkrétna tvorba individuálneho programu.

## 13.2 Rozdelenie tréningov v týždni

**Účel:** Organizácia tréningového týždňa.  
**Témy:** dni, počet tréningov, jednotky, voľno, kombinácie schopností, úpravy rozvrhu.  
**Hranice:** všeobecná frekvencia → kap. 4.5.  
**Automatické zaraďovanie:** konkrétne rozloženie tréningov používateľa.

## 13.3 Tréningový kalendár

**Účel:** Plánovanie a evidencia v kalendári appky.  
**Témy:** týždeň/mesiac, plánované/absolvované/neabsolvované, voľno, regenerácia, testy, presuny, poradie.  
**Hranice:** periodizácia → kap. 4.  
**Automatické zaraďovanie:** pravidlá kalendára a plánovania používateľa.

## 13.4 Adaptácia tréningu na individuálne hodnoty

**Účel:** Prepojenie referenčných hodnôt s praktickým tréningom (váhy, opakovania, intervaly, EMOM počty, individuálne limity).  
**Témy:** referencie z kap. 2.3, prepočet do modulov SILA/EMOM/Cardio/SpeedFIT, úprava podľa výsledkov, pravidlá progresie v pláne.  
**Hranice:** všeobecná progresia → kap. 4.3 a praktické kapitoly 5–7; technická implementácia API → projektový kód.  
**Automatické zaraďovanie:** všetko, čo mení parametre tréningu podľa **konkrétneho** používateľa v rámci plánu.

---

# KAPITOLA 14 – SLEDOVANIE PROGRESU (`progres-vyhodnotenie`)

**Status podkapitol:** NEEDS CLARIFICATION (názov kapitoly a detail doladiť)

## Hlavný účel kapitoly

Priebežné sledovanie plnenia plánu, výkonu v moduloch a trendov (grafy, história, Progres v appke).

## 14.1 Priebežné sledovanie výkonu v aplikácii *(návrh)*

**Účel:** Ako používateľ číta progres zo SESSION a modulov.  
**Témy:** história tréningov, grafy objemu/výkonu, tep, porovnanie týždňov.  
**Hranice:** záverečné testy → kap. 16.  
**Automatické zaraďovanie:** metodika čítania progresu, nie implementácia grafov.

## 14.2 Vyhodnotenie plnenia plánu *(návrh)*

**Účel:** Plnenie kalendára, dochádzka, reakcia na neplnenie.  
**Témy:** zmeškané tréningy, presuny, úprava plánu podľa reality.  
**Hranice:** kalendár pravidlá → 13.3.  
**Automatické zaraďovanie:** hodnotenie dodržiavania plánu.

---

# KAPITOLA 15 – SÚŤAŽNÝ REŽIM (`sutazny-rezim`)

## Hlavný účel kapitoly

Špecifická príprava a režim pred súťažou (Fitness Challenge / profesionálna vetva).

## 15.1 Charakter súťažného obdobia

**Účel:** Čo sa mení v posledných týždňoch (objem, simulácie, izolácia doplnkov).  
**Témy:** zúženie na súťažné cviky, frekvencia simulácie, udržanie sily.  
**Hranice:** všeobecná periodizácia → kap. 4; HTML súťažný formát → legacy plán v2 `ucel` / `protokoly`.  
**Automatické zaraďovanie:** obsah o súťažnom **režime** (nie všeobecná periodizácia).

## 15.2 Úprava tréningu pred súťažou

**Účel:** Konkrétne pravidlá týždňa/dní pred súťažou.  
**Témy:** deload, regenerácia, mentálna príprava, výživa, vybavenie na súťaži.  
**Hranice:** kap. 10–12 podľa témy.  
**Automatické zaraďovanie:** finálna fáza prípravy na event.

---

# KAPITOLA 16 – ZÁVEREČNÉ TESTOVANIE (`zaverecne-testovanie`)

## Hlavný účel kapitoly

Opakované meranie oproti vstupnej diagnostike (kap. 2).

## 16.1 Záverečné testovanie pohybových schopností

**Účel:** Rovnaké alebo porovnateľné testy ako pri vstupe.  
**Témy:** sila, vytrvalosť, kondícia, mobilita, súťažný test/formát kde vhodné.  
**Hranice:** vstup → kap. 2.2.  
**Automatické zaraďovanie:** protokoly záverečných testov.

## 16.2 Porovnanie so vstupnou diagnostikou

**Účel:** Interpretácia zlepšenia, priority ďalšieho cyklu.  
**Témy:** delta výsledkov, silné/slabé stránky po programe, odporúčania.  
**Hranice:** nový cyklus plánu → kap. 13.  
**Automatické zaraďovanie:** vyhodnotenie úspešnosti programu.

---

## Changelog architektúry

| Dátum | Zmena |
| --- | --- |
| 2026-12-15 | SSOT 16 kapitol; kap. 13.4–16 doplnené po orezanom paste; kap. 14 NEEDS CLARIFICATION |