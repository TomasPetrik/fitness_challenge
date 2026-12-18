# Mapa rozporov riadiaceho systému PROFESIONÁL

**Dátum:** 2026-12-18  
**Fáza:** 2, s doplnením po schválení C-02 a C-04.  
**Stavy:** C-02 a C-04 sú `RESOLVED` (18. 12. 2026). Ostatné ostávajú `OPEN`. Súťažný model je 22 minút. Čísla nadpisov v `structure.md` sedia s HTML.

## CRITICAL

### C-01 Rozloženie kapitol 7 a 9 má v jednom súbore dve verzie

- **Súbory:** `docs/training-program/structure.md` (riadky 11–32 a 747–1116 proti 1551–1563), `RESTRUCTURE_MAP_18_TO_9.md`, `WORKFLOW.md` (krok o verzii 4.0), `STRUCTURE_ALIGNMENT.md`, `CONTENT_CHANGELOG.md` (zápis verzie 4.0), `CONTENT_ARCHITECTURE.md` (telo 4.2 je v poriadku, changelog 4.0 je história).
- **Ustanovenia:** Hlavička a tabuľka hovoria verzia 4.2: kapitola 7 je štruktúra tréningovej jednotky (`podporna-priprava`), kapitola 9 spája regeneráciu a progres. Záverečná tabuľka toho istého súboru hovorí verziu 4.0: podpora sa vložila do kapitoly 8, regenerácia je kapitola 7, progres je kapitola 9. `RESTRUCTURE_MAP` posiela pôvodnú kapitolu 4 (diagnostika) na „4 Vstupné testovanie“ a kapitolu 5 (fyziológia) na „5 Základy“, a regeneráciu na kapitolu 7. Aktuálne je testovanie kapitola 5, základy kapitola 4, regenerácia v kapitole 9. `WORKFLOW.md` pri builderi píše: „Podporná príprava je v kapitole 8“.
- **Prečo je to rozpor:** Agent, ktorý číta koniec štruktúry alebo mapu presunu, zaradí rozcvičenie a regeneráciu inam než agent, ktorý číta tabuľku kapitol a HTML.
- **Odporúčanie:** Ponechať tabuľku 4.2 a HTML. Záverečnú tabuľku označiť ako históriu 4.0 a doplniť krátku vetu, čo 4.2 zmenilo. Mapu 18→9 neprepisovať; doplniť, že cieľová verzia mapy je 4.0 a ďalší krok je 4.2. Vo `WORKFLOW.md` a `STRUCTURE_ALIGNMENT.md` prepísať vetu o kapitole 8.
- **Riziko:** Úprava mapy tak, akoby 4.0 nikdy neexistovala, zmaže stopu presunu. Preto sa mapa neprepisuje, len sa označí.
- **Stav:** OPEN

### C-02 Register zdrojov opisuje 24 minút, ktoré v pláne už nie sú

- **Súbory:** `SOURCE_INDEX.md` (Disciplína Gold), `plan-profesional-2.html`, `docs/02-discipliny.md`, `structure.md` účel kapitoly 2, `CONTENT_CHANGELOG.md`.
- **Ustanovenia:** Register: v texte plánu sú dve počítania, 24 minút (šesťkrát práca aj výmena) a 22 minút, a plán ich nezlučuje. 22 minút nie je touto evidenciou overené ako oficiálny čas IFBB. HTML reťazec „24 minút“ neobsahuje. `docs/02` a účel kapitoly 2 počítajú 22 minút ako 6 × 2 + 5 × 2. Changelog hovorí, že veta o 24 minútach sa z 2.5 odstránila.
- **Prečo je to rozpor:** Register popisuje starší stav textu. Metodický model 22 minút je v projekte potvrdený. To, či ho rovnakou vetou uvádza aktuálne PDF IFBB, register zámerne neuzatvára a PDF sa v audite znova nečítalo.
- **Odporúčanie:** V registri oddeliť (1) schválený model projektu 22 minút, stav PRACTICAL METHODOLOGY, (2) čo presne hovorí citované znenie IFBB, stav podľa prečítaného dokumentu, (3) odstrániť tvrdenie, že plán dnes drží obe počítania. Model 22 minút nemeniť. Ak PDF hovorí inak, zapísať rozdiel a nechať rozhodnutie používateľovi.
- **Riziko:** Automatické „zlúčenie s IFBB“ by zmenilo schválený model. Preto sa PDF nepoužilo ako tichá zmena.
- **Stav:** RESOLVED (18. 12. 2026). Používateľ rozhodol, že v programe je všade 22 minút. Register už druhé počítanie neuvádza.

## HIGH

### C-03 Builder a pravidlo stále počítajú s 11 kapitolami

- **Súbory:** `docs/training-program/TRAINING_PLAN_BUILDER.md` (kapitoly 1–11), `.cursor/rules/training-plan-builder.mdc` („kap. 11 = metodika grafov“), `structure.md` (súvisiace polia s „11“, účel kapitoly 9: grafy objemu, tepu a `pulseDrop`).
- **Ustanovenia:** Builder mapuje na 11 kapitol. Pravidlo posiela metodiku grafov do kapitoly 11. Štruktúra 4.2 má 9 kapitol. Kapitola 9 má v účele grafy. Deväť polí „Súvisiace“ odkazuje na 11.
- **Prečo je to rozpor:** Pri zápise plánu builder hľadá kapitolu, ktorá nie je v oficiálnej tabuľke.
- **Odporúčanie:** V builderi a v pravidle povedať 9 kapitol a prílohy A–F. Grafy nechať v kapitole 9. Odkazy „11“ v metadátach zmeniť na 9 tam, kde ide o progres a grafy. `id` nemeniť.
- **Riziko:** Zámena s inou starou kapitolou 11 (v mape 3.0 bola 11 progres). Kontrola podľa `id`, nie podľa čísla v zálohe.
- **Stav:** OPEN

### C-04 Číslovanie a úroveň nadpisov v štruktúre

- **Súbory:** `structure.md` kapitola 7, blok 8.9, blok 9.11, príloha D; `WORKFLOW.md` tabuľka hierarchie HTML.
- **Ustanovenia:** Kapitola 7 je `#####` / `######`, workflow chce `###` / `####`. V 8.9 ide `8.9.2.1` pred `8.9.2` a `8.9.2.2` za `8.9.3`. V 9.11 ide `9.11.4` pred `9.11.2`. Dve položky sa volajú `D.1`.
- **Prečo je to rozpor:** Číslo v nadpise nie je spoľahlivá adresa. `id` sú stabilné a v HTML sú.
- **Odporúčanie:** Po súhlase zrovnať úroveň mriežky a poradie čísel. `id` a HTML kotvy nechať. Prázdne historické kotvy nemazať.
- **Riziko:** Zmena viditeľného čísla v HTML, ak sa čísla prepisujú aj v pláne. Najprv len `structure.md`, HTML až v samostatnom kroku so zoznamom dotknutých nadpisov.
- **Stav:** RESOLVED (18. 12. 2026). Kapitola 7 je 7.1–7.7. Poradie 8.9 a 9.11 je číselné. Druhé D.1 je D.7. V HTML pribudli predpony 5.2.1 a 5.2.2. `id` ostali.

### C-05 Účely podkapitol ukazujú na inú kapitolu, než je nadpis

- **Súbory:** `structure.md`.
- **Ustanovenia:** Desať nadpisov v kapitole 8 má účel „v rámci kapitoly 9“ (8.1.1, 8.6.2, 8.9.3, 8.9.2.2, 8.9.4, 8.9.5, 8.9.5.1, 8.9.5.2, 8.9.6, 8.9.7). Prílohy C, E a F majú v účele písmeno inej prílohy. `CONTENT_ARCHITECTURE.md` pravidlo 8 radí priebežný test do 2.4. 2.4 je súťažný systém a časy. Nadpis 2.5 a jeho účel pomenúvajú inú tému (pravidlá a formát vs. tréningový a súťažný režim).
- **Prečo je to rozpor:** Mapping má čítať účel. Pri týchto blokoch účel klame.
- **Odporúčanie:** Opraviť číslo kapitoly v účele tak, aby sedelo s nadpisom. Pravidlo 8 v architektúre opraviť na skutočné miesto priebežného testu (kapitola 9, ak tam text je). Pri 2.5 nechať rozhodnutie, ktorý názov platí, a druhý dať do hranice, nie do účelu.
- **Riziko:** Šablóna „Rozvinúť túto časť“ sa pri tejto oprave nemá nahrádzať novou metodikou.
- **Stav:** OPEN

### C-06 Výživa: príloha D vs. krátke vety v kapitole 9

- **Súbory:** `structure.md` príloha D (`priloha-vyziva`: „Krátke praktické vety ostanú v kapitole 9“), `CONTENT_ARCHITECTURE.md` pravidlo 10 (výživa ide do prílohy D, v hlavnom dokumente len zmienka).
- **Ustanovenia:** Jedno pravidlo necháva krátke výživové vety v kapitole 9 (regenerácia a progres). Druhé ich posiela do prílohy D.
- **Prečo je to rozpor:** Tá istá veta o jedle má dve povolené miesta.
- **Odporúčanie:** Hlavný výklad výživy je príloha D. V kapitole 9 smie zostať len veta, ktorá patrí k regenerácii (spánok, únava) a odkáže na prílohu. Bez presunu textu, kým sa nepozrie konkrétny odsek v HTML.
- **Riziko:** Presun výživy z regenerácie bez kontroly HTML by odstránil praktickú vetu.
- **Stav:** OPEN

## MEDIUM

### C-07 Register zdrojov nemá stavy dôkazu a metodické rozhodnutia nemajú register

- **Súbory:** `SOURCE_INDEX.md`. `METHODOLOGY_DECISIONS.md` chýba.
- **Ustanovenia:** Formát je tvrdenie, zdroj, poznámka. Nie je ID tvrdenia, typ zdroja, populácia, typ výskumu, obmedzenie, relevancia, stav overenia. Poznámka k 1RM hovorí, že delenie maximálneho počtu tromi alebo štyrmi je pravidlo programu, nie citácia. Päťminútový overovací EMOM je v účele 5.2.2. Kategórie A–F zo zadania (výskum, organizácia, pravidlá, prenos, vlastná metodika, osobná skúsenosť) nie sú v systéme.
- **Prečo je to rozpor:** Agent nevie, ktorú vetu smie označiť ako vedecky podloženú.
- **Odporúčanie:** Rozšíriť `SOURCE_INDEX.md`. Samostatný `EVIDENCE_REGISTER.md` nezakladať. Založiť `METHODOLOGY_DECISIONS.md` a preniesť tam rozhodnutia, ktoré poznámky už tak volajú. Existujúce položky neprepisovať na VERIFIED, ak poznámka hovorí, že sa celý text nečítal.
- **Riziko:** Doplnenie stavov „od oka“ by vytvorilo falošnú istotu. Položky s poznámkou „nečítalo sa celé“ ostanú PARTIALLY VERIFIED alebo UNVERIFIED.
- **Stav:** OPEN

### C-08 Terminológia nemá autoritatívny slovník

- **Súbory:** `TERMINOLOGY.md`, `STYLE_GUIDE.md`, príloha E (`priloha-slovnik`, stav NEEDS_CONTENT), `MODULE_REGISTRY.md` (STYLE DISABLED).
- **Ustanovenia:** `TERMINOLOGY.md` je tabuľka odkazov (Gold, Speed Fit, EMOM). Príloha E je prázdne miesto v pláne pre čitateľa. STYLE sa nesmie spúšťať. Pojmy zo zadania (východisková pracovná dávka, overená pracovná dávka, výkon po záťaži, pilier vs. modul) nemajú jednu definíciu.
- **Prečo je to rozpor:** Tri miesta, žiadne nie je slovník pre agenta. Vypnutý STYLE nesmie byť dôvod hromadného prepisu plánu.
- **Odporúčanie:** `TERMINOLOGY.md` doplniť o pojmy pre agenta, vrátane vety, že pilier nie je modul. Prílohu E plniť až pri písaní textu pre čitateľa. STYLE nechať DISABLED.
- **Riziko:** Skopírovanie celého slovníka do prílohy E aj do `TERMINOLOGY.md`. Do prílohy ide text pre športovca, do `TERMINOLOGY.md` ide pravidlo pre agenta.
- **Stav:** OPEN

### C-09 Legacy súbor si v tele drží starú hierarchiu

- **Súbory:** `CONTENT_ARCHITECTURE_PLAN_PROFESIONAL_V2_LEGACY.md`.
- **Ustanovenia:** Úvod hovorí archív. Tabuľka nižšie: priorita 1 je `plan-profesional-2.structure.md`, priorita 2 je tento súbor, a pri rozpore platí vyšší riadok. Archívy kapitol 1–13 a 13–16 odkazujú na verziu 4.0.
- **Prečo je to rozpor:** Kto číta za banner, dostane iný zdroj pravdy.
- **Odporúčanie:** Pod banner dať jednu vetu: tabuľka hierarchie v tomto súbore je historická, nepoužívať. Číslo verzie v banneroch zmeniť na 4.2. Súbory nemazať.
- **Riziko:** Nízke, ak sa text za bannerom nemaže.
- **Stav:** OPEN

### C-10 Šablónové metadáta

- **Súbory:** `structure.md`.
- **Ustanovenia:** 128 účelov je „Rozvinúť túto časť v rámci kapitoly…“. 121 očakávaných obsahov je „obsah, ktorý ostal pri tomto id“.
- **Prečo je to rozpor:** Architektúra káže zaraďovať podľa účelu a hraníc. Pri týchto blokoch je účel len zopakovaný nadpis a hranice sú často skopírované z rodiča.
- **Odporúčanie:** V prvej konsolidácii opraviť len klamlivé čísla (C-05). Šablóny neprepisovať hromadne. Kvalitné účely dopĺňať pri najbližšej úprave danej podkapitoly.
- **Riziko:** Hromadný prepis účelov by vymyslel metodiku, ktorá v texte nie je.
- **Stav:** OPEN

### C-11 Validátor nevidí rozpory C-01 až C-05

- **Súbory:** `tools/ai-control/validate.sh`, `structure_guard_test.sh`.
- **Ustanovenia:** Skript overí súbory, 9 riadkov tabuľky, zákaz riadku „| 10 |“, 150 `id` v HTML, stavy modulov a slová „KAPITOLA 1“ až „KAPITOLA 9“ v architektúre. Neskúša vetu „podporná príprava je v kapitole 8“, odkaz na kapitolu 11 ani úroveň nadpisov.
- **Prečo je to rozpor:** PASS dnes neznamená zhodu riadiacich viet.
- **Odporúčanie:** Po oprave textov pridať úzke kontroly: `WORKFLOW.md` nesmie obsahovať „Podporná príprava je v kapitole 8“; `TRAINING_PLAN_BUILDER.md` nesmie obsahovať „1–11“; v `structure.md` pole Súvisiace nesmie odkazovať na kapitolu 11. Nerozširovať skript o voľné hľadanie slov v celom HTML.
- **Riziko:** Príliš široký grep zlomí zálohy a changelog, ak sa spustí na celý repozitár. Kontrola len na aktívnych súboroch.
- **Stav:** OPEN

### C-12 Piliere a moduly nie sú v pravidle oddelené vetou

- **Súbory:** `CONTENT_ARCHITECTURE.md`, kapitola 6 v `structure.md`.
- **Ustanovenia:** Štruktúra má 6.5 prepojenie a 6.6 moduly. Architektúra radí EMOM do 6.2 a 6.6, Cardio do 6.4 a 6.6. Veta, že modul nie je pilier a že sa nesmie robiť automatické priradenie 1:1, v pravidlách nie je.
- **Prečo je to rozpor:** Ďalší agent môže zo 6.6.2 spraviť jediný význam silovej vytrvalosti.
- **Odporúčanie:** Jedna veta do `TERMINOLOGY.md` a do pravidiel zaraďovania kapitoly 6. Existujúce priradenie EMOM a Cardio nemeniť, lebo ho architektúra už uvádza ako dve miesta, nie ako identitu.
- **Riziko:** Nízke.
- **Stav:** OPEN

## LOW

### C-13 `AGENTS.md` a umiestnenie Go testov

- **Súbory:** `AGENTS.md` časť Overiteľnosť, `tools/ai-control/run_tests.sh`.
- **Ustanovenia:** `AGENTS.md` hovorí `go test` v `tools/ai-control/`. V tom priečinku Go súbory nie sú. Testy sú v `apps/backend/internal/catalog/` a `run_tests.sh` ich volá.
- **Odporúčanie:** Opraviť vetu v `AGENTS.md`.
- **Riziko:** Žiadne.
- **Stav:** OPEN

### C-14 Drobné zastarané odkazy

- **Súbory:** `USAGE.md` (sekcia `piliere`), `STYLE_GUIDE.md` (neexistujúca sekcia odvodeného indexu), bannery archívov (verzia 4.0).
- **Odporúčanie:** Opraviť odkazy. Súbory nechať.
- **Riziko:** Žiadne.
- **Stav:** OPEN

### C-15 `WORKFLOW_RULES.md` je len odkaz

- **Súbory:** `WORKFLOW_RULES.md`, `WORKFLOW.md`.
- **Ustanovenia:** Prvý súbor neobsahuje pravidlo navyše. `AGENTS.md` a validátor ho vyžadujú.
- **Odporúčanie:** Ponechať ako vstupný odkaz, aby sa nerozbila inicializácia. Nové pravidlá písať do `WORKFLOW.md`.
- **Riziko:** Zmazanie by zhodilo `validate.sh`.
- **Stav:** OPEN

### C-16 `alwaysApply` na AI Control

- **Súbory:** `.cursor/rules/ai-control-system.mdc`.
- **Ustanovenia:** Pravidlo sa načíta pri každej úlohe. Text hovorí, že pri čistom Go, Flutter a API tieto kroky kódu nebránia, a bootstrap obsahu sa robí pred zmenou plánu.
- **Odporúčanie:** Nechať `alwaysApply`. Nerozširovať ho o športovú metodiku. Metodika patrí do dokumentu koncepcie a do skills, ktoré sa nespúšťajú pri každom commite API.
- **Riziko:** Ak by sa metodika vložila do tohto always-on pravidla, miešala by sa s deployom a dizajnom.
- **Stav:** OPEN

## Otvorené odborné body, ktoré audit neuzatvára

Nie sú to chyby číslovania. Nesmú sa „opraviť“ tichou úpravou textu.

| ID | Bod | Kde je dnes | Čo audit neurobil |
| --- | --- | --- | --- |
| O-01 | Znenie času v PDF IFBB voči modelu 22 minút | `SOURCE_INDEX.md`, `docs/02-discipliny.md` | PDF sa nečítalo |
| O-02 | Toes to Bar: zdroj opisuje vis a vetu, že chodidlá ostávajú na zemi | `SOURCE_INDEX.md` | Spor sa nerozhoduje |
| O-03 | Stupne dôrazu v porovnaní športov sú odborné porovnanie autora, nie klasifikácia federácií | `SOURCE_INDEX.md`, príloha F | Ponechať toto označenie |
| O-04 | Percentá 3–5RM a 80 % 1RM pri zhyboch a dipoch sú postup programu nad rámec citovaných štúdií | `SOURCE_INDEX.md` | Preniesť do metodických rozhodnutí, nestáva sa z toho citácia |
| O-05 | Položky ACSM / PubMed s poznámkou, že sa celé znenie nečítalo | `SOURCE_INDEX.md` | Neoznačovať VERIFIED |

## Súhrn

| Závažnosť | Počet | ID |
| --- | --- | --- |
| CRITICAL | 2 | C-01, C-02 |
| HIGH | 4 | C-03, C-04, C-05, C-06 |
| MEDIUM | 6 | C-07 až C-12 |
| LOW | 4 | C-13 až C-16 |
