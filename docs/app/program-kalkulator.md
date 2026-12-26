# Plán na mieru

Plán na mieru (anglicky Personalized Plan, rusky Персональный план) je kalkulačka, ktorá z výsledkov testov zostaví osobný plán. Funguje len v appke a má vlastnú obrazovku. Tréningový program (HTML, neskôr PDF, a čítačka v tabe Program) je bez nej, je to teória. V tomto dokumente „kalkulačka“ znamená túto obrazovku.

Zdroj pravdy pre obrazovku Plán na mieru a pre tlačidlo **Nastaviť plán**. Vzorce sú v `tools/program-calculator/calculator.html`. Kde sa nižšie píše o kalkulačke alebo skripte „v HTML“, je to tento súbor; do 25. decembra 2026 bola kalkulačka v `apps/marketing/plan-profesional-2.html`. Ak sa pri vývoji rozhodne niečo inak, najprv sa zmení tento súbor, potom kód.

Stav k 25. decembru 2026: hotová je kalkulačka (fázy 1 a 2), tlačidlo **Nastaviť plán** a kalendár plánu na karte Domov (fáza 3). Pokryté testami, zatiaľ necommitnuté a neskúšané na telefóne. Podrobnosti sú v častiach 6 a 7.

## 1. Cieľ

1. Kalkulačka je natívna (Flutter widgety, nie WebView) a má vlastnú obrazovku `/peak-builder`. Otvorí ju vlastník plánu PROFESIONÁL z Domova.
2. Používateľ zadá výsledky vstupného testovania a hneď vidí tréningové tabuľky.
3. Podľa dĺžky prípravy (1, 2, 3, 4 a viac mesiacov) sa zobrazia príslušné tabuľky.
4. Každá zmena vstupu tabuľky okamžite prepočíta.
5. Tlačidlo **Nastaviť plán** prednastaví tréningy v appke podľa plánu.

Dizajn sa teraz nerieši. Prvý míľnik je funkčná kalkulačka na skúšanie, so štandardnými Material widgetmi.

**Mimo rozsahu:** plány Začiatočník a Pokročilý, zmena vzorcov alebo textu plánu.

## 2. Východiskový stav

Stav pred fázou 1. Čo sa odvtedy zmenilo, je v časti 7.

| Oblasť | Dnes |
| --- | --- |
| Výpočet | JavaScript v `plan-profesional-2.html`, funkcia `render()` a jej pomocné funkcie. Ruská verzia má vlastnú kópiu s preloženými textami. |
| Tab Program | `program_tab_page.dart` zobrazuje `TrainingPlanReader` z balíka `fch_plan_reader`. Obsah posiela Go API ako bloky (`catalog.BuildPlanView`). |
| Kapitola 3.1 v appke | Go prevod zahodí formulár aj skript. Ostanú nadpisy a text „Tu si vygeneruješ plán“ bez polí a bez tabuliek. |
| Prednastavenie tréningov | Každý typ má lokálny JSON store s **jedným** posledným nastavením. Dialóg pri otvorení tréningu z neho číta predvolené hodnoty. |
| Synchronizácia | `training_plan_sync.dart`, `PUT /api/v1/training-plans`. |

## 3. Vstupy

Predvolené hodnoty sú príklad z HTML. Pohlavie, hmotnosť a disciplína sa pri prvom otvorení predvyplnia z `AthleteProfile`, ak existuje; pri viacerých disciplínach sa vyberie najťažšia. Zmena v kalkulačke profil neprepisuje.

| Vstup | Rozsah | Predvolené |
| --- | --- | --- |
| Dĺžka prípravy | 1, 2, 3, 4+ mesiacov | 2 |
| Mesiacov spolu (len pri 4+) | 4–12 | 4 |
| Začiatok plánu | od dnes | dnes |
| Koniec plánu | 25 dní až 48 týždňov od začiatku | podľa mesiacov |
| Je to deň súťaže | áno, nie | áno |
| Disciplína | Gold, Silver, Bronze | Gold |
| Pohlavie | muž, žena | muž |
| Telesná hmotnosť | od 30 kg, krok 0,5 | 80 |
| Spôsob zadania maxím | 1RM / test 3–5RM | 1RM |
| Zhyby, prídavné závažie | od 0 kg | 40 |
| Dipy, prídavné závažie | od 0 kg | 80 |
| Mŕtvy ťah | od 0 kg | 180 |
| Drep (len pri 4+ mesiacoch) | od 0 kg | 160 |
| Opakovania v teste (len pri teste 3–5RM, pre každý cvik) | 1–10 | 5 |
| Test zhybov: maximum v jednej neprerušenej sérii | 1–99 | 9 |
| Test dipov: maximum v jednej sérii, najviac 1 minúta | 1–99 | 15 |
| Test angličákov: maximum za 1 minútu | 1–99 | 16 |
| Test drepu s príťahom: maximum za 1 minútu | 1–99 | 30 |
| Test zdvihov nôh k hrazde: maximum za 1 minútu | 1–99 | 20 |
| Test výpadov: maximum za 1 minútu | 1–99 | 24 |
| Štart EMOM, pri každom cviku (vypočítaný, ceruzkou sa dá zmeniť) | 1 až 99 | vypočítaný počet |

Prijíma sa desatinná čiarka aj bodka. Kým je pole rozpísané alebo prázdne, tabuľky počítajú s predvolenou hodnotou (pri maximách s 0) ako v HTML a text v poli sa neprepisuje. Hranice „Mesiacov spolu“ a hmotnosti HTML v skripte nevynucuje, Dart ich vynúti.

## 4. Pravidlá výpočtu

Vzorce sa prenášajú 1 : 1. Presná definícia je JavaScript v HTML; tu je súhrn na orientáciu.

- **Týždne:** 1, 2, 3 mesiace = 4, 8, 12 týždňov. Pri 4+ je spolu `mesiace × 4` týždňov: najprv silová fáza `(mesiace − 3) × 4`, potom 12 komplexných týždňov. Tabuľka sily platí pre celú prípravu, ostatné len pre komplexnú fázu.
- **Koniec podľa dátumu** (len v appke, web má celé mesiace): plán končí presne v zvolený deň. Rovnaké vzorce sa rozložia na skutočný počet týždňov.
  - Do 12 týždňov je celý plán komplexný. Pri dlhšom je komplexných vždy posledných 12 týždňov a všetko predtým je silová fáza, aj keď má len 1 až 3 týždne.
  - Ak obdobie nevychádza na celé týždne, posledný týždeň je skrátený. Zvyšok 4–6 dní je samostatný týždeň s vlastnými číslami, zvyšok 1–3 dni opakuje čísla posledného týždňa.
- **1RM z testu:** `(telo + váha) × (1 + opakovania / 30) − telo`, zaokrúhlené na 0,5 kg. Telo sa ráta len pri zhyboch a dipoch.
- **Sila:** štart 80 %, strop 90 % z (telo + 1RM), mínus telo, najmenej 0. Zaokrúhlenie: zhyby a dipy 1,25 kg, mŕtvy ťah a drep 2,5 kg; presná polovica ide nadol. Týždenný prírastok: zhyby 1,25, dipy 2,5, mŕtvy ťah a drep 2,5 kg. Drep je v tabuľke len pri 4+ mesiacoch. V silovej fáze je každý 4. týždeň odľahčenie: 2 série a váha predošlého týždňa.
- **Simulácia:** práca = oddych. 4 týždne: 1:00, 1:15, 1:30, 2:00. Dlhšia príprava ide plynulo z 1:00 na 2:00 po 5 s a posledné 2 týždne drží 2:00, pri 5–7 týždňoch len posledný. Cvikov je 3 až 6, posledné 2 týždne všetkých 6. Výber strieda cviky; pri 3–5 cvikoch je len jedna noha (drep alebo výpady).
- **EMOM:** tie isté cviky ako simulácia, poradie zhyby, angličáky, dipy, zdvihy nôh, drep, výpady. Blok začína na 5 min. V jednom týždni rastie dĺžka bloku alebo opakovania, nikdy oboje.
- **Štart EMOM:** výsledok testu ÷ 3 (zhyby, drep s príťahom, dipy, výpady) alebo ÷ 4 (zdvihy nôh, angličáky), nadol, najmenej 1, angličáky najviac 5. Platí tabuľka 2.2.2 B v HTML. Ak používateľ počet prepíše, platí jeho číslo, nižšie aj vyššie. HTML kalkulačka berie len nižší overený počet. Príklad: 30 zhybov → 10 za minútu. Pri Silver a Bronze ide šiesty cvik podľa výkonu.
- **Cieľ EMOM na konci:** štart + polovica počtu týždňov. Angličáky najviac 5; ručne zadaný vyšší štart sa drží. Výpady dvojnásobok štartu, najviac 16; ak je štart vyšší, drží sa štart. Je to návrh, skutočný rast riadi spätná väzba po tréningu (časť 6).
- **SpeedFIT:** tri pokusy, opakovania na stanovište rastú 6→10, 5→8, 4→5.
- **Šprint:** 10 s, okno 3:00→2:00, blok 15 min.
- **Stredné intervaly:** práca 15→30 s, okno 3:00→2:00, blok 30 min.

Pozor pri prepise: JS `Math.round` a Dart `round()` sa líšia pri záporných poloviciach.

### Kontrolné hodnoty

Získané spustením skriptu z HTML s predvolenými vstupmi.

| Príprava | Týždeň | Zhyby / dipy / mŕtvy ťah (kg) | EMOM blok | Simulácia | SpeedFIT | Šprint, okno × počet | Stredné, práca / okno × počet |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 mesiac | 1 | 16,25 / 47,5 / 145 | 5 min | 3 cviky, 1:00 | 6 / 5 / 4 | 3:00 × 5 | 15 s / 3:00 × 10 |
| 1 mesiac | 4 | 20 / 55 / 152,5 | 6 min | 6 cvikov, 2:00 | 10 / 8 / 5 | 2:00 × 7 | 30 s / 2:00 × 15 |
| 2 mesiace | 5 | 21,25 / 57,5 / 155 | 7 min | 5 cvikov, 1:40 | 8 / 7 / 5 | 2:30 × 6 | 25 s / 2:30 × 12 |
| 2 mesiace | 8 | 25 / 63,75 / 162,5 | 8 min | 6 cvikov, 2:00 | 10 / 8 / 5 | 2:00 × 7 | 30 s / 2:00 × 15 |
| 3 mesiace | 12 | 27,5 / 63,75 / 162,5 | 10 min | 6 cvikov, 2:00 | 10 / 8 / 5 | 2:00 × 7 | 30 s / 2:00 × 15 |
| 5 mesiacov | 4 (odľahčenie) | 18,75 / 52,5 / 150, drep 132,5 | – | – | – | – | – |

Test 5 opakovaní pri 80 kg tela: zhyby +20 → 1RM 36,5; dipy +40 → 60; mŕtvy ťah 150 → 175 kg.

## 5. Architektúra

Nová časť `apps/mobile/lib/features/training_program/`:

| Vrstva | Obsah |
| --- | --- |
| `domain/` | `ProgramInputs`, `ProgramSchedule` (týždne s číslami, nie hotové texty), `calculateProgram(inputs)` ako čistá funkcia bez Flutteru, `ProgramCalendar` |
| `data/` | lokálny JSON store pre rozpísané vstupy a spustený program, rovnaký vzor ako `emom_plan_store.dart` |
| `presentation/` | Riverpod controller, formulár, tabuľky, tlačidlo Nastaviť plán |

- Cviky v simulácii a EMOM sú cviky appky pre zvolenú disciplínu (`StandardLevel.moves`), nie názvy z HTML. Poradie v oboch zoznamoch je rovnaké: zhyby, drep, dipy, výpady, zdvihy nôh, angličáky zodpovedajú 1. až 6. cviku úrovne. Rovnako sa pomenujú aj vstupné polia pre EMOM. Fixture preto porovnáva čísla a poradie cvikov, nie názvy.
- Doména vracia čísla a identifikátory cvikov. Texty tvorí UI cez l10n. Slovenčina a ruština sa preberú z HTML, angličtina a arabčina sa doplnia pred vydaním.
- `PersonalizedPlanPage` je samostatná obrazovka nad spodnou lištou, bez väzby na čítačku plánu. Balík `fch_plan_reader` o kalkulačke nič nevie.
- Klávesnica nesmie zakryť pole, do ktorého sa píše.

**Zhoda so vzorcami:** vzorce sú na dvoch miestach, v appke a v referenčnom `calculator.html`. Pomocný skript spustí JS z HTML pre sadu vstupov a uloží výsledky ako JSON fixture; Dart test s ňou porovná `calculateProgram`. Pri zmene vzorca v HTML sa fixture vygeneruje znova.

## 6. Nastaviť plán a kalendár

### Nastaviť plán (hotové)

Tlačidlo je v kalkulačke pod vstupmi. Otvorí dialóg s dĺžkou prípravy (1, 2, 3, 4+ mesiacov, predvolená je dĺžka z formulára) a potom obrazovku **Tréningové dni**. Plán vznikne až po potvrdení „Vytvoriť rozvrh“ a appka prejde na Domov. Zvolená dĺžka sa zapíše aj do formulára. Ak už nejaký plán beží, dialóg upozorní, že bude ukončený. Hodnoty dňa sa zapíšu do existujúcich nastavení tréningov, takže tréning otvorený z plánu aj zo zoznamu je ten istý.

| Tréning | Čo sa nastaví |
| --- | --- |
| Sila | zhyby, dipy, mŕtvy ťah, 5 sérií (odľahčenie 2), oddych 3 min a pracovné váhy, z ktorých rozcvička vypočíta rozcvičovacie série |
| EMOM | disciplína, cviky týždňa, minúty na cvik a počet opakovaní za minútu. V nastavení je v zátvorke za názvom cviku, počas tréningu vpravo dole vedľa prstenca |
| Simulácia zvolenej disciplíny | práca, oddych, počet kôl a cviky týždňa, aj v histórii |
| SpeedFIT | počet opakovaní pre každý z troch pokusov, pod časom je vždy len ten, ktorý je na rade (napr. „Pokus 1: 7 opakovaní“) |
| Šprinty a stredné intervaly | práca, okno, počet |

- Nemení sa aktivita v kardiu, dĺžka ľahkého kardia ani prestávka v EMOM. V silovej fáze sa nastaví len sila.
- SpeedFIT sa ukladá ako `speedFit` v `training-plans`. **Backend musí byť nasadený skôr ako appka**, starší server celé odoslanie nastavení odmietne. Nastavenie dovtedy ostane v telefóne a odošle sa po nasadení.
- Každý pokus SpeedFIT sa ukladá ako samostatný tréning. História ich zobrazuje spolu: SpeedFIT pokusy z jedného dňa majú jednu kartu s počtom (napr. „3x“) a so súčtom časov. V detaile aj v súhrne po tréningu sa medzi pokusmi listuje potiahnutím grafu, čísla nad ním a zóny pod ním patria zobrazenému pokusu. Zmazať a exportovať sa dá len zobrazený pokus.
- Po druhom a ďalšom pokuse dňa appka na 3 sekundy ukáže rozdiel času oproti predošlému: rýchlejší zeleno so smajlíkom, pomalší červeno. Porovnáva sa čistý čas bez ohľadu na to, že pokusy majú v pláne rôzny počet opakovaní.
- Poradie pokusu je počet SpeedFIT tréningov uložených v ten deň + 1, po treťom sa už neukazuje. Do plánu stačí jeden.
- Pokus SpeedFIT kratší ako 3 sekundy na opakovanie (5 opakovaní 15 s, 10 opakovaní 30 s) sa uloží až po potvrdení. Bez opakovaní z programu platí 30 s.
- **Váha do rozcvičky:** ručná zmena v tréningu, potom silový tréning zapísaný po nastavení plánu, potom plán, potom staršia história.
- **Týždeň aj deň sa nastavia samé** pri otvorení Domova a pri návrate do appky. Ručná zmena tréningu platí, kým plán ten istý tréning nenastaví nanovo.
- Zmena nastavenia bez internetu sa označí a pri ďalšom štarte sa odošle skôr, než sa stiahne kópia z účtu. Platí to pre každú zmenu nastavenia, nielen z plánu.
- **Odhlásenie** najprv odošle neuložené zmeny na účet, až potom zmaže plán a vstupy z telefónu. Keď sa to nepodarí, appka upozorní, že sa stratia, a dá na výber. Po prihlásení sa plán aj vstupy stiahnu z účtu. Plán vytvorený pred prihlásením sa odošle, ak účet žiadny nemá.
- Skrátené tréningy v deň 6 (polovičná sila a polovičný EMOM) sa nastavia v ten deň, v appke sú to dva tréningy za sebou.

#### TODO: silová fáza (4+ mesiacov)

**Otvorené.** Silová fáza ide podľa variantu 2, teda vždy tri hlavné cviky (v deň B drep, v deň C sa mŕtvy ťah a drep striedajú po týždňoch). Doplnkové cviky sú pri dni len ako text.

- Predbežný návrh: hlavné cviky nechať tak, ako sú, a doplnkové pridať po nich. Pravdepodobne to bude stačiť.
- Pri riešení rozhodnúť: ktoré doplnkové cviky patria k tréningom A, B a C (HTML, príloha C), koľko majú sérií a opakovaní, či sa zapisujú do histórie a čo s tréningmi s dvomi hlavnými cvikmi.
- `StrengthPlan` má dnes pevné tri cviky a doplnkové nepozná.

### Kalendár plánu (hotové)

**Obrazovka Tréningové dni** ukáže predvolené rozloženie 7 dní. Zobrazí sa vždy, aj keď niet čo voliť. Názov obrazovky je v hornej lište. Pod ňou je riadok s fázou a počtom tréningov týždenne ako nadpis dní a pod dňami začiatok a koniec plánu, bez rámčekov. Pod dňami je koliesko, ktoré sa krúti do strán. Tréningy sa pri tom plynule posúvajú medzi dňami, názvy dní stoja a koliesko vždy zastaví na celom dni. Potiahnutie dňa na iný ich vymení, bez podržania. Dnešný deň v týždni má zelený rámček. Ikona „Obnoviť predvolené“ vpravo od nadpisu dní sa ukáže až po zmene a vráti poradie dní aj voľná podľa programu, dátum začiatku nechá. Ťuknutím sa dá na voľno zmeniť len deň s ľahkým kardiom. Ak ťažké tréningy idú po sebe častejšie než v pláne, appka upozorní, ale nezakáže to. Začiatok je dnes a dá sa zmeniť, kým plán nezačal.

**Tutoriál** nahrádza text o úprave dní. Pri prvom otvorení obrazovky sa spustí sám, potom ho prehrá ikona info vpravo hore. Má tri kroky: koliesko, výmena dní potiahnutím a ľahké kardio zmenené na voľno. V každom sa gesto opakuje, kým človek neťukne na „Ďalej“; „Preskočiť“ ho ukončí. Ukážka beží na kópii dní, rozvrh sa ňou nezmení. To, že už bol prehratý, si pamätá telefón, nie účet. Pri vypnutých animáciách v systéme ukáže stojaci obrázok.

**Prezrieť celý plán** nad hlavným tlačidlom otvorí spodný panel s kalendárom po mesiacoch (`program_plan_sheet.dart`). Každý deň má názov hlavného tréningu a farebné bodky za jeho časti, deň súťaže má pohár. Ťuknutie na deň ukáže pod mesiacom všetky tréningy s číslami. Mesiace sa prepínajú šípkami alebo potiahnutím. Panel ukazuje práve zvolené, ešte neuložené rozloženie. Ďalšie fázy sú v predvolenom rozložení, lebo dni sa pri zmene fázy vyberajú znova.

**Začiatok a koniec plánu** sú v kalkulačke, v dialógu Nastaviť plán aj na obrazovke Tréningové dni.

- Predvolené sú 2 mesiace od dneška a zapnutý deň súťaže. Mesiac sú 4 týždne.
- Začiatok a počet mesiacov sa nastavujú spolu. Zmena jedného nechá druhé a prepočíta koniec.
- Výber mesiacov zruší len iný koniec, ktorý od začiatku nedáva celé mesiace. Tab sa vtedy odznačí. Ak koniec na celé mesiace vyjde, tab sa označí.
- Ručne zvolený koniec ostáva aj po zmene začiatku, kalendár preto ponúkne len začiatky s dosť dlhou prípravou.
- Začiatok, ktorý už prešiel, sa berie ako dnes. Ak je potom koniec príliš blízko, platia mesiace.
- V kalkulačke a v dialógu sa po zmene obdobia ukáže vpravo od nadpisu ikona **Obnoviť predvolené**. Vráti 2 mesiace od dneška, prepínač súťaže nechá.
- Prepínač **Je to deň súťaže** nezávisí od toho, či je obdobie z mesiacov alebo z dátumov. Zmení len posledné štyri dni podľa HTML, časť 3.8.3, a tie sa nedajú presúvať:

| Dní pred súťažou | Tréning |
| --- | --- |
| 4 | Ľahké kardio |
| 3 | Kratšia sila (polovica sérií, váha týždňa) + šprinty |
| 2 | Celý test, šesť cvikov 2:00 / 2:00, 22 minút, na 90 % |
| 1 | Mobilita (len text) + ľahké kardio v 2. zóne, 30 minút |

- EMOM v týchto dňoch nie je. Všetko skôr ide podľa bežného týždňa. Tabuľky v kalkulačke tieto dni neukazujú, sú len v kalendári.
- Sila a šprinty sú tri dni vopred, lebo únava po nich doznieva až 72 hodín (Thomas 2018). Najlepšie výsledky pri ladení formy mali asi dva týždne s menším objemom (Bosquet 2007). Program je kratší, vychádza z praxe autora.
- Počas plánu sa dá zmeniť koniec, začiatok už nie. Nový koniec platí od aktuálneho týždňa, ak sa v ňom ešte netrénovalo, inak od ďalšieho. Hotové týždne ostanú, ostatné sa prepočítajú, takže váhy a opakovania môžu skočiť. Po tréningu v poslednom týždni sa koniec zmeniť nedá.
- Predošlé konce sú v kalendári pod `pastEnds`, aby hotové týždne mali svoje pôvodné čísla.

**Zmena fázy** (silová → komplexná → posledný mesiac) zmení 7-dňový týždeň, preto sa obrazovka otvorí znova aj s vysvetlením. Kým dni nie sú potvrdené, je na Domove namiesto týždňa výzva.

**Domov** (predtým karta Tréning) má hore aktuálny týždeň plánu a pod ním všetky tréningy ako doteraz.

- Kto má kúpený PROFESIONÁL a nemá nastavený plán, vidí namiesto týždňa kartu **Vytvor si plán na mieru**. Hlavné tlačidlo **Vytvoriť plán** otvorí obrazovku Plán na mieru. Vedľajšie tlačidlo pod ním **Prečítať tréningový program** otvorí text programu v tabe Program, aj keď tam bol vybraný iný program. Po ukončení plánu sa karta vráti.
- Kým plán beží, je Plán na mieru v ponuke pri týždni (tri bodky) a text programu v tabe Program.
- Nad dňami je číslo týždňa, veľký počet hotových dní v týždni (napríklad 1/6) a pásik s dielikom na každý tréningový deň: zelená je odcvičená časť dňa, oranžový je dnešný, sivý ešte príde, prázdny s obrysom je vynechaný. Dielik je zelený presne podľa hotových častí: pri 2 z 3 na dve tretiny, aj keď sa deň už ráta ako hotový. Celý plán má vlastný riadok pod pásikom.
- Deň sa ráta ako hotový, keď je hotová aspoň polovica jeho častí (2 z 3, 1 z 2), aj v počte za týždeň a za celý plán. Ak niečo chýba, je pri ňom počet: „Hotové · 2 z 3“. Dnešný deň sa po polovici už ráta, ale karta ďalej ponúka zvyšné časti. Minulý deň pod polovicou je **Čiastočne** („Čiastočne · 1 z 3“) a do počtu sa neráta. **Vynechané** je len deň, z ktorého nie je hotové nič. Časť sa počíta z histórie: tréning toho istého druhu v ten deň, nech bol spustený odkiaľkoľvek. SpeedFIT je hotový po prvom uloženom pokuse.
- Tlačidlo na dnešnej karte otvorí prvú nedokončenú časť.
- **Pokračovanie po tréningu:** ak dokončený tréning patrí do dnešného dňa a ešte niečo ostáva, súhrn má dole panel s tým, čo je hotové, a s tlačidlom na prvú nedokončenú časť. Pri sile sa najprv vyplnia váhy. „Späť na Domov“ sa vráti na kartu dňa. Platí to pre každý deň s viacerými časťami, aj keď bol tréning otvorený zo zoznamu. Po SpeedFIT je v paneli aj ďalší pokus, kým neboli všetky tri.
- Karta dňa ukazuje cviky pod sebou, pri sile s plánovanou váhou a pri EMOM s opakovaniami. Rovnaká karta je na Domove pre dnešok aj v detaile každého iného dňa, aj hotového. Váhy sú z plánu; ak človek v tom týždni zdvihol inú, obrazovka tréningu ponúkne tú.
- Dĺžka dňa so silou počíta aj rozcvičku 30 minút a po 5 minút rozcvičovacích sérií pred druhým a tretím cvikom, bez záverečného upokojenia. Päť sérií tak vyjde na 90 minút, rovnako ako karta Silový tréning. Rozpis sa v appke nezobrazuje a časovač tréningu sa nemení.
- Ostatné dni a ponuka na výmenu dňa používajú ten istý riadok: deň, názov tréningu, pod ním dĺžka alebo stav.
- Presunutie na iný deň vymení dva dni a platí len v danom týždni.
- Kalendár celého plánu otvorí ikona vedľa profilu, ktorá je tam len počas nastaveného plánu, a tiež ponuka pri názve plánu.
- Z ponuky pri názve plánu sa dajú upraviť aj dni alebo plán ukončiť. História ostane.

**Uloženie:** v telefóne `training_program_calendar.json`, v účte kľúč `calendar` v `training-plans`. Ukladajú sa vstupy, dátum začiatku, rozloženie dní a presuny. Rozvrh sa z nich vypočíta, takže zmena vzorcov zmení aj bežiaci plán. Neskoršia úprava formulára kalkulačky bežiaci plán nemení. **Backend musí byť nasadený skôr ako appka**, starší server neznámy kľúč odmietne aj s ostatnými nastaveniami. Ukončený plán sa nemaže, len označí, aby ho druhý telefón nevrátil.

Denné nastavenia sa zapisujú len do telefónu (`installHere`), každý telefón si ich vypočíta sám.

### Týždeň a rozvrh

Rozvrh dní určuje `plan-profesional-2.html`, časť 3.4; pravidlo o vynechanom dni časť 3.7. Tu je len to, čo z toho plynie pre appku.

Všetky fázy majú 7 dní, takže týždeň programu = týždeň rozvrhu.

| Deň | Silová fáza (4+ mesiacov) | Komplexná fáza | Posledné 4 týždne |
| --- | --- | --- | --- |
| 1 | Sila A + doplnkové | Sila + SpeedFIT + šprinty | Sila + SpeedFIT + šprinty |
| 2 | Ľahké kardio | Rehab + ľahké kardio | EMOM + stredné intervaly 30 min |
| 3 | Sila B + doplnkové | EMOM + stredné intervaly 30 min | Ľahké kardio, masáž |
| 4 | Ľahké kardio | Rehab + ľahké kardio + masáž | Simulácia |
| 5 | Sila C + doplnkové | Simulácia | Simulácia, ľahšie tempo |
| 6 | Ľahké kardio | Polovičná sila + polovičný EMOM | Sila 3 × 3 + polovičný EMOM |
| 7 | Voľno | Voľno | Stredné intervaly 40 min + aktívny pohyb |

Pri príprave na 1 mesiac platí stĺpec posledných 4 týždňov celý čas.

1. Týždeň programu určuje čísla. Ak je tréning v týždni viackrát, váhy a opakovania sú rovnaké; líšiť sa môže objem (deň 6, intervaly v deň 7).
2. Silová fáza má v HTML dva varianty (1: podľa zamerania, 2: vždy tri hlavné cviky). Appka používa variant 2. Vyradený variant posledného mesiaca je v `docs/training-program/plan-profesional-zalohovane-varianty.md` a do appky nejde.
3. (Zatiaľ nie je v appke, tréning sa presúva ručne.) Vynechaný deň sa berie ako voľno alebo kardio. Appka ponúkne vynechaný hlavný tréning na najbližší taký deň v týždni, v poradí simulácia, EMOM, sila. Čo sa nezmestí, sa neprenáša. V poslednom mesiaci sú na presun dni 3 a 7: tréning z dní 1 a 2 ide na deň 3, neskorší na deň 7. Ak sa nezmestia dva, prvá vypadne sila z dňa 1. Ľahšia simulácia sa nenahrádza.
4. (Zatiaľ nie je v appke.) Po 3 a viac vynechaných dňoch sa zopakujú čísla posledného týždňa. Po prestávke dlhšej ako 7 dní appka ponúkne posunutie programu (návrh, v HTML nie je).

Dôsledky pre moduly:

- Dni toho istého týždňa majú rôzny objem, preto sa prednastavenie zapisuje **podľa dňa, nie iba podľa týždňa**.
- Silová fáza má tréningy s dvomi hlavnými cvikmi a tri doplnkové cviky. `StrengthPlan` má dnes pevné tri cviky a doplnkové nepozná.
- Nepárne polovice sa zaokrúhľujú nahor: 5 sérií → 3, 7 minút → 4.

### Odporúčanie a skutočnosť

Plán je návrh. Zapisuje sa skutočnosť a ďalší krok sa počíta z nej. Začína sa silou, jej pravidlá sú v HTML, časť 7.1.3.

**Zápis**

1. Váha a opakovania sú predvyplnené z plánu. Používateľ len potvrdí alebo zmení odchýlku.
2. Po poslednej sérii každého hlavného cviku je jedna otázka: „Koľko čistých opakovaní by si ešte dal?“ s voľbami 0, 1, 2, 3+ a možnosťou označiť, že technika nebola čistá.
3. Na konci tréningu appka ukáže návrh pre každý cvik zvlášť. Používateľ ho potvrdí alebo zmení.

**Rozhodnutie pre ďalší týždeň**

Cvik je splnený, keď má aspoň 3 série a každá má aspoň 3 čisté opakovania.

| Výsledok | Návrh |
| --- | --- |
| Splnené, rezerva 2 a viac | **Pridať** krok, najviac po strop 90 % |
| Splnené, rezerva 0–1 | **Držať** (doplnok, HTML tento prípad nerieši) |
| Nesplnené alebo zlá technika | **Držať** |
| Nesplnené dva týždne za sebou | **Znížiť** o krok, najmenej na 0 |
| Bez zápisu | Držať a opýtať sa |

- Krok je rovnaký ako v kalkulačke: zhyby 1,25 kg, dipy, mŕtvy ťah a drep 2,5 kg.
- Ak používateľ zdvihol inú váhu, než bola navrhnutá, ďalší krok ide zo skutočnej.
- Rozhodujú plné silové tréningy. Skrátená sila v deň 6 váhu nezvyšuje. Ak je cvik v týždni v plnom tréningu viackrát (silová fáza), platí horší výsledok.
- Odľahčovací týždeň sa nevyhodnocuje.
- Držanie posunie ďalšie týždne daného cviku o krok. Ostatné cviky a dĺžka prípravy sa nemenia.
- Pôvodný plán sa neprepisuje. Uloží sa plánovaná hodnota, skutočnosť aj rozhodnutie, aby progres vedel ukázať oboje.
- Doplnkové cviky sa nevyhodnocujú.

**EMOM**

Počty za minútu rastú len podľa zápisu na konci tréningu. Zápis už existuje: `ExerciseRepsForm` sa po EMOM pýta na opakovania v každej minúte. Chýba mu cieľ z aktívneho programu, preto sa spätná väzba dá zapojiť až po fázach 3 a 4.

1. Polia sa predvyplnia cieľom týždňa. Používateľ opraví len minúty, v ktorých urobil iný počet.
2. Cvik je splnený, keď má každá minúta aspoň cieľový počet. Vyšší počet v poslednej minúte (tá ide na maximum) cieľ nezvyšuje.

| Výsledok cviku | Návrh na ďalší týždeň |
| --- | --- |
| Splnené | **Pokračovať** podľa tabuľky: pridať, ak v tom týždni rastú opakovania; ak rastie blok, počet ostáva |
| Nesplnené | **Držať** počet |
| Nesplnené dva týždne za sebou | **Znížiť** o 1, najmenej na 1 |
| Bez zápisu | Držať a opýtať sa |

- Angličáky nikdy neprekročia 5 za minútu.
- Držanie posunie ďalšie týždne daného cviku o krok, ostatné cviky sa nemenia.
- Polovičný EMOM v deň 6 sa nevyhodnocuje.
- Cvik, ktorý v ďalšom týždni nie je, si návrh ponechá, kým sa vráti.

Simulácia dostane rovnaký princíp neskôr podľa udržaného času. Presné hranice ešte nie sú určené.

**Čo appka má a čo chýba:** po silovom tréningu zapisuje jednu váhu na cvik a opakovania v každej sérii (`ExerciseWeightsForm`). Chýba plánovaná hodnota pri zázname, rezerva, označenie techniky a výpočet návrhu.

### Čo sa kam zapíše

| Tréning | Zapíše sa dnes | Chýba v appke |
| --- | --- | --- |
| Sila | `StrengthPlan`: mŕtvy ťah, 5 sérií (pri odľahčení 2), oddych 3 min | **Dva hlavné cviky a doplnkové cviky** v silovej fáze, polovičná sila v deň 6. **Váhy.** Dnes sa berú z posledného tréningu. Poradie má byť: ručná zmena, aktívny program, história. |
| EMOM | `EmomPlan`: disciplína, cviky, poradie, minúty na cvik | **Opakovania.** `EmomSlot` potrebuje voliteľný cieľ opakovaní a obrazovka ho má ukázať. |
| Simulácia | `IntervalPlan` pre gold/silver/bronze: práca, oddych, počet kôl = počet cvikov | **Zoznam cvikov.** Históriu appka popisuje podľa poradia všetkých šiestich, takže pri skrátenej simulácii by cviky pomenovala zle. |
| Šprint a stredné intervaly | `CardioSetup`: práca, okno, počet; aktivita ostane posledná zvolená | Nič |
| Ľahké kardio | `CardioSetup.zone`, 30–60 min | Nič; plán presnú hodnotu neurčuje, necháva sa súčasná |
| SpeedFIT | `SpeedFitPlan`: opakovania pre každý pokus | Nič, obrazovka ukáže pokus, ktorý je na rade |

V silovej fáze (4+ mesiacov) sa zapisuje len sila; EMOM, simulácia, SpeedFIT a intervaly sa nastavia až v prvom komplexnom týždni.

**Riziko synchronizácie:** pri zosúladení vyhráva kópia zo servera. Ak používateľ spustí plán offline, ďalšia synchronizácia môže nové nastavenia prepísať starými. Program si preto musí pamätať neodoslaný zápis a nahrať ho pred stiahnutím.

## 7. Fázy

| Fáza | Výsledok | Hotové, keď |
| --- | --- | --- |
| **1. Výpočet** | Doména v Darte, fixture z HTML | Testy sedia s HTML pre všetky dĺžky, disciplíny, oba spôsoby zadania a krajné hodnoty |
| **2. Interaktívna kalkulačka** | Formulár a tabuľky na vlastnej obrazovke, vstupy sa pamätajú | Na telefóne sa dá zmeniť každý vstup, tabuľky sa hneď prepočítajú a po reštarte vstupy ostanú |
| **3a. Nastaviť plán** (hotové) | Zápis zvoleného týždňa do tréningov vrátane váh, opakovaní v EMOM a cvikov simulácie | Každý nastavený tréning sa otvorí s hodnotami týždňa |
| **3b. Kalendár plánu** (hotové) | Uloženie programu a zápis do existujúcich polí | Sila, EMOM, simulácia a cardio sa otvoria s nastavením aktuálneho týždňa, aj po prechode na ďalší týždeň a po štarte offline |
| **TODO: silová fáza** (otvorené) | Doplnkové cviky po hlavných, pozri časť 6 | Tréning v silovej fáze ukáže hlavné aj doplnkové cviky |
| **4. Doplnenie modulov** | Váhy v sile, opakovania v EMOM, cviky v simulácii, SpeedFIT | Každé číslo z tabuľky aktuálneho týždňa je viditeľné v príslušnom tréningu |
| **5. Odporúčanie a skutočnosť, sila a EMOM** | Predvyplnený zápis, pri sile otázka na rezervu, návrh pridať / držať / znížiť | Testy pokrývajú každý riadok oboch tabuliek rozhodnutí a potvrdený návrh sa objaví v ďalšom týždni |
| **6. Dizajn a preklady** | Finálny vzhľad, 4 jazyky | Schválený dizajn |

Po fáze 2 sa funkcia vyskúša na telefóne a pripomienky sa zapíšu sem. Tlačidlo Nastaviť plán sa do verejnej verzie dostane až po fáze 4, inak by sľubovalo viac, než nastaví.

### Stav fáz 1 a 2

| Časť | Kde |
| --- | --- |
| Výpočet | `domain/calculate_program.dart`, vstupy `program_inputs.dart`, výsledok `program_schedule.dart` |
| Fixture | `tools/program-calculator/gen-fixture.mjs` spustí skript z `tools/program-calculator/calculator.html` a zapíše `apps/mobile/test/fixtures/program_calculator.json` (220 prípadov vrátane 5, 6, 7, 9, 10 a 11 týždňov). S `--check` len overí, či je aktuálna. |
| Uloženie vstupov | `data/program_inputs_store.dart`, súbor `training_program_inputs.json`, v účte kľúč `programInputs` v `training-plans`. Odosiela sa pri každej zmene, aj bez nastaveného plánu. Pri odhlásení sa z telefónu zmaže a po prihlásení sa vráti z účtu. **Backend musí byť nasadený skôr ako appka.** |
| Formulár a tabuľky | `presentation/program_calculator.dart` a `presentation/widgets/` |
| Obrazovka | `presentation/pages/peak_builder_page.dart`, trasa `/peak-builder`; kto program nevlastní, skončí na Domove |

Po zmene vzorca v HTML: spusti generátor, uprav `calculate_program.dart` a spusti testy v `apps/mobile/test/features/training_program`.

Správanie, ktoré treba poznať:

- Hodnota mimo rozsahu sa počíta ako najbližšia povolená. Text v poli sa upraví až po opustení poľa.
- „82,“ sa počíta ako 82, nie ako rozpísaná hodnota.
- Tabuľky komplexnej fázy majú pri 4+ mesiacoch vlastné číslovanie týždňov 1–12, rovnako ako v HTML.
- Texty kalkulačky sú po slovensky a anglicky. Ruština a arabčina zatiaľ ukážu angličtinu (fáza 6).

Ostáva overiť na telefóne: klávesnicu, rolovanie širokých tabuliek a zapamätanie vstupov po reštarte.

Kalendár: `domain/program_period.dart` (obdobie a počet týždňov), `domain/program_competition.dart` (posledné štyri dni pred súťažou), `domain/program_calendar.dart` (fázy, rozloženie dní), `domain/program_progress.dart` (stav podľa histórie), `data/program_calendar_store.dart`, `presentation/state/program_calendar_actions.dart`, `presentation/pages/program_days_page.dart` a `presentation/widgets/home_program_section.dart`.

## 8. Otvorené rozhodnutia

Kým nepadne rozhodnutie, platí návrh.

| # | Otázka | Návrh |
| --- | --- | --- |
| 2 | Odkedy platí návrh pre simuláciu a aké sú hranice? | Po odskúšaní sily |
| 3 | Kto kalkulačku uvidí? | Len vlastník plánu PROFESIONÁL |
| 4 | **TODO:** Ako doplniť doplnkové cviky v silovej fáze? | Pridať ich po hlavných cvikoch, podrobnosti v časti 6 |

## 9. Denník rozhodnutí

| Dátum | Rozhodnutie |
| --- | --- |
| 2026-12-24 | Kalkulačka bude natívna vo Flutteri, na začiatku plánu v tabe Program. Najprv funkčnosť, dizajn neskôr. Tento súbor je zdroj pravdy. |
| 2026-12-24 | Sila sa prednastaví na 5 sérií, pri odľahčení na 2. |
| 2026-12-24 | Pre Silver a Bronze sa od začiatku používajú cviky z appky, nie názvy z HTML. |
| 2026-12-24 | Posledný mesiac a silová fáza majú 7 dní, každé v dvoch variantoch. Zapracované najprv v HTML. Štvordňový cyklus sa ruší. |
| 2026-12-24 | Vynechaný deň sa berie ako voľno alebo kardio, prednosť majú simulácia, EMOM a sila. |
| 2026-12-24 | Nezvládnutá záťaž: podržať čísla predošlého týždňa pri danom tréningu. |
| 2026-12-24 | Všetky fázy majú 7 dní. Posledný mesiac má jediný rozvrh s dvomi simuláciami, druhý variant je zálohovaný. Nahrádza skorší zápis o dvoch variantoch posledného mesiaca. |
| 2026-12-24 | Doplnkové cviky sú zo Silver, Bronze a klasických cvikov podľa HTML, príloha C. |
| 2026-12-24 | Appka po silovom tréningu navrhne váhu pridať, držať alebo znížiť podľa skutočnosti a rezervy; posledné slovo má používateľ. |
| 2026-12-24 | Vysvetlenia tréningov z kapitoly 3.1 sú v appke skrátené priamo pri tabuľkách kalkulačky, lebo text kapitoly nahradil odkaz. |
| 2026-12-24 | Vstupy kalkulačky sa pri odhlásení z telefónu zmažú, obsahujú pohlavie a hmotnosť. |
| 2026-12-24 | Štart EMOM sa nezadáva. Zadávajú sa výsledky testov silovej vytrvalosti a štart sa vypočíta podľa tabuľky 2.2.2 B (÷ 3, ÷ 4, nadol). Zmenené v HTML aj v appke; ruská verzia HTML má zatiaľ pôvodné polia. |
| 2026-12-24 | Pri testoch silovej vytrvalosti je nepovinný overený počet. Štart len znižuje, nezvyšuje. |
| 2026-12-24 | Angličáky majú v EMOM najviac 5 za minútu. Drep s príťahom rastie od štartu ako zhyby, nie do pevných 15. |
| 2026-12-24 | Rast počtov v EMOM riadi zápis opakovaní na konci tréningu. Hranice (nesplnené držať, dvakrát znížiť o 1) sú návrh odvodený zo sily. |
| 2026-12-24 | Pred kalendárom pribudlo tlačidlo Nastaviť plán. Týždeň vyberá používateľ, appka ho len navrhne. Kalendár s tréningami na celé obdobie sa robí neskôr. |
| 2026-12-24 | Nastaviť plán nastaví aj SpeedFIT. Počty opakovaní sú mimo prstenca a napravo od cviku, dizajn počítadla sa nemení. |
| 2026-12-24 | Skrátené tréningy sa zatiaľ vynechávajú, neskôr pôjdu za sebou. Doplnkové cviky silovej fázy ostávajú otvorené (TODO v časti 6). |
| 2026-12-24 | Nastaviť plán sa v dialógu pýta na dĺžku prípravy, nie na týždeň, a vždy začne od 1. týždňa. Ak sa podľa predošlého plánu už trénovalo, upozorní na jeho ukončenie. Ďalší týždeň má vlastné tlačidlo. Nahrádza skorší zápis o výbere týždňa. |
| 2026-12-24 | Samostatné pole Overený počet v appke nie je. Vypočítaný štart EMOM je napravo od výsledku testu a dá sa znížiť ceruzkou. Vyšší počet sa vráti na vypočítaný, vzorec sa nemení. |
| 2026-12-24 | Text plánu za kalkulačkou je `apps/marketing/plan-profesional-2.html`. Do databázy (`products.plan_html`) ho dáva migrácia 0042, ďalšia zmena textu potrebuje novú migráciu alebo vloženie v admine. Strany sa delia podľa nadpisov, tabuľky s 3 a viac stĺpcami sa posúvajú do strán. |
| 2026-12-25 | Kalendár plánu je na karte Domov (predtým Tréning), pod ním ostávajú všetky tréningy. Začína sa najbližší pondelok, dátum sa dá zmeniť. Tlačidlo na ďalší týždeň sa ruší, plán postupuje sám. |
| 2026-12-25 | Deň je hotový až po všetkých častiach. Na voľno sa dá zmeniť len ľahké kardio, hlavné tréningy sa len presúvajú. |
| 2026-12-25 | Silová fáza ide podľa variantu 2 bez doplnkových cvikov, tie sú pri dni len ako text. |
| 2026-12-25 | Plán sa ukladá v telefóne aj v účte. Ukladajú sa vstupy, nie celý rozvrh. |
| 2026-12-25 | Aj rozpísané vstupy kalkulačky (váhy, opakovania, prepísané štarty EMOM) sa ukladajú v účte. |
| 2026-12-25 | Koniec plánu sa dá zadať dátumom v kalkulačke aj na obrazovke Tréningové dni. Posledný týždeň sa skráti, začiatok ostáva. Pri 13–15 týždňoch je krátka silová fáza. |
| 2026-12-25 | Či je koniec deň súťaže, vyberá používateľ prepínačom. Len vtedy sú posledné dni ľahšie. |
| 2026-12-25 | Koniec sa dá zmeniť aj počas plánu. Hotové týždne ostanú, zvyšok sa prepočíta. |
| 2026-12-25 | Voľba mesiacov ukáže dnešný a koncový dátum. Začína sa dnes, nie v najbližší pondelok. Nahrádza skoršie zápisy o začiatku. |
| 2026-12-25 | Pred súťažou sa menia len posledné štyri dni: ľahké kardio, polovičná sila + šprinty, test na 90 %, mobilita + ľahké kardio v 2. zóne. Nahrádza odľahčenie posledných 10 dní, upravené aj v HTML 3.9.3. Do databázy ho dáva migrácia 0046. |
| 2026-12-25 | Začiatok a počet mesiacov sa dajú nastaviť spolu, výber mesiacov odznačí len iný koniec. Deň súťaže je predvolene zapnutý. Zmenené obdobie sa dá obnoviť na 2 mesiace od dneška. |
| 2026-12-25 | Štart EMOM sa dá ceruzkou zmeniť na nižší aj vyšší počet, platí zadané číslo aj pri angličákoch. Nahrádza zápisy z 24. decembra, že štart sa len znižuje. |
| 2026-12-25 | Kalkulačka sa volá **Peak Builder** (v každom jazyku rovnako) a má vlastnú obrazovku. V texte programu už nie je, ani v HTML. Program je teória a číta sa v tabe Plán. Nahrádza zápisy z 24. decembra o začiatku plánu v tabe Program a o odkaze v kapitole 3.1. |
| 2026-12-25 | Kapitola 3 programu je „Ako sa skladá tréningový plán“, časti 3.2–3.9 sú teraz 3.1–3.8. Vzorce sú v `tools/program-calculator/calculator.html`. Text do databázy dáva migrácia 0047. Appka vydaná pred Peak Builderom nahradí novú časť 3.1 odkazom na kalkulačku, kým sa neaktualizuje. |
| 2026-12-25 | Peak Builder sa volá **Plán na mieru** a názov sa prekladá. Slovo program je kúpený text, plán je rozpis s dátumami. Tab Plán je preto Program. Text do databázy dáva migrácia 0048. |
| 2026-12-26 | Hlavička týždňa na Domove má veľký počet hotových dní, pásik po dňoch a samostatný riadok pre celý plán. Dve malé čísla vedľa seba boli neprehľadné. |
| 2026-12-26 | Deň s aspoň polovicou hotových častí sa ráta ako hotový, aj v počtoch. Pod polovicou je Čiastočne, Vynechaný je len deň, z ktorého sa neodcvičilo nič. |
| 2026-12-26 | Karta Progres ukazuje radu z kapitoly 9.7.1 pre cviky v sile (odhad maxima) a v EMOM (opakovania). Porovnáva najlepší výsledok týždňov. Ubrať krok radí len po dvoch týždňoch poklesu a pod plánom týždňa, na únavu sa pýta. Text kapitoly 9 dáva do databázy migrácia 0049. |
| 2026-12-26 | Tréning posiela na server aj identifikátory cvikov (`exercise_moves`, `emom_counts`). Predtým sa po obnove tretí silový cvik vždy ukázal ako mŕtvy ťah. Staršie záznamy, ktoré ich v telefóne ešte majú, sa po aktualizácii raz dopošlú. Server treba vydať pred appkou. |
