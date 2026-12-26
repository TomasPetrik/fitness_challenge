# Evidencia zmien obsahu (AI Control System)

Git diff je doplnková kontrola. **Zelené `ai-change` v HTML** je primárna vizuálna evidencia v dokumente.

Formát záznamu:

```markdown
## YYYY-MM-DD HH:MM — `section_id` — typ

- **Miesto:** …
- **Popis:** …
- **Príkaz:** …
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE WARNING, CHANGE PASS
- **ai-change:** áno / čiastočne / nie (dôvod)
```

---

## Záznamy

## 2026-12-26 10:46 — `progres-vyhodnotenie-01`, `progres-vyhodnotenie-02` a odkazy — edit, add

- **Miesto:** 9.3, 9.6, 9.7, 9.7.1, 9.11.2 a A.5; slovenská aj ruská verzia
- **Typ:** edit, add
- **Popis:** 9.6 opisuje grafy tak, ako ich ukazuje aplikácia: sila podľa odhadu maxima, simulácia v opakovaniach za minútu, SpeedFIT pri rovnakom počte opakovaní, plán týždňa v grafe a pokles tepu 60 sekúnd po úseku. Pravidlo v 9.7.1 hovorí o výkone namiesto objemu a vysvetľuje, že radu ukáže aplikácia a únavu posudzuje cvičenec. Tri rozhodnutia ostali rovnaké.
- **Príkaz:** upraviť 9.6 podľa nových grafov a ukazovať v aplikácii týždennú radu z 9.7.1
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (9.6 a vety, ktoré na ňu odkazujú), PLANNING PASS, STRUCTURE PASS (nadpisy a `id` bez zmeny), CONTEXT PASS, SOURCE PASS (percentá sú z tabuľky v 2.2.1, žiadny nový zdroj), CHANGE PASS
- **ai-change:** áno, na novom a prepísanom texte. Predchádzajúca zeleň je zložená.

## 2026-12-25 — celý program — edit

- **Miesto:** názov programu, úvod, 1.4, 2.2.1, 2.3, kapitola 3, 4.2, 7.1.4, 7.3.6, 7.4.5, 7.6, kapitola 9, 9.11.5, príloha E; slovenská aj ruská verzia
- **Typ:** edit
- **Popis:** Peak Builder sa volá Plán na mieru (Персональный план). Názov „Plán pre profesionálov“ je „Program PROFESIONÁL“. Slovo program znamená text, plán znamená rozpis. Vety „pravidlá sú v pláne“ odkazujú na kapitolu 3. Odborný obsah sa nemení.
- **Príkaz:** premenovať Peak Builder a zjednotiť slová program a plán všade
- **Moduly:** MASTER PASS, CONTENT MAPPING MULTIPLE, PLANNING PASS, STRUCTURE PASS (kapitoly a `id` bez zmeny), CONTEXT PASS, SOURCE PASS (bez nových odborných tvrdení), CHANGE PASS
- **ai-change:** áno, na prepísaných častiach viet okrem názvu a navigácie. Predchádzajúca zeleň je zložená.

## 2026-12-25 — `personalizovany-plan`, `uvod-filozofia` a odkazy — remove, relocate, edit

- **Miesto:** kapitola 3 (nový názov „Ako sa skladá tréningový plán“, 3.1–3.8), úvod, 1.4, 2.2.1, 2.3, 4.2, 7.1.4, 7.3.6, 7.4.5, 7.6, 9.11.5; slovenská aj ruská verzia
- **Typ:** remove, relocate, edit
- **Popis:** Kalkulačka (3.1 a 3.1.1–3.1.5) odišla z programu do appky ako Peak Builder. Podkapitoly 3.2–3.9 sú 3.1–3.8 a odkazy v texte sedia s novými číslami. Vysvetlenia tréningov z 3.1.1–3.1.5 sú v 3.5. Vzorce ostali v `tools/program-calculator/calculator.html`.
- **Príkaz:** program má byť teória na čítanie bez kalkulačky, kapitoly preusporiadať s minimálnou zmenou
- **Moduly:** MASTER PASS, CONTENT MAPPING RELOCATE, PLANNING PASS (štruktúru vybral používateľ), STRUCTURE PASS, CONTEXT WARNING (ruská verzia má naďalej staršie rozloženie týždňa a dní pred súťažou), SOURCE PASS (bez nových odborných tvrdení), CHANGE PASS
- **ai-change:** áno, na novom texte. Presunutý text je bez označenia, predchádzajúca zeleň je zložená.

## 2026-12-25 — `sutazny-rezim-03`, `periodizacia-07` — edit, add

- **Miesto:** 3.9.3 Úprava tréningu pred súťažou; 3.5, veta o posledných dňoch pred súťažou
- **Typ:** edit, add
- **Popis:** Namiesto posledných 7–10 dní majú pevné poradie posledné štyri dni: ľahké kardio, polovičná sila a šprinty, celý test 22 minút na 90 %, mobilita a 30 minút ľahkého kardia v druhej zóne. EMOM v 5-minútových blokoch, voľno deň pred súťažou a simulácia 7–10 dní vopred odpadli. Pribudli dva zdroje.
- **Príkaz:** prerobiť dni pred súťažou podľa vlastnej praxe a overiť to odbornými článkami
- **Moduly:** MASTER PASS, CONTENT MAPPING MULTIPLE, STRUCTURE PASS, CONTEXT WARNING (ruská verzia má pôvodný text), SOURCE WARNING (doznievanie únavy a zníženie objemu majú zdroj, presné poradie dní je prax autora), CHANGE PASS
- **ai-change:** áno, na novom texte. Predchádzajúca zeleň je zložená.

## 2026-12-24 15:58 — `periodizacia-09`, `vstupna-diagnostika-12` — add, edit

- **Miesto:** 3.1 polia silovej vytrvalosti a výpočet EMOM; 2.2.2 B, riadok angličákov
- **Typ:** add, edit
- **Popis:** Pri každom zo šiestich cvikov EMOM pribudol nepovinný overený počet, ktorý štart len znižuje. Angličáky majú najviac 5 za minútu, aj v tabuľke 2.2.2 B. Drep s príťahom rastie od štartu o polovicu počtu týždňov, nie do pevných 15.
- **Príkaz:** pridať nepovinné pole overeného počtu; rast počítať od štartu, angličáky max. 5
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (ruská verzia má pôvodné polia a výpočet), SOURCE PASS (metodika programu bez nového odborného tvrdenia), CHANGE PASS
- **ai-change:** áno, na nových textoch. Predchádzajúca zeleň je zložená.

## 2026-12-24 15:45 — `periodizacia-09` — edit

- **Miesto:** 3.1 Zostav si tréningový plán, polia silovej vytrvalosti a výpočet štartu EMOM
- **Typ:** edit
- **Popis:** Šesť polí EMOM už nepýta štart za minútu, ale výsledok testu z 2.2.2 B. Štart sa vypočíta podľa tabuľky v 2.2.2 B (÷ 3 alebo ÷ 4, nadol, najmenej 1) a ukáže sa pod poľom. Príklady v poliach sú z tabuľky v 2.2.2 B. Cieľ angličákov a výpadov neklesne pod štart.
- **Príkaz:** všetky výpočty EMOM majú vychádzať z výsledku testu a sedieť s tabuľkou 2.2.2 B
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (ruská verzia má pôvodné polia), SOURCE PASS (bez nového odborného tvrdenia), CHANGE PASS
- **ai-change:** áno, na popisoch polí a novom texte v úvode 3.1. Predchádzajúca zeleň je zložená.

## 2026-12-24 12:45 — `periodizacia-07`, `periodizacia-08` — remove, edit

- **Miesto:** 3.5 posledný mesiac, 3.8 vynechaný deň; nadväzne 3.2, 3.3, 3.4, 3.6, 9.5, 9.6
- **Typ:** remove, edit
- **Popis:** Z posledného mesiaca je vyradený Variant 2 (opakovanie dní 1 až 3). Ostáva jeden týždeň s dvomi simuláciami. Vyradený text je v `docs/training-program/plan-profesional-zalohovane-varianty.md`. V 3.8 pribudlo, ako sa v poslednom mesiaci presúva vynechaný tréning. Pri únave sa druhá simulácia nahradí ľahkým kardiom.
- **Príkaz:** skryť alebo zálohovať Variant 2, pre Variant 1 použiť navrhnutú logiku vynechaného tréningu
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (MD-08 a `docs/app/program-kalkulator.md` ešte uvádzajú dva varianty), SOURCE PASS (bez nového odborného tvrdenia), CHANGE PASS
- **ai-change:** áno, na nových a prepísaných vetách. Predchádzajúca zeleň je zložená.

## 2026-12-24 12:33 — `priloha-cviky-01`, `periodizacia-07` — edit

- **Miesto:** C.1 katalóg, 3.5 rozpis doplnkových cvikov silovej fázy; nadväzne 8 (príklad jednostranných cvikov)
- **Typ:** edit
- **Popis:** Doplnkové cviky sú kompletne vymenené. Von išli farmárska chôdza, Pallof press, dead bug a ostatné cviky pôvodného katalógu. Nové sú cviky zo Silver a Bronze podľa názvov v appke a klasické cviky military press, dipy na kruhoch a biceps curl. Každý silový tréning má tri doplnkové cviky.
- **Príkaz:** úplne zmeniť doplnkové cviky, vyhodiť farmársku chôdzu, Pallof press a dead bug, použiť cviky zo Silver, Bronze a štandardné cviky
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (ruská verzia má pôvodný katalóg), SOURCE WARNING (výber cvikov je metodika programu bez externého zdroja), CHANGE PASS
- **ai-change:** áno, na nových cvikoch, vetách a tabuľke C.1. Predchádzajúca zeleň je zložená.

## 2026-12-24 12:22 — `periodizacia-07` — edit

- **Miesto:** 3.5 (komplexná fáza, posledný mesiac); nadväzne úvod, 3.1.2, 3.1.3, 3.2, 3.3, 3.4, 3.6, 7.2.4, 7.3, 7.5, 9.5, 9.6
- **Typ:** edit
- **Popis:** Komplexná fáza má namiesto šesťdňového cyklu sedemdňový týždeň: sila so SpeedFIT a šprintmi, rehab, EMOM s intervalmi, rehab s masážou, simulácia, polovičná sila a EMOM, voľno. V poslednom mesiaci je odporúčaný variant 1. Výpočty kalkulačky sú bez zmeny.
- **Príkaz:** komplexnú fázu zmeniť na 7 dní podľa zadaného rozpisu, odporúčať variant 1, ruskú verziu zatiaľ vynechať, upraviť iba tréningový plán
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (MD-08, `structure.md`, `docs/app/program-kalkulator.md`, `docs/03`, `docs/07` a ruská verzia ešte opisujú starší stav; pojem rehab nie je v TERMINOLOGY.md), SOURCE WARNING (rozloženie týždňa je metodika programu bez externého zdroja), CHANGE PASS
- **ai-change:** áno, na novej tabuľke, odsekoch a vetách. Predchádzajúca zeleň je zložená.

## 2026-12-24 12:03 — `periodizacia-07`, `periodizacia-08`, 3.1 kalkulačka — edit

- **Miesto:** 3.5 (posledný mesiac, silová fáza), 3.8 (vynechaný deň); nadväzne úvod, 2.2.1, 3.1, 3.1.1, 3.2, 3.3, 3.4, 3.7, 3.9, 3.9.3, 7.1.5, 9.5, 9.6, C.1
- **Typ:** edit
- **Popis:** Posledný mesiac má namiesto štvordňového cyklu sedemdňový týždeň v dvoch variantoch, odporúčaný je variant 2. Silová fáza má tri rôzne silové tréningy, tri ľahké dni a voľno, tiež v dvoch variantoch, s doplnkovými cvikmi z prílohy C. Vynechaný deň sa berie ako voľno alebo kardio, prednosť majú simulácia, EMOM a sila; cyklus sa už neposúva. Kalkulačka má pri 4 a viac mesiacoch vstup a stĺpec Drep. Ostatné výpočty sú bez zmeny. Šesťdňový cyklus komplexnej fázy ostal.
- **Príkaz:** posledný mesiac a silovú fázu prispôsobiť týždňu, navrhnúť doplnkové cviky, upraviť vynechaný deň, zapracovať najprv do HTML
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (ruská verzia, `docs/03-treningovy-system.md` a `docs/07-priklady-planov.md` majú stále štvordňový cyklus), SOURCE WARNING (rozloženie týždňa a výber doplnkových cvikov sú metodika programu bez externého zdroja), CHANGE PASS
- **ai-change:** áno, na nových odsekoch, nadpisoch, tabuľkách a vetách. Text a stĺpec drepu v kalkulačke zvýraznené nie sú. Predchádzajúca zeleň je zložená.

## 2026-12-20 13:05 — `personalizovany-plan-emom`, `silova-vytrvalost-06` — edit

- **Miesto:** 3.1.2 úvod a tabuľka EMOM v kalkulačke; 7.2.5 Progresia silovej vytrvalosti
- **Typ:** edit
- **Popis:** V EMOM v jednom týždni rastie len dĺžka bloku, alebo len počet opakovaní. Tabuľka má stĺpec Čo sa zmenilo. Dĺžka bloku končí pri 1 mesiaci na 6 minútach, pri 2 mesiacoch na 8 a pri 3 a 4+ mesiacoch na 10. Cviky pribúdajú podľa doterajších funkcií. Text 7.2.5 má pravidlo jednej veci a štítok zdroja ACSM a Gabbett.
- **Príkaz:** upraviť kalkulátor EMOM a text, aby v jednom týždni nerástla naraz dĺžka bloku aj počet opakovaní
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (7.2.4 a tabuľka 7.5 stále píšu, že blok ide v závere až na 10 minút; pri 1 a 2 mesiacoch kalkulačka končí na 6 a 8), SOURCE WARNING (ACSM a Gabbett podopierajú postupný rast a vyhnutie sa prudkému skoku; týždenné pravidlo jednej veci je metodika programu), CHANGE PASS
- **ai-change:** áno, na novej vete v 3.1.2 a na oboch odsekoch 7.2.5 vrátane štítku zdroja. Predchádzajúca zeleň je zložená.

## 2026-12-20 12:55 — ruská jazyková verzia webu — add

- **Miesto:** `apps/marketing/ru/` vrátane `plan-profesional-2.html`
- **Typ:** add
- **Popis:** Pribudla ruská verzia verejného webu a plánu PROFESIONÁL. Slovenský plán ostal zdrojovým textom. Prepínač SK/RU je na stránkach.
- **Príkaz:** nasadiť živý web a preložiť ho do ruštiny
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie, celý preklad nie je nový odborný text v slovenskom pláne

## 2026-12-20 12:40 — `periodizacia-12` — add

- **Miesto:** 3.7.3 za 3.7.2, pred 3.8
- **Typ:** add
- **Popis:** Pribudla podkapitola 3.7.3 o orientačnom progrese a o tom, kedy záťaž len udržiavaš. Kalkulačka v 3.1 aj samostatný súbor kalkulator-planu-profesional (2).html ostali bez opravy: kontrolné body 1–7 sedia.
- **Príkaz:** skontrolovať kalkulačku a doplniť 3.7.3 Orientačný progres
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (podobný pokyn je už v poznámke kalkulačky 3.1 a v 3.7.2), SOURCE WARNING (ACSM a Spiering podopierajú spomalenie progresu a prednosť intenzity; konkrétne týždenné pravidlá sú metodika programu), CHANGE PASS
- **ai-change:** áno, na novom nadpise, odsekoch, zozname a štítku zdroja. Predchádzajúca zeleň je zložená.

## 2026-12-20 12:25 — 3.1 kalkulačka — edit

- **Miesto:** 3.1 až 3.1.5, formulár a skript tabuliek
- **Typ:** edit
- **Popis:** Do plánu je vložená kalkulačka zo súboru kalkulator-planu-profesional (2). Maximá idú ako 1RM alebo ako test 3–5RM. Tabuľky sily, EMOM, simulácie, SpeedFIT, šprintu a tempa sa počítajú podľa jej logiky, vrátane poznámky o udržiavaní záťaže.
- **Príkaz:** použiť priloženú kalkulačku s obsahom aj logikou v plan-profesional-2.html
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (prepočet 3–5RM v kalkulačke je vzorec 1RM ≈ váha × (1 + opakovania/30); kapitola 2.2.1 stále učí percentá NSCA), SOURCE WARNING (vzorec prepočtu 3–5RM v kalkulačke nemá štítok zdroja), CHANGE PASS
- **ai-change:** áno, na novom texte kalkulačky. Predchádzajúca zeleň je zložená.

## 2026-12-20 12:10 — štruktúra 4.4, kapitoly 1–9, kalkulačka 3.1 — edit

- **Miesto:** poradie kapitol, úvod Začni tu, 1.4, 2.2–2.2.3, 3.1–3.1.5, 3.5, 3.7.1, 3.9.1–3.9.3, 3.9.7, 4.1, 5.2.1–5.2.6, 6.4, 6.5, 7.1.3, 7.1.5, 7.2.4, 7.2.5, 7.3.1, 7.4.1, 7.4.2, 7.4.4, 7.4.6, 7.5, 7.6.2, 7.6.4, 8.2, 8.5, 9.4, 9.5, 9.7.1, 9.8–9.10, F.2, formulár a skript tabuliek
- **Typ:** edit
- **Popis:** Kapitoly sú v poradí úvod, diagnostika, plán, disciplína, cviky, základy, piliere, jednotka, regenerácia. Kalkulačka je 3.1 a po zmene ukáže týždenné tabuľky sily, EMOM, simulácie, SpeedFIT, šprintu a tempa. Texty sú prepísané podľa zadania. Odkazy typu kapitola ostali v úvode.
- **Príkaz:** zapracovať zoznam zmien plánu PROFESIONÁL vrátane nového poradia kapitol a kalkulačky
- **Moduly:** STRUCTURE PASS (poradie a 3.1.1–3.1.5 na výslovný pokyn), CONTEXT WARNING (3.9.2 v zadaní končilo neúplnou vetou; ostalo pravidlo výberu cvikov v 3.9.1), SOURCE PASS (Riebe, Zourdos a IFBB Toes to Bar ostali pri pôvodných odsekoch), CHANGE PASS
- **ai-change:** áno, na novom a prepísanom texte. Presunuté kapitoly bez novej vety ostali bez triedy.

## 2026-12-20 10:20 — kapitoly 1–9, prílohy E a F, kalkulačka 8.7 — edit

- **Miesto:** úvod, 1.3–1.5, 2.1, 2.4, 2.5, 3.1–3.2, 3.4, 4.4, 4.5, 5.1.3, 5.1.5, 5.2.2, 5.2.4, 5.3.1, 5.4.1, 5.4.2, 5.4.4, 5.5, 6.2, 7.1, 7.2, 7.2.1, 7.2.3, 8.4, 8.6.1, 8.7, 8.8, 8.9.1–8.9.3, 9.2, 9.4, 9.5, 9.7.1, 9.8–9.10, E.1, F.2, formulár a prvý skript
- **Typ:** edit
- **Popis:** Kalkulačka volí Gold, Silver alebo Bronze, skladá týždennú simuláciu s počtom a poradím cvikov a ukazuje EMOM váhy. Texty kapitol sú prepísané podľa zadania. Pribudla 7.2.3. Zdroj Physical Activity Guidelines je pri odseku o telesnej zdatnosti. Overené citácie sú v registri.
- **Príkaz:** zapracovať kalkulačku a texty kapitol podľa zoznamu úprav plánu
- **Moduly:** STRUCTURE PASS (pribudla 7.2.3 na výslovný pokyn), CONTEXT WARNING (Silver a Bronze v kalkulačke menia len šieste stanovište; oficiálne zoznamy 2026 majú aj iné cviky), SOURCE WARNING (kotúč pri Toes to Bar v Gold 2026 nie je; RPE 5 = RIR 5 je pomôcka programu; 9.4 o regeneračných metódach ostáva bez nového zdroja), CHANGE PASS
- **ai-change:** áno, len na novom a prepísanom texte. Presunuté odseky z 2.4 do 8.9.1 ostali bez triedy.

## 2026-12-18 17:05 — kapitoly 2.4, 5, 7.2.1, 7.3, 8.3, 8.7, 8.9.2, 9.6 — edit

- **Miesto:** 2.4, 5.1.2, 5.1.4, 5.1.6, 5.2.4, 5.3.6, 5.4.3, 5.4.4, 5.5, 5.6.3, 7.2.1, 7.3, 8.3, 8.7, 8.9.2, 9.6 a skript tabuliek
- **Typ:** edit
- **Popis:** Štartovacia sila je 80 % odhadovaného 1RM, pri zhyboch a dipoch z celkovej hmotnosti, so zaokrúhlením na kotúč. Tempo po EMOM je 70–80 % a okná od 2:00. Frekvencia simulácie je v 8.3 (2.4 a 9.6 na ňu odkazujú). SpeedFIT ide 6/5/4 až 10/8/5. Odkaz na neexistujúcu kapitolu 10 je preč. Drep v EMOM je s príťahom k hrudníku. V 5.1.3 už odkaz smeroval na 5.1.6.
- **Príkaz:** zjednotiť rozpory 70/80 %, tempo, frekvenciu testu, počty SpeedFIT, odkaz na kapitolu 10 a názov drepu s príťahom
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS (80 % 1RM už stojí na zdroji v 7.2.1; tempo je dávkovanie programu, nie nové fyziologické tvrdenie), CHANGE PASS
- **ai-change:** áno, len na prepísanom texte. Predchádzajúca zeleň je zložená.

## 2026-12-18 13:45 — kapitoly 5, 6, 8, 9 a prílohy A, C, D, E — add

- **Miesto:** 5.1.1, 5.1.3, úvod 5.2, 5.2.1, 5.2.2, úvod 5.3, 5.3.1–5.3.5, 6.1, 6.2.1, 6.3, 6.4, 6.4.1, 6.4.2, 6.5 (odkaz), 6.6, 6.7, 8.1, 8.1.1, 8.6.2, 8.8, 8.9.2.1, 8.9.4, 8.9.5–8.9.5.2, 9.1–9.3, 9.7.1, 9.10, 9.11–9.11.5, A.1–A.5, C.1, D.1–D.7, E.1
- **Typ:** add
- **Popis:** Namiesto placeholderov je metodický text pilierov, rozcvičky, fáz a odľahčenia, súťažného tempa, regenerácie, vyhodnotenia, protokolov, katalógu cvikov, výživy bez dávok a slovníka. Krok váhy v 5.1.3 odkazuje na 5.1.6. Normy podľa veku a dávky doplnkov ostali prázdne. V 6.5 je odkaz na prílohu C.
- **Príkaz:** doplniť chýbajúci obsah do kapitol 5, 6, 8, 9 a príloh
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING (odkaz 5.1.1 → 5.1.6; 8.9.3 ešte nemá presný taper), SOURCE WARNING (nervová adaptácia, 7 hodín spánku, stupeň dôkazov doplnkov nie sú v SOURCE_INDEX), CHANGE PASS
- **ai-change:** áno, len na novom texte. Predchádzajúca zelená veta v 2.4 je bez triedy.

## 2026-12-18 13:20 — štruktúra 4.3 — relocate

- **Miesto:** poradie kapitol 5–7 v `structure.md` a `plan-profesional-2.html`
- **Pôvodné miesto:** 5 vstupné testovanie, 6 piliere, 7 štruktúra jednotky
- **Nové miesto:** 5 piliere, 6 štruktúra jednotky, 7 vstupné testovanie. Kapitoly 1–4, 8, 9 a prílohy A–F ostali.
- **Typ:** relocate
- **Popis:** Prečíslované nadpisy a interné odkazy. `id` a odborný text ostali. Tretia úroveň podkapitol ostala.
- **Príkaz:** preusporiadať kapitoly tak, aby piliere a štruktúra jednotky boli pred vstupnou diagnostikou
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie, menili sa čísla a poradie, nie znenie metodiky

## 2026-12-18 13:05 — `referencne-cviky-05`, `progres-vyhodnotenie-01` — edit

- **Miesto:** 3.2.5 Toes to Bar; presun frekvencie testu z 2.4 do 9.6
- **Popis:** Platné opakovanie je vis a dotyk hrazdy. Veta, že chodidlá ostávajú na zemi, je z plánu preč. Veta o frekvencii testu je v 9.6. V 2.4 ostal odkaz.
- **Príkaz:** vis a dotyk hrazdy; frekvenciu testu presunúť do kapitoly 9
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, len na odkaze v 2.4

## 2026-12-18 12:50 — `vstupna-diagnostika-11`, `vstupna-diagnostika-12` — edit

- **Miesto:** nadpisy 5.2.1 a 5.2.2 v `plan-profesional-2.html`
- **Popis:** Nadpisy dostali čísla 5.2.1 a 5.2.2, zhodné so `structure.md`. Text testov ostal. V štruktúre sa zrovnalo číslovanie kapitoly 7, poradie 8.9 a 9.11 a druhé D.1 je D.7. `id` sa nemenili. Súťažný model je 22 minút; register zdrojov už neopisuje druhé počítanie.
- **Príkaz:** zrovnať čísla nadpisov; všade 22 minút
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, len na dvoch nadpisoch

## 2026-12-18 11:50 — `kondicna-priprava-04`, `styri-piliere-05` — edit

- **Miesto:** kapitola 6.4.4 a referenčná tabuľka v 6.5
- **Popis:** Pri šprinte po sile a tempe po EMOM je žltá značka s názvom z aplikácie: Šprintové intervaly a Tempo 70–80 %. Dávkovanie v texte ostalo 80–90 %.
- **Príkaz:** doplniť žltý tag podľa názvu v appke
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, len na nových značkách

## 2026-12-18 11:45 — `podporna-priprava`, `progres-vyhodnotenie` — relocate

- **Miesto:** `plan-profesional-2.html`, `docs/training-program/structure.md` verzia 4.2
- **Pôvodné miesto:** rozcvičenie a kompenzácia v kapitole 8 medzi 8.8 a 8.9; regenerácia ako kapitola 7; progres ako kapitola 9
- **Nové miesto:** kapitola 7 štruktúra jednotky (`podporna-priprava`); kapitola 9 regenerácia (`regeneracia-unava`) a progres (`progres-vyhodnotenie`); 4.3 a bývalá 4.4 zlúčené; 2.5, 3.1, 3.3, 6.5, 6.6, 8.1, 8.5, 8.6, 8.8, 8.9 premenované
- **Typ:** relocate, edit
- **Popis:** Texty sa presunuli podľa cieľovej štruktúry pre športovca. `id` ostali. Opakovaný postup simulácie z 2.5 ostal v 8.9.1. Energetické systémy ostali bez nového fyziologického tvrdenia.
- **Príkaz:** kompletná reorganizácia dokumentu PROFESIONÁL
- **Moduly:** STRUCTURE PASS, CONTEXT WARNING, SOURCE WARNING, CHANGE PASS
- **ai-change:** áno, len na nových vetách (prepojenie kapitol, 2.5, 4.5, 6.4, 6.5, 6.6, 7, 9, prílohy D a F)

## 2026-12-18 11:20 — `zaklady-pripravy` — relocate

- **Miesto:** Kapitoly 4 a 5 v `structure.md` a `plan-profesional-2.html`
- **Popis:** Základy tréningu a záťaž sú kapitola 4, vstupné testovanie je kapitola 5. Podkapitoly a odkazy na ne sú prečíslované. `id` sekcií ostali.
- **Príkaz:** prehodiť kapitoly 4 a 5 a upraviť structure.md
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie (presun a prečíslovanie, text kapitol sa nemenil)

## 2026-12-18 11:00 — `zaklady-pripravy-01` — rewrite

- **Miesto:** 5.1, bod Špecifickosť
- **Popis:** Veta o súťažných cvikoch teraz hovorí, že príprava ich má obsahovať hlavne, nie iba aj.
- **Príkaz:** zmeniť „aj“ na „hlavne“ v jednej vete
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie (veta už bola označená v prepise kapitoly 5)

## 2026-12-18 10:50 — `zaklady-pripravy` — rewrite

- **Miesto:** Kapitola 5, podkapitoly 5.1–5.6 v `apps/marketing/plan-profesional-2.html`
- **Popis:** Nový text princípov, adaptácie, parametrov záťaže, intenzity a RIR/RPE. Dávkovanie ostáva odkazom na kapitolu 6 a rozvrh na kapitolu 8. Podkapitola 5.6 ostáva odložená do doplnenia zdroja.
- **Príkaz:** upraviť celú kapitolu 5 podľa dodaného znenia
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS (bez nových citácií; 5.6 bez fyziológie), CHANGE PASS
- **ai-change:** áno

## 2026-12-18 10:45 — `styri-piliere-05` — relocate

- **Miesto:** Tabuľka typov práce z 5.3 (`zaklady-pripravy-04`) do 6.5 (`styri-piliere-05`)
- **Popis:** Presun pôvodnej tabuľky bez zmeny riadkov. V 5.3 ostal odkaz. Veta v 5.4 a v 6.5 ukazuje na nové miesto.
- **Príkaz:** preniesť tabuľku 5.3 do kapitoly 6
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** čiastočne (len nové odkazové vety; tabuľka bez označenia)

## 2026-12-16 20:30 — `vstupna-diagnostika` — odborná revízia

- **Miesto:** Kapitola 4 (4.1–4.3, časti A a B)
- **Popis:** Opravený výpočet 5RM → 1RM a 80 % (prídavná záťaž pri zhyboch a dipoch); samostatný overovací EMOM na cvik; delenie ÷3/÷4 označené ako pravidlo programu; jednotné podmienky testu.
- **Príkaz:** odborná kontrola a úprava celej kapitoly 4
- **Moduly:** STRUCTURE PASS, SOURCE PASS (existujúce odkazy, bez nových citácií), CHANGE PASS
- **ai-change:** áno

## 2026-12-16 13:25 — `vstupna-diagnostika-11` — source

- **Miesto:** 4.2.A – za tabuľkou odhadu 1RM
- **Popis:** Štítok `zdroj` so štyrmi odkazmi (NSCA Training Load Chart, Kravitz 2003, LeSuer 1997, ACSM 2026); záznam v `SOURCE_INDEX.md`.
- **Príkaz:** odborné referencie k postupu 3–5RM a 80 % 1RM
- **Moduly:** SOURCE PASS, CHANGE PASS
- **ai-change:** áno (odsek so zdrojom)

## 2026-12-16 13:10 — `vstupna-diagnostika` — rewrite

- **Miesto:** Kapitola 4 celá — 4.1 anamnéza, 4.2 sila (A) a silová vytrvalosť (B) s tabuľkami, 4.3 vyhodnotenie
- **Popis:** Kompletný text podľa zadania používateľa; nové `id` `vstupna-diagnostika-11`, `-12` v `structure.md`.
- **Príkaz:** prepis kapitoly 4 a podkapitol
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, CHANGE PASS
- **ai-change:** áno (kapitola 4)

## 2026-12-16 12:10 — `vstupna-diagnostika` — edit + structure

- **Miesto:** Kapitola 4 — podkapitoly 4.1–4.3 prepísané podľa zadania; 4.4 odstránená z HTML a `structure.md`; prázdna kotva `psychicka-priprava-01`.
- **Popis:** Nové nadpisy (účel testovania, výkonnostné hodnoty, vyhodnotenie a záťaž); odkaz na kapitolu 8.
- **Príkaz:** úprava 4.1–4.3, zmazanie 4.4
- **Moduly:** STRUCTURE PASS, CONTENT MAPPING PASS, CHANGE PASS
- **ai-change:** áno (nový text kapitoly 4)

## 2026-12-16 12:05 — `referencne-cviky-10` — edit

- **Miesto:** 3.4 Poradie cvikov v tréningovej príprave
- **Popis:** Doplnený text a tri odrážky (výkon v závere, rozloženie záťaže DK, súťažná pripravenosť) podľa zadania používateľa; odstránený CONTENT_NEEDED.
- **Príkaz:** obsah kapitoly 3.4
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, CHANGE PASS
- **ai-change:** áno

## 2026-12-16 11:55 — `referencne-cviky-01`–`06` — media

- **Miesto:** 3.2.1–3.2.6 — obrazové sekvencie
- **Popis:** Po tri PNG zábery na cvik (`gold-*-1..3.png`) z app videí, vedľa seba v `.plan-exercise-sequence`; relatívne cesty `img/exercises/` pre file:// aj web.
- **Príkaz:** 3 snímky z každého videa, sekvencia pri cviku
- **Moduly:** STRUCTURE PASS, CHANGE PASS
- **ai-change:** áno

## 2026-12-16 11:45 — `referencne-cviky-01`–`06` — media

- **Miesto:** 3.2.1–3.2.6 Technika cvikov — ilustrácie
- **Popis:** PNG zábery z app videí (`apps/mobile/assets/exercises/*.mp4`) s chroma key; nasadené do `apps/marketing/img/exercises/gold-*.png` a vložené do HTML namiesto CONTENT_NEEDED.
- **Príkaz:** fotografie z appky / jeden frame z videa pre referenčné cviky Gold
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, CHANGE PASS
- **ai-change:** áno (figure bloky)

## 2026-12-16 11:40 — `system-preverovania-vykonnosti-sportovca-06` — edit

- **Miesto:** 2.4 Súťažný systém, poradie stanovíšť a časové limity — súťažné poradie šiestich cvikov Gold
- **Popis:** Zoznam stanovíšť očíslovaný 1–6 v oficiálnom poradí (Pull-Ups → Devil Press).
- **Príkaz:** očíslovať poradie stanovíšť Fitness Challenge Gold
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, CHANGE PASS
- **ai-change:** áno (odsek + zoznam)

## 2026-12-16 11:35 — `uvod-filozofia-01` — edit

- **Miesto:** 1.1 Predstavenie tréningového programu PROFESIONÁL
- **Popis:** Prepísaných päť odsekov podľa zadania používateľa; zachovaný žltý štítok `source-uvod-11` pri tituloch a rekordoch MS 2026.
- **Príkaz:** úprava textu kapitoly 1.1
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, SOURCE PASS (existujúce odkazy), CHANGE PASS
- **ai-change:** áno (všetkých päť odsekov)

## 2026-12-16 12:00 — štruktúra 4.0 — relocate

- **Miesto:** `plan-profesional-2.html`, `docs/training-program/structure.md`, `WORKFLOW.md`, `CONTENT_ARCHITECTURE.md`, `validate.sh`, odvodený `plan-profesional-2.structure.md`
- **Pôvodné umiestnenie:** verzia 3.0, 11 hlavných kapitol (vrátane samostatných kapitol 7 podporná príprava a 9 výživa)
- **Nové umiestnenie:** verzia 4.0, 9 hlavných kapitol a prílohy A–F. Kapitola 7 regenerácia (predtým 8). Kapitola 8 personalizovaný plán (predtým 10); podporná príprava je vložená do kapitoly 8 (`podporna-priprava`). Kapitola 9 progres (predtým 11). Výživa len príloha D (`sportova-vyziva-*`, `priloha-vyziva`).
- **Typ:** `relocate`, `premenovanie`, `zrušenie samostatnej hlavnej kapitoly`
- **Dôvod:** cieľová metodická štruktúra pre profesionálnych športovcov: 9 kapitol, výživa a rozsiahla teória do príloh, praktické jadro v kapitole 8
- **Dotknuté id:** `podporna-priprava`, `sportova-vyziva`, `sportova-vyziva-01`–`-07`, `regeneracia-unava`, `personalizovany-plan`, `progres-vyhodnotenie`, `priloha-vyziva`; prečíslované odkazy kapitol v metadátach
- **Príkaz:** komplexná reštrukturalizácia na 9 kapitol (dokončenie zadania po medzikroku 11 kapitol)
- **Moduly:** STRUCTURE PASS, CONTEXT PASS, CHANGE PASS
- **ai-change:** nie (pokračovanie reštrukturalizácie 2026-12-16)

Mapa presunu 18 kapitol na verziu 4.0 bola 18. 12. 2026 zmazaná. Záznam o presune ostáva v tomto changelogu. Staršie znenie je v histórii gitu.

## 2026-12-16 10:30 — štruktúra 3.0 — relocate

- **Miesto:** celé `plan-profesional-2.html` a `docs/training-program/structure.md`
- **Pôvodné umiestnenie:** 18 kapitol, verzia štruktúry 2.0
- **Nové umiestnenie:** 11 kapitol a prílohy A–F. Kapitoly 6–9 sú piliere v kapitole 6. Kapitoly 10 a 11 sú kapitola 7. Kapitoly 15 a 17 sú kapitola 10 (`personalizovany-plan`). Kapitoly 16 a 18 sú kapitola 11. Kapitola 14 je rozdelená do 4.4, 10.1.1 a 10.9.7–10.9.9. Protokoly vstupu sú príloha A, porovnanie športov príloha F, odkazy IFBB príloha B.
- **Typ:** `relocate`
- **Dôvod:** schválená reštrukturalizácia, zlúčenie duplicít, personalizovaný plán ako jadro dokumentu
- **Dotknuté id:** všetky kapitolové `id` verzie 2.0; nové sekcie `styri-piliere`, `podporna-priprava`, `priloha-testy`, `priloha-ifbb`, `priloha-cviky`, `priloha-vyziva`, `priloha-slovnik`, `priloha-zaznamy`, `zaklady-pripravy-08`, `styri-piliere-05`, `styri-piliere-06`
- **Príkaz:** komplexná reštrukturalizácia dokumentu PROFESIONÁL na 11 kapitol a aktualizácia riadiacich súborov
- **Moduly:** MASTER PASS, CONTENT MAPPING RELOCATE, PLANNING CLEAR (štruktúru určil používateľ), STRUCTURE PASS, CONTEXT WARNING (časť podkapitol je stále CONTENT_NEEDED; definícia zdatnosti je zladená so štyrmi piliermi), SOURCE WARNING (zdroje pri presune ostali, nové citácie sa nevymýšľali; energetické systémy ostávajú CONTENT_NEEDED), CHANGE PASS
- **ai-change:** nie (výslovný pokyn pri tejto reštrukturalizácii; workflow 3.0 to pre túto úlohu dovoľuje)

## 2026-12-15 21:45 — `referencne-cviky` — structure + TOC

- **Miesto:** `structure.md` kapitoly 2–3, `plan-profesional-2.html` (TOC skript, `referencne-cviky-08`), WORKFLOW, CONTENT_RULES, STRUCTURE
- **Popis:** Štruktúra kapitol 2 a 3 podľa HTML (2.1–2.10, 3.1–3.4 a 3.2.1–3.2.6). Obsah plánu podporuje tretiu úroveň nadpisov; 3.2 Technika cvikov má `id` a v úvode je vnorená pod 3.2.1–3.2.6.
- **Príkaz:** Podpora tretej úrovne nadpisov, oprava 3.2 v úvode, aktualizácia structure.md a workflow.
- **Moduly:** MASTER PASS, CONTENT MAPPING MULTIPLE, PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, CHANGE PASS
- **ai-change:** nie

## 2026-12-15 20:50 — `uvod-filozofia-01` — edit

- **Miesto:** 1.1 a blok Odborné a praktické základy v 1.7
- **Popis:** Predstavenie programu: skúsenosti autora, tri tituly MS 2026 a tri rekordy. Žltý zdroj so šiestimi odkazmi (IFBB výsledky, SAFKST, SITA, Instagram). V 1.7 nový text o systematickom tréningu a nadväznosti postupov.
- **Príkaz:** Kapitolu 1.1 zmeň na zadaný text so zdrojmi. Uprav Odborné a praktické základy v 1.7.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (1.1, 1.7), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno

## 2026-12-15 20:29 — `system-preverovania-vykonnosti-sportovca-08` — edit

- **Miesto:** 2.8
- **Popis:** Text o pravidlách IFBB a odkaz na kapitolu 3. Doplnená veta o video katalógu. Zdroj Gold a SpeedFIT ostáva. Video katalóg nemá adresu, preto nie je odkaz.
- **Príkaz:** Kapitolu 2.8 zmeň na zadaný text a nechaj zdroj.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (2.8), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, oba odseky

## 2026-12-15 19:40 — `periodizacia-11` — edit

- **Miesto:** 15.11
- **Popis:** Tabuľka práce a oddychu sa znova prepočítava z dĺžky v 15.9. Rozpis 1:00 až 2:00 po desiatich sekundách je výsledok pre dva mesiace, teda osem týždňov. Tabuľka počtu cvikov ostáva.
- **Príkaz:** Uprav to tak, aby sa to prepočítavalo ako predtým, lebo toto bolo nastavenie pre 8 týždňov.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (15.11), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, veta o prepočte

## 2026-12-15 19:35 — `system-preverovania-vykonnosti-sportovca-07` — edit

- **Miesto:** 2.7 a 15.11
- **Popis:** 2.7 opisuje súťažné poradie a to, že príprava začína tromi cvikmi a pri štyroch alebo piatich je na druhej pozícii výpad alebo drep s príťahom. Odkaz vedie na 15.11. Tam je pevná osemtýždňová tabuľka 1:00 až 2:00 a tabuľka počtu cvikov. Prepočet simulácie z formulára sa do 15.11 už nezapisuje, ostávajú tabuľky sily, EMOM a Speed Fit.
- **Príkaz:** Uprav 2.7 a 15.11 zadaným textom a tabuľkami.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (2.7 a 15.11), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, nové odseky a tabuľky

## 2026-12-15 19:17 — `system-preverovania-vykonnosti-sportovca-07` — edit

- **Miesto:** 2.7 a veta v 2.4
- **Popis:** 2.7 uvádza súťažné poradie Gold: zhyby, drep s príťahom, dipy, výpady, zdvihy nôh, angličáky. Tréningové poradie, v ktorom boli angličáky druhé, je preč. 2.4 už neodkazuje na tréningové poradie v 2.7, ale na súťažné. Odkaz na časové rozloženie ostáva kapitola 15, pravidlá IFBB kapitola 2.8.
- **Príkaz:** Uprav kapitolu 2.7 zadaným textom.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`system-preverovania-vykonnosti-sportovca-07`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, nový text 2.7 a upravená veta v 2.4

## 2026-12-15 19:10 — `system-preverovania-vykonnosti-sportovca` — edit

- **Miesto:** 2.2 až 2.8
- **Popis:** Text je nahradený zadaným znením. Odkazy vedú na kapitolu 3, 2.7 a 15. V 2.5 je 22 minút vysvetlené ako 12 minút práce a 10 minút prestávok, bez prestávky po poslednom cviku. Veta o 24 minútach je preč. Tréningové poradie cvikov ostalo v 2.7. V 2.8 je štítok na pravidlá Gold a SpeedFIT.
- **Príkaz:** Uprav kapitoly 2.2 až 2.8 zadaným textom.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (2.2–2.8), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS (22 minút je teraz v 2.5 aj 2.6), SOURCE PASS (IFBB dokumenty už v registri), CHANGE PASS
- **ai-change:** áno, nové odseky

## 2026-12-15 18:51 — `system-preverovania-vykonnosti-sportovca-01` — edit

- **Miesto:** štítok `zdroj` pod tabuľkou v 2.1
- **Popis:** Riadky v popupe sú pomenované Oficiálne pravidlá Gold 2026 a Oficiálne pravidlá SpeedFIT 2026. Adresy sa nemenia. Z odkazu Gold je preč `utm_source=chatgpt.com`.
- **Príkaz:** Doplniť oficiálne pravidlá pre Gold aj SpeedFIT.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`system-preverovania-vykonnosti-sportovca-01`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie, menia sa len názvy už prítomných odkazov

## 2026-12-15 18:43 — `system-preverovania-vykonnosti-sportovca-01` — edit

- **Miesto:** 2.1 Predstavenie disciplíny Fitness Challenge
- **Popis:** Text opisuje Gold a SpeedFIT a tabuľku dôrazu s dĺžkou zaťaženia približne 22 minút a 1–2 minúty. Pod tabuľkou je poznámka, že ide o orientačný dôraz a približné trvanie. Štítok `zdroj` má pravidlá IFBB 2026 pre Gold, SpeedFIT a pravidlá z mája 2024. Veta, že tento plán rozpisuje Gold, v 2.1 už nie je. Silver a Bronze ostávajú v 2.2.
- **Príkaz:** Uprav 2.1 zadaným textom, tabuľkou a poznámkou.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`system-preverovania-vykonnosti-sportovca-01`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT WARNING (tabuľka hovorí približne 22 minút, 2.5 stále počíta 24 minút), SOURCE PASS (existujúce IFBB dokumenty), CHANGE PASS
- **ai-change:** áno, nové odseky, tabuľka a poznámka

## 2026-12-15 18:34 — `uvod-filozofia-07` — edit

- **Miesto:** odsek v 1.7 o postupnom procese
- **Popis:** Namiesto vety o disciplíne je veta o strave a suplementácii. Odkazy: technika kapitola 3, intenzita 5.4, poradie 15.7, regenerácia kapitola 12, strava kapitola 13, suplementácia 13.6.
- **Príkaz:** Uprav vetu a odkáž na kapitoly.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-07`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, len tento odsek

## 2026-12-15 18:29 — `uvod-filozofia-07` — add

- **Miesto:** 1.7 Očakávania, zodpovednosť a bezpečnosť
- **Popis:** Prázdna podkapitola má zadaný text o základoch, očakávaniach, bezpečnosti a upozornení. Odkazy vedú na 1.3, kapitolu 3, 5.4, 15.7, kapitolu 12 a 13.6.
- **Príkaz:** Sprav kapitolu 1.7 zadaným textom a odkáž na konkrétne kapitoly.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-07`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS (text autora, bez novej citácie), CHANGE PASS
- **ai-change:** áno, nové odseky

## 2026-12-15 18:01 — `uvod-filozofia-06` — edit

- **Miesto:** 1.6, odsek Žlté označenia v dokumente
- **Popis:** Žlté značky sú všetky typy z `TrainingKind`: silový tréning, EMOM, Gold, Silver, Bronze, Speed Fit, kardio intervaly a light cardio.
- **Príkaz:** Doplniť všetky žlté značky podľa tréningov, ktoré appka podporuje.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-06`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS (zoznam je z kódu appky, nie nová citácia), CHANGE PASS
- **ai-change:** áno, len upravený odsek

## 2026-12-15 17:59 — `uvod-filozofia-06` — add

- **Miesto:** 1.6 Ako používať program a aplikáciu
- **Popis:** Namiesto prázdnej poznámky sú časti o personalizovanom pláne, rozvrhu, progresu, žltých značkách modulov a o tom, že dokument a aplikácia sú jeden systém.
- **Príkaz:** Kapitolu 1.6 upraviť zadaným textom.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-06`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS (návod na použitie, bez novej citácie), CHANGE PASS
- **ai-change:** áno, nové odseky

## 2026-12-15 17:48 — `uvod-filozofia` — remove

- **Miesto:** bývalá 1.6 o postave; poznámka `docs/training-program/plan-zaciatocnik-poznamka.md`
- **Popis:** Kapitola o postave je z PROFESIONÁL preč. Spolu s kapitolou o všeobecnej populácii je zapísaná ako budúci obsah plánu začiatočník. Aplikácia je 1.6, bezpečnosť 1.7.
- **Príkaz:** Uložiť obe kapitoly do poznámky pre začiatočníka a postavu z plánu zmazať.
- **Moduly:** MASTER PASS, CONTENT MAPPING RELOCATE (mimo PROFESIONÁL), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie, ide o zmazanie a presun do poznámky

## 2026-12-15 17:45 — `uvod-filozofia` — edit

- **Miesto:** veta pod porovnávacou tabuľkou v 1.5; podkapitola 1.6
- **Popis:** „naše odborné porovnanie“ je „moje odborné porovnanie“. Podkapitola Využitie programu pre všeobecnú populáciu je zmazaná. Postava je 1.6, aplikácia 1.7, bezpečnosť 1.8. `id` sa posunuli o jedno dozadu.
- **Príkaz:** Opraviť formuláciu na moje odborné porovnanie a zmazať kapitolu o všeobecnej populácii.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (zmazanie `uvod-filozofia-06`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, len slovo „moje“

## 2026-12-15 17:42 — `uvod-filozofia-05` — add

- **Miesto:** koniec 1.5, pred 1.6
- **Popis:** Veta, že Gold a SpeedFIT vystihujú štyri piliere. Porovnávacia tabuľka šiestich disciplín. Pod ňou veta, že ide o orientačné odborné hodnotenie, nie laboratórne meranie, a že stupne dôrazu nie sú oficiálna klasifikácia federácií. Štítok `zdroj` má päť dokumentov už použitých v 1.5.
- **Príkaz:** Vykresliť porovnávaciu tabuľku, doplniť vetu o Gold a SpeedFIT a uviesť zdroje tabuľky.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-05`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE WARNING (stupne dôrazu sú porovnanie programu, nie údaj z dokumentov), CHANGE PASS
- **ai-change:** áno, nová veta, tabuľka a dve vety pod ňou

## 2026-12-15 17:33 — `uvod-filozofia-05` — edit

- **Miesto:** 1.5 Význam komplexnej zdatnosti v rôznych športoch
- **Popis:** Krátka veta je nahradená porovnaním HYROX, CrossFit, silového trojboja, vzpierania, Gold a SpeedFIT. Na konci je štítok `zdroj` so šiestimi oficiálnymi dokumentmi IFBB, HYROX, CrossFit, IPF a IWF.
- **Príkaz:** Prerob kapitolu 1.5 zadaným textom a oficiálnymi zdrojmi.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-05`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT WARNING (súťažný SpeedFIT je tu desať opakovaní na čas; tréningový modul v 8.7 má iné počty pokusov), SOURCE WARNING (PDF sa pri zápise nečítali riadok po riadku), CHANGE PASS
- **ai-change:** áno, nadpis a nové odseky

## 2026-12-15 17:01 — `uvod-filozofia-04` — add

- **Miesto:** koniec podkapitoly 1.4
- **Popis:** Žltý štítok `zdroj`. Popup otvorí Physical Activity Guidelines for Americans, 2nd edition (2018), strana 30. Z odkazu je preč `utm_source=chatgpt.com`.
- **Príkaz:** Pre kapitolu 1.4 uviesť tento zdroj.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-04`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE WARNING (strana 30 je zo zadania, text sa podľa PDF neprepisoval), CHANGE PASS
- **ai-change:** áno, len štítok `zdroj`

## 2026-12-15 16:55 — `referencne-cviky-07` — add

- **Miesto:** 3.7 Súhrnná analýza zapojených svalových skupín
- **Popis:** Prázdna podkapitola má úvod, tabuľku šiestich cvikov (názov, hlavné svalové skupiny, pomocné a stabilizačné svaly) a súhrnné zhodnotenie. Vysvetľujúce odseky pri jednotlivých cvikoch sú v stĺpcoch tabuľky, nie zopakované pod sebou.
- **Príkaz:** Uprav 3.7 zadaným textom a daj svalové skupiny do tabuľky.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`referencne-cviky-07`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE WARNING (zoznamy svalov nemajú v registri externý zdroj; citácia sa nevymýšľala), CHANGE PASS
- **ai-change:** áno, nové odseky a tabuľka

## 2026-12-15 16:52 — `uvod-filozofia-04` — edit

- **Miesto:** 1.4 Komplexný rozvoj svalových skupín a pohybových schopností
- **Popis:** Dve pôvodné vety sú nahradené tromi zadanými odsekmi. Odkaz na súhrn svalov ostáva, teraz na kapitolu 3.7 v novom znení. Názov podkapitoly sa nemení.
- **Príkaz:** Uprav kapitolu 1.4 zadaným textom.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-04`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS (bez novej citácie), CHANGE PASS
- **ai-change:** áno, tri nové odseky

## 2026-12-15 16:40 — `uvod-filozofia-03` — edit

- **Miesto:** 1.3, nadpis a text. `id` ostáva `uvod-filozofia-03`.
- **Popis:** Názov je Štyri hlavné piliere tréningového programu PROFESIONÁL. Pôvodné štyri vety o chýbajúcej schopnosti sú nahradené troma zadanými odsekmi. Na konci je štítok `zdroj` s ACSM GETP12, Australian Sports Commission a PubMed 42350265. Z odkazov je preč `utm_source=chatgpt.com`.
- **Príkaz:** Premenovať 1.3 a vložiť zadaný text a tri zdroje.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-03`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS (rýchlosť a dynamika sú jeden pilier; 1.2 stále menuje výbušnosť a kondíciu v definícii zdatnosti), SOURCE WARNING (strany a PubMed sú zo zadania, odsek sa podľa nich neprepisoval), CHANGE PASS
- **ai-change:** áno, nadpis a tri nové odseky

## 2026-12-15 16:29 — `uvod-filozofia-02` — add

- **Miesto:** koniec odseku 1.2
- **Popis:** Žltý štítok `zdroj`. Popup má tri riadky: ACSM GETP12 strana 4, Physical Activity Guidelines for Americans strana 107, IFBB About Fitness Challenge. Klik na riadok otvorí daný dokument. Z odkazov je preč parameter `utm_source=chatgpt.com`.
- **Príkaz:** Do 1.2 doplniť tri uvedené zdroje.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-02`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE WARNING (strany PDF sú zo zadania, text odseku sa podľa nich neprepisoval), CHANGE PASS
- **ai-change:** áno, len štítok `zdroj`

## 2026-12-15 16:27 — `uvod-filozofia-02` — edit

- **Miesto:** 1.2 Filozofia komplexnej fyzickej zdatnosti
- **Popis:** Odsek je nahradený novým znením. Tučne sú „Komplexná fyzická zdatnosť“ a „Fitness Challenge“. Test je šesť cvikov, výkon, únava a práca počas celého testu.
- **Príkaz:** Ešte raz zmeň 1.2 za zadaný odsek.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-02`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT WARNING (1.3 stále hovorí o štyroch pilieroch a dynamike), SOURCE PASS (zadanie programu, bez novej citácie), CHANGE PASS
- **ai-change:** áno, celý odsek

## 2026-12-15 16:25 — `uvod-filozofia-02` — edit

- **Miesto:** 1.2 Filozofia komplexnej fyzickej zdatnosti
- **Popis:** Krátka definícia je nahradená zadaným textom o spojení sily, silovej vytrvalosti, rýchlosti, výbušnosti a kondície a o tom, že ich prepojenie preveruje Fitness Challenge.
- **Príkaz:** Do 1.2 napísať zadaný odsek o komplexnej fyzickej zdatnosti.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia-02`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT WARNING (1.3 stále hovorí o štyroch pilieroch a dynamike, 1.2 už menuje rýchlosť a výbušnosť osobitne), SOURCE PASS (text je zadanie programu, bez novej citácie), CHANGE PASS
- **ai-change:** áno, celý nový odsek

## 2026-12-15 16:20 — obsah plánu — add

- **Miesto:** úvod `plan-profesional-2.html`, `nav.toc`
- **Popis:** Na začiatku je obsah s kapitolami aj podkapitolami. Časť s textom je zelená, prázdna červená. Keď nezostane prázdna časť, farby aj veta o nich sa skryjú a odkazy ostanú.
- **Príkaz:** Na začiatku obsah s podkapitolami a farebným stavom, ktorý sa skryje, keď bude plán kompletný.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (úvod, nie nová kapitola), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie, farebný stav by zelené pozadie prekrylo

## 2026-12-15 16:12 — `system-preverovania-vykonnosti-sportovca` — edit

- **Miesto:** odsek 2.1 v `plan-profesional-2.html`; pravidlo vo fáze 6 v `WORKFLOW.md`
- **Popis:** Citácia IFBB už nie je veta s holou adresou. Na konci odseku o disciplíne je žltý štítok `zdroj`. Klik otvorí popup s názvom pravidiel. Klik na popup otvorí https://ifbb.com/rules-ifbb-fitness-challenge. Text citácie je pôvodný.
- **Príkaz:** Zdroj vždy ako žltý label `zdroj`, popup a až z neho odkaz na web. Pravidlo zaradiť do WORKFLOW.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`system-preverovania-vykonnosti-sportovca-01`), PLANNING CLEAR, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, len štítok `zdroj`

## 2026-12-15 14:28 — kapitoly 1–18 — relocate

- **Miesto:** `docs/training-program/structure.md` verzia 2.0; `plan-profesional-2.html`; workflow, architektúra, builder, validátor, `planChapterGroup`.
- **Pôvod:** 16 kapitol verzie 1.0 a text v `plan-profesional-2.html` pred commitom `4524102`.
- **Nové umiestnenie:** 18 kapitol. `personalizovany-plan` ostáva kotva v kapitole 15, nie samostatná kapitola. Nové `id`: `referencne-cviky`, `vstupna-diagnostika`, `silova-vytrvalost`.
- **Typ:** `relocate` existujúceho textu, `add` len na nové nadpisy, odkazy a značky `CONTENT_NEEDED`.
- **Dôvod:** zadaná 18-kapitolová štruktúra programu PROFESIONÁL. `structure.md` je jediný zdroj pravdy. Architektúra definície neopakuje.
- **Príkaz:** Kompletná reorganizácia štruktúry programu PROFESIONÁL a migrácia obsahu.
- **Moduly:** MASTER PASS, CONTENT MAPPING RELOCATE, PLANNING CLEAR, STRUCTURE PASS, CONTEXT WARNING (24 minút a 22 minút ostávajú vedľa seba; špičky na hrazdu ostávajú s rozporom zdroja), SOURCE WARNING (22 minút nie je zlúčené s oficiálnymi 24 minútami; nové odborné tvrdenia sa nedopĺňali), CHANGE PASS
- **ai-change:** nie na presunutom znení; áno na nových nadpisoch, odkazoch medzi kapitolami a `CONTENT_NEEDED`

### Migračná mapa

| Pôvodné umiestnenie | Nové umiestnenie | Typ | Stav |
| --- | --- | --- | --- |
| 1.1–1.3 definícia, piliere, prepojenie | 1.2, 1.3, 1.4 | PRESUN | HOTOVO |
| 1.4 športovec a populácia | 1.5 a 1.6 | ROZDELENIE | HOTOVO |
| 1.1, 1.7, 1.8, 1.9 | tie isté podkapitoly | NOVÝ OBSAH | TODO |
| 2 úvod a zdroj IFBB | 2.1 | PRESUN | HOTOVO |
| 2 celotelový súčet a remíza | 2.2 | PRESUN | HOTOVO |
| 2 veta „prevedenie je takéto“ | začiatok kapitoly 3 | PRESUN | HOTOVO |
| 2 šesť popisov cvikov Gold | 3.1–3.6 | PRESUN | HOTOVO |
| 2 aktívna a regeneračná fáza, 24 minút | 2.5 | ROZDELENIE | HOTOVO |
| 2 predlžovanie 1:00 / 1:00 | 2.6 | ROZDELENIE | HOTOVO |
| 2 rozdiel tréningu a súťaže | 2.7 | PRESUN | HOTOVO |
| 16 frekvencia testu a 11 / 22 minút | 2.6 | PRESUN | HOTOVO |
| 16 tréningové poradie cvikov | 2.7 | PRESUN | HOTOVO |
| 16 zápis opakovaní do progresu | 16.3 | PRESUN | HOTOVO |
| 3 veta o účele práce | 5.1 | PRESUN | HOTOVO |
| 3 tabuľka prác v cykle | 5.4 | PRESUN | HOTOVO |
| 3 poznámka o adaptácii | 5.2 | PRESUN | HOTOVO |
| 5.5, 5.6, 5.7 | tie isté | NOVÝ OBSAH | TODO |
| 4 úvod a tabuľka mesiacov | 15.2 | PRESUN | HOTOVO |
| 4 veta o týždennej zmene | 15.3 | PRESUN | HOTOVO |
| 8 veta o doplnkových cvikoch vo fáze | 15.2 | PRESUN | HOTOVO |
| 5 dávka sily a 70 % | 6.4 a 6.2 | ROZDELENIE | HOTOVO |
| 5 drep namiesto mŕtveho ťahu | 6.6 | PRESUN | HOTOVO |
| 5 príklad rastu váhy | 6.7 | PRESUN | HOTOVO |
| 5 tabuľka modulu | 6.8 | PRESUN | HOTOVO |
| 7 EMOM, text a tabuľka | 7.5 | PRESUN | HOTOVO |
| 6 Speed Fit, úvod | 8.7 | PRESUN | HOTOVO |
| 6 tabuľka pokusov | 8.6 | PRESUN | HOTOVO |
| 7 kardio, tri práce a druhá zóna | 9.1 a 9.2 | ROZDELENIE | HOTOVO |
| 7 šprint, tempo a tabuľky | 9.4 | PRESUN | HOTOVO |
| 8 poznámka mobility | 10.1 | PRESUN | HOTOVO |
| 9 rozcvička | 11.2 | PRESUN | HOTOVO |
| 10 ľahké kardio a masáž v cykle | 12.5 | PRESUN | HOTOVO |
| 11 poznámka výživy | 13.1 | PRESUN | HOTOVO |
| 12 poznámka psychiky | 14.1 | PRESUN | HOTOVO |
| 13 úvod a obe týždenné tabuľky | 15.6 a 15.7 | PRESUN | HOTOVO |
| 13 formulár | 15.9 | PRESUN | HOTOVO |
| 13 poznámka kalendára | 15.8 | PRESUN | HOTOVO |
| 15 tabuľka týždňov simulácie | 15.11 | PRESUN | HOTOVO |
| 15 text simulácie v aplikácii | 17.2 | PRESUN | HOTOVO |
| 14 grafy | 16.1 | PRESUN | HOTOVO |
| 14 poznámka o úprave týždňa | 16.2 | PRESUN | HOTOVO |
| 16 poznámka o porovnaní so vstupom | 18.3 | PRESUN | HOTOVO |
| Kapitola 4 celá, 3.7, 6.1, 6.5, 7.1, 8.1, 10.2–10.5, 13.2–13.8, 14.2–14.5, 17.5, 18.4–18.6 a ďalšie prázdne podkapitoly | vlastné `id` | NOVÝ OBSAH | TODO |

Čísla kapitol v odkazoch, ktoré po presune ukazovali staré číslo, sú upravené v `span.ai-change`: sila a EMOM odkazujú na kapitolu 15, formulár na kapitoly 6, 8, 7 a 15, simulácia na kapitoly 2 a 15.

Poslucháč formulára počúva `#personalizovany-plan`, lebo pôvodný selektor `#dlzka` v dokumente nebol.

## 2026-12-15 13:52 — `zaverecne-testovanie` — add

- **Miesto:** kapitola 16, blok Oficiálny popis disciplíny Gold
- **Popis:** Preklad pravidiel okruhu a šiestich cvikov Gold z IFBB. Uvedený oficiálny odkaz. Tréningové poradie cvikov v pláne ostalo. Pri špičkách na hrazdu je v zdroji rozpor visu a chodidiel na zemi, obe vety sú v texte.
- **Príkaz:** Doplň zdroj Gold z ifbb.com a prelož vysvetlenie cvikov do slovenčiny.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`zaverecne-testovanie`), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE WARNING (rozpor v oficiálnom texte pri špičkách na hrazdu), CHANGE PASS
- **ai-change:** áno, len nový blok a jedna upravená veta o poradí

## 2026-12-15 14:22 — `system-preverovania-vykonnosti-sportovca` — edit

- **Miesto:** `id` kapitoly 2 v štruktúre, HTML, architektúre, validátore a čítači plánu
- **Popis:** `vstupna-diagnostika` nahradené identifikátorom `system-preverovania-vykonnosti-sportovca`. Názov kapitoly sa nemení.
- **Príkaz:** Namiesto vstupna-diagnostika má byť system-preverovania-vykonnosti-sportovca.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE, PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie, mení sa len identifikátor

## 2026-12-15 14:20 — `vstupna-diagnostika` — edit

- **Miesto:** kapitola 2 v `structure.md` a `plan-profesional-2.html`. Oficiálny popis Gold presunutý z kapitoly 16.
- **Popis:** Kapitola 2 je Fitness Challenge ako systém testovania. Má charakteristiku disciplíny, celotelový test, výkon v cvikoch, aktívnu a regeneračnú fázu a rozdiel tréningu a súťaže. `id` ostáva `vstupna-diagnostika`.
- **Príkaz:** Pokračuj kapitolou 2, Fitness Challenge ako systém testovania.
- **Moduly:** MASTER PASS, CONTENT MAPPING RELOCATE (oficiálny popis z 16 do 2) a SINGLE pre nový rámec, PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE WARNING (rozpor pri špičkách na hrazdu ostáva), CHANGE PASS
- **ai-change:** áno, len kapitola 2

## 2026-12-15 14:15 — `uvod-filozofia` — edit

- **Miesto:** `docs/training-program/structure.md` kapitola 1 a rovnomenná sekcia v `plan-profesional-2.html`
- **Popis:** Kapitola 1 je Filozofia komplexnej fyzickej zdatnosti. Podkapitoly sú význam zdatnosti, prečo nestačí jedna schopnosť, prepojenie štyroch schopností a význam pre športovca aj bežnú populáciu. `id` ostáva `uvod-filozofia`. Veta, že plán je len pre Gold, v kapitole 1 už nie je. Je v kapitolách 15 a 16.
- **Príkaz:** Zmeň prvú kapitolu na filozofiu komplexnej fyzickej zdatnosti.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`uvod-filozofia`), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS (bez nových citácií), CHANGE PASS
- **ai-change:** áno, len nový text kapitoly 1

## 2026-12-15 13:24 — kapitoly 1–16 — relocate

- **Miesto:** `plan-profesional-2.html`. Zrušené samostatné sekcie `ucel`, `cviky`, `rozvoj`, `subezne`, `dlzka`, `pred`, `treningy`, `regeneracia`, `protokoly`.
- **Popis:** Existujúci text je v kapitolách 1–16. Úvod v 1, prehľad prác v 3, dĺžky v 4, sila v 5, Speed Fit v 6, EMOM a kardio v 7, rozcvička v 9, regenerácia v 10, cyklus a formulár v 13, progres v 14, simulácia v 15, test a zostava cvikov v 16. Kapitoly 2, 8, 11 a 12 ostali s poznámkou, lebo na ne text nebol. Veta o šesťmesačnom cykle sa nepreniesla, lebo odporuje tabuľke 1 / 2 / 3 / 4+ mesiace.
- **Príkaz:** Použiť existujúci obsah v kapitolách podľa workflow.
- **Moduly:** MASTER PASS, CONTENT MAPPING RELOCATE, PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie, znenie sa nepridávalo, len sa presunulo

## 2026-12-15 13:20 — kapitoly 1–16 — add

- **Miesto:** koniec `plan-profesional-2.html`, sekcie `uvod-filozofia` až `zaverecne-testovanie`, odkazy v obsahu
- **Popis:** Do dokumentu pribudlo 16 kapitol oficiálnej štruktúry. V každej je poznámka, čo sa má doplniť. Existujúci rozpis Gold ostal na pôvodnom mieste.
- **Príkaz:** Doplň kapitoly podľa structure.md a pri každej napíš, čo sa očakáva doplniť.
- **Moduly:** MASTER PASS, CONTENT MAPPING MULTIPLE (16 id zo structure.md), PLANNING PASS, STRUCTURE PASS (záznam v štruktúre v2), CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, len nové kapitoly a ich odkazy

## 2026-12-15 13:18 — `dlzka` — edit

- **Miesto:** tabuľka Speed Fit v `dlzka`
- **Popis:** Hlavičky hovoria, že číslo je počet opakovaní na cvik v danom pokuse. Veta nad tabuľkou vymenúva angličáky, zhyby a výpady raz.
- **Príkaz:** V tabuľke Speed Fit má byť jasné, že ide o opakovania pre daný cvik a pokus.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`dlzka`), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, len veta nad tabuľkou

## 2026-12-15 13:16 — rozloženie — edit

- **Miesto:** štýl tabuliek v `plan-profesional-2.html`
- **Popis:** Pod 700 px sa riadok tabuľky skladá do karty s názvom stĺpca nad hodnotou. Vodorovný posun tabuliek na telefóne netreba.
- **Príkaz:** Responzívne tabuľky bez horizontálneho scrollu.
- **Moduly:** MASTER PASS, CONTENT MAPPING OUT_OF_SCOPE pre text (len zobrazenie), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie

## 2026-12-15 13:14 — `dlzka` — edit

- **Miesto:** EMOM v `dlzka`
- **Popis:** Jedna tabuľka šiestich cvikov. Príklad opakovaní v sériách a veta poslednej série sú pri cviku raz, nie v každom týždni.
- **Príkaz:** Všeobecná tabuľka 6 cvikov bez opakovania vety o poslednej sérii.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`dlzka`), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno, len nadpis a tabuľka EMOM

## 2026-12-15 13:12 — celý plán v2 — edit

- **Miesto:** `plan-profesional-2.html`, všetky `ai-change`
- **Popis:** Zložené zelené zvýraznenie z textu, ktorý sa v poslednej úprave nemenil. Ďalšia zmena ho dá len na pridanú alebo prepísanú časť.
- **Príkaz:** Nezvýrazňuj zelenou text, ktorý sa neupravoval ani nepridával.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (zvýraznenie, nie presun obsahu), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** nie (zámerne zložené)

## 2026-12-15 13:10 — `dlzka` — edit

- **Miesto:** EMOM v `dlzka`
- **Popis:** Namiesto jednej spoločnej tabuľky je príkladová tabuľka pre každý cvik. Stĺpec Posledná séria má vetu len pre ten cvik.
- **Príkaz:** Tabuľka pre každý cvik a konkrétna veta v poslednej sérii.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`dlzka`), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno

## 2026-12-15 13:08 — `dlzka` — edit

- **Miesto:** tabuľka EMOM v `dlzka`
- **Popis:** Stĺpec Posledná séria s poznámkou pri každom cviku (maximum v čase alebo o koľko opakovaní viac).
- **Príkaz:** Zobraz stĺpec posledná séria.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`dlzka`), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno (blok štartu už má `ai-change`)

## 2026-12-15 13:05 — `dlzka` — add

- **Miesto:** `dlzka` (interaktívny štart), `cviky` (poradie), `subezne` deň 1, `treningy` sila / EMOM / simulácia / Speed Fit, `protokoly`
- **Popis:** Používateľ zadá maximá a štartovacie počty. Plán dopočíta 70 % sily, EMOM 5→10 minút, simuláciu 1:00→2:00 a Speed Fit 6/5/4→10/8/6 pre 1, 2 a 3 mesiace. Pri 4 a viac mesiacoch je najprv silová fáza s ľahkým kardiom a potom 3 mesiace komplexu. Angličáky sú druhé, dôvod zatiaľ len ako poznámka.
- **Príkaz:** Interaktívny plán so štartovacími počtami a príkladmi na 1, 2 a 3 mesiace.
- **Moduly:** MASTER PASS, CONTENT MAPPING MULTIPLE (`dlzka`, `treningy`, `cviky`, `subezne`, `protokoly`), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS (nahradený starý skok 15 s pri 2 mesiacoch), SOURCE WARNING (výpočet kroku je z tohto pokynu, nie z `03`), CHANGE PASS
- **ai-change:** áno

## 2026-12-15 12:26 — `cviky` — edit / remove

- **Miesto:** `ucel`, `cviky`, `rozvoj`, `dlzka`, `treningy` (simulácia, EMOM), `protokoly` Dynamika Gold
- **Popis:** Silver a Bronze odstránené. Gold je vždy šesť cvikov v danom poradí. Test predpisuje čas práce a oddychu. Počty opakovaní si cvičenec zapisuje na progres. Tabuľka „3–6 cvikov v simulácii“ je preč.
- **Príkaz:** Vymenuj všetky cviky; test určuje čas, nie počty; Silver a Bronze von.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`cviky` + súvisiace vety), PLANNING PASS, STRUCTURE PASS (h2 sekcie cviky), CONTEXT PASS, SOURCE WARNING (oprava oproti vete v `03` o raste počtu cvikov — platí pokyn používateľa), CHANGE PASS
- **ai-change:** áno

## 2026-12-15 12:22 — `cviky` — edit

- **Miesto:** tabuľky Gold, Silver, Bronze — hlavička ľavého stĺpca
- **Popis:** `Počet` → `Cvikov v simulácii`, aby nešlo o poradie ani opakovania.
- **Príkaz:** Nerozumiem číslam vľavo.
- **Moduly:** MASTER PASS, CONTENT MAPPING SINGLE (`cviky`), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS, CHANGE PASS
- **ai-change:** áno (celá tabuľka už má `ai-change`)

## 2026-12-15 12:20 — viac sekcií — add / edit

- **Miesto:** `plan-profesional-2.html` — `ucel` (prepísané), `cviky`, `rozvoj`, `subezne`, `dlzka`, `pred`, `treningy`, `regeneracia`, `protokoly`
- **Popis:** Plán v2 z `docs/03-treningovy-system.md`. Cyklus 6/4 dni, simulácia 3→6 cvikov a 1:00→2:00, sila 70–80 %, šprint a tempo rebríčky, dve rýchlosti 2/4/6 mesiacov. EMOM počty a rozcvička zámerne bez čísel. Týždenné mriežky z `07` sa neprepisovali. UI farieb grafov sa do plánu nedávalo.
- **Príkaz:** Aplikuj `docs/03-treningovy-system.md` do plánu v2 cez workflow.
- **Moduly:** MASTER PASS, CONTENT MAPPING MULTIPLE (jednoznačné sekcie v2, bez novej hlavnej kapitoly), PLANNING PASS (podsekcie `subezne`/`treningy` zosúladené s podkladom), STRUCTURE PASS, CONTEXT PASS, SOURCE WARNING (produktová metodika v `03`, nie externá štúdia; mriežky 07 mimo tohto kroku), CHANGE PASS
- **ai-change:** áno

## 2026-12-15 12:12 — `ucel` — nový obsah

- **Miesto:** `apps/marketing/plan-profesional-2.html` — úvodný blok + sekcia `ucel`
- **Popis:** Prvý text plánu v2 od nuly. Úroveň 3, elitný cieľ (sila, objem, rýchlosť, dynamika, vytrvalosť), Gold a formát testu 11–22 min. Tri okná prípravy len odkázané, nie rozpísané.
- **Príkaz:** Áno — začať sekciou Účel.
- **Moduly:** MASTER PASS, CONTENT MAPPING PASS (`ucel`), PLANNING PASS, STRUCTURE PASS, CONTEXT PASS, SOURCE PASS (tvrdenia zo zadania používateľa, bez cudzieho HTML), CHANGE PASS
- **ai-change:** áno