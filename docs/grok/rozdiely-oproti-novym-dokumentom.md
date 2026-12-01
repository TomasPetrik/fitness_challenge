# Rozdiely návrhu Grok Bot oproti autorovým dokumentom

Návrh je v [treningovy-plan-draft.md](treningovy-plan-draft.md). Autorove dokumenty sa neprepisujú. Porovnanie je voči tomu, čo v nich je napísané, nie voči kódu appky.

Autorove podklady (stav `main` k 2026-12-01, posledný commit `a06accb`):

| Súbor | Commit | Čo pokrýva |
| --- | --- | --- |
| [docs/README.md](../README.md) | `5bb0d22`, 2026-11-27 | Ako čítať poznámky a čo prepis pokazil |
| [docs/01-vizia-a-produkty.md](../01-vizia-a-produkty.md) | `5bb0d22` | Kto, dva produkty, čo do prvej verzie patrí |
| [docs/02-discipliny.md](../02-discipliny.md) | `5bb0d22` | Fitness Challenge Individual a Individual Speed Fit |
| [docs/03-treningovy-system.md](../03-treningovy-system.md) | `5bb0d22` | Frekvencia testu a štyri typy tréningu |
| [docs/04-aplikacia.md](../04-aplikacia.md) | `5bb0d22` | Čo appka robí počas tréningu |
| [docs/05-web-a-pdf-plany.md](../05-web-a-pdf-plany.md) | `5bb0d22` | Jednorazový plán a delenie PDF / appka |
| [docs/06-znacka-a-otvorene-otazky.md](../06-znacka-a-otvorene-otazky.md) | `5bb0d22` | Značka a veci, ktoré autor ešte doplní |
| [docs/prepis-zdroj.md](../prepis-zdroj.md) | `5bb0d22` | Doslovný hlasový prepis |
| [docs/web/obsah-stranky.md](../web/obsah-stranky.md) | `d1e6b55`, 2026-11-29 | Text propagačnej stránky |
| [docs/web/web-plan.md](../web/web-plan.md) | `8f3373c`, 2026-11-28 | Plán webu; kde sa technický plán rozchádza s produktom |

`docs/03-treningovy-system.md` hovorí priamo: presné série, váhy a príklady ešte nie sú vypísané. `docs/05-web-a-pdf-plany.md` a `docs/06-znacka-a-otvorene-otazky.md` držia zoznam cvikov, silový týždeň, presný EMOM, konkrétny plán simulácií a intervalový protokol ako otvorené. Návrh bota na týchto miestach buď tiež píše „doplníš“, alebo dopĺňa veci, ktoré autorove dokumenty nemajú.

## Čo sedí

- Dve individuálne disciplíny: silovo-vytrvalostný test so šiestimi cvikmi (Gold ťažšie, Silver ľahšie, Bronze najľahšie) a Speed Fit ako tri stanovištia po 10 opakovaniach na čas.
- Plná súťažná verzia je 2 minúty práce a 2 minúty oddychu.
- Okolo testu sú sila, EMOM, simulácia a ľahší vytrvalostný blok.
- Konkrétny silový zoznam, presný EMOM vrátane poslednej série a intervalový protokol autor ešte nedal. Návrh to na týchto troch miestach tiež necháva otvorené.
- Návrh sám označuje týždenný rozpis za pracovný návrh, nie za hotový plán.

## Promo kód, cena a komu je plán určený

Návrh dáva kód `PROMO-XXXX`. S ním je mobilná aplikácia na Androide aj iOS zadarmo a kód odomkne Premium automaticky, bez predplatného a bez platby. Krok 4 v „Ako plán funguje“ to opakuje.

Autorove produktové poznámky opisujú iný predaj:

- Web: človek príde, **jednorazovo zaplatí**, stiahne plán a podľa neho trénuje (`docs/01-vizia-a-produkty.md`, `docs/05-web-a-pdf-plany.md`).
- Plán **nemá byť predplatné** ani seriál viazaný na účet.
- `docs/web/obsah-stranky.md`: jednorazový plán, nie predplatné. **Cena na stránke nie je.** Tlačidlo Kúpiť je v návrhu, predaj príde, až keď bude plán hotový.
- Promo kód, odomknutie Premium ani appka zadarmo v týchto dokumentoch nie sú.
- Appka je miesto, kde sa podľa stiahnutého plánu cvičí, meria a zapisuje. Nie je darček odomknutý kódom z plánu.

`docs/1_development_plan.md` (technický plán, commit `8f3373c`) popisuje širší model: jednorazové plány **aj** Premium predplatné. `docs/web/web-plan.md`, časť 9, to výslovne nenecháva ako produktové rozhodnutie. Kým autor predplatné nepotvrdí, prvá verzia webu ho neberie. Návrh bota teda stojí na tretej variante: žiadna platba a Premium cez kód. To sa nezhoduje ani s jednorazovým nákupom, ani s otvoreným technickým predplatným.

Cieľová skupina:

- Návrh: každý, kto chce kondíciu, postavu, lepší vzhľad, silovú vytrvalosť a prípadne svaly. Úroveň podľa toho, čo zvládne. Kombinácia simulácií Gold, Silver a Bronze je v texte povolená.
- Dokumenty: prvá verzia je individuálny Fitness Challenge a Individual Speed Fit, od úplného začiatočníka až po majstra sveta (`docs/web/obsah-stranky.md`). Nie zmes štýlov. Páry a tímy sú len životopis (Elena Masaryková), nie produkt. Kalistenika a všeobecné cvičenie teraz nie. Kombináciu troch úrovní v jednom tréningu dokumenty nespomínajú.

## Týždeň

Návrh stavia konkrétny týždeň:

| Deň | Návrh bota |
| --- | --- |
| Pondelok | Simulácia, vždy v logike 2:00 / 2:00, prípadne kombinácia úrovní |
| Utorok | Silový tréning, obsah doplníš |
| Streda | EMOM, obsah doplníš |
| Štvrtok | Oddych |
| Piatok | Kardio intervaly, obsah doplníš |
| Sobota | Speed Fit ako týždenný peak |
| Nedeľa | Oddych |

Autorove dokumenty **denný rozpis nemajú**. `docs/web/web-plan.md` hovorí, že stránka metódy nemá predstierať, že vzorový týždeň existuje, a že hotové PDF dostane týždenný náčrt až keď ho autor napíše.

Čo dokumenty o rytme hovoria:

- Test Fitness Challenge: **raz za týždeň alebo dvakrát do mesiaca**, s vlastným trackingom. Dôvod: plné dvojminútovky sú príliš ťažké na to, aby boli jediný režim (`docs/03-treningovy-system.md`, `docs/02-discipliny.md`).
- Medzi testami sú **štyri** typy: sila, EMOM, simulácia, ľahší blok (kardio, intervaly, fyzioterapia).
- Silový tréning je **jeden do týždňa**.
- Speed Fit je druhá disciplína, nie piaty týždenný tréning a nie sobotný peak. Frekvenciu Speed Fit dokumenty neurčujú.
- Dva dni oddychu v návrhu bota dokumenty nepredpisujú. Návrh to sám označuje za pracovný návrh, nie overený predpis.

## Simulácia Gold, Silver, Bronze

Zhoda v plnom formáte: 6 cvikov, 2 minúty práce, 2 minúty oddychu.

Rozdiel v tom, čo je štart a čo je cieľ:

- Návrh berie 2:00 / 2:00 ako hlavnú disciplínu hneď v úvode, v metrikách aj v type „Simulácia“. Postup kôl a kombinovanie úrovní necháva na „doplníš“.
- Dokumenty: plné dve minúty sú **cieľ**. Cesta ide po aktívnej fáze 1:00 → 1:15 → 1:30 → 1:40 → 1:50 → 2:00. Pri 1 minúte práce a 1 minúte oddychu trvá simulácia **11 minút** (6 × 1 minúta práce a 5 × 1 minúta prestávok). Kratšia simulácia je plnohodnotný tréning, nie nedokončený test. `docs/05-web-a-pdf-plany.md` ešte chce tento rebríček zapísať ako konkrétny plán, nie len ako zoznam časov.

Trvanie plnej verzie. Dokumenty počítajú **22 minút**: 6 × 2 minúty práce a **5** × 2 minúty prestávok. Po poslednom cviku sa ďalšia prestávka nepočíta (`docs/02-discipliny.md`). Návrh pomer 2:00 / 2:00 opakuje a 22 minút nespomína. Kto by počítal oddych aj po šiestom cviku, dostane 24 minút.

Oddych na medzistupňoch. `docs/02-discipliny.md` vymenúva dĺžky aktívnej fázy a oddych výslovne viaže na vstup (1:00 / 1:00) a na plnú verziu (2:00 / 2:00). `docs/web/web-plan.md` v tabuľke rebríčka dáva oddych zhodný s prácou aj na 1:15, 1:30, 1:40 a 1:50. Prepis hovorí o predlžovaní aktívnej fázy. Návrh medzistupne nemá vôbec.

Cviky a štandardy úrovní:

- Návrh vypisuje všetkých šesť cvikov Gold, Silver aj Bronze, vrátane prevedenia a niektorých záťaží (Silver: hex os s dvoma 20 kg kotúčmi z každej strany, sed-ľah s 10 kg kotúčom).
- `docs/02-discipliny.md`: konkrétne názvy cvikov, záťaže, štandardy prevedenia a rozdiely medzi úrovňami **v reporte nie sú**. Majú byť v appke a v PDF, až keď ich autor dodá. `docs/web/web-plan.md` zakazuje dovtedy vymýšľať pohyby. `docs/web/obsah-stranky.md` na stránke zoznam cvikov nemá.
- Návrh teda dopĺňa obsah, ktorý autorove dokumenty zámerne nechávajú prázdne. Miesto „Čo ešte doplníš“ pri simulácii žiada ešte postup kôl a kombinovanie úrovní, nie samotný zoznam cvikov — ten už v návrhu je.

## Silový tréning

Návrh: budovanie a udržiavanie sily. Cviky, série, opakovania a oddych **doplníš**. V týždni je jeden silový deň (utorok). Žiadna záťaž, žiadna alternatíva.

Dokumenty:

- Jeden silový typ do týždňa.
- Odporúčané cviky na cestu k Fitness Challenge a ku každému **alternatívy**.
- Konkrétny zoznam v reporte nie je. Série, váhy a príklady nie sú vypísané a `docs/web/web-plan.md` zakazuje zverejniť vymyslené čísla.
- Stránka k tomu má krátku vetu, že sila drží sval a kosť (`docs/web/obsah-stranky.md`). To nie je predpis sérií.

Rozdiel nie je v číslach (obe strany ich nemajú), ale v zámere: dokumenty viažu silu na cestu k súťažným cvikom a žiadajú alternatívy. Návrh hovorí všeobecne o sile a svale a alternatívy nespomína.

## EMOM

Návrh: vytrvalostný tréning na silovú vytrvalosť. Presný recept, vrátane poslednej série, **doplníš**. Vedecká časť hovorí, že EMOM zhustí prácu a medzi minútami necháva krátky oddych, a že citované práce formát EMOM netestovali.

Dokumenty už držia kostru, ktorú návrh nemá:

- Väčšinou **všetkých šesť cvikov danej úrovne**.
- **Posledná séria** má vyšší počet opakovaní, prípadne ide na maximum.
- Presné „koľko toho tréningu“ autor ešte doplní. Do appky a do PDF sa to zatiaľ **nemá dať ako hotové číslo** (`docs/03-treningovy-system.md`, `docs/06-znacka-a-otvorene-otazky.md`).

Návrh teda správne necháva recept otvorený, ale nepíše ani šesť cvikov úrovne, ani poslednú sériu na vyšší počet alebo maximum. To sú jediné predpisy, ktoré autor k EMOM dal.

## Kardio intervaly

Návrh: štvrtý tréningový typ sú kardio intervaly na kondíciu a VO2 max. V týždni piatok. Dĺžky úsekov, intenzita a dávkovanie **doplníš**. Vedecká časť cituje HIIT a VO2 max (okrem iného protokol 4 × 4 min u Helgeruda) a hovorí, že konkrétny protokol plánu ešte nie je určený.

Dokumenty skladajú štvrtý typ širšie a inak:

- Zámerne **ľahší blok** vedľa ťažkých silových tréningov.
- Patrí sem kardio, **fyzioterapia (strečing a mobilita)** a intervaly, keď človek nestíha dýchať cez silové úseky.
- Nástroje, ktoré autor spomína: **bicykel a veslovanie (rowing)**. Intervaly sa trackujú. Appka má odporučiť, ako s nimi začať.
- Protokol (dĺžky, intenzita, postup) v reporte nie je a **nemá sa vymyslieť namiesto autora** (`docs/03-treningovy-system.md`). `docs/05-web-a-pdf-plany.md` ešte žiada doplniť, čo presne je strečing a mobilita a kedy.
- `docs/web/obsah-stranky.md` k tomu má vetu: intervaly riešia dych, mobilita drží každodenné zdravie. Konkrétne citácie v podkladoch nie sú a návrh stránky **nenesie zoznam vymyslených štúdií ani percentá**.

Rozdiely: v návrhu chýba mobilita a strečing, chýba bicykel a veslovanie, a blok je postavený ako kondičný / VO2 max tréning, nie ako ľahší oddychový blok vedľa sily. Citácie [4], [5], [6] sú obsah, ktorý stránka podľa `obsah-stranky.md` zatiaľ nemá niesť. Návrh ich dáva s výhradou, že netestovali formát Fitness Challenge, a protokol 4 × 4 min uvádza ako nález štúdie, nie ako predpis plánu.

## Speed Fit

Zhoda: tri cviky, v každom 10 opakovaní, výsledok je čas, ide o šprint a výbušnosť.

Návrh:

- Raz týždenne ako peak, v návrhu týždňa v sobotu.
- Stanovištia: **Angličáky**, **Zhyby**, **Výpady**.
- Záťaž a presné prevedenie pri všetkých troch **doplníš**. Časť „Čo ešte doplníš“ žiada záťaže a štandardy prevedenia.

Dokumenty už záťaže a prevedenie majú (`docs/02-discipliny.md`, zhodne `docs/web/web-plan.md` a prepis):

| Stanovište | Dokumenty | Návrh bota |
| --- | --- | --- |
| 1 | Pracovný názov **agličáky**. Oficiálny názov nie je overený. Muži 15 kg jednoručky, ženy 10 kg. Pohyb: dole jeden klik, postaviť sa a vytlačiť jednoručky nad hlavu, hneď znova. 10 opakovaní. | Angličáky. Záťaž a prevedenie doplníš. |
| 2 | Prísne príťahy, asi 3 metre od prvého stanovišťa. Výskok na hrazdu. Dole ruky úplne vystreté, hore brada vyššie ako hrazda. 10 opakovaní, potom zoskok a šprint ďalej. | Zhyby. Záťaž a prevedenie doplníš. |
| 3 | Výpady s činkou. Muži 50 kg, ženy 30 kg. Činka zo zeme na ramená, 10 výpadov čo najrýchlejšie, činku zložiť na zem a hneď Stop. | Výpady. Záťaž a prevedenie doplníš. |

Ďalšie body, ktoré sú v dokumentoch a v návrhu nie:

- Čas od Štart po Stop je výsledok. Po poslednom cviku sa čas zastavuje až po zložení činky a stlačení Stop.
- Používateľ sa medzi stanovišťami rozostaví. Telefón ukáže priebeh testu.
- Autorov svetový rekord 2026, Santa Susanna, Španielsko: **1:01.98**. `docs/web/web-plan.md` ho berie ako výsledok autora, nie ako cieľovú normu vytlačenú v pláne.
- `docs/README.md` necháva „agličáky“ ako pracovný názov. Návrh na stanovišti 1 píše „Angličáky“ a v Gold simulácii „Angličák a tlak“. To sú rôzne miesta (test vs. šiesty cvik Gold) a dokumenty názov prvého stanovišťa Speed Fit zatiaľ nepotvrdzujú.

## Čo návrh žiada doplniť a čo už dokumenty majú

| Miesto v návrhu | Návrh | Dokumenty |
| --- | --- | --- |
| Postup kôl simulácie | Doplníš | Rebríček 1:00 až 2:00 je daný. Konkrétny plán (kedy ktorý stupeň) ešte nie. |
| Kombinácia Gold / Silver / Bronze | Povolená, postup doplníš | Nespomína sa |
| Silové cviky, série, opakovania, oddych | Doplníš | Tiež nie sú. Navyše majú byť alternatívy. Jeden silový tréning do týždňa. |
| EMOM vrátane poslednej série | Doplníš | Šesť cvikov úrovne. Posledná séria vyšší počet alebo maximum. Číslo ešte nie a nemá sa vymyslieť. |
| Kardio: dĺžky, intenzita, dávkovanie | Doplníš | Tiež nie. Nástroje sú bicykel a rowing. K bloku patrí strečing a mobilita. |
| Speed Fit: záťaže a štandardy | Doplníš | Sú v `docs/02-discipliny.md` (15/10 kg, príťahy, 50/30 kg). |
| Finálne dni, poradie, oddych | Doplníš, medzitým je návrh Po–Ne | Denný rozpis nie je. Test raz týždenne alebo dvakrát do mesiaca. |

## Veda a verejný text

Návrh má časť „Prečo to funguje“ so zdrojmi [1]–[7] (ACSM 2009, Schoenfeld 2016 a 2017, Milanović 2015, Helgerud 2007, Gibala 2012, WHO 2020). Sám píše, že tieto práce netestovali formát 2 + 2, EMOM ani Speed Fit, a že dva dni oddychu nie sú overený predpis.

`docs/web/obsah-stranky.md` chce na webe vetu, že typy tréningu sa opierajú o desiatky štúdií silového tréningu, vytrvalosti, kondície a každodenného zdravia, a hneď dodáva: konkrétne citácie v podkladoch nie sú a stránka nenesie vymyslený zoznam štúdií ani percentá. Zoznam [1]–[7] je teda nový obsah návrhu. Do autorových dokumentov nepatrí, kým ho autor neprevezme.

## Mimo porovnania s dokumentmi

Commit `8a1a8b0` z 2026-12-01 („Add onboarding, standards, and protocol setup“) dal názvy a prevedenie cvikov Gold, Silver a Bronze do aplikácie (`lib/l10n/app_sk.arb`, `lib/features/standards/`). Znenie sedí so zoznamom v návrhu bota. V markdown dokumentoch tieto názvy stále nie sú a `docs/02-discipliny.md` ich ďalej uvádza ako chýbajúce. Predpisy časovača v kóde (napríklad silový predvolený plán alebo kardio 8 × 45 s / 15 s) v autorových dokumentoch nie sú a toto porovnanie ich neberie ako autorov tréningový plán.
