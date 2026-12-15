# Oficiálna štruktúra: program PROFESIONÁL

Tento súbor je **jediný zdroj pravdy** pre názvy, poradie, číslovanie, stabilné `id` a redakčné metadáta hlavných kapitol a podkapitol programu PROFESIONÁL.

Metadáta (účel, očakávaný obsah, hranice, pravidlá zaraďovania, súvisiace časti, stav) sú interné. Do `plan-profesional-2.html` sa nekopírujú ako odborný text pre čitateľa.

Obsahová mapa na ne odkazuje a neopakuje ich: [`docs/ai-control-system/CONTENT_ARCHITECTURE.md`](../ai-control-system/CONTENT_ARCHITECTURE.md).  
Adaptívna tvorba plánu: [`TRAINING_PLAN_BUILDER.md`](TRAINING_PLAN_BUILDER.md).  
Odvodený HTML index: [`apps/marketing/plan-profesional-2.structure.md`](../../apps/marketing/plan-profesional-2.structure.md).

**Verzia štruktúry:** 2.0 (2026-12-15)  
**Schválenie:** 18 kapitol podľa zadania používateľa (nahrádza verziu 1.0 so 16 kapitolami)

Stav obsahu: `EXISTING` | `PARTIAL` | `NEEDS_CONTENT` | `NEEDS_REVIEW`.

---

## Hlavné kapitoly

| # | `id` | Názov |
| ---: | --- | --- |
| 1 | `uvod-filozofia` | Úvod a filozofia komplexnej fyzickej zdatnosti |
| 2 | `system-preverovania-vykonnosti-sportovca` | Fitness Challenge – filozofia a systém testovania |
| 3 | `referencne-cviky` | Referenčné cviky a technika ich prevedenia |
| 4 | `vstupna-diagnostika` | Vstupná diagnostika a hodnotenie výkonnosti |
| 5 | `zaklady-pripravy` | Základy športovej prípravy a fyziológie výkonu |
| 6 | `silova-priprava` | Silová príprava |
| 7 | `silova-vytrvalost` | Silová vytrvalosť a svalová odolnosť |
| 8 | `dynamika-vybuchnost` | Rýchlosť, dynamika a výbušnosť |
| 9 | `kondicna-priprava` | Kondičná príprava a vytrvalosť |
| 10 | `mobilita-prevencia` | Mobilita, stabilita a prevencia zranení |
| 11 | `rozcvička-priprava` | Rozcvičenie a príprava na výkon |
| 12 | `regeneracia-unava` | Regenerácia a riadenie únavy |
| 13 | `sportova-vyziva` | Športová výživa a telesná kompozícia |
| 14 | `psychicka-priprava` | Psychická príprava a tréningové návyky |
| 15 | `periodizacia` | Periodizácia a personalizovaný tréningový plán |
| 16 | `progres-vyhodnotenie` | Sledovanie progresu a vyhodnotenie výkonu |
| 17 | `sutazny-rezim` | Súťažná príprava a súťažný režim |
| 18 | `zaverecne-testovanie` | Záverečné testovanie a vyhodnotenie programu |

Zachovaný kotva, nie samostatná kapitola: `personalizovany-plan` je `article` v kapitole 15 (podkapitoly 15.6–15.11).

---

## 1. Úvod a filozofia komplexnej fyzickej zdatnosti

- **id:** `uvod-filozofia`
- **Účel:** Usadiť program PROFESIONÁL: prečo sa zdatnosť berie ako celok, nie ako jedna schopnosť, a čo má čitateľ od programu čakať.
- **Očakávaný obsah:** Predstavenie programu, štyri piliere, význam pre šport aj bežný deň, hranica sľubov o postave, spôsob použitia, zodpovednosť a bezpečnosť.
- **Hranice:** Metodika cvikov je kapitola 3. Test je kapitola 2. Rozpis týždňa je kapitola 15. Výživa a hmotnosť sú kapitola 13. Sem nepatrí tréningový recept.
- **Pravidlá zaraďovania:** Text, ktorého zmysel je „prečo tento program existuje a ako k nemu pristupovať“. Keď text učí, ako cvičiť, testovať alebo jesť, patrí do príslušnej odbornej kapitoly a tu ostane len odkaz.
- **Súvisiace:** 2.1, 5.3, 13.7, 13.8, 15.6
- **Stav:** PARTIAL

### 1.1 Predstavenie tréningového programu PROFESIONÁL

- **id:** `uvod-filozofia-01`
- **Účel:** Povedať, čo je PROFESIONÁL a aký výkonnostný cieľ sleduje.
- **Očakávaný obsah:** Pôvod programu, skúsenosti autora, tri tituly MS 2026 a tri svetové rekordy so zdrojmi IFBB a správami o rekordoch. Štyri piliere, personalizácia, dokument a aplikácia.
- **Hranice:** Filozofia schopností je 1.2–1.4. Návod na aplikáciu je 1.6. Popis disciplíny je 2.1.
- **Pravidlá zaraďovania:** Význam „čo je tento dokument a komu slúži“, nie výklad cviku, modulu ani týždenného rozpisu.
- **Súvisiace:** 1.3, 1.6, 1.7, 2.1
- **Stav:** EXISTING

### 1.2 Filozofia komplexnej fyzickej zdatnosti

- **id:** `uvod-filozofia-02`
- **Účel:** Definovať komplexnú zdatnosť ako spoločné použitie schopností v jednej činnosti.
- **Očakávaný obsah:** Definícia. Nie štyri oddelené cviky bez spoločného cieľa.
- **Hranice:** Prečo jedna schopnosť nestačí, je 1.3. Fyziológia adaptácie je kapitola 5.
- **Pravidlá zaraďovania:** Text definuje pojem komplexnej zdatnosti. Text, ktorý už rozoberá dôsledok chýbajúcej schopnosti, ide do 1.3.
- **Súvisiace:** 1.3, 5.3
- **Stav:** EXISTING

### 1.3 Štyri hlavné piliere tréningového programu PROFESIONÁL

- **id:** `uvod-filozofia-03`
- **Účel:** Pomenovať štyri oblasti programu: silu, silovú vytrvalosť, rýchlosť a dynamiku, kondičnú vytrvalosť. Ukázat, že výkon stojí na ich spojení, nie na jednej oblasti.
- **Očakávaný obsah:** Štyri piliere a úloha každého z nich. Bez metodiky ich rozvoja.
- **Hranice:** Rozvoj sily je kapitola 6, silovej vytrvalosti kapitola 7, dynamiky kapitola 8, kondície kapitola 9. Prepojenie v jednej vete programu je 1.4.
- **Pravidlá zaraďovania:** Význam „ktoré štyri schopnosti program uznáva a prečo musia byť všetky“. Návod, ako schopnosť trénovať, do tejto podkapitoly nepatrí.
- **Súvisiace:** 1.4, 6, 7, 8, 9
- **Stav:** EXISTING

### 1.4 Komplexný rozvoj svalových skupín a pohybových schopností

- **id:** `uvod-filozofia-04`
- **Účel:** Ukázat úlohu štyroch schopností a to, že program rozvíja aj hornú a dolnú časť tela, stred tela, úchop a stabilizáciu.
- **Očakávaný obsah:** Úloha sily, silovej vytrvalosti, rýchlosti a dynamiky a kondičnej vytrvalosti. Rozsah svalových skupín bez katalógu cvikov. Odkaz na súhrn v 3.7.
- **Hranice:** Katalóg svalov pri jednotlivom cviku je 3.7. Týždenné spojenie modulov je 15.10. Sem nepatrí anatomický atlas.
- **Pravidlá zaraďovania:** Text o tom, že schopnosti idú v jednom týždni a navzájom si držia výkon. Detail jedného cviku alebo jedného modulu ide inam.
- **Súvisiace:** 1.3, 3.7, 15.10
- **Stav:** EXISTING

### 1.5 Význam komplexnej zdatnosti v rôznych športoch

- **id:** `uvod-filozofia-05`
- **Účel:** Ukázat, že rôzne súťaže zaťažujú iné schopnosti, a odlíšiť Gold od SpeedFIT.
- **Očakávaný obsah:** Limitujúca schopnosť. Príklady HYROX, CrossFit, silový trojboj a vzpieranie. Gold ako opakovania v limite a SpeedFIT ako čas na troch stanovištiach. Porovnávacia tabuľka dôrazu je orientačné odborné hodnotenie, nie laboratórne meranie ani oficiálna klasifikácia federácií. Bez sľubu, že program nahrádza špeciálnu prípravu iného športu.
- **Hranice:** Text o všeobecnej populácii do programu PROFESIONÁL nepatrí. Plný štandard každého cviku Gold je kapitola 3. Súťažný týždeň je kapitola 17. Tréningový modul Speed Fit v aplikácii je 8.7, nie súťažný formát desať opakovaní.
- **Pravidlá zaraďovania:** Porovnanie športov a rozdiel Gold oproti SpeedFIT. Samotné pravidlo platného opakovania ostáva pri cviku v kapitole 3.
- **Súvisiace:** 2.2, 3, 8.7, 17
- **Stav:** EXISTING

### 1.6 Ako používať program a aplikáciu

- **id:** `uvod-filozofia-06`
- **Účel:** Ukázat, kde v programe a v aplikácii čitateľ nájde plán, moduly a progres.
- **Očakávaný obsah:** Personalizovaný plán zo vstupných parametrov, rozvrh a jeho úprava, sledovanie progresu, význam žltých značiek modulov. Nie implementácia grafov ani dávkovanie modulov.
- **Hranice:** Ako čítať grafy, je 16.1. Ako sa modul dávkuje, je v kapitole toho modulu (6.8, 7.7, 8.7, 9.7).
- **Pravidlá zaraďovania:** Navigácia a spôsob použitia. Metodický obsah modulu do 1.6 nepatrí.
- **Súvisiace:** 6.8, 7.7, 8.7, 9.7, 15.8, 16.1
- **Stav:** EXISTING

### 1.7 Očakávania, zodpovednosť a bezpečnosť

- **id:** `uvod-filozofia-07`
- **Účel:** Povedať, že plán nie je lekárska diagnóza a že bolesť a zdravotné riziko patria odborníkovi.
- **Očakávaný obsah:** Odborné a praktické základy: systematický tréning, progresia záťaže, nadväznosť jednotiek. Individuálne rozdiely, kedy prerušiť tréning, lekár a hranica zodpovednosti. Odkazy na piliere 1.3, techniku v kapitole 3, intenzitu 5.4, poradie 15.7, regeneráciu v kapitole 12 a suplementáciu 13.6.
- **Hranice:** Technika cviku je kapitola 3. Prevencia a kompenzácia sú kapitola 10. Regenerácia je kapitola 12. Doplnky sú 13.6.
- **Pravidlá zaraďovania:** Text o hranici programu, zodpovednosti a kedy nepokračovať. Konkrétny cvikový zákaz, ktorý je súčasťou štandardu opakovania, ostáva pri cviku v kapitole 3.
- **Súvisiace:** 1.3, 3, 5.4, 10.3, 12, 13.6, 15.7, 4.1
- **Stav:** EXISTING

---

## 2. Fitness Challenge – filozofia a systém testovania

- **id:** `system-preverovania-vykonnosti-sportovca`
- **Účel:** Vysvetliť disciplínu ako jeden test komplexnej zdatnosti: stanovištia, fázy, tréningový a súťažný režim, zdroj pravidiel.
- **Očakávaný obsah:** Čo je okruh, prečo je to jeden výsledok, poradie, aktívna a regeneračná fáza, rast času 1:00 / 1:00 až 2:00 / 2:00, rozdiel tréningu a súťaže, odkaz na IFBB.
- **Hranice:** Technika jedného cviku je kapitola 3. Vstupný profil človeka je kapitola 4. Týždenný kalendár simulácie je 15.11. Súťažný týždeň je kapitola 17.
- **Pravidlá zaraďovania:** Text o tom, ako je disciplína postavená a ako sa v nej meria výkon. Text, ktorý učí prevedenie jedného cviku, ide do kapitoly 3, aj keď obsahuje slovo Fitness Challenge.
- **Súvisiace:** 3, 4.3, 15.11, 17, 18
- **Stav:** EXISTING

### 2.1 Predstavenie disciplíny Fitness Challenge

- **id:** `system-preverovania-vykonnosti-sportovca-01`
- **Účel:** Pomenovať disciplínu a uviesť zdroj pravidiel.
- **Očakávaný obsah:** Fitness Challenge ako Gold a SpeedFIT. Gold: šesť stanovíšť, 2 minúty, prerušenie je dovolené. SpeedFIT: tri stanovištia, desať opakovaní, rozhoduje čas. Tabuľka dôrazu a približnej dĺžky. Citácia IFBB.
- **Hranice:** Bodovanie remízy je 2.2. Štandard opakovania je kapitola 3 a 2.8. Tréningové poradie nie je súťažné poradie (2.7).
- **Pravidlá zaraďovania:** Text, ktorý disciplínu predstavuje ako celok alebo uvádza oficiálny zdroj. Detail jedného stanovišťa ide do kapitoly 3.
- **Súvisiace:** 2.8, 3.1
- **Stav:** EXISTING

### 2.2 Fitness Challenge ako nástroj preverovania komplexnej zdatnosti

- **id:** `system-preverovania-vykonnosti-sportovca-02`
- **Účel:** Ukázat, že šesť cvikov je jeden test a že rozhoduje súčet.
- **Očakávaný obsah:** Jeden test, nie šesť súťaží. Súčet opakovaní. Pravidlo remízy podľa úrovne.
- **Hranice:** Prevedenie cviku je kapitola 3. Ako sa z výsledku skladá tréningový plán, je kapitola 4 a 15.
- **Pravidlá zaraďovania:** Význam „čo sa na okruhu vlastne meria ako celok“. Technická veta o platnom opakovaní ide k cviku.
- **Súvisiace:** 1.2, 4.9, 18.4
- **Stav:** EXISTING

### 2.3 Charakteristika referenčných disciplín

- **id:** `system-preverovania-vykonnosti-sportovca-03`
- **Účel:** Povedať, že referenčných disciplín je šesť a že sa počítajú len platné opakovania.
- **Očakávaný obsah:** Zoznam úloh stanovišť a odkaz na kapitolu 3. Nie zopakovaný technický popis.
- **Hranice:** Plný popis cviku je 3.1–3.6. Varianty v tréningu sú 3.10.
- **Pravidlá zaraďovania:** Text, ktorý charakterizuje sadu disciplín ako sadu. Ak text popisuje štart, priebeh a koniec jedného cviku, patrí do kapitoly 3.
- **Súvisiace:** 3.1, 3.2, 3.3, 3.4, 3.5, 3.6
- **Stav:** PARTIAL

### 2.4 Štruktúra testovania a poradie disciplín

- **id:** `system-preverovania-vykonnosti-sportovca-04`
- **Účel:** Určiť oficiálne poradie stanovišť a to, že pretekár ide od 1 ďalej v číselnom poradí.
- **Očakávaný obsah:** Súťažné poradie. Tréningové poradie sa tu necituje znova, je v 2.7.
- **Hranice:** Tréningová zostava (angličáky druhé) je 2.7 a 3.10. Časy fáz sú 2.5 a 2.6.
- **Pravidlá zaraďovania:** Text o poradí a prechodoch medzi stanovišťami v súťažnom teste. Iné poradie použité len v príprave ide do 2.7.
- **Súvisiace:** 2.7, 3.10, 17.4
- **Stav:** PARTIAL

### 2.5 Aktívna fáza a regeneračná fáza

- **id:** `system-preverovania-vykonnosti-sportovca-05`
- **Účel:** Oddeliť čas práce a čas na presun a prípravu.
- **Očakávaný obsah:** 2 minúty práce, prerušenie je dovolené, 2 minúty regenerácie. Šesť stanovišť trvá približne 22 minút: 12 minút cvičenia a 10 minút prestávok. Po poslednom cviku sa ďalšia prestávka nepočíta.
- **Hranice:** Predlžovanie fáz v príprave je 2.6. Regenerácia medzi disciplínami ako únavová téma je 12.6 a 17.6, s odkazom sem.
- **Pravidlá zaraďovania:** Text, ktorý definuje dve fázy súťažného formátu. Text o tom, ako sa fázy v príprave skracujú alebo predlžujú, ide do 2.6.
- **Súvisiace:** 2.6, 12.6, 17.6
- **Stav:** EXISTING

### 2.6 Tréningový testovací režim 1:00 / 1:00 až 2:00 / 2:00

- **id:** `system-preverovania-vykonnosti-sportovca-06`
- **Účel:** Popísať, ako sa v príprave obe fázy predlžujú spolu a ako často sa test v tréningu opakuje.
- **Očakávaný obsah:** Rovnako dlhá práca a oddych od 1:00 / 1:00 po 2:00 / 2:00. Frekvencia raz za týždeň alebo dvakrát do mesiaca. Trvanie 11 a 22 minút tak, ako je v pôvodnom texte. Plán nepredpisuje počet opakovaní.
- **Hranice:** Súťažné 2:00 / 2:00 a počítanie 22 minút sú v 2.5. Týždenné kroky simulácie sú 15.11. Záverečný test, ktorý ten istý režim použije na konci, je kapitola 18 a sem sa neodpisuje druhý raz.
- **Pravidlá zaraďovania:** Text o tréningovom čase testu, jeho frekvencii a o tom, že cvičenec si počty zapisuje. Text o súťažnom dni a rozhodcovi ide do 2.7 alebo 17.
- **Súvisiace:** 2.5, 15.3, 15.11, 18.1
- **Stav:** EXISTING

### 2.7 Rozdiel medzi tréningovým a súťažným režimom

- **id:** `system-preverovania-vykonnosti-sportovca-07`
- **Účel:** Oddeliť pevné súťažné pravidlá od toho, čo sa v príprave mení.
- **Očakávaný obsah:** Súťažné poradie šiestich cvikov Gold, 2 minúty práce a 2 minúty regenerácie, kontrola podľa IFBB. V tréningu sa môže meniť čas, poradie aj počet cvikov. Časové rozloženie testov je v 15.11.
- **Hranice:** Technika ostáva kapitola 3. Charakter súťažného týždňa je kapitola 17. Hodnoty času po týždňoch sú 15.11.
- **Pravidlá zaraďovania:** Text, ktorý porovnáva tréning a súťaž. Samotný súťažný mikrocyklus pred štartom ide do kapitoly 17.
- **Súvisiace:** 2.4, 3.10, 15.11, 17.1
- **Stav:** EXISTING

### 2.8 Pravidlá a oficiálne technické štandardy IFBB

- **id:** `system-preverovania-vykonnosti-sportovca-08`
- **Účel:** Držať odkaz na oficiálne pravidlá a hranicu, čo je štandard a čo je výklad plánu.
- **Očakávaný obsah:** Oficiálne predpisy IFBB so zdrojom Gold a SpeedFIT. Technika je v kapitole 3. Video katalóg je žltá značka ako v aplikácii, bez URL v pláne. Spor v texte o špičkách na hrazdu sa nerozhoduje.
- **Hranice:** Nepísať sem druhú kópiu techniky. Nepísať sem váhy EMOM ani Speed Fit.
- **Pravidlá zaraďovania:** Nový odkaz na oficiálne pravidlá, zmena štandardu, spor v znení pravidiel. Tréningová dávka, ktorá pravidlá necituje, sem nepatrí.
- **Súvisiace:** 2.1, 3.9, 17.4
- **Stav:** PARTIAL

---

## 3. Referenčné cviky a technika ich prevedenia

- **id:** `referencne-cviky`
- **Účel:** Mať jedno miesto pre prevedenie šiestich referenčných cvikov Gold.
- **Očakávaný obsah:** Štart, priebeh, koniec, váhy, čo robí opakovanie neplatným. Súhrn svalov, chyby, štandardy a tréningové varianty ako samostatné podkapitoly, keď budú mať vlastný text.
- **Hranice:** Ako sa cvik dávkuje v sile, EMOM alebo Speed Fit, je kapitola toho modulu. Vstupný test výkonu je 4.3. Súťažné poradie je 2.4.
- **Pravidlá zaraďovania:** Text, ktorého význam je „ako vyzerá platné opakovanie tohto cviku“. Počty sérií, minút EMOM alebo pokusov Speed Fit idú do kapitol 6, 7 alebo 8.
- **Súvisiace:** 2.3, 2.8, 4.3, 6, 7, 8
- **Stav:** PARTIAL

### 3.1 Pull-Ups – zhyby na hrazde

- **id:** `referencne-cviky-01`
- **Účel:** Podržať oficiálne prevedenie prísnych zhybov nadhmatom.
- **Očakávaný obsah:** Úchop, brada nad hrazdu, vystreté lakťe, pauza 1 sekunda, zákaz švihu.
- **Hranice:** Záťažové zhyby v module SILA sú 6.4. EMOM počty sú 7.5. Sem nepatrí progres váhy.
- **Pravidlá zaraďovania:** Význam je štandard zhybu na stanovišti. Ak text hovorí, koľko kilogramov a sérií ide v silovom tréningu, patrí do kapitoly 6.
- **Súvisiace:** 2.8, 6.4, 7.5
- **Stav:** EXISTING

### 3.2 Kettlebell Squat & Pull – drep s kettlebellom a príťahom

- **id:** `referencne-cviky-02`
- **Účel:** Podržať prevedenie a váhu kettlebellu na tomto stanovišti.
- **Očakávaný obsah:** 32 kg muži, 24 kg ženy, dno na zem, príťah k hrudníku, návrat do stoja.
- **Hranice:** Mŕtvy ťah a drep v module SILA sú iný cvik (6.6). EMOM „drep s príťahom na bradu“ je dávkovanie v 7.5, nie druhý technický popis.
- **Pravidlá zaraďovania:** Oficiálny cvik stanovišťa. Silový drep alebo mŕtvy ťah ako doplnok modulu SILA ide do 6.6.
- **Súvisiace:** 6.6, 7.5
- **Stav:** EXISTING

### 3.3 Dips – kľuky na bradlách

- **id:** `referencne-cviky-03`
- **Účel:** Podržať prevedenie dipov s nohami vpredu.
- **Očakávaný obsah:** Vystreté lakťe, 90°, pauza hore, zákaz švihu.
- **Hranice:** Záťažové dipy v sile sú 6.4. EMOM počty sú 7.5.
- **Pravidlá zaraďovania:** Štandard dipu na stanovišti. Dávka a pridaná váha v tréningu idú do kapitoly 6 alebo 7 podľa toho, či ide o maximum, alebo o opakovania v čase.
- **Súvisiace:** 6.4, 7.5
- **Stav:** EXISTING

### 3.4 Walking Lunges – chôdza vo výpadoch

- **id:** `referencne-cviky-04`
- **Účel:** Podržať prevedenie výpadov v chôdzi s činkou na pleciach.
- **Očakávaný obsah:** 50 kg muži, 30 kg ženy, 90° v oboch kolenách, koleno zadnej nohy na zem, činka ostáva na pleciach celé 2 minúty.
- **Hranice:** EMOM počty výpadov sú 7.5. Speed Fit počty sú 8.7.
- **Pravidlá zaraďovania:** Štandard súťažného výpadu. Počet opakovaní v minúte alebo v pokuse ide do modulu, ktorý ho predpisuje.
- **Súvisiace:** 7.5, 8.7
- **Stav:** EXISTING

### 3.5 Toes to Bar – zdvihy špičiek k hrazde

- **id:** `referencne-cviky-05`
- **Účel:** Podržať znenie pravidiel vrátane vnútorného rozporu zdroja.
- **Očakávaný obsah:** Vis, špičky na hrazdu, drieková a hrudná chrbtica, vystreté lakťe, kotúč 10 kg, a veta zdroja o chodidlách na zemi. Spor sa nerozhoduje.
- **Hranice:** EMOM „zdvih nôh“ je dávka v 7.5. Sem nepatrí oprava oficiálneho textu.
- **Pravidlá zaraďovania:** Text o štandarde tohto stanovišťa. Ak by niekto chcel spor „vyhrať“ prepisom, zastaví sa v SOURCE a ostane NEEDS_REVIEW.
- **Súvisiace:** 2.8, 7.5
- **Stav:** NEEDS_REVIEW

### 3.6 Devil Press – kombinovaný celotelový cvik s jednoručkami

- **id:** `referencne-cviky-06`
- **Účel:** Podržať prevedenie angličáka a devil press a zákaz trhu.
- **Očakávaný obsah:** 15 kg muži, 10 kg ženy, angličák do 90°, príťah a tlak nad hlavu, trh sa neuznáva.
- **Hranice:** EMOM a Speed Fit počty sú 7.5 a 8.7. Remízové pravidlo, ktoré tento cvik používa, je 2.2.
- **Pravidlá zaraďovania:** Štandard stanovišťa. Tréningový počet opakovaní ide do modulu.
- **Súvisiace:** 2.2, 7.5, 8.7
- **Stav:** EXISTING

### 3.7 Súhrnná analýza zapojených svalových skupín

- **id:** `referencne-cviky-07`
- **Účel:** Mať jedno miesto pre hlavné a pomocné svalové skupiny šiestich referenčných cvikov.
- **Očakávaný obsah:** Úvod, tabuľka cvik / hlavné svaly / pomocné a stabilizačné svaly, súhrn. Nie pevné poradie podľa aktivácie a nie druhý technický popis opakovania.
- **Hranice:** Jednotlivá veta o chybnej polohe ostáva v 3.1–3.6, ak je súčasťou štandardu. Tréning svalovej skupiny mimo referenčných cvikov nie je katalóg programu.
- **Pravidlá zaraďovania:** Text, ktorého hlavný význam je „ktoré svaly cvik nesie“. Štandard platného opakovania ostáva pri cviku.
- **Súvisiace:** 1.4, 10.5
- **Stav:** EXISTING

### 3.8 Technické chyby a bezpečnostné zásady

- **id:** `referencne-cviky-08`
- **Účel:** Zbierať chyby, ktoré platia naprieč cvikmi, keď taký súhrn vznikne.
- **Očakávaný obsah:** Súhrn. Zákaz švihu a podmienky neplatného opakovania zatiaľ ostávajú v texte cviku, aby sa oficiálny odsek neroztrhol.
- **Hranice:** Nepresúvať vety preč z 3.1–3.6, kým sú súčasťou citovaného štandardu. Bolesť a zdravotná stopka sú 1.9 a 10.3.
- **Pravidlá zaraďovania:** Nový súhrn chýb. Veta, ktorá je podmienkou platnosti jedného cviku, ostáva pri tom cviku.
- **Súvisiace:** 1.7, 3.9, 10.3
- **Stav:** NEEDS_CONTENT

### 3.9 Oficiálne štandardy platných a neplatných opakovaní

- **id:** `referencne-cviky-09`
- **Účel:** Pripomenúť, že platnosť rozhoduje rozhodca podľa pravidiel pri cviku.
- **Očakávaný obsah:** Odkaz na 3.1–3.6 a 2.8. Bez druhej kópie tých istých viet.
- **Hranice:** Tréningový zápis, kde počty píše cvičenec, je 2.6 a 16.3.
- **Pravidlá zaraďovania:** Text o tom, kto a podľa čoho počíta opakovanie v súťaži. Samotné kritérium cviku ostáva pri cviku.
- **Súvisiace:** 2.1, 2.8, 17.4
- **Stav:** PARTIAL

### 3.10 Varianty cvikov a ich využitie pri tréningovej príprave

- **id:** `referencne-cviky-10`
- **Účel:** Oddeliť súťažný cvik od tréningovej varianty a od iného poradia v príprave.
- **Očakávaný obsah:** Odkaz na tréningové poradie v 2.7. Doplnkový drep namiesto mŕtveho ťahu je 6.6, nie variant referenčného stanovišťa.
- **Hranice:** Nevytvárať katalóg cudzích cvikov. Silver a Bronze sa nerozpisujú, kým plán rozpisuje Gold.
- **Pravidlá zaraďovania:** Text o náhrade alebo o tréningovom poradí referenčného pohybu. Nový cvik mimo šiestich stanovišť a mimo modulu SILA sa bez rozhodnutia nepridáva.
- **Súvisiace:** 2.7, 6.6
- **Stav:** PARTIAL

---

## 4. Vstupná diagnostika a hodnotenie výkonnosti

- **id:** `vstupna-diagnostika`
- **Účel:** Zistiť, s čím človek do programu vstupuje, a pomenovať slabú stránku skôr, než sa skladá plán.
- **Očakávaný obsah:** Vstupné údaje, testy schopností, šesť cvikov, referenčné hodnoty, hodnotenie štyroch schopností, záver o úrovni.
- **Hranice:** Popis disciplíny je kapitola 2. Technika je kapitola 3. Čísla, ktoré plán prepočítava (maximá, štarty EMOM), sa zadávajú v 15.9. Záverečné porovnanie je kapitola 18. Táto kapitola zatiaľ nemá vlastný odborný text.
- **Pravidlá zaraďovania:** Text o vstupnom stave konkrétneho človeka alebo o tom, ako sa vstup meria. Opakovaný tréningový test v priebehu prípravy je 2.6. Záver programu je kapitola 18.
- **Súvisiace:** 2.6, 15.9, 18.3
- **Stav:** NEEDS_CONTENT

### 4.1 Zber vstupných informácií

- **id:** `vstupna-diagnostika-01`
- **Účel:** Určiť, ktoré fakty o človeku plán potrebuje, kým niečo predpíše.
- **Očakávaný obsah:** Cieľ, čas, obmedzenia, pohlavie tam, kde mení váhu náradia. Bez zdravotnej diagnózy.
- **Hranice:** Formulár maxim a štartov v aplikácii plánu je 15.9. Otázky enginu B sú proces, nie táto kapitola ako text pre čitateľa.
- **Pravidlá zaraďovania:** Význam „čo treba vedieť na začiatku“. Hotové maximum v kilogramoch, ktoré už mení tabuľku sily, je 15.9.
- **Súvisiace:** 1.7, 15.9
- **Stav:** NEEDS_CONTENT

### 4.2 Vstupné testovanie pohybových schopností

- **id:** `vstupna-diagnostika-02`
- **Účel:** Oddeliť test schopností od bežnej tréningovej jednotky.
- **Očakávaný obsah:** Ako sa na vstupe pozrie sila, silová vytrvalosť, dynamika a kondícia. Zatiaľ prázdne.
- **Hranice:** Šesť cvikov ako jeden okruh je 4.3. Priebežné grafy sú kapitola 16.
- **Pravidlá zaraďovania:** Text o vstupnom teste schopnosti, ktorá nie je samotný okruh šiestich cvikov. Okruh ide do 4.3.
- **Súvisiace:** 4.3, 4.5, 4.6, 4.7, 4.8
- **Stav:** NEEDS_CONTENT

### 4.3 Testovanie šiestich referenčných cvikov

- **id:** `vstupna-diagnostika-03`
- **Účel:** Použiť šesť cvikov ako vstupný obraz výkonu, nie ako každodenný tréning.
- **Očakávaný obsah:** Odkaz na režim v 2.6 a na techniku v kapitole 3. Vlastný postup vstupu zatiaľ chýba.
- **Hranice:** Nepísať sem znova štandardy cvikov ani týždennú simuláciu.
- **Pravidlá zaraďovania:** Text o prvom alebo vstupnom prejdení šiestich cvikov. Opakovaná simulácia v kalendári je 15.11 a 17.2.
- **Súvisiace:** 2.6, 3, 18.2
- **Stav:** NEEDS_CONTENT

### 4.4 Referenčné hodnoty a výkonnostné parametre

- **id:** `vstupna-diagnostika-04`
- **Účel:** Mať miesto pre čísla, voči ktorým sa vstup porovná, keď budú zo zdroja.
- **Očakávaný obsah:** Len hodnoty, ktoré sú v registri zdrojov. Inak prázdne.
- **Hranice:** 70 % maxima v module SILA je 6.2, nie všeobecná norma populácie.
- **Pravidlá zaraďovania:** Normy a referenčné pásma. Osobné maximum konkrétneho človeka je vstup 4.1 alebo výpočet 15.9.
- **Súvisiace:** 6.2, 15.9
- **Stav:** NEEDS_CONTENT

### 4.5 Hodnotenie sily a relatívnej sily

- **id:** `vstupna-diagnostika-05`
- **Účel:** Ako z vstupu prečítať silu. Metodika tréningu sily sem nepatrí.
- **Očakávaný obsah:** Spôsob hodnotenia. Zatiaľ prázdne.
- **Hranice:** Tréning sily je kapitola 6.
- **Pravidlá zaraďovania:** Text hodnotí vstupnú silu. Text učí, ako silu zvyšovať, ide do kapitoly 6.
- **Súvisiace:** 6.2, 5.6
- **Stav:** NEEDS_CONTENT

### 4.6 Hodnotenie silovej vytrvalosti

- **id:** `vstupna-diagnostika-06`
- **Účel:** Ako z vstupu prečítať silovú vytrvalosť.
- **Očakávaný obsah:** Spôsob hodnotenia. Zatiaľ prázdne.
- **Hranice:** Tréning je kapitola 7. EMOM dávky nie sú vstupná norma.
- **Pravidlá zaraďovania:** Hodnotenie vstupu. Metóda rozvoja ide do kapitoly 7.
- **Súvisiace:** 7.1, 2.2
- **Stav:** NEEDS_CONTENT

### 4.7 Hodnotenie rýchlosti a dynamiky

- **id:** `vstupna-diagnostika-07`
- **Účel:** Ako z vstupu prečítať rýchlosť a výbušnosť.
- **Očakávaný obsah:** Spôsob hodnotenia. Zatiaľ prázdne.
- **Hranice:** Tréning je kapitola 8.
- **Pravidlá zaraďovania:** Hodnotenie vstupu. Speed Fit ako tréningová jednotka je 8.7.
- **Súvisiace:** 8.1
- **Stav:** NEEDS_CONTENT

### 4.8 Hodnotenie kondičnej vytrvalosti

- **id:** `vstupna-diagnostika-08`
- **Účel:** Ako z vstupu prečítať kondíciu.
- **Očakávaný obsah:** Spôsob hodnotenia. Zatiaľ prázdne.
- **Hranice:** Tréning je kapitola 9. Tep v grafe progresu je 16.1.
- **Pravidlá zaraďovania:** Hodnotenie vstupu. Intervalový tréning ide do kapitoly 9.
- **Súvisiace:** 9.1, 16.1
- **Stav:** NEEDS_CONTENT

### 4.9 Vyhodnotenie vstupnej úrovne a identifikácia slabých stránok

- **id:** `vstupna-diagnostika-09`
- **Účel:** Zložiť vstupy do vety, ktorá hovorí, čo je slabé a čo plán má preto ťahať.
- **Očakávaný obsah:** Záver diagnostiky a odkaz na skladanie plánu v 15.6 a 15.9. Zatiaľ prázdne.
- **Hranice:** Samotný kalendár je 15.7 a 15.8. Záverečné porovnanie so vstupom je 18.3.
- **Pravidlá zaraďovania:** Syntéza vstupu a pomenovanie slabiny. Konkrétny týždenný rozpis, ktorý z toho vznikne, je kapitola 15.
- **Súvisiace:** 15.6, 15.9, 18.3
- **Stav:** NEEDS_CONTENT

---

## 5. Základy športovej prípravy a fyziológie výkonu

- **id:** `zaklady-pripravy`
- **Účel:** Dať spoločný jazyk záťaže, schopností a energetických systémov, aby kapitoly 6–9 nemuseli každá znova vysvetľovať princíp.
- **Očakávaný obsah:** Princípy, adaptácia, schopnosti, parametre záťaže, energetické systémy, vzťah sily a silovej vytrvalosti, vzťah rýchlosti a kondície. Prehľadová tabuľka prác v cykle.
- **Hranice:** Dávka konkrétneho modulu je v jeho kapitole. Periodizácia fáz je kapitola 15. Nevymýšľať fyziológiu, kým nie je v zdrojoch.
- **Pravidlá zaraďovania:** Text, ktorý vysvetľuje princíp spoločný pre viac modulov. Keď text už predpisuje série, minúty alebo percentá jedného modulu, ide do kapitoly toho modulu. Tabuľka „čím sa práca rozvíja“ ostáva tu ako mapa, nie ako druhý rozpis.
- **Súvisiace:** 6, 7, 8, 9, 15.3
- **Stav:** PARTIAL

### 5.1 Základné princípy športového tréningu

- **id:** `zaklady-pripravy-01`
- **Účel:** Povedať, že každá práca v cykle má vlastný účel.
- **Očakávaný obsah:** Veta o účele práce. Ľahké kardio v druhej zóne tu ostáva ako príklad práce, ktorá nemá progres v grafe a slúži regenerácii. Podrobný výklad regenerácie sa neopakuje.
- **Hranice:** Grafy sú 16.1. Zaradenie kardia do dňa je 12.5 a 15.7.
- **Pravidlá zaraďovania:** Princíp, ktorý platí pre celý cyklus. Popis jedného tréningu ide do jeho kapitoly.
- **Súvisiace:** 9.2, 12.5, 16.1
- **Stav:** PARTIAL

### 5.2 Adaptácia organizmu na tréning

- **id:** `zaklady-pripravy-02`
- **Účel:** Vysvetliť adaptáciu, keď bude zdroj. Dovtedy prázdne.
- **Očakávaný obsah:** Čo sa mení opakovaním záťaže. Bez nových citácií.
- **Hranice:** Konkrétna progresia váhy je 6.7. Progresia času simulácie je 15.3.
- **Pravidlá zaraďovania:** Všeobecný mechanizmus adaptácie. Číselný krok jedného modulu ide do toho modulu.
- **Súvisiace:** 6.7, 15.3, 16.7
- **Stav:** NEEDS_CONTENT

### 5.3 Pohybové schopnosti a ich vzájomné prepojenie

- **id:** `zaklady-pripravy-03`
- **Účel:** Podržať odborný vzťah schopností ako prípravu na kapitoly 6–9.
- **Očakávaný obsah:** Odkaz na 1.3 a 1.4. Vlastný fyziologický výklad zatiaľ chýba. Tabuľka prác sem nepatrí, je v 5.4.
- **Hranice:** Neopakovať úvodnú filozofiu. Nezačínať tu rozpis.
- **Pravidlá zaraďovania:** Text o vzťahu schopností ako o princípe prípravy. Motivačná veta pre čitateľa na začiatku programu ostáva v kapitole 1.
- **Súvisiace:** 1.3, 1.4, 5.6, 5.7
- **Stav:** NEEDS_CONTENT

### 5.4 Tréningová záťaž a jej parametre

- **id:** `zaklady-pripravy-04`
- **Účel:** Mať mapu prác v cykle: čím sa ktorá práca rozvíja.
- **Očakávaný obsah:** Tabuľka Sila, Simulácia, EMOM, šprint po sile, tempo po EMOM, aktívny pohyb a ľahké kardio. Krátke parametre a odkaz na modul. Nie plný rozpis.
- **Hranice:** Plný silový rozpis je kapitola 6, EMOM kapitola 7, šprint a tempo kapitola 9, rozcvička kapitola 11.
- **Pravidlá zaraďovania:** Prehľad, ktorý porovnáva typy práce. Detail jednej práce ide do jej kapitoly, aj keď tabuľka tu ostane ako index.
- **Súvisiace:** 6.4, 7.5, 8.7, 9.4, 11.2
- **Stav:** EXISTING

### 5.5 Energetické systémy

- **id:** `zaklady-pripravy-05`
- **Účel:** Mať miesto pre energetické systémy, keď budú v zdrojoch.
- **Očakávaný obsah:** Prázdne, kým nie je citácia. Poznámka, že sa nedopĺňajú bez registra zdrojov, ostáva.
- **Hranice:** Intervalové okná v sekundách sú kapitola 9, nie táto teória.
- **Pravidlá zaraďovania:** Výklad energetických systémov. Konkrétny intervalový recept ide do kapitoly 9.
- **Súvisiace:** 9.2, 9.3
- **Stav:** NEEDS_CONTENT

### 5.6 Vzťah maximálnej sily a silovej vytrvalosti

- **id:** `zaklady-pripravy-06`
- **Účel:** Vysvetliť vzťah raz, aby ho kapitola 6 a 7 len používali.
- **Očakávaný obsah:** Zatiaľ prázdne. Neodvodiť vzťah z tabuliek bez zdroja.
- **Hranice:** 6.2 je maximum a percento v sile. 7.2 na tento výklad odkáže, neopakuje ho.
- **Pravidlá zaraďovania:** Text, ktorého téma je vzťah dvoch schopností. Dávka jednej z nich ide do jej kapitoly.
- **Súvisiace:** 6.2, 7.2
- **Stav:** NEEDS_CONTENT

### 5.7 Vzťah rýchlosti, dynamiky a kondičnej vytrvalosti

- **id:** `zaklady-pripravy-07`
- **Účel:** Vysvetliť vzťah raz pre kapitoly 8 a 9.
- **Očakávaný obsah:** Zatiaľ prázdne.
- **Hranice:** Speed Fit je kapitola 8. Intervaly sú kapitola 9.
- **Pravidlá zaraďovania:** Vzťah schopností. Recept jednotky ide do kapitoly 8 alebo 9.
- **Súvisiace:** 8.1, 9.3
- **Stav:** NEEDS_CONTENT

---

## 6. Silová príprava

- **id:** `silova-priprava`
- **Účel:** Rozvíjať maximálnu a relatívnu silu a ukázať, ako ju dávkuje modul SILA.
- **Očakávaný obsah:** Základy, maximum a percento, metódy, parametre, RIR a RPE, výber cvikov, progresia, modul v aplikácii.
- **Hranice:** Silová vytrvalosť a EMOM sú kapitola 7. Technika referenčných cvikov je kapitola 3. Vstupné hodnotenie sily je 4.5.
- **Pravidlá zaraďovania:** Text o ťažkej silovej práci, nízkom počte opakovaní, percente maxima a module Silový tréning. Text o opakovaniach v minúte alebo o udržaní opakovania v čase ide do kapitoly 7, aj keď používa tie isté cviky.
- **Súvisiace:** 3, 5.6, 7, 15.9
- **Stav:** PARTIAL

### 6.1 Základy silového tréningu

- **id:** `silova-priprava-01`
- **Účel:** Povedať, čo sa v tomto programe silou myslí, kým príde dávka.
- **Očakávaný obsah:** Zatiaľ prázdne. Praktická dávka je v 6.4 a 6.8, aby sa tu neopakovala.
- **Hranice:** 6.4 sú čísla. 6.8 je modul.
- **Pravidlá zaraďovania:** Úvodný výklad sily. Tabuľka 70 % sem nepatrí.
- **Súvisiace:** 5.1, 6.4
- **Stav:** NEEDS_CONTENT

### 6.2 Maximálna a relatívna sila

- **id:** `silova-priprava-02`
- **Účel:** Ukázat, že štartovacia váha je podiel maxima, nie ľubovoľné číslo.
- **Očakávaný obsah:** 70 % maxima, zaokrúhlenie na kotúč, deliteľ 1,25 kg a 2,5 kg, pravidlo nižšieho kotúča medzi dvoma.
- **Hranice:** Ako váha týždenne rastie, je 6.7. Zadanie maxima človekom je 15.9.
- **Pravidlá zaraďovania:** Text o maxime, percente a zaokrúhlení. Týždenný krok váhy ide do 6.7.
- **Súvisiace:** 4.5, 6.7, 15.9
- **Stav:** EXISTING

### 6.3 Metódy silového tréningu

- **id:** `silova-priprava-03`
- **Účel:** Mať miesto pre metódy, keď budú napísané. Dávka 3–5 × 3–5 tu nie je druhý raz.
- **Očakávaný obsah:** Výklad metód. Zatiaľ poznámka, že chýba.
- **Hranice:** Čísla jednotky sú 6.4.
- **Pravidlá zaraďovania:** Názov a zmysel metódy. Konkrétny riadok tabuľky cvik–váha–série ide do 6.4 alebo 6.8.
- **Súvisiace:** 6.4
- **Stav:** NEEDS_CONTENT

### 6.4 Tréningové parametre a dávkovanie

- **id:** `silova-priprava-04`
- **Účel:** Predpísať série, opakovania, oddych a štartovacie percento.
- **Očakávaný obsah:** Tri cviky, 3–5 sérií, 3–5 opakovaní, oddych 3 minúty, 70 %, zaokrúhlenie zhybov a dipov na 1,25 kg, mŕtveho ťahu na 2,5 kg.
- **Hranice:** Výber drep namiesto mŕtveho ťahu je 6.6. Progresia príkladom je 6.7. Tabuľka prepočtu je 6.8, lebo ju kreslí formulár.
- **Pravidlá zaraďovania:** Dávka silovej jednotky. Osobné kilogramy z formulára sa zobrazujú v 6.8, pravidlo ostáva tu.
- **Súvisiace:** 6.2, 6.6, 6.8
- **Stav:** EXISTING

### 6.5 RIR a RPE – riadenie intenzity

- **id:** `silova-priprava-05`
- **Účel:** Mať miesto pre RIR a RPE v silovej práci.
- **Očakávaný obsah:** Zatiaľ prázdne. Veta o RPE 5 pri zhyboch v EMOM ostáva v 7.5, lebo riadi silovú vytrvalosť, nie túto jednotku.
- **Hranice:** Neprenášať EMOM vetu sem.
- **Pravidlá zaraďovania:** Intenzita silových sérií. RPE v minútovej práci EMOM ide do 7.5.
- **Súvisiace:** 7.5
- **Stav:** NEEDS_CONTENT

### 6.6 Výber a technika doplnkových silových cvičení

- **id:** `silova-priprava-06`
- **Účel:** Povedať, ktoré silové cviky modul používa a aká náhrada je dovolená.
- **Očakávaný obsah:** Namiesto mŕtveho ťahu môže ísť drep. Oba používajú krok 2,5 kg. Technika referenčných stanovišť sa tu neopakuje.
- **Hranice:** Zhyb a dip ako stanovište sú 3.1 a 3.3. Ich silová dávka je 6.4.
- **Pravidlá zaraďovania:** Výber a náhrada cviku v silovom module. Oficiálny štandard stanovišťa ide do kapitoly 3.
- **Súvisiace:** 3.1, 3.3, 6.4
- **Stav:** EXISTING

### 6.7 Progresia a rozvoj sily

- **id:** `silova-priprava-07`
- **Účel:** Ukázat, ako váha v čase rastie a aký krok je dovolený.
- **Očakávaný obsah:** Príklad zhyb 20→40 kg, dip 50→80 kg, mŕtvy ťah 140→180 kg. Krok 1,25 kg len pri zhyboch a dipoch. Mŕtvy ťah a drep po 2,5 kg. Kedy váhu držať, zatiaľ chýba.
- **Hranice:** Zaokrúhlenie štartu je 6.2. Týždenné pravidlo „váha sa mení raz za týždeň“ v rámci celého plánu je aj 15.3. Čísla príkladu ostávajú tu.
- **Pravidlá zaraďovania:** Rast záťaže v sile. Rast času simulácie alebo opakovaní EMOM ide do svojej kapitoly.
- **Súvisiace:** 6.2, 15.3
- **Stav:** PARTIAL

### 6.8 SILA – tréningový modul aplikácie

- **id:** `silova-priprava-08`
- **Účel:** Spojiť výklad s modulom Silový tréning v aplikácii.
- **Očakávaný obsah:** Označenie modulu a tabuľka 70 % pre zhyby, dipy a mŕtvy ťah, ktorú plní formulár z 15.9.
- **Hranice:** Pravidlá dávky sú 6.4. Formulár nie je v tejto kapitole.
- **Pravidlá zaraďovania:** Text o tom, ako modul v aplikácii silu zobrazuje alebo spúšťa. Čistá metodika bez aplikácie ide do 6.1–6.7.
- **Súvisiace:** 6.4, 15.9
- **Stav:** EXISTING

---

## 7. Silová vytrvalosť a svalová odolnosť

- **id:** `silova-vytrvalost`
- **Účel:** Rozvíjať schopnosť opakovať prácu v čase. V tomto programe je jej hlavný modul EMOM.
- **Očakávaný obsah:** Základy, vzťah k maximálnej sile, metódy, intervalové opakovanie, EMOM, progresia, modul.
- **Hranice:** Maximálna sila je kapitola 6. Kondičné intervaly na bicykli a veslovaní sú kapitola 9. EMOM nie je kondičný kardio blok.
- **Pravidlá zaraďovania:** Text o opakovaní silového cviku v minútach, o rezerve opakovaní a o module EMOM. Text o šprinte, tempe alebo druhej srdcovej zóne ide do kapitoly 9, aj keď v týždni stojí hneď za EMOM.
- **Súvisiace:** 5.6, 6.2, 9.4, 15.10
- **Stav:** PARTIAL

### 7.1 Základy silovej vytrvalosti

- **id:** `silova-vytrvalost-01`
- **Účel:** Pomenovať schopnosť skôr, než príde rozpis EMOM.
- **Očakávaný obsah:** Zatiaľ prázdne. Rozpis sa nekopíruje z 7.5.
- **Hranice:** 7.5 je metodika EMOM.
- **Pravidlá zaraďovania:** Definícia schopnosti. Minútový rozpis ide do 7.5.
- **Súvisiace:** 5.6, 7.5
- **Stav:** NEEDS_CONTENT

### 7.2 Vzťah maximálnej sily a silovej vytrvalosti

- **id:** `silova-vytrvalost-02`
- **Účel:** Odkázať na jediný výklad vzťahu v 5.6 a povedať, čo z neho platí pre EMOM, keď výklad bude.
- **Očakávaný obsah:** Odkaz. Bez druhého teoretického textu.
- **Hranice:** 5.6 je zdroj výkladu. 6.2 je percento v sile.
- **Pravidlá zaraďovania:** Aplikácia vzťahu na silovú vytrvalosť. Samotný výklad princípu ide do 5.6.
- **Súvisiace:** 5.6, 6.2
- **Stav:** NEEDS_CONTENT

### 7.3 Metódy rozvoja silovej vytrvalosti

- **id:** `silova-vytrvalost-03`
- **Účel:** Mať miesto pre metódy okrem konkrétneho EMOM rozpisu.
- **Očakávaný obsah:** Zatiaľ prázdne.
- **Hranice:** EMOM ako použitá metóda je 7.5.
- **Pravidlá zaraďovania:** Názov a zmysel metódy. Rozpis šiestich cvikov v minútach ide do 7.5.
- **Súvisiace:** 7.5
- **Stav:** NEEDS_CONTENT

### 7.4 Intervalové a opakované zaťaženie

- **id:** `silova-vytrvalost-04`
- **Účel:** Pomenovať opakovanú prácu silou v krátkych oknách.
- **Očakávaný obsah:** Odkaz na EMOM v 7.5. Kondičné okná 10 sekúnd a 15–30 sekúnd sem nepatria.
- **Hranice:** Kapitola 9.
- **Pravidlá zaraďovania:** Opakovaná silová práca. Beh, bicykel, veslovanie a srdcová zóna idú do kapitoly 9.
- **Súvisiace:** 7.5, 9.4
- **Stav:** PARTIAL

### 7.5 EMOM – metodika a tréningové využitie

- **id:** `silova-vytrvalost-05`
- **Účel:** Predpísať EMOM šiestich cvikov Gold.
- **Očakávaný obsah:** 5 až 10 minút na cvik, poradie, rezerva a RPE 5 pri zhyboch, posledná minúta na maximum, štartovacie počty angličákov, dipov, zdvihu nôh, drepu a výpadov, váhy angličákov, tabuľka sérií.
- **Hranice:** Štandard cviku je kapitola 3. Interval po EMOM je 9.4. Štartovacie čísla zadáva človek v 15.9. Vzťah k sile sa tu neprednáša znova.
- **Pravidlá zaraďovania:** Text, ktorý hovorí, čo sa deje v minúte EMOM a ako číslo rastie. Kardiotabuľka za tým istým dňom ide do kapitoly 9.
- **Súvisiace:** 3, 7.7, 9.4, 15.9
- **Stav:** EXISTING

### 7.6 Progresia silovej vytrvalosti

- **id:** `silova-vytrvalost-06`
- **Účel:** Držať pravidlá rastu EMOM, keď budú oddelené od rozpisu. Zatiaľ sú v 7.5.
- **Očakávaný obsah:** Odkaz na vety o pridaní opakovania a o predĺžení minút v 7.5. Bez kópie tabuliek.
- **Hranice:** 7.5 ostáva plný rozpis.
- **Pravidlá zaraďovania:** Samostatné pravidlo progresie, ktoré nemá byť nový rozpis. Dnešné vety o raste ostávajú v 7.5, kým sa vedome nerozdelia.
- **Súvisiace:** 7.5, 16.5
- **Stav:** PARTIAL

### 7.7 EMOM – tréningový modul aplikácie

- **id:** `silova-vytrvalost-07`
- **Účel:** Spojiť metodiku s modulom EMOM v aplikácii.
- **Očakávaný obsah:** Modul je v 7.5 spolu s označením. Tu je odkaz, nie druhý rozpis.
- **Hranice:** Neopakovať tabuľku.
- **Pravidlá zaraďovania:** Text o ovládaní modulu v aplikácii. Čísla sérií ostávajú v 7.5.
- **Súvisiace:** 7.5, 16.1
- **Stav:** PARTIAL

---

## 8. Rýchlosť, dynamika a výbušnosť

- **id:** `dynamika-vybuchnost`
- **Účel:** Rozvíjať rýchle a výbušné prevedenie a ukázať modul Speed Fit.
- **Očakávaný obsah:** Základy, metódy, plyometria, akcelerácia, dynamika referenčných pohybov, progresia, modul.
- **Hranice:** Silová vytrvalosť je kapitola 7. Kondičný šprint na bicykli po sile je kapitola 9, nie Speed Fit. Technika cviku je kapitola 3.
- **Pravidlá zaraďovania:** Text o krátkom maximálnom úsilí na stanovišti, o pokusoch a o Speed Fit. Minútová práca EMOM ide do kapitoly 7. Desaťsekundový šprint na stroji ide do kapitoly 9.
- **Súvisiace:** 3, 5.7, 9.3
- **Stav:** PARTIAL

### 8.1 Základy dynamiky a výbušnosti

- **id:** `dynamika-vybuchnost-01`
- **Účel:** Pomenovať schopnosť. Rozpis Speed Fit tu nie je.
- **Očakávaný obsah:** Zatiaľ prázdne.
- **Hranice:** 8.7 je modul.
- **Pravidlá zaraďovania:** Definícia. Počty pokusov idú do 8.6 a 8.7.
- **Súvisiace:** 5.7, 8.7
- **Stav:** NEEDS_CONTENT

### 8.2 Metódy rozvoja výbušnosti

- **id:** `dynamika-vybuchnost-02`
- **Účel:** Mať miesto pre metódy okrem hotového Speed Fit.
- **Očakávaný obsah:** Zatiaľ prázdne.
- **Hranice:** 8.7.
- **Pravidlá zaraďovania:** Metóda. Konkrétne 6 / 5 / 4 a 10 / 8 / 6 idú do modulu.
- **Súvisiace:** 8.7
- **Stav:** NEEDS_CONTENT

### 8.3 Plyometrický tréning

- **id:** `dynamika-vybuchnost-03`
- **Účel:** Mať miesto pre plyometriu mimo stanovišť Speed Fit.
- **Očakávaný obsah:** Zatiaľ len poznámka, že sa doplní. Bez vymyslených doskokov.
- **Hranice:** Speed Fit nie je plyometrická kapitola.
- **Pravidlá zaraďovania:** Odrazy a plyometria. Stanovištia angličákov, zhybov a výpadov v pokusoch sú 8.7.
- **Súvisiace:** 8.7
- **Stav:** NEEDS_CONTENT

### 8.4 Rýchlostná a akceleračná príprava

- **id:** `dynamika-vybuchnost-04`
- **Účel:** Mať miesto pre akceleráciu mimo kondičného šprintu v kapitole 9.
- **Očakávaný obsah:** Zatiaľ prázdne.
- **Hranice:** 15 minút šprintu po sile je 9.4.
- **Pravidlá zaraďovania:** Rýchlosť pohybu ako schopnosť. Interval s oknom a oddychom na stroji ide do kapitoly 9.
- **Súvisiace:** 9.4
- **Stav:** NEEDS_CONTENT

### 8.5 Dynamické prevedenie referenčných pohybov

- **id:** `dynamika-vybuchnost-05`
- **Účel:** Povedať, ako sa referenčný pohyb robí rýchlo, keď to nie je súťažný štandard pomalého opakovania.
- **Očakávaný obsah:** Zatiaľ prázdne. Súťažný zákaz švihu ostáva v kapitole 3.
- **Hranice:** Neoslabiť štandard platného opakovania.
- **Pravidlá zaraďovania:** Zámerne rýchle prevedenie v tréningu dynamiky. Veta „švih je neplatný“ ostáva pri cviku v kapitole 3.
- **Súvisiace:** 3.1, 3.8, 8.7
- **Stav:** NEEDS_CONTENT

### 8.6 Progresia rýchlosti a výbušnosti

- **id:** `dynamika-vybuchnost-06`
- **Účel:** Ukázat, ako počty v pokusoch rastú po týždňoch.
- **Očakávaný obsah:** Tabuľka Speed Fit. Rovnaký počet na angličákoch, zhyboch a výpadoch. Medzi pokusmi 3–5 minút.
- **Hranice:** Úvodná veta o troch pokusoch je pri module v 8.7. Tabuľka je tu.
- **Pravidlá zaraďovania:** Týždenný rast pokusov. Popis, že ide o modul aplikácie, je 8.7.
- **Súvisiace:** 8.7, 15.3
- **Stav:** EXISTING

### 8.7 SpeedFIT – tréningový modul aplikácie

- **id:** `dynamika-vybuchnost-07`
- **Účel:** Spojiť výklad s modulom Speed Fit.
- **Očakávaný obsah:** Tri pokusy, oddych 3–5 minút, štart 6, 5 a 4, koniec 10, 8 a 6, stanovištia angličáky, zhyby, výpady.
- **Hranice:** Týždenná tabuľka je 8.6. Plyometria je 8.3.
- **Pravidlá zaraďovania:** Text o module a o tom, čo pokus obsahuje. Stĺpce týždňov sú 8.6.
- **Súvisiace:** 8.6, 15.9
- **Stav:** EXISTING

---

## 9. Kondičná príprava a vytrvalosť

- **id:** `kondicna-priprava`
- **Účel:** Rozvíjať aeróbnu prácu a vysokointenzívne intervaly, ktoré nie sú EMOM.
- **Očakávaný obsah:** Základy, aeróbny tréning, anaeróbna práca, intervaly, riadenie záťaže, oddych medzi úsekmi, modul Cardio.
- **Hranice:** EMOM je kapitola 7. Speed Fit je kapitola 8. Regeneračný zmysel ľahkého kardia je aj 12.5. Tu je spôsob, akým sa kardio robí.
- **Pravidlá zaraďovania:** Text o bicykli, veslovaní, srdcovej zóne, šprinte okolo 10 sekúnd a o tempe 80–90 %. Text o opakovaniach cviku s vlastnou váhou alebo činami v minúte ide do kapitoly 7.
- **Súvisiace:** 5.5, 5.7, 7.5, 12.5
- **Stav:** PARTIAL

### 9.1 Základy kondičnej prípravy

- **id:** `kondicna-priprava-01`
- **Účel:** Povedať, že v pláne sú tri rôzne kondičné práce a že nemajú rovnaký progres.
- **Očakávaný obsah:** Veta, že intervaly sú na bicykli alebo veslovaní a že prvé dve práce majú progres a tretia nie.
- **Hranice:** Tabuľky okien sú 9.4. Druhá zóna je 9.2.
- **Pravidlá zaraďovania:** Rozlíšenie typov kondičnej práce. Čísla okien idú do 9.4.
- **Súvisiace:** 9.2, 9.4
- **Stav:** EXISTING

### 9.2 Aeróbny tréning

- **id:** `kondicna-priprava-02`
- **Účel:** Popísať ľahké kardio v druhej zóne a aktívny pohyb bez hľadania progresu.
- **Očakávaný obsah:** 30–60 minút v druhej zóne, aktívny pohyb okolo 30 minút, typ Light cardio, veta, že sa nehľadá progres.
- **Hranice:** Zaradenie do dňa a masáž sú 12.5 a 15.7. Čítanie grafu, kam sa ľahké kardio nedáva, je 16.1. Veta v 5.1 je princíp, tu je prevedenie.
- **Pravidlá zaraďovania:** Ľahká súvislá práca a aktívny pohyb. Tvrdý interval ide do 9.3 a 9.4.
- **Súvisiace:** 5.1, 11.2, 12.5, 16.1
- **Stav:** EXISTING

### 9.3 Anaeróbna kapacita a vysokointenzívny tréning

- **id:** `kondicna-priprava-03`
- **Účel:** Oddeliť maximálny šprint a prácu na 80–90 % od ľahkého kardia.
- **Očakávaný obsah:** Odkaz na tabuľky v 9.4, ktoré tieto dve práce číslujú. Bez druhého prepisu tabuliek.
- **Hranice:** 9.4 drží okná. EMOM nie je táto podkapitola.
- **Pravidlá zaraďovania:** Význam vysokej intenzity. Konkrétny rebríček okien ostáva v 9.4.
- **Súvisiace:** 9.4, 5.7
- **Stav:** PARTIAL

### 9.4 Intervalový tréning

- **id:** `kondicna-priprava-04`
- **Účel:** Predpísať oba intervalové rebríčky.
- **Očakávaný obsah:** 15 minút po sile, šprint okolo 10 sekúnd, okná 3:00 až 2:00. 30 minút po EMOM, 15–30 sekúnd na 80–90 %, okná od 3:00 po 2:00, najprv dlhšia práca, potom kratšie okno. Zvyšok pol minúty nespúšťa ďalší úsek.
- **Hranice:** EMOM, po ktorom tempo ide, je 7.5. Ľahké kardio je 9.2.
- **Pravidlá zaraďovania:** Okná, dĺžka práce a oddychu na stroji. Minúty cvikov Gold idú do 7.5.
- **Súvisiace:** 7.5, 9.2, 9.7
- **Stav:** EXISTING

### 9.5 Riadenie kondičnej záťaže

- **id:** `kondicna-priprava-05`
- **Účel:** Pomenovať, podľa čoho sa kondičná práca sťažuje.
- **Očakávaný obsah:** Odkaz na pravidlá v 9.4: po sile sa skracuje oddych, po EMOM sa najprv predĺži práca. Ľahké kardio progres nemá.
- **Hranice:** Neopakovať tabuľky.
- **Pravidlá zaraďovania:** Pravidlo, ako sa záťaž mení. Nový riadok tabuľky ide do 9.4.
- **Súvisiace:** 9.4, 16.4
- **Stav:** PARTIAL

### 9.6 Regenerácia medzi opakovanými úsekmi výkonu

- **id:** `kondicna-priprava-06`
- **Účel:** Vysvetliť oddych medzi intervalmi ako súčasť kondičnej dávky.
- **Očakávaný obsah:** Odkaz na stĺpce oddychu v 9.4. Oddych 2 minúty medzi disciplínami Fitness Challenge je 2.5, nie táto podkapitola.
- **Hranice:** 2.5, 12.6, 17.6.
- **Pravidlá zaraďovania:** Pauza medzi šprintmi alebo tempovými úsekmi. Pauza medzi stanovišťami okruhu ide do 2.5.
- **Súvisiace:** 2.5, 9.4, 16.1
- **Stav:** PARTIAL

### 9.7 Cardio – tréningový modul aplikácie

- **id:** `kondicna-priprava-07`
- **Účel:** Spojiť ľahké kardio s typom Light cardio v aplikácii.
- **Očakávaný obsah:** Odkaz na 9.2, kde je názov typu. Intervaly zatiaľ nemajú samostatný druhý modul v texte.
- **Hranice:** Neopakovať tabuľky z 9.4.
- **Pravidlá zaraďovania:** Text o spustení kardia v aplikácii. Recept intervalu ostáva v 9.4.
- **Súvisiace:** 9.2, 16.1
- **Stav:** PARTIAL

---

## 10. Mobilita, stabilita a prevencia zranení

- **id:** `mobilita-prevencia`
- **Účel:** Udržať rozsah, kontrolu pohybu a prevenciu tak, aby referenčné cviky ostali bezpečné.
- **Očakávaný obsah:** Mobilita, stabilita, prevencia, kompenzácia, vzťah k šiestich cvikom.
- **Hranice:** Rozcvička, ktorá pohyb len pripraví na jednotku, je kapitola 11. Veta o tom, kedy sú doplnkové cviky v poriadku, je periodizácia 15.2, nie zoznam mobilít. Zatiaľ tu nie je hotový zoznam.
- **Pravidlá zaraďovania:** Text o rozsahu, kontrole kĺbu, prevencii a kompenzácii. Rozcvičovací blok pred tréningom ide do kapitoly 11. Rozhodnutie, v ktorej fáze prípravy sú doplnkové cviky dovolené, ide do 15.2.
- **Súvisiace:** 3.8, 11, 15.2
- **Stav:** NEEDS_CONTENT

### 10.1 Mobilita a flexibilita

- **id:** `mobilita-prevencia-01`
- **Účel:** Mať miesto pre mobilitu. Zatiaľ prázdne.
- **Očakávaný obsah:** Čo sa má hýbať a prečo. Bez vymysleného zoznamu cvikov.
- **Hranice:** 11.2 je aktívny blok pred tréningom.
- **Pravidlá zaraďovania:** Rozsah a pohyblivosť ako vlastnosť. Krátka rozcvička pred jednotkou je kapitola 11.
- **Súvisiace:** 11.2
- **Stav:** NEEDS_CONTENT

### 10.2 Stabilita a kontrola pohybu

- **id:** `mobilita-prevencia-02`
- **Účel:** Mať miesto pre stabilitu. Zatiaľ prázdne.
- **Očakávaný obsah:** Kontrola polohy. Nie štandard súťažného opakovania.
- **Hranice:** Kapitola 3.
- **Pravidlá zaraďovania:** Kontrola a stabilita. Podmienka platného opakovania ostáva pri cviku.
- **Súvisiace:** 3.8
- **Stav:** NEEDS_CONTENT

### 10.3 Prevencia zranení

- **id:** `mobilita-prevencia-03`
- **Účel:** Mať miesto pre prevenciu. Zatiaľ prázdne.
- **Očakávaný obsah:** Zásady bez nových zdravotných tvrdení. Bolesť a stopka sú aj 1.7.
- **Hranice:** 1.7, 3.8.
- **Pravidlá zaraďovania:** Ako predchádzať zraneniu v príprave. Jednorazové bezpečnostné pravidlo programu je 1.7.
- **Súvisiace:** 1.7, 12.3
- **Stav:** NEEDS_CONTENT

### 10.4 Kompenzačné a doplnkové cvičenia

- **id:** `mobilita-prevencia-04`
- **Účel:** Mať miesto pre kompenzáciu, keď vznikne zoznam.
- **Očakávaný obsah:** Zoznam zatiaľ chýba. Kedy v dlhej príprave doplnkové cviky smú byť, je 15.2.
- **Hranice:** 15.2. Nevytvárať všeobecný katalóg cvikov.
- **Pravidlá zaraďovania:** Konkrétne kompenzačné cvičenie. Veta „v úvodnej silovej fáze sú doplnkové cviky v poriadku“ je o fáze, preto je v 15.2.
- **Súvisiace:** 15.2, 6.6
- **Stav:** NEEDS_CONTENT

### 10.5 Mobilita a stabilita pri referenčných cvikoch

- **id:** `mobilita-prevencia-05`
- **Účel:** Spojiť mobilitu s šiestimi cvikmi, keď bude text.
- **Očakávaný obsah:** Zatiaľ prázdne. Technické požiadavky cviku ostávajú v kapitole 3.
- **Hranice:** Kapitola 3.
- **Pravidlá zaraďovania:** Rozsah alebo stabilita potrebná pre referenčný cvik. Štandard opakovania sa nepresúva.
- **Súvisiace:** 3, 11.4
- **Stav:** NEEDS_CONTENT

---

## 11. Rozcvičenie a príprava na výkon

- **id:** `rozcvička-priprava`
- **Účel:** Pripraviť človeka na jednotku a uzavrieť tréning. Nie nahradiť kapitolu o mobilite.
- **Očakávaný obsah:** Účel rozcvičky, všeobecný blok, špecifická príprava, príprava na Fitness Challenge, záver tréningu.
- **Hranice:** Ľahké kardio ako samostatná regeneračná práca je 9.2 a 12.5. Zoznam cvikov rozcvičky zatiaľ nie je určený a nevymýšľa sa.
- **Pravidlá zaraďovania:** Text o tom, čo sa robí bezprostredne pred výkonom alebo na konci jednotky. Samostatná 30–60 minútová druhá zóna mimo tohto bloku je kapitola 9.
- **Súvisiace:** 9.2, 10, 17.2
- **Stav:** PARTIAL

### 11.1 Účel a princípy rozcvičenia

- **id:** `rozcvička-priprava-01`
- **Účel:** Povedať, načo rozcvička je. Zatiaľ bez samostatného textu.
- **Očakávaný obsah:** Princíp. Popis bloku je 11.2.
- **Hranice:** 11.2.
- **Pravidlá zaraďovania:** Prečo sa rozcvička robí. Zloženie bloku je 11.2.
- **Súvisiace:** 11.2
- **Stav:** NEEDS_CONTENT

### 11.2 Všeobecné rozcvičenie

- **id:** `rozcvička-priprava-02`
- **Účel:** Popísať ľahký blok aktívneho pohybu.
- **Očakávaný obsah:** Rozcvička, mobilizácia, aktivácia a strečing, okolo 30 minút. Zoznam cvikov nie je určený, preto nie je v pláne ako hotový rozpis.
- **Hranice:** Špecifická príprava na cvik je 11.3. Druhá zóna je 9.2.
- **Pravidlá zaraďovania:** Všeobecný úvodný blok. Príprava na konkrétny cvik alebo na okruh je 11.3 a 11.4.
- **Súvisiace:** 9.2, 10.1
- **Stav:** EXISTING

### 11.3 Špecifické rozcvičenie

- **id:** `rozcvička-priprava-03`
- **Účel:** Mať miesto pre rozcvičku viazanú na jednotku. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Bez vymyslených sérií.
- **Hranice:** 11.2 je všeobecný blok.
- **Pravidlá zaraďovania:** Príprava na konkrétny typ tréningu. Všeobecný 30-minútový blok ostáva v 11.2.
- **Súvisiace:** 11.2, 6.8, 7.5
- **Stav:** NEEDS_CONTENT

### 11.4 Príprava na Fitness Challenge

- **id:** `rozcvička-priprava-04`
- **Účel:** Mať miesto pre rozcvičku pred okruhom. Zatiaľ prázdne.
- **Očakávaný obsah:** Odkaz na stanovištia v kapitole 3, keď text vznikne.
- **Hranice:** Samotný test je kapitola 2. Súťažný deň je kapitola 17.
- **Pravidlá zaraďovania:** Bezprostredná príprava na okruh. Pravidlá stanovišťa sem nepatria.
- **Súvisiace:** 2.5, 3, 17.7
- **Stav:** NEEDS_CONTENT

### 11.5 Záverečná časť tréningu

- **id:** `rozcvička-priprava-05`
- **Účel:** Mať miesto pre záver jednotky. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Regenerácia nasledujúcich dní je kapitola 12.
- **Hranice:** Kapitola 12.
- **Pravidlá zaraďovania:** Čo sa robí na konci tej istej jednotky. Spánok, masáž a voľný deň idú do kapitoly 12 alebo 15.
- **Súvisiace:** 12.1
- **Stav:** NEEDS_CONTENT

---

## 12. Regenerácia a riadenie únavy

- **id:** `regeneracia-unava`
- **Účel:** Riadiť únavu medzi jednotkami, nie popísať samotný tréning.
- **Očakávaný obsah:** Základy, spánok, monitorovanie, metódy, únava v týždni, regenerácia medzi disciplínami.
- **Hranice:** Dve minúty medzi stanovišťami sú 2.5. Oddych medzi intervalmi je 9.6. Ľahké kardio ako prevedenie je 9.2. Tu je jeho miesto v cykle a masáž.
- **Pravidlá zaraďovania:** Text o zotavení, spánku, únave a o tom, kedy sa nerobí tvrdá práca. Popis intervalu alebo EMOM sem nepatrí, ani keď sa v ňom spomína oddych v rámci série.
- **Súvisiace:** 2.5, 9.2, 15.4, 15.7, 17.6
- **Stav:** PARTIAL

### 12.1 Základy regenerácie

- **id:** `regeneracia-unava-01`
- **Účel:** Pomenovať regeneráciu. Praktické zaradenie je v 12.5.
- **Očakávaný obsah:** Zatiaľ prázdne.
- **Hranice:** 12.5.
- **Pravidlá zaraďovania:** Definícia. Konkrétny deň v cykle je 12.5 a 15.7.
- **Súvisiace:** 12.5
- **Stav:** NEEDS_CONTENT

### 12.2 Spánok a odpočinok

- **id:** `regeneracia-unava-02`
- **Účel:** Mať miesto pre spánok a voľno. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa, keď bude zdroj. Voľný deň v cykle je aj v tabuľke 15.7 a tu sa neprepisuje.
- **Hranice:** 15.7.
- **Pravidlá zaraďovania:** Spánok a odpočinok ako režim. Stĺpec „voľno“ v týždni ostáva v 15.7.
- **Súvisiace:** 15.4, 15.7
- **Stav:** NEEDS_CONTENT

### 12.3 Monitorovanie únavy

- **id:** `regeneracia-unava-03`
- **Účel:** Mať miesto pre sledovanie únavy. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Pokles tepu v grafe je 16.1, nie automaticky táto podkapitola.
- **Hranice:** 16.1, 16.4.
- **Pravidlá zaraďovania:** Ako spoznať únavu. Ako čítať už existujúci graf objemu a tepu je kapitola 16.
- **Súvisiace:** 16.1, 16.7
- **Stav:** NEEDS_CONTENT

### 12.4 Regeneračné metódy

- **id:** `regeneracia-unava-04`
- **Účel:** Pomenovať metódy. Masáž v cykle je súčasťou vety v 12.5.
- **Očakávaný obsah:** Odkaz na 12.5. Ďalšie metódy zatiaľ chýbajú.
- **Hranice:** Neoddeľovať masáž od vety, ktorá hovorí, v ktorý deň je.
- **Pravidlá zaraďovania:** Nová metóda regenerácie. Jej zaradenie do konkrétneho dňa, ak už je v cykle, ostáva v 12.5.
- **Súvisiace:** 12.5, 9.2
- **Stav:** PARTIAL

### 12.5 Riadenie tréningovej únavy

- **id:** `regeneracia-unava-05`
- **Účel:** Určiť, kde v cykle sedí ľahká práca a masáž.
- **Očakávaný obsah:** Ľahké kardio v druhej zóne sa nedáva do grafu progresu. V šesťdňovom cykle je na treťom dni a ako voliteľný šiesty deň, alebo namiesto neho masáž. V poslednom mesiaci je masáž na treťom dni a stačí každý druhý cyklus.
- **Hranice:** Ako sa kardio robí, je 9.2. Ako sa graf číta, je 16.1. Tabuľka dní je 15.7. Tu ostáva dôvod a pravidlo masáže.
- **Pravidlá zaraďovania:** Rozhodnutie, kedy zaradiť ľahký deň alebo masáž kvôli únave. Rozpis všetkých šiestich dní ako kalendár je 15.7.
- **Súvisiace:** 9.2, 15.7, 16.1, 17.3
- **Stav:** EXISTING

### 12.6 Regenerácia medzi jednotlivými disciplínami

- **id:** `regeneracia-unava-06`
- **Účel:** Odkázať na 2 minúty medzi stanovišťami bez druhého popisu fáz.
- **Očakávaný obsah:** Odkaz na 2.5 a 17.6.
- **Hranice:** Definícia fázy je 2.5.
- **Pravidlá zaraďovania:** Únava a zotavenie medzi cvikmi okruhu. Čísla fáz sa nekopírujú.
- **Súvisiace:** 2.5, 17.6
- **Stav:** PARTIAL

---

## 13. Športová výživa a telesná kompozícia

- **id:** `sportova-vyziva`
- **Účel:** Dať výživu a kompozíciu na jedno miesto, oddelené od tréningových modulov.
- **Očakávaný obsah:** Základy, makroživiny, hydratácia, jedlo pred a po tréningu, doplnky, redukcia hmotnosti, svalová hmota.
- **Hranice:** Dávky sa sem nedávajú, kým nie sú zadané a v zdrojoch. Sľub o postave nie je v programe PROFESIONÁL. Patrí do plánu začiatočník, pozri `plan-zaciatocnik-poznamka.md`. Meranie v čase je 16.6. Žiadny text tu zatiaľ nie je, len táto hranica.
- **Pravidlá zaraďovania:** Text o jedle, tekutinách, doplnkoch a o tom, ako výživa slúži redukcii alebo svalovej hmote. Tréningová dávka cviku sem nepatrí.
- **Súvisiace:** 16.6
- **Stav:** NEEDS_CONTENT

### 13.1 Základy športovej výživy

- **id:** `sportova-vyziva-01`
- **Účel:** Úvod do výživy v tomto programe. Zatiaľ prázdne.
- **Očakávaný obsah:** Princípy, nie vymyslené gramy.
- **Hranice:** Makroživiny sú 13.2.
- **Pravidlá zaraďovania:** Všeobecný rámec. Jedna živina ide do 13.2.
- **Súvisiace:** 13.2
- **Stav:** NEEDS_CONTENT

### 13.2 Bielkoviny, sacharidy a tuky

- **id:** `sportova-vyziva-02`
- **Účel:** Miesto pre makroživiny. Zatiaľ prázdne.
- **Očakávaný obsah:** Len so zdrojom. Dávky sa nedoplnia odhadom.
- **Hranice:** 13.7 a 13.8 sú účel jedálnička, nie zoznam živín.
- **Pravidlá zaraďovania:** Čo sú bielkoviny, sacharidy a tuky v príprave. Režim chudnutia ide do 13.7.
- **Súvisiace:** 13.7, 13.8
- **Stav:** NEEDS_CONTENT

### 13.3 Hydratácia

- **id:** `sportova-vyziva-03`
- **Účel:** Miesto pre pitný režim. Zatiaľ prázdne.
- **Očakávaný obsah:** Bez vymyslených litrov.
- **Hranice:** 13.1.
- **Pravidlá zaraďovania:** Tekutiny. Jedlo ide do 13.4 alebo 13.5.
- **Súvisiace:** 13.4
- **Stav:** NEEDS_CONTENT

### 13.4 Výživa pred tréningom

- **id:** `sportova-vyziva-04`
- **Účel:** Jedlo pred jednotkou. Zatiaľ prázdne.
- **Očakávaný obsah:** Časovanie, keď bude zdroj.
- **Hranice:** Rozcvička je kapitola 11.
- **Pravidlá zaraďovania:** Čo sa je alebo pije pred tréningom. Po tréningu je 13.5.
- **Súvisiace:** 13.5, 11.1
- **Stav:** NEEDS_CONTENT

### 13.5 Výživa po tréningu

- **id:** `sportova-vyziva-05`
- **Účel:** Jedlo po jednotke. Zatiaľ prázdne.
- **Očakávaný obsah:** Časovanie, keď bude zdroj.
- **Hranice:** Regenerácia spánkom je 12.2.
- **Pravidlá zaraďovania:** Čo nasleduje po tréningu v jedle. Regeneračný deň nie je táto podkapitola.
- **Súvisiace:** 12.1, 13.4
- **Stav:** NEEDS_CONTENT

### 13.6 Doplnky výživy

- **id:** `sportova-vyziva-06`
- **Účel:** Miesto pre doplnky. Zatiaľ prázdne.
- **Očakávaný obsah:** Len doplnky, ktoré program skutočne odporúča a má k nim zdroj. Inak nič.
- **Hranice:** Nezamienať s jedlom v 13.2.
- **Pravidlá zaraďovania:** Doplnok. Bežná strava ide do 13.1–13.5.
- **Súvisiace:** 13.2
- **Stav:** NEEDS_CONTENT

### 13.7 Výživa pri redukcii telesnej hmotnosti

- **id:** `sportova-vyziva-07`
- **Účel:** Jedálniček, keď je cieľ znížiť hmotnosť. Zatiaľ prázdne.
- **Očakávaný obsah:** Bez sľubu kilogramov. Očakávanie o postave nie je v programe PROFESIONÁL.
- **Hranice:** 16.6, 13.8. Kapitola o postave je odložená pre plán začiatočník.
- **Pravidlá zaraďovania:** Výživa v službe redukcie. Text o vplyve tréningu na postavu do PROFESIONÁL nepatrí.
- **Súvisiace:** 16.6
- **Stav:** NEEDS_CONTENT

### 13.8 Výživa pri rozvoji svalovej hmoty

- **id:** `sportova-vyziva-08`
- **Účel:** Jedálniček, keď je cieľ svalová hmota. Zatiaľ prázdne.
- **Očakávaný obsah:** Bez vymyslených gramov na kilogram.
- **Hranice:** Silový tréning, ktorý hmotu podnecuje prácou, je kapitola 6.
- **Pravidlá zaraďovania:** Výživa v službe svalovej hmoty. Série a percentá sily idú do kapitoly 6.
- **Súvisiace:** 6.1, 16.6
- **Stav:** NEEDS_CONTENT

---

## 14. Psychická príprava a tréningové návyky

- **id:** `psychicka-priprava`
- **Účel:** Držať ciele, návyky a správanie pod tlakom ako súčasť prípravy, nie ako motivačný doplnok na začiatku.
- **Očakávaný obsah:** Ciele, disciplína, koncentrácia, stres, odolnosť pri vysokointenzívnom výkone.
- **Hranice:** Filozofia programu je kapitola 1. Súťažný režim ako rozpis je kapitola 17. Zatiaľ tu nie je hotový text.
- **Pravidlá zaraďovania:** Text o motivácii, návyku, pozornosti a tlaku. Text o čase stanovišťa alebo o počte opakovaní ide do kapitoly 2, 15 alebo 17 podľa toho, či ide o pravidlo, plán, alebo súťažný deň.
- **Súvisiace:** 1.1, 17.5, 15.6
- **Stav:** NEEDS_CONTENT

### 14.1 Motivácia a stanovovanie cieľov

- **id:** `psychicka-priprava-01`
- **Účel:** Ciele. Zatiaľ prázdne.
- **Očakávaný obsah:** Ako sa cieľ formuluje. Číselný cieľ plánu, ktorý mení kalendár, je 15.6.
- **Hranice:** 15.6, 1.1.
- **Pravidlá zaraďovania:** Prečo a ako si človek drží cieľ. Dĺžka prípravy v mesiacoch je 15.2.
- **Súvisiace:** 1.1, 15.6
- **Stav:** NEEDS_CONTENT

### 14.2 Disciplína a návyky

- **id:** `psychicka-priprava-02`
- **Účel:** Návyky. Zatiaľ prázdne.
- **Očakávaný obsah:** Dochádzka ako návyk. Vyhodnotenie dochádzky v číslach je 16.2.
- **Hranice:** 16.2.
- **Pravidlá zaraďovania:** Ako sa návyk drží. Tabuľka plnenia je kapitola 16.
- **Súvisiace:** 16.2
- **Stav:** NEEDS_CONTENT

### 14.3 Koncentrácia a mentálna príprava

- **id:** `psychicka-priprava-03`
- **Účel:** Pozornosť pred výkonom. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa.
- **Hranice:** Rozcvička je kapitola 11.
- **Pravidlá zaraďovania:** Mentálna príprava. Telesná rozcvička je kapitola 11.
- **Súvisiace:** 11.1, 17.7
- **Stav:** NEEDS_CONTENT

### 14.4 Stres a zvládanie tlaku

- **id:** `psychicka-priprava-04`
- **Účel:** Tlak, vrátane tlaku pred súťažou. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Súťažný rozpis nie je táto podkapitola.
- **Hranice:** Kapitola 17.
- **Pravidlá zaraďovania:** Zvládanie tlaku. Úprava tréningu pred súťažou je 17.3.
- **Súvisiace:** 17.1, 17.5
- **Stav:** NEEDS_CONTENT

### 14.5 Psychická odolnosť pri vysokointenzívnom výkone

- **id:** `psychicka-priprava-05`
- **Účel:** Odolnosť, keď výkon bolí a ešte trvá. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Nepliesť s fyziológiou únavy v kapitole 12.
- **Hranice:** 12.3, 2.5.
- **Pravidlá zaraďovania:** Psychická stránka tvrdého úseku. Tep, spánok a masáž idú do kapitoly 12 alebo 16.
- **Súvisiace:** 12.5, 9.3
- **Stav:** NEEDS_CONTENT

---

## 15. Periodizácia a personalizovaný tréningový plán

- **id:** `periodizacia`
- **Účel:** Zložiť dĺžku prípravy, fázy, týždeň a osobné čísla do jedného plánu.
- **Očakávaný obsah:** Periodizácia, fázy, progresia, odľahčenie, frekvencia, tvorba plánu, týždeň, kalendár, osobné hodnoty, skladanie modulov, príprava na Fitness Challenge.
- **Hranice:** Metodika modulu ostáva v kapitole 6, 7, 8 alebo 9. Formulár a týždenné tabuľky sú tu. Kotva `personalizovany-plan` pokrýva 15.6–15.11.
- **Pravidlá zaraďovania:** Text o tom, kedy sa čo robí, ako dlho príprava trvá a ako sa osobné čísla dostanú do tabuliek. Text, ktorý učí, ako sa robí jedna práca, ide do kapitoly tej práce.
- **Súvisiace:** 2.6, 6, 7, 8, 9, 12.5, 17
- **Stav:** PARTIAL

### 15.1 Základy periodizácie

- **id:** `periodizacia-01`
- **Účel:** Všeobecný výklad periodizácie. Zatiaľ chýba.
- **Očakávaný obsah:** Doplní sa. Konkrétne dĺžky 1 až 4 a viac mesiacov sú v 15.2.
- **Hranice:** 15.2.
- **Pravidlá zaraďovania:** Pojem periodizácie. Tabuľka mesiacov ide do 15.2.
- **Súvisiace:** 15.2, 5.1
- **Stav:** NEEDS_CONTENT

### 15.2 Tréningové fázy

- **id:** `periodizacia-02`
- **Účel:** Rozlíšiť dĺžky prípravy a úvodnú silovú fázu.
- **Očakávaný obsah:** Tabuľka 1, 2, 3 a 4 a viac mesiacov. Pri 4 a viac mesiacoch najprv silová fáza a ľahké kardio, doplnkové cviky sú v nej v poriadku, posledné 3 mesiace sú komplexný plán. V komplexnom pláne ostáva práca na súťažných cvikoch.
- **Hranice:** Zoznam kompenzačných cvikov je 10.4. Týždenný krok simulácie je 15.11. Posledný mesiac ako štvordňový cyklus je 15.7.
- **Pravidlá zaraďovania:** Fáza a dĺžka prípravy. Konkrétny deň v týždni ide do 15.7.
- **Súvisiace:** 10.4, 15.7, 15.11
- **Stav:** EXISTING

### 15.3 Progresia tréningovej záťaže

- **id:** `periodizacia-03`
- **Účel:** Povedať, ako rastie čas simulácie a kedy sa menia čísla.
- **Očakávaný obsah:** Štart 1:00 / 1:00, cieľ 2:00 / 2:00, ideálny krok 5 sekúnd za týždeň, inak plynulé rozdelenie. Plný formát 1 až 4 týždne, optimálne 2. Váha v sile a krok simulácie sa menia raz za týždeň. Druhé opakovanie tej istej jednotky v poslednom mesiaci drží čísla toho týždňa.
- **Hranice:** Príklad rastu kilogramov v sile je 6.7. Tabuľka týždňov simulácie je 15.11. Definícia fáz testu je 2.5 a 2.6.
- **Pravidlá zaraďovania:** Pravidlo, ako záťaž v čase rastie naprieč plánom. Rozpis jednej silovej série ide do kapitoly 6.
- **Súvisiace:** 2.6, 6.7, 15.11
- **Stav:** EXISTING

### 15.4 Regulačné a odľahčovacie obdobia

- **id:** `periodizacia-04`
- **Účel:** Miesto pre odľahčenie. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Ľahký deň v cykle nie je automaticky odľahčovací týždeň. Ten je v 12.5 a 15.7.
- **Hranice:** 12.5, 15.7.
- **Pravidlá zaraďovania:** Zámerne ľahšie obdobie v periodizácii. Jeden ľahký deň v mikrocykle ostáva v 15.7.
- **Súvisiace:** 12.5, 16.7
- **Stav:** NEEDS_CONTENT

### 15.5 Plánovanie tréningovej frekvencie

- **id:** `periodizacia-05`
- **Účel:** Koľkokrát sa práca v týždni opakuje.
- **Očakávaný obsah:** Odkaz na šesťdňový a štvordňový cyklus v 15.7. Frekvencia testu je 2.6 a tu sa neopakuje.
- **Hranice:** 2.6, 15.7.
- **Pravidlá zaraďovania:** Koľko expozícií za týždeň. Zloženie dňa je 15.7.
- **Súvisiace:** 15.7, 2.6
- **Stav:** PARTIAL

### 15.6 Tvorba individuálneho tréningového plánu

- **id:** `periodizacia-06`
- **Účel:** Povedať, že plán sa skladá z cieľa, dĺžky a osobných čísel.
- **Očakávaný obsah:** Úvod k formuláru. Samotné polia sú 15.9. Dĺžky sú 15.2.
- **Hranice:** 15.9, 4.9.
- **Pravidlá zaraďovania:** Postup skladania plánu. Konkrétne vstupné pole ide do 15.9.
- **Súvisiace:** 4.9, 15.9, 15.10
- **Stav:** PARTIAL

### 15.7 Rozdelenie tréningov v týždni

- **id:** `periodizacia-07`
- **Účel:** Ukázat šesťdňový cyklus a štvordňový cyklus posledného mesiaca.
- **Očakávaný obsah:** Obe tabuľky dní. Posledný mesiac nemá voľno ani voliteľný šiesty deň. Simulácia príde častejšie.
- **Hranice:** Prečo je na treťom dni ľahké kardio a kedy stačí masáž, je 12.5. Čo sa v sile, EMOM a Speed Fit robí, je ich kapitola.
- **Pravidlá zaraďovania:** Ktorý deň nesie ktorú prácu. Vnútorný obsah práce ide do kapitoly modulu.
- **Súvisiace:** 12.5, 15.10, 17.3
- **Stav:** EXISTING

### 15.8 Tréningový kalendár

- **id:** `periodizacia-08`
- **Účel:** Kalendár a presun tréningov. Aplikácia to zatiaľ v tomto texte nemá.
- **Očakávaný obsah:** Poznámka, že kalendár a pravidlá presunu sa doplnia. Špecifikácia produktu je `plan-scheduler.md`, nie druhý kalendár tu.
- **Hranice:** Týždenné tabuľky sú 15.7. Engine G kalendár nevymýšľa mimo spec.
- **Pravidlá zaraďovania:** Dátum, posun dňa, zmeškaná jednotka. Opakujúci sa vzor týždňa je 15.7.
- **Súvisiace:** 15.7, 16.2
- **Stav:** NEEDS_CONTENT

### 15.9 Adaptácia tréningu na individuálne hodnoty

- **id:** `periodizacia-09`
- **Účel:** Zadať osobné čísla, z ktorých sa prepočítajú tabuľky.
- **Očakávaný obsah:** Formulár dĺžky, pohlavia, maxim zhybu, dipu a mŕtveho ťahu, štartov EMOM. Veta, že tabuľky v kapitolách 6, 8, 7 a 15 sa prepočítajú.
- **Hranice:** Pravidlo 70 % je 6.2. EMOM metodika je 7.5. Tu sú vstupy.
- **Pravidlá zaraďovania:** Osobné číslo, ktoré mení rozpis. Všeobecné pravidlo dávky ostáva v kapitole modulu.
- **Súvisiace:** 4.1, 6.2, 6.8, 7.5, 8.6, 15.11
- **Stav:** EXISTING

### 15.10 Kombinovanie tréningových modulov

- **id:** `periodizacia-10`
- **Účel:** Ukázat, že deň 1 spája silu, Speed Fit a šprint a deň 2 spája EMOM a tempo.
- **Očakávaný obsah:** Odkaz na tabuľky v 15.7, ktoré spojenie už obsahujú. Bez tretej tabuľky.
- **Hranice:** 15.7. Poradie vo vnútri dňa sa neoddeľuje od tabuľky, kým nie je dôvod.
- **Pravidlá zaraďovania:** Prečo moduly stoja v jednom dni spolu. Nový deň v týždni ide do 15.7.
- **Súvisiace:** 1.4, 6.8, 7.5, 8.7, 9.4
- **Stav:** PARTIAL

### 15.11 Plánovanie prípravy na Fitness Challenge

- **id:** `periodizacia-11`
- **Účel:** Ukázat týždeň po týždni čas práce a oddychu a postupné pridávanie cvikov až po šesť.
- **Očakávaný obsah:** Tabuľku časov plní formulár v 15.9. Pri dvoch mesiacoch (8 týždňov) je to 1:00 / 1:00, potom +10 s každý týždeň, siedmy a ôsmy týždeň 2:00 / 2:00. Vedľa je tabuľka 3 až 6 cvikov. Pri štyroch alebo piatich cvikoch je na druhej pozícii výpad alebo drep s príťahom.
- **Hranice:** 2.6, 15.3, 17.2.
- **Pravidlá zaraďovania:** Kalendár časov simulácie. Vysvetlenie, že appka drží človeka v jednom tréningu, je 17.2.
- **Súvisiace:** 2.6, 15.3, 17.2
- **Stav:** EXISTING

---

## 16. Sledovanie progresu a vyhodnotenie výkonu

- **id:** `progres-vyhodnotenie`
- **Účel:** Naučiť čítať výkon, ktorý aplikácia už meria, a povedať, kedy z neho zmeniť plán.
- **Očakávaný obsah:** Grafy, plnenie plánu, cviky, záťaž, schopnosti, kompozícia, adaptácia plánu.
- **Hranice:** Aplikácia grafy kreslí. Plán ich nekreslí. Ako sa jednotka robí, je v jej kapitole. Záverečný test programu je kapitola 18.
- **Pravidlá zaraďovania:** Text o tom, ako čítať záznam, trend a dochádzku. Nová tréningová dávka sem nepatrí. Patria sem pravidlá, kedy dávku kvôli trendu zmeniť, a odkaz na 15 a na engine H.
- **Súvisiace:** 6.8, 7.5, 8.7, 9.7, 15.9, 18
- **Stav:** PARTIAL

### 16.1 Priebežné sledovanie výkonu v aplikácii

- **id:** `progres-vyhodnotenie-01`
- **Účel:** Vysvetliť, čo sa z ukončeného tréningu berie do grafu.
- **Očakávaný obsah:** Sila ako objem, EMOM ako objem opakovaní, Gold ako dĺžka práce a zapísané opakovania, Speed Fit ako čas, kardio intervaly ako dĺžka a priemerný tep, ľahké kardio v druhej zóne sa do grafu nedáva, pokles tepu medzi úsekmi, posledný úsek pokles nemá.
- **Hranice:** Prečo ľahké kardio slúži regenerácii, je 5.1 a 12.5. Tu je len pravidlo grafu. Rozhodnutie o ďalšom týždni je 16.7.
- **Pravidlá zaraďovania:** Čo graf obsahuje a čo nie. Úprava plánu podľa grafu je 16.7.
- **Súvisiace:** 12.5, 9.2, 16.7
- **Stav:** EXISTING

### 16.2 Vyhodnotenie plnenia tréningového plánu

- **id:** `progres-vyhodnotenie-02`
- **Účel:** Dochádzka a neplnenie. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Kalendár presunov je 15.8.
- **Hranice:** 15.8, 14.2.
- **Pravidlá zaraďovania:** Či sa plán plnil. Kvalita jedného výkonu je 16.3–16.5.
- **Súvisiace:** 15.8, 14.2
- **Stav:** NEEDS_CONTENT

### 16.3 Sledovanie výkonnosti v jednotlivých referenčných cvikoch

- **id:** `progres-vyhodnotenie-03`
- **Účel:** Podržať vetu, že počty z testu si cvičenec zapisuje sám a idú do progresu.
- **Očakávaný obsah:** Táto veta. Plán počty nepredpisuje. Technika cviku sa neopakuje.
- **Hranice:** 2.6, 3, 16.1.
- **Pravidlá zaraďovania:** Výkon jedného referenčného cviku v čase. Súhrnný graf všetkých typov tréningu je 16.1.
- **Súvisiace:** 2.6, 4.3, 18.2
- **Stav:** EXISTING

### 16.4 Vyhodnotenie tréningovej záťaže a intenzity

- **id:** `progres-vyhodnotenie-04`
- **Účel:** Čítať záťaž a intenzitu z záznamu. Zatiaľ bez samostatného textu.
- **Očakávaný obsah:** Odkaz na objem a tep v 16.1.
- **Hranice:** Ako záťaž predpísať, je kapitola 5 a kapitoly modulov.
- **Pravidlá zaraďovania:** Spätné čítanie záťaže. Nový predpis dávky ide do modulu.
- **Súvisiace:** 5.4, 16.1
- **Stav:** PARTIAL

### 16.5 Vyhodnotenie progresu jednotlivých pohybových schopností

- **id:** `progres-vyhodnotenie-05`
- **Účel:** Rozlíšiť trend sily, silovej vytrvalosti, dynamiky a kondície. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Surové pravidlá grafu sú v 16.1.
- **Hranice:** 16.1, 4.5–4.8.
- **Pravidlá zaraďovania:** Trend jednej schopnosti. Vstupná diagnóza tej istej schopnosti je kapitola 4.
- **Súvisiace:** 4.9, 16.1
- **Stav:** NEEDS_CONTENT

### 16.6 Vyhodnotenie telesnej kompozície

- **id:** `progres-vyhodnotenie-06`
- **Účel:** Meranie kompozície v čase. Zatiaľ prázdne.
- **Očakávaný obsah:** Bez vymyslenej metódy. Výživa je kapitola 13.
- **Hranice:** 13.7, 13.8. Kapitola o postave je odložená pre plán začiatočník.
- **Pravidlá zaraďovania:** Ako sa kompozícia sleduje. Ako sa pre ňu je, je kapitola 13.
- **Súvisiace:** 13.7, 13.8
- **Stav:** NEEDS_CONTENT

### 16.7 Adaptácia plánu podľa dosiahnutých výsledkov

- **id:** `progres-vyhodnotenie-07`
- **Účel:** Rozhodnúť, kedy ďalší týždeň zmeniť. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Pravidlá progresie, ktoré platia dopredu bez ohľadu na graf, sú 6.7, 7.5 a 15.3.
- **Hranice:** Engine H. 15.4 odľahčenie.
- **Pravidlá zaraďovania:** Zmena plánu ako reakcia na výsledok. Plánovaná progresia dopredu ide do kapitoly 15 alebo do modulu.
- **Súvisiace:** 15.3, 15.4, 16.1
- **Stav:** NEEDS_CONTENT

---

## 17. Súťažná príprava a súťažný režim

- **id:** `sutazny-rezim`
- **Účel:** Pripraviť prechod z tréningu do súťažného režimu Fitness Challenge.
- **Očakávaný obsah:** Charakter obdobia, špecifická príprava, úprava pred súťažou, nácvik štandardov, tempo, regenerácia medzi disciplínami, záverečný režim v aplikácii.
- **Hranice:** Rozdiel tréningu a súťaže ako princíp je 2.7. Týždenné časy sú 15.11. Štvordňový posledný mesiac je 15.7. Technika je kapitola 3.
- **Pravidlá zaraďovania:** Text o súťažnom období a o tom, ako appka vedie simuláciu súťaže. Všeobecné pravidlo okruhu ide do kapitoly 2. Kalendár časov ide do 15.11.
- **Súvisiace:** 2.7, 3.9, 15.7, 15.11, 12.6
- **Stav:** PARTIAL

### 17.1 Charakter súťažného obdobia

- **id:** `sutazny-rezim-01`
- **Účel:** Popísať súťažný týždeň tesne pred štartom. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa. Štvordňový cyklus posledného mesiaca zatiaľ stojí v 15.7.
- **Hranice:** 15.7, 15.2.
- **Pravidlá zaraďovania:** Nálada a zámer súťažného obdobia. Konkrétny deň cyklu ostáva v 15.7, kým nevznikne samostatný súťažný mikrocyklus.
- **Súvisiace:** 15.2, 15.7, 14.4
- **Stav:** NEEDS_CONTENT

### 17.2 Špecifická príprava na Fitness Challenge

- **id:** `sutazny-rezim-02`
- **Účel:** Popísať simuláciu v aplikácii.
- **Očakávaný obsah:** Appka drží človeka v jednom tréningu: časovač, cvik, pauza, zápis opakovaní. Zápis nie je samostatná obrazovka. Zostava je vždy šesť cvikov. Meniť sa má len čas. Štart 1:00 / 1:00, cieľ 2:00 / 2:00. Test nepredpisuje opakovania.
- **Hranice:** Týždenná tabuľka časov je 15.11. Poradie v tréningu je 2.7. Dĺžky podľa mesiacov sú 15.2 a 15.3.
- **Pravidlá zaraďovania:** Ako prebieha simulácia ako tréningová jednotka. Oficiálny súťažný popis stanovišťa ide do kapitoly 2 a 3.
- **Súvisiace:** 2.7, 15.11, 17.7
- **Stav:** EXISTING

### 17.3 Úprava tréningu pred súťažou

- **id:** `sutazny-rezim-03`
- **Účel:** Odkázať na posledný mesiac bez kópie tabuľky.
- **Očakávaný obsah:** Odkaz na 15.7 a na masáž v 12.5.
- **Hranice:** Tabuľka ostáva v 15.7.
- **Pravidlá zaraďovania:** Čo sa pred súťažou mení. Nový riadok týždňa ide do 15.7, kým nie je súťažný mikrocyklus samostatný.
- **Súvisiace:** 15.7, 12.5
- **Stav:** PARTIAL

### 17.4 Nácvik súťažných štandardov

- **id:** `sutazny-rezim-04`
- **Účel:** Odkázať na štandardy, ktoré sa majú cvičiť ako v súťaži.
- **Očakávaný obsah:** Odkaz na kapitolu 3 a 2.8. Bez druhého popisu cvikov.
- **Hranice:** Kapitola 3.
- **Pravidlá zaraďovania:** Ako v súťažnom období držať štandard. Samotný štandard sa nepresúva z kapitoly 3.
- **Súvisiace:** 3.9, 2.8, 2.4
- **Stav:** PARTIAL

### 17.5 Súťažné tempo a rozloženie výkonu

- **id:** `sutazny-rezim-05`
- **Účel:** Tempo a rozloženie síl v súťaži. Čísla času sú v 15.11.
- **Očakávaný obsah:** Odkaz. Samostatný taktický text zatiaľ chýba.
- **Hranice:** 15.3, 15.11, 14.5.
- **Pravidlá zaraďovania:** Ako rozložiť výkon v súťažnom preteku. Tréningový krok 5 sekúnd je 15.3.
- **Súvisiace:** 15.11, 14.5
- **Stav:** NEEDS_CONTENT

### 17.6 Regenerácia a príprava medzi disciplínami

- **id:** `sutazny-rezim-06`
- **Účel:** Súťažná pauza medzi stanovišťami.
- **Očakávaný obsah:** Odkaz na 2.5. Neopisovať 2 minúty druhý raz.
- **Hranice:** 2.5, 12.6.
- **Pravidlá zaraďovania:** Pauza v súťažnom režime. Definícia fázy ostáva v 2.5.
- **Súvisiace:** 2.5, 12.6
- **Stav:** PARTIAL

### 17.7 Záverečná príprava a súťažný režim

- **id:** `sutazny-rezim-07`
- **Účel:** Držať vety o plnom formáte a o tom, že cvičenec zapíše, koľko stihol.
- **Očakávaný obsah:** Krok 5 sekúnd, keď je dosť týždňov. Kratšie okno sa rozdelí plynulo. V jednom mesiaci je krok väčší. Plný čas 1 až 4 týždne, optimálne 2. Tieto vety sú aj v 17.2, lebo sú súčasťou toho istého odseku o simulácii. Neoddeľujú sa, kým by sa roztrhol význam. Táto podkapitola na ne odkazuje.
- **Hranice:** 17.2 je celý odsek. 15.3 je pravidlo progresie.
- **Pravidlá zaraďovania:** Záver pred štartom. Ak text už žije v odseku simulácie, ostáva v 17.2.
- **Súvisiace:** 17.1, 17.2, 18.1
- **Stav:** PARTIAL

---

## 18. Záverečné testovanie a vyhodnotenie programu

- **id:** `zaverecne-testovanie`
- **Účel:** Uzavrieť program porovnaním s vstupom a pomenovať, čo ostalo.
- **Očakávaný obsah:** Záverečný test schopností, šesť cvikov, porovnanie, progres, rezervy, odporúčanie ďalšieho obdobia.
- **Hranice:** Priebežný test a jeho frekvencia sú 2.6. Technika je kapitola 3. Priebežné grafy sú kapitola 16. Tu je koniec programu, nie každotýždenný test.
- **Pravidlá zaraďovania:** Text o záverečnom meraní a o tom, čo z neho nasleduje. Opis disciplíny a cvikov sa nekopíruje. Keď text hovorí, ako často sa test robí počas prípravy, ide do 2.6.
- **Súvisiace:** 2.6, 4, 16, 15.2
- **Stav:** PARTIAL

### 18.1 Záverečné testovanie pohybových schopností

- **id:** `zaverecne-testovanie-01`
- **Účel:** Záverečný obraz schopností.
- **Očakávaný obsah:** Odkaz na režim v 2.6. Vlastný záverečný postup zatiaľ chýba.
- **Hranice:** 2.6, 4.2.
- **Pravidlá zaraďovania:** Test na konci programu. Priebežná frekvencia ostáva v 2.6.
- **Súvisiace:** 2.6, 4.2, 16.5
- **Stav:** NEEDS_CONTENT

### 18.2 Záverečné testovanie šiestich referenčných cvikov

- **id:** `zaverecne-testovanie-02`
- **Účel:** Záverečný okruh šiestich cvikov.
- **Očakávaný obsah:** Odkaz na kapitolu 3 a 2.4. Bez zoznamu techniky.
- **Hranice:** Tréningové poradie je 2.7.
- **Pravidlá zaraďovania:** Záverečné prejdenie stanovišť. Priebežný zápis počtov je 16.3.
- **Súvisiace:** 3, 2.4, 16.3
- **Stav:** NEEDS_CONTENT

### 18.3 Porovnanie so vstupnou diagnostikou

- **id:** `zaverecne-testovanie-03`
- **Účel:** Porovnať koniec so vstupom. Postup zatiaľ chýba.
- **Očakávaný obsah:** Poznámka, že porovnanie sa doplní. Popis disciplíny je v kapitole 2.
- **Hranice:** Kapitola 4.
- **Pravidlá zaraďovania:** Porovnanie dvoch časových bodov. Samotný vstupný test je kapitola 4.
- **Súvisiace:** 4.9, 16.5
- **Stav:** NEEDS_CONTENT

### 18.4 Vyhodnotenie progresu

- **id:** `zaverecne-testovanie-04`
- **Účel:** Súhrn, čo sa za program zmenilo. Zatiaľ prázdne.
- **Očakávaný obsah:** Záverečný súhrn. Priebežné grafy sú kapitola 16.
- **Hranice:** 16.1.
- **Pravidlá zaraďovania:** Súhrn na konci. Týždenný graf ide do kapitoly 16.
- **Súvisiace:** 16.1, 18.3
- **Stav:** NEEDS_CONTENT

### 18.5 Identifikácia zostávajúcich rezerv

- **id:** `zaverecne-testovanie-05`
- **Účel:** Pomenovať, čo ostalo slabé. Zatiaľ prázdne.
- **Očakávaný obsah:** Doplní sa spolu s 18.3.
- **Hranice:** 4.9 je vstupná slabina.
- **Pravidlá zaraďovania:** Rezerva na konci. Vstupná slabina je 4.9.
- **Súvisiace:** 4.9, 18.6
- **Stav:** NEEDS_CONTENT

### 18.6 Odporúčania pre ďalšie tréningové obdobie

- **id:** `zaverecne-testovanie-06`
- **Účel:** Čo robiť v ďalšom bloku. Zatiaľ prázdne.
- **Očakávaný obsah:** Odporúčanie viazané na výsledok, nie nový všeobecný plán. Ďalšia periodizácia, keď vznikne, odkáže na kapitolu 15.
- **Hranice:** 15.1, 16.7.
- **Pravidlá zaraďovania:** Rada po skončení programu. Úprava prebiehajúceho plánu je 16.7.
- **Súvisiace:** 15.2, 16.7
- **Stav:** NEEDS_CONTENT

---

## Mapovanie identifikátorov z verzie 1.0

| Verzia 1.0 | Verzia 2.0 |
| --- | --- |
| `uvod-filozofia` kapitola 1 | kapitola 1, to isté `id` |
| `system-preverovania-vykonnosti-sportovca` kapitola 2 | kapitola 2, to isté `id`; technika cvikov je kapitola 3 `referencne-cviky` |
| `zaklady-pripravy` kapitola 3 | kapitola 5 |
| `periodizacia` kapitola 4 | kapitola 15 |
| `silova-priprava` kapitola 5 | kapitola 6 |
| `dynamika-vybuchnost` kapitola 6 | kapitola 8 |
| `kondicna-priprava` kapitola 7 | kapitola 9; EMOM je kapitola 7 `silova-vytrvalost` |
| `mobilita-prevencia` kapitola 8 | kapitola 10 |
| `rozcvička-priprava` kapitola 9 | kapitola 11 |
| `regeneracia-unava` kapitola 10 | kapitola 12 |
| `sportova-vyziva` kapitola 11 | kapitola 13 |
| `psychicka-priprava` kapitola 12 | kapitola 14 |
| `personalizovany-plan` kapitola 13 | kotva v kapitole 15, nie samostatná kapitola |
| `progres-vyhodnotenie` kapitola 14 | kapitola 16 |
| `sutazny-rezim` kapitola 15 | kapitola 17 |
| `zaverecne-testovanie` kapitola 16 | kapitola 18 |
| — | nové `referencne-cviky`, `vstupna-diagnostika`, `silova-vytrvalost` |

---

## Changelog štruktúry

| Dátum | Zmena |
| --- | --- |
| 2026-12-15 | Podkapitola 1.3 premenovaná na Štyri hlavné piliere tréningového programu PROFESIONÁL. `id` ostáva `uvod-filozofia-03`. |
| 2026-12-15 | Verzia 2.0. Osemnásť kapitol programu PROFESIONÁL. Metadáta podkapitol sú v tomto súbore. HTML index je odvodený. |
| 2026-12-15 | Verzia 1.0. Šestnásť kapitol. Nahradené verziou 2.0. |
| 2026-12-15 | Kapitola 1 premenovaná na Filozofiu komplexnej fyzickej zdatnosti. `id` ostáva `uvod-filozofia`. |
| 2026-12-15 | `id` kapitoly o teste zmenené z `vstupna-diagnostika` na `system-preverovania-vykonnosti-sportovca`. Od verzie 2.0 je `vstupna-diagnostika` kapitola 4. |
