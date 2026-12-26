# Tréningový systém

Test nie je tréning, ktorý sa robí stále. Odporúčaná frekvencia testu je **raz za týždeň alebo dvakrát do mesiaca**. Appka má mať na test vlastný tracking.

Príprava na súťaž trvá **2 až 6 mesiacov**. Plán vzniká kombináciou dvoch vecí, ktoré sa v Gold, Silver aj Bronze menia: počtu cvikov a pomeru práce a oddychu. Okolo simulácie beží stále ten istý týždenný cyklus. Konkrétne mriežky na 2, 4 a 6 mesiacov sú v [07-priklady-planov.md](07-priklady-planov.md). Tieto poznámky sú podklad pre tréningové plány v aplikácii.

## Čo sa z tréningu ukladá

Z ukončeného tréningu sa berú výstupné hodnoty výkonu. Keď sa ten istý tréning zopakuje, tieto hodnoty idú do grafu progresu toho tréningu. Vodorovná os je čas. Každý cvik alebo veličina je jedna čiara.

Ten istý tréning je ten istý typ: sila, EMOM, Gold, Silver, Bronze, Speed Fit alebo kardio intervaly. Cvik, ktorý sa v ňom opakuje, má vlastnú čiaru.

- **Sila.** Odhad maxima (1RM) každého zdvihu. Každá séria sa prepočíta podľa tabuľky z kapitoly 2.2.1 A (3 opakovania 93 %, 4 sú 90 %, 5 je 87 %) a za tréning platí priemer sérií. Pri zhyboch a dipoch sa ráta aj telesná hmotnosť. Mŕtvy ťah a drep sú dve čiary, keď sa v sile vystriedajú. Objem, teda váha krát súčet opakovaní, je druhý graf v detaile zdvihu. Váha v librách sa pred porovnaním prepočíta na kilogramy. V detaile tréningu je graf objemu hneď pod grafom výkonu. Od druhého silového tréningu sa pod aktuálnu krivku položí predchádzajúci. Predchádzajúci je oranžový, aktuálny svetlozelený, obe čiary hladké, priehľadné a bez výplne. Legenda pomenuje predchádzajúci a tento tréning, až keď predchádzajúci existuje. Graf sa otvára na celú obrazovku a prst po ňom prechádza rovnako ako po grafe tepu. Kurzor a popisok sa ukážu až po dotyku.
- **EMOM.** Objem opakovaní každého cviku v čase: opakovania v jednej minúte krát počet minút toho cviku. Čiara nesie názov cviku. Keď starší záznam názov nemá, doplní sa z posledného uloženého plánu EMOM. Keď počet minút chýba, čiara berie zapísané opakovania. V detaile tréningu je graf objemu hneď pod grafom výkonu. Objem je jedna hladká čiara po cvikoch, bez bodov. Od druhého EMOM sa pod ňu položí objem predchádzajúceho tréningu. Predchádzajúci je oranžový, aktuálny svetlozelený, obe čiary priehľadné a bez výplne. Legenda pomenuje predchádzajúci a tento tréning, až keď predchádzajúci existuje. Graf sa otvára na celú obrazovku a prst po ňom prechádza rovnako ako po grafe tepu. Kurzor a popisok sa ukážu až po dotyku.
- **Gold, Silver a Bronze.** Opakovania za minútu práce, lebo príprava ide z 1:00 / 1:00 po 1:05 / 1:05 až po 2:00 / 2:00 a súčet by rástol sám. V detaile je aj súčet opakovaní a dĺžka tréningu. Po simulácii sa appka opýta na opakovania každého stanovišťa. Kým nie sú zapísané, čiara ukazuje dĺžku.
- **Výkon.** Samostatný graf pre EMOM, Gold, Silver, Bronze a silu. V histórii tréningu je graf v čase: krivka špičky a pod ňou krivka tepu po poklese, teda špička mínus pokles. Osi sú ako pri grafe tepu, vľavo bpm a dole čas. Odpočet pred štartom sa do času nerátá, značky sedia na celých minútach a pod hodinu sa hodiny nepíšu. Od druhého tréningu toho istého druhu sa pod aktuálny priebeh položí predchádzajúci. Každý cvik má jednu farbu, rovnakú na špičke aj na poklese, pri sile, EMOM, Gold, Silver aj Bronze. Predchádzajúci tréning je slabo sivý a leží pod farebnými krivkami aktuálneho. Medzi špičkou a tepom po poklese je priehľadná výplň vo farbe cviku, len pri aktuálnom tréningu. Legenda pomenuje cviky. Predchádzajúci a tento tréning sa pomenujú až keď predchádzajúci existuje. Predchádzajúci má sivú bodku, tento farebnú. Čiara je hladká, bez bodov, a medzi cvikmi sa nepretrháva. Farba sa mení na ďalšom cviku. Kým sa grafu nikto nedotkne, kurzor ani popisok nie sú. Prst po grafe prechádza rovnako ako po grafe tepu a ukáže čas, špičku a pokles jedného úseku. Graf sa otvára na celú obrazovku. Špička je najvyšší tep od začiatku úseku do začiatku ďalšieho. Pokles je rozdiel tej špičky a tepu 60 sekúnd po konci úseku. Pri EMOM je to tep tesne pred ďalšou minútou, lebo vtedy sa už znova pracuje. Keď je oddych kratší ako minúta, úsek pokles nemá. Nezáleží na tom, či opakovania trvali 10 alebo 30 sekúnd, lebo špička sa hľadá v celom okne a tep sa medzitým stíha vrátiť. V karte Progres je z toho priemerný pokles za tréning, jedna čiara pre každý typ tréningu.
- **Speed Fit.** Čas najlepšieho pokusu dňa. Porovnávajú sa len pokusy s rovnakým počtom opakovaní na stanovišti. Po zastavení času sa s hrudným pásom ešte minútu meria tep, do výsledného času sa nepočíta.
- **Kardio intervaly.** Pokles tepu za 60 sekúnd, keď je v tréningu záznam tepu.
- **Ľahké kardio** v zóne 2 sa do grafu progresu nedáva. Slúži regenerácii.

Časovač pri behu zapisuje každý úsek práce a oddychu, aj keď ho pauza rozdelí. Špička a pokles sa počítajú z týchto úsekov a zo vzoriek tepu. Tep po poklese je najbližšia vzorka do pätnástich sekúnd. Tréning uložený pred týmto zápisom úseky nemá, takže ostáva bez poklesu. Graf výkonu sa na ňom neobjaví.

Počas bežiaceho plánu je hore rada z kapitoly 9.7.1: pokračuj, nechaj rovnaké čísla, alebo po dvoch týždňoch poklesu uber krok. Výkon v pláne týždňa sa za pokles neráta. Únavu appka nepozná, preto sa na ňu v rade pýta.

Karta Progres má dva vzhľady: riadky s malou krivkou a malé grafy v dvoch stĺpcoch. Prepína ich ikona vpravo hore a voľba ostáva v telefóne. Klepnutie otvorí veľký graf.

Keď beží plán, sila a EMOM majú v grafe aj rozsah plánu. Pri sile je minimum plánovaná váha s 3 opakovaniami v každej sérii a výborný výsledok s 5. Vodorovná čiara je maximum zo vstupného testu. Pri EMOM je výborný výsledok plán daného týždňa a minimum plán spred dvoch týždňov. Zotavenie rozsah nemá, lebo program preň nedáva cieľ.

Graf špičky a poklesu každého úseku je aj na konci tréningu. Kam karta patrí a že ju otvorí len premium, je v [04-aplikacia.md](04-aplikacia.md). Úseky sa ukladajú s tréningom.

Kým nie je uložený žiadny tréning, ktorý do progresu patrí, karta povie, nech človek začne trénovať, a že údaje progresu sa začnú ukazovať po ukončení aspoň dvoch tréningov. Po jednom ukončenom tréningu sa graf aj tak nakreslí, s hodnotami toho tréningu. Ďalší bod na čiare pribudne, keď sa ten istý tréning zopakuje. Sila a EMOM bez zapísaných váh a opakovaní vo výkone čiaru nemajú.

V úvode plánu v appke má byť veta, že tento progres sa zapisuje a na karte Progres sú grafy. Plán grafy nekreslí. Vysvetľuje, že sa zapisujú, a ukáže, na čo sa človek pozerá.

## Cyklus

Na začiatku prípravy sa opakuje šesť dní:

| Deň | Tréning |
| --- | --- |
| 1 | Sila + 15 minút šprint intervalov |
| 2 | EMOM + 30 minút stredne ťažkých intervalov |
| 3 | Active movement + ľahké kardio 30–60 minút |
| 4 | Simulácia súťaže |
| 5 | Voľno |
| 6 | Voliteľné: active movement + ľahké kardio 30–60 minút, alebo masáž |

Posledný mesiac pred súťažou sa opakujú štyri dni. Simulácia príde častejšie. Voľno a voliteľný šiesty deň v tomto cykle nie sú.

| Deň | Tréning |
| --- | --- |
| 1 | Sila + 15 minút šprint intervalov |
| 2 | EMOM + 30 minút stredne ťažkých intervalov |
| 3 | Active movement + ľahké kardio 30–60 minút + masáž (stačí každý druhý cyklus) |
| 4 | Simulácia súťaže |

Váha v sile a krok simulácie sa menia **raz za týždeň**. Keď posledný mesiac prinesie tú istú jednotku dvakrát v jednom týždni, druhé opakovanie drží čísla toho týždňa.

Dvojmesačný plán ide prvý mesiac šesťdňovým cyklom a druhý štvordňovým. Štvormesačný drží šesť dní prvé tri mesiace. Šesťmesačný drží šesť dní prvých päť mesiacov.

## 1. Silový tréning

Tri cviky, 3–5 opakovaní, 3–5 sérií. Záťaž sedí s opakovaniami a je okolo **70–80 %** jednorazového maxima.

Autorov vlastný tréning:

| Cvik | Série | Opakovania |
| --- | --- | --- |
| Zhyby so záťažou | 5 | 4–5 |
| Dipy so záťažou | 5 | 3–5 |
| Mŕtvy ťah | 5 | 3–5 |

Namiesto mŕtveho ťahu môže ísť drep. Oba používajú krok 2,5 kg.

Autorov príklad, ako váha rastie: zhyb začína na 20 kg a po 2,5 kg týždenne končí na 40 kg. Dip začína na 50 kg a končí na 80 kg. Mŕtvy ťah začína na 140 kg a končí na 180 kg. Týždenné mriežky, ktoré z týchto štartov vzniknú, sú v [07-priklady-planov.md](07-priklady-planov.md). Krok je 1,25 až 2,5 kg. Po dosiahnutí cieľovej váhy sa váha drží a opakovania ostávajú v uvedenom rozsahu.

Appka má vedieť ten istý prepočet. Opýta sa na maximum v každom cviku, vezme 70 % a zaokrúhli na povolený kotúč:

- zhyby a dipy: deliteľ **1,25 kg**,
- mŕtvy ťah a drep: deliteľ **2,5 kg**.

Zaokrúhľuje sa na najbližší povolený kotúč. Keď surová hodnota padne presne medzi dva kotúče, berie sa nižší. Z tejto štartovacej váhy appka poskladá týždennú tabuľku s prírastkom 1,25 alebo 2,5 kg. Krok 1,25 kg je len pri zhyboch a dipoch. Mŕtvy ťah a drep idú po 2,5 kg.

## 2. EMOM

Druhý tréning v cykle. Väčšinou všetkých šesť cvikov danej úrovne. Posledná séria má vyšší počet opakovaní, prípadne ide na maximum.

Presný recept opakovaní autor ešte doplní. Do plánu ho zatiaľ nedávať ako hotové číslo. Do plánu patrí vysvetlenie objemu a grafu progresu z odseku vyššie.

Za EMOM idú 30-minútové intervaly z časti 4.

## 3. Simulácia súťaže

Rovnaká stavba ako Fitness Challenge Individual na zvolenej úrovni. Počas simulácie appka drží človeka v jednom tréningu: timer, aktuálny cvik, pauza a hneď zápis opakovaní. Zápis nie je samostatná obrazovka po tréningu.

Menia sa dve veci.

**Počet cvikov.** Na začiatku prípravy idú 3 cviky zo 6. Potom 4, potom 5, nakoniec 6. Zmysel je pridávať záťaž, nie začať plným testom.

**Práca a oddych.** Štart je 1:00 / 1:00. Ďalej sa obe čísla dvíhajú po 5 sekundách: 1:05 / 1:05, 1:10 / 1:10, až po 2:00 / 2:00. Práca a oddych ostávajú rovnako dlhé. Trvanie je `(2 × počet cvikov - 1) × dĺžka úseku`. Tri cviky po 1:00 trvajú 5:00. Šesť cvikov po 2:00 trvá 22:00.

Keď sa pridá cvik, hodiny sa ten týždeň nepredlžujú. Nový cvik a dlhší úsek neprídu naraz. Výnimka je dvojmesačný plán: ten zámerne skáče po 15 sekundách, lebo osem týždňov nestihne každý päťsekundový stupeň aj štyri počty cvikov.

### Nohy v príprave

Dva cviky v úrovni sú veľká záťaž nôh a veľká spotreba kyslíka. V príprave sa má trénovať pravidelne, a preto tieto dva cviky nie sú v simulácii spolu od začiatku. Na začiatku je v zostave len jeden z nich. Oba sú až v plnej šestici, teda v závere prípravy.

| Úroveň | Jeden z tejto dvojice na začiatku | Druhý príde až so šiestimi cvikmi |
| --- | --- | --- |
| Gold | Drep a príťah, alebo výpady v chôdzi | ten, ktorý na začiatku chýbal |
| Silver | Drepy s hex osou, alebo výpady | ten, ktorý na začiatku chýbal |
| Bronze | Drep s kettlebellom, alebo výpady vzad | ten, ktorý na začiatku chýbal |

Gold to má povedané priamo: druhý cvik je drep a príťah, a v príprave ho možno nahradiť výpadmi. Silver a Bronze používajú tú istú zásadu na svoje dve nožné stanovištia.

Zostava rastie v súťažnom poradí. Chýbajúci nožný cvik sa do neho vráti, až keď idú všetky stanovištia.

| Počet | Gold |
| --- | --- |
| 3 | Zhyby nadhmatom, jeden nožný cvik, dipy |
| 4 | k tomu špičky na hrazdu |
| 5 | k tomu angličák a tlak |
| 6 | doplní sa druhý nožný cvik, poradie je súťažné |

| Počet | Silver |
| --- | --- |
| 3 | Príťahy v ľahu, jeden nožný cvik, dipy na lavičke |
| 4 | k tomu sed-ľah so záťažou |
| 5 | k tomu trh kettlebellom |
| 6 | doplní sa druhý nožný cvik |

| Počet | Bronze |
| --- | --- |
| 3 | Zhyby podhmatom, jeden nožný cvik, kliky |
| 4 | k tomu sed-ľah |
| 5 | k tomu švih kettlebellom |
| 6 | doplní sa druhý nožný cvik |

Hodiny sú pre všetky tri úrovne tie isté. Líšia sa cviky.

## 4. Kardio, active movement a fyzioterapia

Intervaly sa robia na bicykli alebo na veslovaní. Sú tri rôzne práce. Prvé dve majú progres. Tretia nie.

### 15 minút hneď po sile

Maximálny šprint okolo 10 sekúnd, potom oddych do konca okna. Okno sa skracuje z 3:00 na 2:00. Cvičenec po sile nie je kondične vybitý a na tieto šprinty mu ešte ostáva sila. Progres tohto bloku je kratší oddych, nie dlhší šprint.

V 15 minútach sa počítajú len celé okná:

| Okno | Šprint | Oddych | Šprintov |
| --- | --- | --- | --- |
| 3:00 | 10 s na maximum | 2:50 | 5 |
| 2:45 | 10 s na maximum | 2:35 | 5 |
| 2:30 | 10 s na maximum | 2:20 | 6 |
| 2:15 | 10 s na maximum | 2:05 | 6 |
| 2:00 | 10 s na maximum | 1:50 | 7 |

### 30 minút po EMOM

Stredne ťažké intervaly. Každých 1:30 až 3:00 ide 15–30 sekúnd na **80–90 %** maxima. Nie je to šprint na doraz. Cvičenec už má za sebou EMOM.

Postup, ktorý sa v pláne strieda: najprv sa predĺži práca, potom sa skráti okno. Štart je 15 sekúnd na 80–90 % každé 3:00. O týždeň 20 sekúnd každé 3:00. Ďalší týždeň 20 sekúnd každé 2:45. Takto sa dôjde na 30 sekúnd práce a 1:30 oddychu.

| Krok | Práca 80–90 % | Každé | Oddych | Plných úsekov v 30 min |
| --- | --- | --- | --- | --- |
| 1 | 15 s | 3:00 | 2:45 | 10 |
| 2 | 20 s | 3:00 | 2:40 | 10 |
| 3 | 20 s | 2:45 | 2:25 | 10 |
| 4 | 25 s | 2:45 | 2:20 | 10 |
| 5 | 25 s | 2:30 | 2:05 | 12 |
| 6 | 30 s | 2:30 | 2:00 | 12 |
| 7 | 30 s | 2:15 | 1:45 | 13 |
| 8 | 30 s | 2:00 | 1:30 | 15 |

Pri 2:45 a 2:15 ostane na konci polminúty zvyšok. Ďalší úsek sa už nespúšťa.

### Active movement + LIGHT CARDIO

Ľahký blok na pohyb: rozcvička, mobilizácia, aktivácia a strečing, okolo 30 minút. Pred ním alebo po ňom ide 30–60 minút kardia v **2. srdcovej zóne**. V appke je kardio časť typ tréningu **LIGHT CARDIO**. Zobrazí sa vysvetlenie, že sa ide 30–60 minút v druhej zóne, a tlačidlo Štart. Štart pustí jednoduchý timer a pod ním graf tepu.

Pri tomto karde sa nehľadá žiadny progres. Slúži regenerácii. Zoznam konkrétnych mobilizačných cvikov autor ešte doplní.

## Dve rýchlosti prípravy

Plán v appke má ukázať oba póly a povedať rozdiel.

Dvojmesačná príprava je agresívnejšia a náročnejšia. Simulácia skáče po 15 sekundách a plných 6 × 2:00 je až v ôsmom týždni. Sila ide po 2,5 kg. Intervaly prejdú celý rebríček za osem týždňov.

Šesťmesačná príprava trvá dlhšie a je kvalitnejšia na postupné rozvinutie sily, vytrvalosti a objemu. Simulácia ide po 5 sekundách, nový cvik nepríde spolu s novým časom a plný formát má niekoľko týždňov na opakovanie. Sila ide po menšom kroku a po dosiahnutí cieľovej váhy sa drží.

Štyri mesiace sú stred. Simulácia stihne každý päťsekundový stupeň presne raz. Tabuľky všetkých troch sú v [07-priklady-planov.md](07-priklady-planov.md).

## Čo ešte nie je číslo

- Presný počet opakovaní v EMOM, vrátane poslednej série.
- Zoznam cvikov v active movement: rozcvička, mobilizácia, aktivácia, strečing.
