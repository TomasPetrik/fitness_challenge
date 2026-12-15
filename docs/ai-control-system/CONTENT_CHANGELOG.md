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