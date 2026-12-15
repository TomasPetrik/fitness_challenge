# CONTENT_ARCHITECTURE.md

# OBSAHOVÁ ARCHITEKTÚRA PERSONALIZOVANÉHO TRÉNINGOVÉHO PROGRAMU

**Verzia:** 1.0  
**Účel:** Centrálna obsahová mapa tréningového programu  
**Oficiálna štruktúra (SSOT):** [`docs/training-program/structure.md`](../training-program/structure.md)  
**Legacy mapovanie (Plán profesionál v2 HTML):** [`CONTENT_ARCHITECTURE_PLAN_PROFESIONAL_V2_LEGACY.md`](CONTENT_ARCHITECTURE_PLAN_PROFESIONAL_V2_LEGACY.md)

---

# 1. ÚČEL DOKUMENTU

Tento dokument definuje obsahovú architektúru celého tréningového programu.

Jeho úlohou je zabezpečiť, aby každý nový obsah, odborné vysvetlenie, tréningový postup, metodika, odporúčanie alebo zmena bola automaticky zaradená do správnej kapitoly a podkapitoly podľa číslovania v oficiálnej štruktúre.

Slúži ako centrálny podklad pre CONTENT MAPPING, MASTER CONTROL, STRUCTURE CONTROL, CONTEXT CONTROL, SOURCE CONTROL a PLANNING & CLARIFICATION MODE.

## 1.1 Hierarchia dokumentov

1. [`docs/training-program/structure.md`](../training-program/structure.md) — názvy, poradie, číslovanie, hierarchia.
2. **CONTENT_ARCHITECTURE.md** (tento súbor) — účel, hranice, pravidlá zaraďovania.
3. [WORKFLOW_RULES.md](WORKFLOW_RULES.md) — spracovanie požiadaviek.
4. [CONTENT_RULES.md](CONTENT_RULES.md) — tvorba obsahu a `ai-change`.
5. [SOURCE_INDEX.md](SOURCE_INDEX.md) — zdroje.
6. [TERMINOLOGY.md](TERMINOLOGY.md) — terminológia.
7. Graphify — podporný kontext kódu (nie Graphiti).
8. Ostatné dokumenty — konkrétny obsah (HTML plány, app texty).

Tento dokument **nesmie** meniť oficiálnu štruktúru. Pri nezhode nadradená je štruktúra; nezhodu oznám a synchronizuj po overení.

---

# 2. ZÁKLADNÉ PRAVIDLÁ AUTOMATICKÉHO ZARAĎOVANIA

## 2.1 Povinný postup

1. Analyzovať príkaz. 2. Hlavná téma. 3. Vedľajšie témy. 4. Definície v tomto dokumente. 5. Podkapitola. 6. Existujúci obsah. 7. Súvisiace kapitoly. 8. Nový / rozšírenie / úprava / presun. 9. Návrh umiestnenia. 10. Pri nejasnosti PLANNING. 11. Ďalšie kontroly. 12. Zelené označenie (CHANGE CONTROL).

## 2.2 Hlavná a vedľajšia téma

Hlavná téma → primárna kapitola; vedľajšie → súvisiace podkapitoly; bez zbytočnej duplicity; odkazy medzi kapitolami.

## 2.3 Jedno hlavné umiestnenie

Komplexný výklad na jednom mieste; inde len pripomienka, aplikácia alebo odkaz.

## 2.4 Nejednoznačnosť

Porovnať definície; pri rovnocenných možnostiach sa opýtať.

## 2.5 Nové kapitoly

Bez tvojho výslovného súhlasu žiadna nová hlavná kapitola ani oficiálna podkapitola.

---

# 3. OBSAHOVÁ ARCHITEKTÚRA KAPITOL

# KAPITOLA 1 – FILOZOFIA KOMPLEXNEJ FYZICKEJ ZDATNOSTI (`uvod-filozofia`)

## Hlavný účel kapitoly

Vysvetliť, čo je komplexná fyzická zdatnosť a prečo sa sila, silová vytrvalosť, dynamika a kondícia rozvíjajú spolu.

## 1.1 Čo znamená komplexná fyzická zdatnosť

**Účel:** Pomenovať komplexnú zdatnosť ako spoločné použitie štyroch schopností v jednej činnosti.

**Hranice:** Metodika jednotiek patrí do kapitol 5–7.

## 1.2 Prečo nestačí rozvíjať iba jednu pohybovú schopnosť

**Účel:** Ukázat, kde výkon spadne, keď jedna schopnosť chýba.

**Hranice:** Detailný rozvoj jednej schopnosti patrí do jej kapitoly.

## 1.3 Prepojenie sily, silovej vytrvalosti, dynamiky a kondície

**Účel:** Povedať, čo ktorá schopnosť v okruhu robí a že v pláne idú v jednom týždni.

**Hranice:** Rozpis týždňa patrí do kapitoly 13.

## 1.4 Význam komplexnosti pre športovca aj bežnú populáciu

**Účel:** Odlišit, prečo ju potrebuje športovec a prečo bežná populácia.

**Hranice:** Súťažný režim patrí do kapitoly 15. Návod na aplikáciu a bezpečnosť už nie sú súčasťou tejto kapitoly.

---

# KAPITOLA 2 – FITNESS CHALLENGE AKO SYSTÉM TESTOVANIA (`system-preverovania-vykonnosti-sportovca`)

## Hlavný účel kapitoly

Opísať disciplínu Fitness Challenge ako test: celotelový okruh, výkon v jednotlivých cvikoch, aktívnu a regeneračnú fázu a rozdiel medzi tréningom a súťažou.

Zdroj techniky a formátu Gold: IFBB, https://ifbb.com/rules-ifbb-fitness-challenge

Zber osobných údajov a vstupný profil už nie je táto kapitola.

## 2.1 Charakteristika disciplíny

**Účel:** Pomenovať Fitness Challenge ako okruh šiestich stanovišť. Zdroj je IFBB.

**Hranice:** Týždenný rozpis prípravy patrí do kapitol 4, 13 a 15.

## 2.2 Testovanie celotelovej svalovej zdatnosti

**Účel:** Vysvetliť, že výsledok je súčet šiestich cvikov, nie jeden cvik.

## 2.3 Testovanie výkonu v jednotlivých cvikoch

**Účel:** Opísať oficiálne prevedenie a váhy cvikov Gold.

**Hranice:** Tréningové počty EMOM patria do kapitoly 7.

## 2.4 Aktívna fáza a regeneračná fáza

**Účel:** Oddeliť 2 minúty práce a 2 minúty na výmenu. Kratšie rovnaké fázy v pláne sú kroky prípravy.

## 2.5 Rozdiel medzi tréningovým a súťažným režimom

**Účel:** Odlišit pevné súťažné poradie a čas od tréningového poradia a rastúceho času. Plán nepredpisuje počet opakovaní v teste.

---

# KAPITOLA 3 – ZÁKLADY ŠPORTOVEJ PRÍPRAVY

## Hlavný účel kapitoly

Vysvetliť základné odborné princípy športového tréningu, fyziologické a adaptačné procesy a rozvoj pohybových schopností.

Táto kapitola tvorí teoretický základ pre pochopenie tréningových metód.

## 3.1 Základné princípy športového tréningu

**Účel:**
Vysvetliť všeobecné princípy správneho tréningového procesu.

**Témy:**
- individualizácia,
- špecifickosť,
- progresívne preťaženie,
- kontinuita,
- variabilita,
- primeranosť záťaže,
- princíp superkompenzácie,
- princíp postupnosti.

**Hranice:**
Konkrétne plánovanie týchto princípov v čase patrí do kapitoly 4.

**Automatické zaraďovanie:**
Všeobecné teoretické vysvetlenie princípov patrí sem.

## 3.2 Adaptácia organizmu na tréning

**Účel:**
Vysvetliť, ako organizmus reaguje na tréningový podnet.

**Témy:**
- akútna reakcia na záťaž,
- dlhodobá adaptácia,
- fyziologické zmeny,
- nervovosvalová adaptácia,
- tréningový podnet,
- únava a adaptácia,
- individuálne rozdiely.

**Hranice:**
Praktické riadenie regenerácie patrí do kapitoly 10.

**Automatické zaraďovanie:**
Vysvetlenia fyziologických adaptačných procesov patria sem.

## 3.3 Pohybové schopnosti

**Účel:**
Vysvetliť jednotlivé pohybové schopnosti a ich význam.

**Témy:**
- maximálna sila,
- relatívna sila,
- silová vytrvalosť,
- rýchlosť,
- výbušnosť,
- dynamická sila,
- aeróbna vytrvalosť,
- anaeróbna kapacita,
- koordinácia,
- mobilita.

**Hranice:**
Konkrétne tréningové metódy jednotlivých schopností patria do kapitol 5, 6, 7 a 8.

**Automatické zaraďovanie:**
Definície a odborné vysvetlenia pohybových schopností patria sem.

## 3.4 Tréningová záťaž a jej parametre

**Účel:**
Vysvetliť, z čoho sa skladá tréningová záťaž.

**Témy:**
- intenzita,
- objem,
- frekvencia,
- hustota tréningu,
- trvanie,
- prestávky,
- počet opakovaní,
- počet sérií,
- subjektívna náročnosť,
- tréningový objem a intenzita.

**Hranice:**
Konkrétne plánovanie parametrov v čase patrí do kapitoly 4 a do praktických tréningových kapitol.

**Automatické zaraďovanie:**
Všeobecné definície tréningových parametrov patria sem.

## 3.5 Energetické systémy

**Účel:**
Vysvetliť energetické zabezpečenie pohybovej činnosti.

**Témy:**
- ATP,
- fosfagénový systém,
- anaeróbna glykolýza,
- aeróbny metabolizmus,
- energetické zabezpečenie výkonu,
- spolupráca energetických systémov,
- vzťah medzi intenzitou a trvaním výkonu.

**Hranice:**
Praktické kondičné metódy patria do kapitoly 7.

**Automatické zaraďovanie:**
Teoretické vysvetlenie energetických systémov patrí sem.

---

# KAPITOLA 4 – PERIODIZÁCIA TRÉNINGOVÉHO PROCESU

## Hlavný účel kapitoly

Vysvetliť a definovať plánovanie tréningového procesu v čase.

Kapitola prepája jednotlivé tréningové schopnosti do systematického dlhodobého programu.

## 4.1 Základy periodizácie

**Účel:**
Vysvetliť princípy rozdelenia tréningového procesu.

**Témy:**
- periodizácia,
- tréningové obdobia,
- makrocyklus,
- mezocyklus,
- mikrocyklus,
- tréningová jednotka,
- dlhodobé plánovanie.

**Hranice:**
Odborné definície pohybových schopností patria do kapitoly 3.

**Automatické zaraďovanie:**
Všetky informácie o časovej organizácii tréningového procesu patria sem.

## 4.2 Tréningové fázy

**Účel:**
Definovať jednotlivé fázy programu.

**Témy:**
- úvodná adaptačná fáza,
- rozvojová fáza,
- intenzifikačná fáza,
- špecifická prípravná fáza,
- záverečná prípravná fáza,
- regenerácia a prechodné obdobie.

**Hranice:**
Konkrétny súťažný režim patrí do kapitoly 15.

**Automatické zaraďovanie:**
Informácie o charaktere jednotlivých tréningových období patria sem.

## 4.3 Progresia tréningovej záťaže

**Účel:**
Definovať postupné zvyšovanie náročnosti.

**Témy:**
- progresívne preťaženie,
- zvyšovanie objemu,
- zvyšovanie intenzity,
- zmena frekvencie,
- zmena hustoty,
- progresia podľa výkonnosti,
- individuálna progresia.

**Hranice:**
Všeobecný princíp progresívneho preťaženia sa vysvetľuje v kapitole 3. Jeho plánovanie v čase patrí sem.

**Automatické zaraďovanie:**
Pravidlá, podľa ktorých sa mení tréningová náročnosť počas programu, patria sem.

## 4.4 Regulačné a odľahčovacie obdobia

**Účel:**
Vysvetliť úpravu záťaže podľa aktuálnej adaptácie.

**Témy:**
- deload,
- odľahčovací týždeň,
- zníženie objemu,
- úprava intenzity,
- reakcia na únavu,
- úprava programu podľa výsledkov.

**Hranice:**
Fyziologické procesy regenerácie patria do kapitoly 10.

**Automatické zaraďovanie:**
Plánovanie odľahčovacích období patrí sem. Praktické regeneračné metódy patria do kapitoly 10.

## 4.5 Plánovanie tréningovej frekvencie

**Účel:**
Určiť rozloženie tréningov v rámci týždňa a dlhšieho obdobia.

**Témy:**
- počet tréningov za týždeň,
- rozloženie tréningových dní,
- kombinovanie tréningových schopností,
- odpočinok medzi tréningami,
- časová dostupnosť používateľa,
- úprava kalendára.

**Hranice:**
Konkrétny používateľský rozpis patrí do kapitoly 13.

**Automatické zaraďovanie:**
Všeobecné pravidlá frekvencie a rozloženia tréningov patria sem.

---

# KAPITOLA 5 – SILOVÁ PRÍPRAVA

## Hlavný účel kapitoly

Vysvetliť a metodicky rozpracovať rozvoj silových schopností.

Obsahuje teóriu, tréningové metódy, výber cvičení, techniku a praktické pravidlá silového tréningu.

## 5.1 Základy silového tréningu

**Účel:**
Vysvetliť podstatu silového tréningu.

**Témy:**
- maximálna sila,
- relatívna sila,
- hypertrofia,
- silová vytrvalosť,
- nervovosvalová adaptácia,
- význam sily pre športový výkon.

**Hranice:**
Všeobecné definície pohybových schopností patria do kapitoly 3.

**Automatické zaraďovanie:**
Všetky odborné vysvetlenia silových schopností patria sem.

## 5.2 Metódy silového tréningu

**Účel:**
Predstaviť tréningové metódy rozvoja sily.

**Témy:**
- tréning maximálnej sily,
- hypertrofický tréning,
- silová vytrvalosť,
- kruhový silový tréning,
- submaximálny tréning,
- tréning s vlastnou hmotnosťou,
- odporový tréning.

**Hranice:**
Kondičné metódy bez primárneho silového cieľa patria do kapitoly 7.

**Automatické zaraďovanie:**
Metódy, ktorých hlavným cieľom je rozvoj silovej schopnosti, patria sem.

## 5.3 Tréningové parametre a dávkovanie

**Účel:**
Definovať správne nastavenie silovej záťaže.

**Témy:**
- série,
- opakovania,
- intenzita,
- percentá maximálneho výkonu,
- prestávky,
- tempo,
- frekvencia,
- RPE a RIR,
- progresia.

**Hranice:**
Všeobecné vysvetlenie parametrov záťaže patrí do kapitoly 3. Ich aplikácia na silový tréning patrí sem.

**Automatické zaraďovanie:**
Konkrétne nastavenia silového tréningu patria sem.

## 5.4 Výber a technika cvičení

**Účel:**
Definovať výber cvikov a ich správne vykonávanie.

**Témy:**
- základné pohybové vzory,
- tlakové pohyby,
- ťahové pohyby,
- drepy,
- hip hinge,
- stabilizácia,
- jednostranné cvičenia,
- technika,
- chyby pri vykonávaní.

**Hranice:**
Rozcvičenie pred cvičením patrí do kapitoly 9. Prevencia zranení patrí do kapitoly 8.

**Automatické zaraďovanie:**
Technika a metodika silových cvičení patria sem.

## 5.5 Progresia a rozvoj sily

**Účel:**
Vysvetliť systematický rozvoj silových schopností.

**Témy:**
- lineárna progresia,
- dvojitá progresia,
- zvyšovanie záťaže,
- zvyšovanie počtu opakovaní,
- zmena tréningového objemu,
- vyhodnotenie silového progresu.

**Hranice:**
Celková periodizácia programu patrí do kapitoly 4.

**Automatické zaraďovanie:**
Praktická progresia silového tréningu patrí sem.

## 5.6 SILA – tréningový modul aplikácie

**Účel:**
Prepojiť odbornú metodiku silového tréningu s existujúcim modulom SILA.

**Témy:**
- nastavenie tréningových parametrov,
- individuálne hodnoty,
- adaptácia tréningu,
- predvyplnenie tréningu,
- vykonanie tréningu,
- zaznamenávanie výsledkov,
- sledovanie progresu.

**Hranice:**
Technická implementácia modulu v aplikácii patrí do projektovej dokumentácie. Táto podkapitola obsahuje jeho tréningovú metodiku a používateľské pravidlá.

**Automatické zaraďovanie:**
Všetko, čo priamo súvisí s metodikou a používaním modulu SILA, patrí sem.

---

# KAPITOLA 6 – DYNAMIKA A VÝBUŠNOSŤ

## Hlavný účel kapitoly

Rozpracovať rozvoj rýchlosti produkcie sily, výbušnosti, dynamickej sily a schopnosti vykonávať pohyby s vysokou intenzitou.

## 6.1 Základy dynamiky a výbušnosti

**Účel:**
Vysvetliť charakteristiku dynamických a výbušných schopností.

**Témy:**
- výbušná sila,
- rýchlosť rozvoja sily,
- dynamická sila,
- akceleračná schopnosť,
- neuromuskulárna koordinácia,
- vzťah sily a rýchlosti.

**Hranice:**
Všeobecná teória sily patrí do kapitoly 3 a kapitoly 5.

**Automatické zaraďovanie:**
Odborné definície a vysvetlenia výbušnosti patria sem.

## 6.2 Metódy rozvoja výbušnosti

**Účel:**
Predstaviť tréningové metódy zamerané na výbušnosť.

**Témy:**
- plyometria,
- odrazy,
- skoky,
- hody,
- šprinty,
- dynamické pohyby,
- rýchlostno-silové cvičenia.

**Hranice:**
Kondičný tréning bez dominantného výbušného cieľa patrí do kapitoly 7.

**Automatické zaraďovanie:**
Metódy s hlavným cieľom rozvoja výbušnosti patria sem.

## 6.3 Plyometrický tréning

**Účel:**
Detailne vysvetliť plyometrické metódy.

**Témy:**
- cyklus natiahnutia a skrátenia,
- reaktívna sila,
- kontaktný čas,
- intenzita odrazov,
- výber cvičení,
- objem plyometrie,
- progresia.

**Hranice:**
Všeobecná prevencia zranení patrí do kapitoly 8.

**Automatické zaraďovanie:**
Odborná a praktická metodika plyometrie patrí sem.

## 6.4 Rýchlostná a akceleračná príprava

**Účel:**
Rozvíjať schopnosť rýchleho pohybu a akcelerácie.

**Témy:**
- akcelerácia,
- maximálna rýchlosť,
- štart,
- technika behu,
- šprintérske cvičenia,
- frekvencia krokov,
- rýchlostná koordinácia.

**Hranice:**
Aeróbny a všeobecný kondičný tréning patrí do kapitoly 7.

**Automatické zaraďovanie:**
Obsah zameraný na rýchlosť pohybu patrí sem.

## 6.5 SpeedFIT – tréningový modul aplikácie

**Účel:**
Prepojiť metodiku výbušnosti s existujúcim modulom SpeedFIT.

**Témy:**
- výber tréningových úloh,
- nastavenie intenzity,
- individuálna náročnosť,
- adaptácia tréningu,
- zaznamenávanie výkonu,
- sledovanie progresu.

**Hranice:**
Technická implementácia aplikácie patrí do projektovej dokumentácie.

**Automatické zaraďovanie:**
Obsah, ktorý priamo súvisí s výbušnosťou a metodikou SpeedFIT, patrí sem.

---

# KAPITOLA 7 – KONDÍČNÁ PRÍPRAVA A VYTRVALOSŤ

## Hlavný účel kapitoly

Vysvetliť rozvoj aeróbnej a anaeróbnej výkonnosti, kondičných schopností a schopnosti udržať výkon počas dlhšieho alebo opakovaného zaťaženia.

## 7.1 Základy kondičnej prípravy

**Účel:**
Vysvetliť kondičné schopnosti a ich význam.

**Témy:**
- aeróbna vytrvalosť,
- anaeróbna kapacita,
- kondícia,
- pracovná kapacita,
- energetické zabezpečenie výkonu,
- športovo špecifická vytrvalosť.

**Hranice:**
Podrobné energetické systémy patria do kapitoly 3.

**Automatické zaraďovanie:**
Všeobecná kondičná teória patrí sem.

## 7.2 Aeróbny tréning

**Účel:**
Rozpracovať metódy rozvoja aeróbnej vytrvalosti.

**Témy:**
- kontinuálny tréning,
- rovnomerné zaťaženie,
- aeróbne zóny,
- intenzita,
- trvanie,
- objem,
- frekvencia.

**Hranice:**
Vysokointenzívne intervalové metódy patria do podkapitoly 7.3.

**Automatické zaraďovanie:**
Obsah zameraný na dlhodobejší aeróbny výkon patrí sem.

## 7.3 Intervalový a vysokointenzívny tréning

**Účel:**
Vysvetliť intervalové a vysokointenzívne metódy.

**Témy:**
- HIIT,
- intervaly,
- pracovné intervaly,
- prestávky,
- pomer práca/odpočinok,
- intenzita,
- opakované vysoko intenzívne úseky.

**Hranice:**
Konkrétne metodiky EMOM patria do podkapitoly 7.5, pokiaľ je ich hlavným cieľom kondičná adaptácia.

**Automatické zaraďovanie:**
Intervalové metódy kondičného tréningu patria sem.

## 7.4 Riadenie kondičnej záťaže

**Účel:**
Naučiť používateľa správne nastavovať kondičnú záťaž.

**Témy:**
- tréningové zóny,
- tepová frekvencia,
- subjektívna náročnosť,
- intenzita,
- objem,
- prestávky,
- sledovanie kondičného progresu.

**Hranice:**
Všeobecná teória tréningovej záťaže patrí do kapitoly 3.

**Automatické zaraďovanie:**
Praktické nastavenie kondičnej intenzity patrí sem.

## 7.5 EMOM – tréningový modul aplikácie

**Účel:**
Definovať metodiku EMOM v kontexte programu.

**Témy:**
- Every Minute On the Minute,
- nastavenie pracovnej úlohy,
- časový interval,
- počet kôl,
- intenzita,
- objem práce,
- zvyšný čas na odpočinok,
- svalová vytrvalosť,
- dynamika,
- sledovanie výkonu.

**Hranice:**
EMOM je tréningová metóda, nie samostatná fyziologická pohybová schopnosť.

Jeho zaradenie do tejto kapitoly vychádza z používania v programe na rozvoj svalovej vytrvalosti a dynamiky. Ak konkrétny EMOM tréning sleduje primárne iný cieľ, AI musí klasifikovať jeho obsah podľa hlavného cieľa.

**Automatické zaraďovanie:**
Metodika EMOM patrí sem. Výbušné prvky s dominantným cieľom rozvoja výbušnosti môžu byť zároveň prepojené s kapitolou 6.

## 7.6 Cardio – tréningový modul aplikácie

**Účel:**
Prepojiť kondičnú metodiku s existujúcim modulom Cardio.

**Témy:**
- nastavenie kondičného tréningu,
- intenzita,
- trvanie,
- frekvencia,
- individuálne hodnoty,
- adaptácia,
- zaznamenávanie výkonu,
- sledovanie progresu.

**Hranice:**
Technická implementácia aplikácie patrí do projektovej dokumentácie.

**Automatické zaraďovanie:**
Metodika a používanie Cardio modulu patrí sem.

---

# KAPITOLA 8 – MOBILITA, STABILITA A PREVENCIA ZRANENÍ

## Hlavný účel kapitoly

Vysvetliť rozvoj pohyblivosti, stability, kontroly pohybu a zásady znižovania rizika zranení.

## 8.1 Mobilita a flexibilita

**Účel:**
Vysvetliť pohyblivosť a jej rozvoj.

**Témy:**
- mobilita,
- flexibilita,
- aktívny rozsah pohybu,
- pasívny rozsah pohybu,
- dynamický strečing,
- statický strečing,
- pohybové obmedzenia.

**Hranice:**
Rozcvičenie pred konkrétnym tréningom patrí do kapitoly 9.

**Automatické zaraďovanie:**
Obsah zameraný na pohyblivosť a rozsah pohybu patrí sem.

## 8.2 Stabilita a kontrola pohybu

**Účel:**
Rozpracovať schopnosť kontrolovať pohyb a udržiavať stabilitu.

**Témy:**
- stabilita trupu,
- dynamická stabilita,
- rovnováha,
- koordinácia,
- kontrola kĺbov,
- propriocepcia,
- jednostranné cvičenia.

**Hranice:**
Silové cvičenia s primárnym cieľom rozvoja sily patria do kapitoly 5.

**Automatické zaraďovanie:**
Obsah zameraný predovšetkým na stabilitu a kontrolu pohybu patrí sem.

## 8.3 Prevencia zranení

**Účel:**
Vysvetliť zásady bezpečného tréningu a znižovania rizikových faktorov.

**Témy:**
- primeraná tréningová záťaž,
- technika pohybu,
- postupná progresia,
- pohybové obmedzenia,
- rizikové faktory,
- bezpečnostné zásady.

**Hranice:**
Diagnostika a liečba zranení nepatria do kompetencie tréningového programu.

**Automatické zaraďovanie:**
Všeobecné preventívne zásady patria sem. Akútna rehabilitácia a liečba patria do kompetencie zdravotníckeho odborníka.

## 8.4 Kompenzačné a doplnkové cvičenia

**Účel:**
Predstaviť doplnkové cvičenia na podporu kvalitného pohybového prejavu.

**Témy:**
- kompenzačné cvičenia,
- aktivácia svalových skupín,
- stabilizačné cvičenia,
- korekcia pohybových vzorov,
- doplnková mobilita.

**Hranice:**
Samotná silová progresia patrí do kapitoly 5.

**Automatické zaraďovanie:**
Doplnkové cvičenia s hlavným cieľom zlepšenia pohybovej kontroly patria sem.

---

# KAPITOLA 9 – ROZCVIČENIE A PRÍPRAVA NA TRÉNING

## Hlavný účel kapitoly

Vysvetliť prípravu organizmu na tréningovú jednotku.

## 9.1 Účel a princípy rozcvičenia

**Účel:**
Vysvetliť význam rozcvičenia a jeho základné princípy.

**Témy:**
- zvýšenie pripravenosti,
- zvýšenie telesnej teploty,
- aktivácia,
- príprava nervovosvalového systému,
- špecifická príprava.

**Hranice:**
Všeobecná mobilita patrí do kapitoly 8.

**Automatické zaraďovanie:**
Teória a účel rozcvičenia patria sem.

## 9.2 Všeobecné rozcvičenie

**Účel:**
Definovať všeobecnú prípravnú časť tréningu.

**Témy:**
- ľahká pohybová aktivita,
- dynamické pohyby,
- všeobecná aktivácia,
- postupné zvyšovanie intenzity.

**Hranice:**
Špecifická príprava na silový alebo rýchlostný výkon patrí do 9.3.

**Automatické zaraďovanie:**
Všeobecné rozcvičovacie postupy patria sem.

## 9.3 Špecifické rozcvičenie

**Účel:**
Pripraviť organizmus na konkrétny typ tréningovej záťaže.

**Témy:**
- prípravné série,
- špecifické aktivačné cvičenia,
- príprava na silový tréning,
- príprava na výbušnosť,
- príprava na kondičný tréning.

**Hranice:**
Kompletná metodika silového alebo kondičného tréningu patrí do príslušných kapitol.

**Automatické zaraďovanie:**
Rozcvičovacie postupy viazané na konkrétny tréning patria sem.

## 9.4 Záverečná časť tréningu

**Účel:**
Vysvetliť ukončenie tréningovej jednotky.

**Témy:**
- postupné zníženie intenzity,
- ľahká pohybová aktivita,
- subjektívne vyhodnotenie tréningu,
- základné záznamy o tréningu.

**Hranice:**
Samostatné regeneračné metódy patria do kapitoly 10.

**Automatické zaraďovanie:**
Obsah týkajúci sa ukončenia tréningovej jednotky patrí sem.

---

# KAPITOLA 10 – REGENERÁCIA A RIADENIE ÚNAVY

## Hlavný účel kapitoly

Vysvetliť regeneráciu, únavu a monitorovanie pripravenosti na ďalšiu tréningovú záťaž.

## 10.1 Základy regenerácie

**Účel:**
Vysvetliť procesy regenerácie po tréningovej záťaži.

**Témy:**
- regenerácia,
- adaptácia,
- únava,
- zotavenie,
- superkompenzácia,
- individuálne rozdiely.

**Hranice:**
Teoretická adaptácia organizmu je rozpracovaná v kapitole 3.

**Automatické zaraďovanie:**
Informácie o procesoch regenerácie patria sem.

## 10.2 Spánok a odpočinok

**Účel:**
Vysvetliť význam spánku a odpočinku.

**Témy:**
- dĺžka spánku,
- kvalita spánku,
- spánková hygiena,
- odpočinkové dni,
- pravidelnosť,
- vplyv spánku na výkon.

**Hranice:**
Výživa patrí do kapitoly 11.

**Automatické zaraďovanie:**
Všetky informácie o spánku a odpočinku patria sem.

## 10.3 Monitorovanie únavy

**Účel:**
Vysvetliť sledovanie aktuálnej pripravenosti a únavy.

**Témy:**
- subjektívna únava,
- RPE,
- svalová únava,
- pokles výkonu,
- kvalita spánku,
- monitorovanie tréningovej záťaže,
- varovné signály.

**Hranice:**
Vstupná diagnostika patrí do kapitoly 2.

**Automatické zaraďovanie:**
Nástroje na priebežné sledovanie únavy patria sem.

## 10.4 Regeneračné metódy

**Účel:**
Predstaviť dostupné metódy regenerácie.

**Témy:**
- aktívna regenerácia,
- pasívny odpočinok,
- mobilita,
- relaxácia,
- regeneračné postupy,
- plánovanie odpočinku.

**Hranice:**
Mobilita ako samostatná pohybová schopnosť patrí do kapitoly 8.

**Automatické zaraďovanie:**
Metódy s primárnym cieľom podporiť regeneráciu patria sem.

## 10.5 Riadenie tréningovej únavy

**Účel:**
Definovať úpravu tréningu podľa aktuálneho stavu používateľa.

**Témy:**
- zníženie záťaže,
- odľahčovacie obdobia,
- zmena intenzity,
- zmena objemu,
- úprava frekvencie,
- reakcia na dlhodobú únavu.

**Hranice:**
Periodizácia a plánovanie odľahčovacích období patria do kapitoly 4.

**Automatické zaraďovanie:**
Praktické rozhodovanie o úprave tréningu podľa únavy patrí sem.

---

# KAPITOLA 11 – ŠPORTOVÁ VÝŽIVA

## Hlavný účel kapitoly

Poskytnúť základné odborné informácie o výžive v kontexte športového výkonu, tréningovej záťaže a regenerácie.

## 11.1 Základy športovej výživy

**Účel:**
Vysvetliť význam výživy pre športovú prípravu.

**Témy:**
- energetická bilancia,
- energetický príjem,
- energetický výdaj,
- makroživiny,
- mikroživiny,
- individuálne potreby.

**Hranice:**
Konkrétne medicínske výživové postupy patria do kompetencie kvalifikovaného odborníka.

**Automatické zaraďovanie:**
Všeobecné výživové princípy patria sem.

## 11.2 Bielkoviny, sacharidy a tuky

**Účel:**
Vysvetliť úlohu makroživín.

**Témy:**
- bielkoviny,
- sacharidy,
- tuky,
- zdroje potravín,
- energetická hodnota,
- úloha makroživín pri tréningu.

**Hranice:**
Hydratácia patrí do 11.3.

**Automatické zaraďovanie:**
Obsah o makroživinách patrí sem.

## 11.3 Hydratácia

**Účel:**
Vysvetliť význam tekutín a hydratácie.

**Témy:**
- príjem tekutín,
- hydratácia pred tréningom,
- hydratácia počas tréningu,
- hydratácia po tréningu,
- strata tekutín,
- elektrolyty.

**Hranice:**
Všeobecná regenerácia patrí do kapitoly 10.

**Automatické zaraďovanie:**
Všetky informácie o hydratácii patria sem.

## 11.4 Výživa pred tréningom

**Účel:**
Vysvetliť stravovanie pred tréningovou záťažou.

**Témy:**
- načasovanie jedla,
- dostupnosť energie,
- zloženie jedla,
- individuálna tolerancia,
- predtréningové stravovanie.

**Hranice:**
Špecifické suplementy sa riešia v 11.6.

**Automatické zaraďovanie:**
Výživa pred tréningom patrí sem.

## 11.5 Výživa po tréningu

**Účel:**
Vysvetliť výživu po tréningovej záťaži.

**Témy:**
- doplnenie energie,
- príjem bielkovín,
- sacharidy,
- hydratácia,
- regenerácia,
- načasovanie príjmu potravy.

**Hranice:**
Všeobecné regeneračné metódy patria do kapitoly 10.

**Automatické zaraďovanie:**
Výživa po tréningu patrí sem.

## 11.6 Doplnky výživy

**Účel:**
Vysvetliť miesto a limity doplnkov výživy.

**Témy:**
- základné kategórie doplnkov,
- kvalita a bezpečnosť,
- vedecká podpora,
- individuálna vhodnosť,
- riziká,
- interakcie,
- antidopingové hľadisko.

**Hranice:**
Diagnostika a liečba zdravotných problémov nepatria do tejto kapitoly.

**Automatické zaraďovanie:**
Všetky informácie o doplnkoch výživy patria sem a podliehajú SOURCE CONTROL.

---

# KAPITOLA 12 – PSYCHICKÁ PRÍPRAVA

## Hlavný účel kapitoly

Vysvetliť psychologické faktory, ktoré ovplyvňujú tréningovú pravidelnosť, motiváciu a športový výkon.

## 12.1 Motivácia a stanovovanie cieľov

**Účel:**
Pomôcť používateľovi nastaviť realistické ciele a udržať motiváciu.

**Témy:**
- krátkodobé ciele,
- dlhodobé ciele,
- motivácia,
- vnútorná a vonkajšia motivácia,
- pravidelnosť,
- sledovanie úspechov.

**Hranice:**
Konkrétne plánovanie tréningového kalendára patrí do kapitoly 13.

**Automatické zaraďovanie:**
Informácie o motivácii a cieľoch patria sem.

## 12.2 Disciplína a návyky

**Účel:**
Vysvetliť budovanie dlhodobej tréningovej disciplíny.

**Témy:**
- návyky,
- pravidelnosť,
- plánovanie,
- sebakontrola,
- konzistentnosť,
- prekonávanie prekážok.

**Hranice:**
Periodizácia tréningu patrí do kapitoly 4.

**Automatické zaraďovanie:**
Psychologické aspekty pravidelnosti patria sem.

## 12.3 Koncentrácia a mentálna príprava

**Účel:**
Rozvíjať sústredenie a psychickú pripravenosť.

**Témy:**
- koncentrácia,
- pozornosť,
- mentálna príprava,
- vizualizácia,
- rutiny,
- práca s cieľmi.

**Hranice:**
Konkrétna technika vykonávania cvičení patrí do príslušnej tréningovej kapitoly.

**Automatické zaraďovanie:**
Mentálne techniky patria sem.

## 12.4 Stres a zvládanie tlaku

**Účel:**
Vysvetliť vplyv stresu na tréning a výkon.

**Témy:**
- stres,
- psychická záťaž,
- zvládanie tlaku,
- sebavedomie,
- psychická odolnosť,
- práca s neúspechom.

**Hranice:**
Klinická psychologická diagnostika a liečba nepatria do tejto kapitoly.

**Automatické zaraďovanie:**
Všeobecné športovo-psychologické postupy patria sem.

---

# KAPITOLA 13 – HLAVNÝ PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN

## Hlavný účel kapitoly

Predstavuje praktické jadro programu.

Prepája všetky odborné poznatky do individuálneho tréningového plánu vytvoreného na základe diagnostiky, cieľov a referenčných hodnôt používateľa.

## 13.1 Tvorba individuálneho tréningového plánu

**Účel:**
Vysvetliť tvorbu personalizovaného programu.

**Témy:**
- vstupné hodnoty,
- tréningové ciele,
- výber priorít,
- individuálna úroveň,
- výber tréningových metód,
- nastavenie náročnosti,
- časový horizont.

**Hranice:**
Všeobecné teoretické princípy patria do kapitoly 3 a periodizácia do kapitoly 4.

**Automatické zaraďovanie:**
Konkrétna tvorba individuálneho programu patrí sem.

## 13.2 Rozdelenie tréningov v týždni

**Účel:**
Vysvetliť organizáciu tréningového týždňa.

**Témy:**
- výber tréningových dní,
- počet tréningov,
- rozloženie tréningových jednotiek,
- odpočinkové dni,
- kombinovanie tréningových schopností,
- úpravy rozvrhu.

**Hranice:**
Všeobecné pravidlá frekvencie patria do kapitoly 4.

**Automatické zaraďovanie:**
Konkrétne rozloženie tréningov používateľa patrí sem.

## 13.3 Tréningový kalendár

**Účel:**
Definovať plánovanie a sledovanie tréningov v kalendári.

**Témy:**
- týždenný prehľad,
- mesačný prehľad,
- plánované tréningy,
- absolvované tréningy,
- neabsolvované tréningy,
- voľno,
- regenerácia,
- testovacie termíny,
- presúvanie tréningov,
- zachovanie poradia tréningov.

**Hranice:**
Všeobecná periodizácia patrí do kapitoly 4.

**Automatické zaraďovanie:**
Praktické pravidlá kalendára a používateľského plánovania patria sem.

## 13.4 Adaptácia tréningu na individuálne hodnoty

**Účel:** Prepojenie referenčných hodnôt s praktickým tréningom (váhy, opakovania, intervaly, EMOM počty, individuálne limity).  
**Témy:** referencie z kap. 2.3, prepočet do modulov SILA/EMOM/Cardio/SpeedFIT, úprava podľa výsledkov, pravidlá progresie v pláne.  
**Hranice:** všeobecná progresia → kap. 4.3 a praktické kapitoly 5–7; technická implementácia API → projektový kód.  
**Automatické zaraďovanie:** všetko, čo mení parametre tréningu podľa **konkrétneho** používateľa v rámci plánu.

---

# KAPITOLA 14 – SLEDOVANIE PROGRESU (`progres-vyhodnotenie`)

**Status:** rozsah potvrdený (2026-12-15); výkon meria appka, plán v `plan-profesional-2.html`.

## Hlavný účel kapitoly

Priebežné sledovanie plnenia plánu, výkonu v moduloch a trendov (história, obrazovka Progres v appke).

## 14.1 Priebežné sledovanie výkonu v aplikácii

**Účel:** Ako používateľ číta progres zo SESSION a modulov.  
**Témy:** grafy **objemu** (sila: kg×rep; EMOM: súčet rep v minútach), **priemerný tep** session, **pokles pulzu** medzi sériami/effortmi (`pulseDrop`, `sessionHeart`, `intervalHeart` v `training_progress.dart`).  
**Hranice:** záverečné testy → kap. 16; žiadny nový merací systém v HTML.  
**Automatické zaraďovanie:** metodika čítania progresu a reakcia na trend (úprava plánu → kap. 13.4 / engine H).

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
