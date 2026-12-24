# Kalkulačka plánu v tabe Program

Zdroj pravdy pre prenos kalkulačky z `apps/marketing/plan-profesional-2.html` do Flutter appky a pre tlačidlo **Začať plán**. Ak sa pri vývoji rozhodne niečo inak, najprv sa zmení tento súbor, potom kód.

Stav k 24. decembru 2026: hotová je kalkulačka (fázy 1 a 2) a tlačidlo **Nastaviť plán**, ktoré zapíše zvolený týždeň do tréningov. Pokryté testami, zatiaľ necommitnuté a neskúšané na telefóne. Kalendár sa zatiaľ nerobí. Podrobnosti sú v časti 7.

## 1. Cieľ

1. Kalkulačka je natívna (Flutter widgety, nie WebView) a je na začiatku plánu PROFESIONÁL v tabe Program.
2. Používateľ zadá výsledky vstupného testovania a hneď vidí tréningové tabuľky.
3. Podľa dĺžky prípravy (1, 2, 3, 4 a viac mesiacov) sa zobrazia príslušné tabuľky.
4. Každá zmena vstupu tabuľky okamžite prepočíta.
5. Tlačidlo **Začať plán** prednastaví tréningy v appke podľa plánu.

Dizajn sa teraz nerieši. Prvý míľnik je funkčná kalkulačka na skúšanie, so štandardnými Material widgetmi.

**Mimo rozsahu:** kalendár a presúvanie tréningov (`apps/marketing/plan-scheduler.md`), plány Začiatočník a Pokročilý, zmena vzorcov alebo textu plánu.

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
| Štart EMOM, pri každom cviku (vypočítaný, ceruzkou sa dá znížiť) | 1 až vypočítaný počet | vypočítaný počet |

Prijíma sa desatinná čiarka aj bodka. Kým je pole rozpísané alebo prázdne, tabuľky počítajú s predvolenou hodnotou (pri maximách s 0) ako v HTML a text v poli sa neprepisuje. Hranice „Mesiacov spolu“ a hmotnosti HTML v skripte nevynucuje, Dart ich vynúti.

## 4. Pravidlá výpočtu

Vzorce sa prenášajú 1 : 1. Presná definícia je JavaScript v HTML; tu je súhrn na orientáciu.

- **Týždne:** 1, 2, 3 mesiace = 4, 8, 12 týždňov. Pri 4+ je spolu `mesiace × 4` týždňov: najprv silová fáza `(mesiace − 3) × 4`, potom 12 komplexných týždňov. Tabuľka sily platí pre celú prípravu, ostatné len pre komplexnú fázu.
- **1RM z testu:** `(telo + váha) × (1 + opakovania / 30) − telo`, zaokrúhlené na 0,5 kg. Telo sa ráta len pri zhyboch a dipoch.
- **Sila:** štart 80 %, strop 90 % z (telo + 1RM), mínus telo, najmenej 0. Zaokrúhlenie: zhyby a dipy 1,25 kg, mŕtvy ťah a drep 2,5 kg; presná polovica ide nadol. Týždenný prírastok: zhyby 1,25, dipy 2,5, mŕtvy ťah a drep 2,5 kg. Drep je v tabuľke len pri 4+ mesiacoch. V silovej fáze je každý 4. týždeň odľahčenie: 2 série a váha predošlého týždňa.
- **Simulácia:** práca = oddych. 4 týždne: 1:00, 1:15, 1:30, 2:00. Dlhšia príprava ide plynulo z 1:00 na 2:00 po 5 s a posledné 2 týždne drží 2:00. Cvikov je 3 až 6, posledné 2 týždne všetkých 6. Výber strieda cviky; pri 3–5 cvikoch je len jedna noha (drep alebo výpady).
- **EMOM:** tie isté cviky ako simulácia, poradie zhyby, angličáky, dipy, zdvihy nôh, drep, výpady. Blok začína na 5 min. V jednom týždni rastie dĺžka bloku alebo opakovania, nikdy oboje.
- **Štart EMOM:** výsledok testu ÷ 3 (zhyby, drep s príťahom, dipy, výpady) alebo ÷ 4 (zdvihy nôh, angličáky), nadol, najmenej 1, angličáky najviac 5. Platí tabuľka 2.2.2 B v HTML. Ak je vyplnený overený počet a je nižší, platí ten. Príklad: 30 zhybov → 10 za minútu. Pri Silver a Bronze ide šiesty cvik podľa výkonu.
- **Cieľ EMOM na konci:** štart + polovica počtu týždňov. Angličáky najviac 5. Výpady dvojnásobok štartu, najviac 16; ak je štart vyšší, drží sa štart. Je to návrh, skutočný rast riadi spätná väzba po tréningu (časť 6).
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
| `domain/` | `ProgramInputs`, `ProgramSchedule` (týždne s číslami, nie hotové texty), `calculateProgram(inputs)` ako čistá funkcia bez Flutteru, `ActiveTrainingProgram` |
| `data/` | lokálny JSON store pre rozpísané vstupy a spustený program, rovnaký vzor ako `emom_plan_store.dart` |
| `presentation/` | Riverpod controller, formulár, tabuľky, tlačidlo Začať plán |

- Cviky v simulácii a EMOM sú cviky appky pre zvolenú disciplínu (`StandardLevel.moves`), nie názvy z HTML. Poradie v oboch zoznamoch je rovnaké: zhyby, drep, dipy, výpady, zdvihy nôh, angličáky zodpovedajú 1. až 6. cviku úrovne. Rovnako sa pomenujú aj vstupné polia pre EMOM. Fixture preto porovnáva čísla a poradie cvikov, nie názvy.
- Doména vracia čísla a identifikátory cvikov. Texty tvorí UI cez l10n. Slovenčina a ruština sa preberú z HTML, angličtina a arabčina sa doplnia pred vydaním.
- `TrainingPlanReader` dostane voliteľný widget úvodnej strany. Balík `fch_plan_reader` o kalkulačke nič nevie; vkladá ju `ProgramTabPage` a len pre `kProfessionalProgramId`. Admin náhľad ostane bez zmeny.
- S úvodnou stranou sa posunie počítadlo strán a bočná lišta kapitol, treba ich ošetriť.
- Vnorené rolovanie, klávesnica a ťuknutie do poľa nesmú prepnúť stranu ani spodnú lištu.
- Mŕtva kapitola 3.1 zo servera sa v appke nahradí odkazom na kalkulačku. HTML na webe sa nemení.

**Zhoda s HTML:** vzorce budú dočasne na dvoch miestach. Pomocný skript spustí JS z HTML pre sadu vstupov a uloží výsledky ako JSON fixture; Dart test s ňou porovná `calculateProgram`. Pri zmene vzorca v HTML sa fixture vygeneruje znova.

## 6. Nastaviť plán a Začať plán

### Nastaviť plán (hotové)

Tlačidlo je v kalkulačke pod vstupmi. Otvorí dialóg s dĺžkou prípravy (1, 2, 3, 4+ mesiacov, predvolená je dĺžka z formulára) a po potvrdení začne plán od 1. týždňa. Zvolená dĺžka sa zapíše aj do formulára. Ak už bol plán nastavený a odvtedy je v histórii aspoň jeden tréning, dialóg upozorní, že predošlý plán bude ukončený. Hodnoty týždňa sa zapíšu do existujúcich nastavení tréningov, takže ich ukážu dialógy pri otvorení tréningu a synchronizujú sa s účtom ako doteraz.

| Tréning | Čo sa nastaví |
| --- | --- |
| Sila | zhyby, dipy, mŕtvy ťah, 5 sérií (odľahčenie 2), oddych 3 min a pracovné váhy, z ktorých rozcvička vypočíta rozcvičovacie série |
| EMOM | disciplína, cviky týždňa, minúty na cvik a počet opakovaní za minútu. V nastavení je v zátvorke za názvom cviku, počas tréningu vpravo dole vedľa prstenca |
| Simulácia zvolenej disciplíny | práca, oddych, počet kôl a cviky týždňa, aj v histórii |
| SpeedFIT | počet opakovaní pre každý z troch pokusov, vpravo dole vedľa tlačidla Štart (napr. 7/5/4) |
| Šprinty a stredné intervaly | práca, okno, počet |

- Nemení sa aktivita v kardiu, dĺžka ľahkého kardia ani prestávka v EMOM. V silovej fáze sa nastaví len sila.
- SpeedFIT sa ukladá ako `speedFit` v `training-plans`. **Backend musí byť nasadený skôr ako appka**, starší server celé odoslanie nastavení odmietne. Nastavenie dovtedy ostane v telefóne a odošle sa po nasadení.
- Každý pokus SpeedFIT je v appke samostatný tréning. Appka ukáže všetky tri počty, poradie pokusu nesleduje.
- **Váha do rozcvičky:** ručná zmena v tréningu, potom silový tréning zapísaný po nastavení plánu, potom plán, potom staršia história.
- **Ďalší týždeň sa nenastaví sám.** Po týždni sa pod tlačidlom objaví „Nastaviť týždeň X z Y“, ktoré pokračuje v pláne bez dialógu. Týždeň určí počet celých týždňov od posledného nastavenia. Začiatok plánu sa neukladá, odhaduje sa z posledného nastaveného týždňa (7 dní na týždeň). Automatický postup príde s kalendárom.
- Zmena nastavenia bez internetu sa označí a pri ďalšom štarte sa odošle skôr, než sa stiahne kópia z účtu. Platí to pre každú zmenu nastavenia, nielen z plánu.
- Skrátené tréningy v deň 6 (polovičná sila a polovičný EMOM) sa zatiaľ nenastavujú. Neskôr pôjdu v appke za sebou ako jeden celok.

#### TODO: silová fáza (4+ mesiacov)

**Otvorené, treba doriešiť.** Dnes sa nastavia len tri hlavné cviky so sériami a váhami. Chýbajú doplnkové cviky zo silovej fázy.

- Predbežný návrh: hlavné cviky nechať tak, ako sú, a doplnkové pridať po nich. Pravdepodobne to bude stačiť.
- Pri riešení rozhodnúť: ktoré doplnkové cviky patria k tréningom A, B a C (HTML, príloha C), koľko majú sérií a opakovaní, či sa zapisujú do histórie a čo s tréningmi s dvomi hlavnými cvikmi.
- `StrengthPlan` má dnes pevné tri cviky a doplnkové nepozná.

### Začať plán (neskôr, s kalendárom)

Po stlačení appka ukáže súhrn (dĺžka, disciplína, dátum začiatku) a upozorní, že prepíše súčasné nastavenia tréningov. Po potvrdení:

1. Uloží `ActiveTrainingProgram`: vstupy, vypočítaný rozvrh, verziu vzorcov, dátum začiatku, naposledy použitý týždeň a deň, variant silovej fázy a rozhodnutia o váhach. Rozvrh sa ukladá celý, aby ho neskoršia zmena vzorcov nezmenila uprostred prípravy.
2. Určí aktuálny týždeň z dátumu začiatku a zapíše jeho hodnoty do existujúcich store.
3. Odošle nastavenia cez `trainingPlanSyncProvider.push()`.

Store drží len jedno nastavenie, preto sa nedajú naraz zapísať všetky týždne. Pri novom dni programu appka po spustení alebo návrate do popredia zapíše jeho nastavenia. Ručná zmena platí do konca týždňa; o ďalšom týždni rozhodujú pravidlá v časti Odporúčanie a skutočnosť. Zmena vstupov po spustení program nemení, kým ju používateľ nepotvrdí; odtrénovaná história sa nemení nikdy.

### Týždeň a rozvrh

Rozvrh dní určuje `plan-profesional-2.html`, časť 3.5; pravidlo o vynechanom dni časť 3.8. Tu je len to, čo z toho plynie pre appku.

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
2. Výber variantu má len silová fáza (1: podľa zamerania, 2: vždy tri hlavné cviky), pred spustením plánu, predvolený je 1. Vyradený variant posledného mesiaca je v `docs/training-program/plan-profesional-zalohovane-varianty.md` a do appky nejde.
3. Vynechaný deň sa berie ako voľno alebo kardio. Appka ponúkne vynechaný hlavný tréning na najbližší taký deň v týždni, v poradí simulácia, EMOM, sila. Čo sa nezmestí, sa neprenáša. V poslednom mesiaci sú na presun dni 3 a 7: tréning z dní 1 a 2 ide na deň 3, neskorší na deň 7. Ak sa nezmestia dva, prvá vypadne sila z dňa 1. Ľahšia simulácia sa nenahrádza.
4. Po 3 a viac vynechaných dňoch sa zopakujú čísla posledného týždňa. Po prestávke dlhšej ako 7 dní appka ponúkne posunutie programu (návrh, v HTML nie je).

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
| SpeedFIT | `SpeedFitPlan`: opakovania pre každý pokus | Sledovanie, ktorý pokus práve ide. |

V silovej fáze (4+ mesiacov) sa zapisuje len sila; EMOM, simulácia, SpeedFIT a intervaly sa nastavia až v prvom komplexnom týždni.

**Riziko synchronizácie:** pri zosúladení vyhráva kópia zo servera. Ak používateľ spustí plán offline, ďalšia synchronizácia môže nové nastavenia prepísať starými. Program si preto musí pamätať neodoslaný zápis a nahrať ho pred stiahnutím.

## 7. Fázy

| Fáza | Výsledok | Hotové, keď |
| --- | --- | --- |
| **1. Výpočet** | Doména v Darte, fixture z HTML | Testy sedia s HTML pre všetky dĺžky, disciplíny, oba spôsoby zadania a krajné hodnoty |
| **2. Interaktívna kalkulačka** | Formulár a tabuľky na začiatku tabu Program, vstupy sa pamätajú | Na telefóne sa dá zmeniť každý vstup, tabuľky sa hneď prepočítajú a po reštarte vstupy ostanú |
| **3a. Nastaviť plán** (hotové) | Zápis zvoleného týždňa do tréningov vrátane váh, opakovaní v EMOM a cvikov simulácie | Každý nastavený tréning sa otvorí s hodnotami týždňa |
| **3b. Začať plán, kalendár** | Uloženie programu a zápis do existujúcich polí | Sila, EMOM, simulácia a cardio sa otvoria s nastavením aktuálneho týždňa, aj po prechode na ďalší týždeň a po štarte offline |
| **TODO: silová fáza** (otvorené) | Doplnkové cviky po hlavných, pozri časť 6 | Tréning v silovej fáze ukáže hlavné aj doplnkové cviky |
| **4. Doplnenie modulov** | Váhy v sile, opakovania v EMOM, cviky v simulácii, SpeedFIT | Každé číslo z tabuľky aktuálneho týždňa je viditeľné v príslušnom tréningu |
| **5. Odporúčanie a skutočnosť, sila a EMOM** | Predvyplnený zápis, pri sile otázka na rezervu, návrh pridať / držať / znížiť | Testy pokrývajú každý riadok oboch tabuliek rozhodnutí a potvrdený návrh sa objaví v ďalšom týždni |
| **6. Dizajn a preklady** | Finálny vzhľad, 4 jazyky | Schválený dizajn |

Po fáze 2 sa funkcia vyskúša na telefóne a pripomienky sa zapíšu sem. Tlačidlo Začať plán sa do verejnej verzie dostane až po fáze 4, inak by sľubovalo viac, než nastaví.

### Stav fáz 1 a 2

| Časť | Kde |
| --- | --- |
| Výpočet | `domain/calculate_program.dart`, vstupy `program_inputs.dart`, výsledok `program_schedule.dart` |
| Fixture | `tools/program-calculator/gen-fixture.mjs` spustí pôvodný skript z HTML a zapíše `apps/mobile/test/fixtures/program_calculator.json` (202 prípadov). S `--check` len overí, či je aktuálna. |
| Uloženie vstupov | `data/program_inputs_store.dart`, súbor `training_program_inputs.json`. Pri odhlásení sa zmaže spolu s profilom. |
| Formulár a tabuľky | `presentation/program_calculator.dart` a `presentation/widgets/` |
| Vloženie do plánu | `TrainingPlanReader.leadingPage` v `fch_plan_reader`, vkladá ho `ProgramTabPage` len pre PROFESIONÁL |
| Kapitola 3.1 | `presentation/calculator_chapter.dart` nahradí obsah medzi nadpismi 3.1 a 3.2 tlačidlom na kalkulačku, aj keď je na viacerých stranách |

Po zmene vzorca v HTML: spusti generátor, uprav `calculate_program.dart` a spusti testy v `apps/mobile/test/features/training_program`.

Správanie, ktoré treba poznať:

- Hodnota mimo rozsahu sa počíta ako najbližšia povolená. Text v poli sa upraví až po opustení poľa.
- „82,“ sa počíta ako 82, nie ako rozpísaná hodnota.
- Tabuľky komplexnej fázy majú pri 4+ mesiacoch vlastné číslovanie týždňov 1–12, rovnako ako v HTML.
- Na ďalšiu stranu plánu sa z kalkulačky prechádza bočnou lištou, rovnako ako pri iných dlhých stranách.
- Texty kalkulačky sú po slovensky a anglicky. Ruština a arabčina zatiaľ ukážu angličtinu (fáza 6).

Ostáva overiť na telefóne: klávesnicu, rolovanie širokých tabuliek a zapamätanie vstupov po reštarte.

Synchronizácia samotného programu medzi telefónmi a kalendár nadviažu na `ActiveTrainingProgram` neskôr. Dovtedy je spustený program len na jednom telefóne.

## 8. Otvorené rozhodnutia

Kým nepadne rozhodnutie, platí návrh.

| # | Otázka | Návrh |
| --- | --- | --- |
| 1 | Kedy sa program začína? | Používateľ vyberie dátum, predvolený je dnešok |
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
