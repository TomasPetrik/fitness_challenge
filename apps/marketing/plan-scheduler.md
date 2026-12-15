# ZADANIE PRE CURSOR – ROZVRH TRÉNINGOV A KALENDÁR

## 1. CIEĽ

Navrhnúť a pripraviť systém plánovania tréningov v rámci personalizovaného tréningového programu.

Systém musí umožniť klientovi vybrať si vlastné tréningové dni a podľa jeho výberu automaticky vytvoriť časový rozvrh celého tréningového programu.

Program môže trvať približne 2 až 6 mesiacov.

Dôležité:
- Konkrétny výber tréningov, ich obsah, poradie a tréningové zaťaženie budú definované samostatne v tréningovom programe.
- V tomto zadaní rieš výhradne kalendár, plánovanie dní, presúvanie tréningov, regeneráciu a evidenciu absolvovania.
- Nevymýšľaj ani neurčuj, ktoré tréningové moduly má klient absolvovať.
- Zachovaj existujúcu architektúru aplikácie a jej súčasné tréningové moduly.

## 2. VÝBER TRÉNINGOVÝCH DNÍ KLIENTOM

Pri prvotnom nastavení programu umožni klientovi:
- vybrať si dni v týždni, počas ktorých môže alebo chce trénovať,
- nastaviť požadovanú frekvenciu tréningov za týždeň,
- zmeniť vybrané dni aj počas aktívneho programu,
- nastaviť preferované dni regenerácie,
- potvrdiť svoj výber pred vytvorením rozvrhu.

Klient si vyberá dostupné dni. Konkrétny obsah tréningov neurčuje.

## 3. AUTOMATICKÉ VYTVORENIE ROZVRHU

Na základe výberu klienta vytvor automatický rozvrh celého programu.

Požiadavky:
- Rozvrh musí rešpektovať klientom vybrané tréningové dni.
- Zachovať poradie a časovú nadväznosť tréningov definovaných v tréningovom programe.
- Zohľadniť plánované dni regenerácie.
- Dodržiavať definované minimálne intervaly medzi tréningami, ak sú určené v programe.
- Rozložiť tréningy rovnomerne podľa pravidiel programu.
- Zohľadniť celkovú dĺžku programu.
- Umožniť plánovanie tréningov, voľných dní, regenerácie a testovacích termínov.
- Rozvrh musí byť možné vytvoriť na celé obdobie programu.

Ak klient vyberie nevhodnú kombináciu dní, systém ho upozorní a navrhne vhodnejšie rozloženie. Nesmie bez upozornenia porušiť pravidlá tréningového programu.

## 4. KALENDÁR V APLIKÁCII

Vytvor prehľadný kalendár, v ktorom klient uvidí:
- naplánované tréningové dni,
- označenie konkrétnej naplánovanej tréningovej jednotky podľa údajov z programu,
- dni regenerácie a voľna,
- absolvované tréningy,
- neabsolvované tréningy,
- presunuté tréningy,
- plánované testovacie termíny.

Požiadavky na zobrazenie:
- týždenný prehľad ako hlavné zobrazenie,
- možnosť prechádzať medzi jednotlivými týždňami,
- možnosť zobraziť celý mesiac,
- jasné farebné alebo vizuálne rozlíšenie jednotlivých stavov,
- možnosť otvoriť detail konkrétneho naplánovaného dňa,
- optimalizácia pre mobilné zariadenia.

Kalendár musí byť prehľadný a jednoduchý na používanie.

## 5. PRESÚVANIE A ZMENA TRÉNINGOVÝCH DNÍ

Klient musí mať možnosť:
- presunúť naplánovaný tréning na iný vhodný deň,
- zmeniť dátum tréningu,
- upraviť svoj týždenný rozvrh,
- označiť tréning ako neabsolvovaný,
- zobraziť upozornenie pri konflikte s inými tréningami alebo regeneráciou.

Pri presunutí tréningu:
- zachovať identitu pôvodnej tréningovej jednotky,
- zachovať jej väzbu na konkrétny program a fázu,
- neprepísať pôvodný plán bez zaznamenania zmeny,
- skontrolovať časové a tréningové nadväznosti,
- zabrániť vytváraniu duplicitných tréningových jednotiek.

Ak presunutie naruší ďalšiu časť rozvrhu, systém upozorní klienta a navrhne úpravu dotknutých termínov.

## 6. FLEXIBILITA A REGENERÁCIA

Rozvrh nesmie byť rigidný.

Systém musí:
- umožniť klientovi meniť tréningové dni,
- zachovať potrebnú regeneráciu,
- rešpektovať pravidlá definované v tréningovom programe,
- upozorniť na príliš veľa tréningov v krátkom časovom období,
- upozorniť na nedostatočné regeneračné intervaly,
- zabrániť automatickému presúvaniu tréningov spôsobom, ktorý naruší tréningovú logiku.

Klient má možnosť rozhodovať o svojom časovom rozvrhu, ale aplikácia musí kontrolovať jeho vhodnosť.

## 7. EVIDENCIA A STAVY TRÉNINGOV

Každá naplánovaná jednotka musí mať samostatný stav.

Navrhované stavy:
- Naplánované
- Čaká na absolvovanie
- Absolvované
- Vynechané
- Presunuté
- Zrušené

Po absolvovaní tréningu sa musí stav aktualizovať podľa výsledku existujúceho tréningového modulu.

Kalendár musí vedieť rozlišovať medzi pôvodným plánovaným termínom a skutočným dátumom absolvovania.

## 8. ZMENY ROZVRHU POČAS PROGRAMU

Ak klient zmení svoje preferované tréningové dni:
- systém umožní prepočítať budúci rozvrh,
- už absolvované tréningy zostanú nezmenené,
- historické záznamy zostanú zachované,
- existujúce naplánované tréningy sa upravia iba podľa pravidiel programu,
- klient pred potvrdením uvidí navrhované zmeny.

Zmena rozvrhu nesmie automaticky meniť obsah, referenčné hodnoty ani plánované parametre tréningov.

## 9. PREPOJENIE S EXISTUJÚCIMI TRÉNINGOVÝMI MODULMI

Kalendár musí byť prepojený s existujúcimi tréningovými modulmi aplikácie.

Po otvorení naplánovanej jednotky musí byť možné:
- zobraziť jej detail,
- otvoriť príslušný existujúci tréningový modul,
- preniesť používateľa na konkrétnu naplánovanú tréningovú jednotku,
- po dokončení tréningu zaznamenať jeho výsledok a aktualizovať stav v kalendári.

Nevytváraj duplicitné tréningové moduly ani samostatný systém vykonávania tréningov.

## 10. DÁTOVÁ A ARCHITEKTONICKÁ ŠTRUKTÚRA

Najskôr preskúmaj existujúce dátové modely a databázovú štruktúru.

Navrhni riešenie, ktoré umožní evidovať:
- používateľom vybrané tréningové dni,
- požadovanú frekvenciu tréningov,
- začiatok a koniec programu,
- jednotlivé naplánované tréningové jednotky,
- plánovaný dátum a skutočný dátum absolvovania,
- stav každej jednotky,
- históriu presúvania a zmien,
- väzbu na konkrétny tréningový program a existujúci tréningový modul.

Nevytváraj duplicitné entity, ak už aplikácia obsahuje vhodné dátové modely.

Zachovaj kompatibilitu s existujúcou databázou a aplikáciou.

## 11. DÔLEŽITÉ PRAVIDLÁ

- Klient si vyberá tréningové dni.
- Aplikácia podľa výberu vytvára rozvrh.
- Konkrétny obsah a poradie tréningov určuje tréningový program.
- Kalendár zobrazuje plán aj skutočné absolvovanie.
- Klient môže meniť budúce termíny.
- Systém kontroluje regeneráciu a časové nadväznosti.
- História absolvovaných tréningov sa nesmie prepísať.
- Zmena rozvrhu nesmie meniť tréningové parametre.
- Všetky zmeny musia byť spätne dohľadateľné.

## 12. POSTUP REALIZÁCIE

V prvej fáze:
1. Analyzuj existujúcu Flutter architektúru.
2. Preskúmaj súčasný kalendár, navigáciu, tréningové moduly a databázu.
3. Identifikuj existujúce dátové modely a možnosti ich opätovného využitia.
4. Navrhni architektúru plánovania a kalendára.
5. Navrhni používateľské rozhranie a jednotlivé obrazovky.
6. Popíš logiku vytvárania a úpravy rozvrhu.
7. Identifikuj potrebné zmeny databázy a prepojení.

V tejto fáze zatiaľ nevykonávaj rozsiahle zmeny existujúceho kódu.

Najskôr predlož návrh riešenia, dátových modelov, používateľského rozhrania a logiky fungovania. Implementáciu začni až po schválení návrhu.

**Výsledkom má byť flexibilný kalendár personalizovaného tréningového programu, v ktorom si klient vyberá svoje tréningové dni a aplikácia mu na základe definovaného tréningového programu automaticky pripraví, kontroluje a eviduje celý rozvrh.**