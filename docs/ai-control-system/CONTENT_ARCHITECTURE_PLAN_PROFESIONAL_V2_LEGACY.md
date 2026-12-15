# CONTENT ARCHITECTURE — obsahová mapa plánu pre profesionálov (v2)

> **Archív starej 12-sekciovej mapy.** Nie je zdroj pravdy a nepoužíva sa pri písaní `plan-profesional-2.html`. Platí [`docs/training-program/structure.md`](../training-program/structure.md).

**Účel:** Historická mapa tém starého exportu.  
**Nepoužívať** pri písaní `plan-profesional-2.html`. Text v2 vzniká od nuly cez TRAINING PLAN BUILDER.  
**Nesmie** meniť oficiálnu štruktúru (názvy, poradie, nové hlavné sekcie).

## Hierarchia dokumentov

| Priorita | Dokument |
| ---: | --- |
| 1 | `apps/marketing/plan-profesional-2.structure.md` — názvy, `id`, poradie, podsekcie |
| 2 | **Tento súbor** — čo kam tematicky patrí |
| 3 | `WORKFLOW.md`, `MODULE_REGISTRY.md`, … — postup |
| 4 | Graphify — technické väzby v kóde |
| 5 | `plan-profesional-2.html` — jediný text plánu v2 |

Pri rozpore platí vyšší riadok. Po zmene štruktúry na tvoj pokyn aktualizuj tento dokument a záznam v **Changelog architektúry** (dole).

**`plan-profesional.html` nie je zdroj obsahu.**

---

## Globálne pravidlá rozlišovania podobných tém

| Téma A | Téma B | Rozhodnutie |
| --- | --- | --- |
| Pilier (prečo existuje) | Rozvoj piliera (čím sa trénuje) | `piliere` = úloha a dôsledok chýbajúceho piliera; `rozvoj` = mapovanie pilier → typ tréningu / app chip |
| Typ tréningu (výklad) | Týždeň / deň v kalendári | `treningy` = čo je sila/EMOM/kardio/Speed Fit; `subezne` = ako sa kombinujú v týždni a fázach |
| Regenerácia (pilier v `piliere`) | Regenerácia po tréningoch (sekcia) | pilier = celotýždenný režim (strava, sauna…); sekcia `regeneracia` = konkrétne prostriedky po záťaži (masáž, roller…) |
| Doplnky výživy (tabuľka) | Pilier Regenerácia (strava) | `vyziva` = doplnky, dávky, fáza; pilier = rytmus stravy v regenerácii, nie detail tabuľky |
| Protokoly (progressia) | Tréningy (výklad) | `protokoly` = číselné rebríčky týždňov; `treningy` = princíp a prepojenie na app |
| Súťažné cviky | Doplnkové / izolačné cviky | Vždy `subezne` → podsekcia Súťažné a doplnkové cviky; nie do `cviky` |
| Pred tréningom | Aktivácia a mobilizácia (pilier) | `pred` = pás, rozcvička pred jednotkou; pilier = každodenná ľahká práca a mobilita v pláne |
| Dĺžka prípravy | Súbežný tréning | `dlzka` = ktorú **fázu** začať podľa času do súťaže; `subezne` = **ako** vyzerá komplexný týždeň |

---

## Šablóna položky

Každá definícia obsahuje: **Účel** · **Patrí sem** · **Témy** · **Nepatrí sem** · **Súvisiace** · **Zaradenie nového obsahu**

---

## Úvodný blok — `intro`

| | |
| --- | --- |
| **Stav definície** | COMPLETE |
| **Účel** | Orientácia: úroveň plánu (Professional), názov, výkonnostný sľub v 1–2 vetách, navigácia (TOC). |
| **Patrí sem** | Badge `Professional`, `h1` Plán pre profesionálov, lead, `nav.toc` odkazy na sekcie s `v_toc: áno`. |
| **Témy** | Kto je cieľovka (pokročilý / súťažný atlét), že plán je pre Fitness Challenge profesionálnu vetvu. |
| **Nepatrí sem** | Odborné detaily pilierov, rozpisy, tabuľky prípravy, návod na app mimo odkazu v TOC. |
| **Súvisiace** | `ucel` (hneď po úvode). |
| **Zaradenie** | Marketingové zhrnutie a TOC — nie dlhé kapitoly. |

---

## Kapitola 1 — `ucel` — Na čo tento plán je

### Podkapitola: Úvodný odsek

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Jedna veta: primárny účel plánu v celku. |
| **Patrí sem** | Zhrnutie dvoch parallel cieľov pred kartami 01/02. |
| **Témy** | Dve hlavné osi (elita + súťaž). |
| **Nepatrí sem** | Rozpis týždňa, cviky, pilierové tabuľky. |
| **Súvisiace** | Karty 01, 02. |
| **Zaradenie** | Stručný lead; detaily do kariet. |

### Podkapitola: `01` Elitná úroveň

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Vysvetliť posun z „bežného cvičenia“ na výkon atléta naprieč silou, objemom, rýchlosťou, dynamikou, vytrvalosťou. |
| **Patrí sem** | Prečo nestačí jedna vlastnosť; súťažná logika maximálneho výkonu. |
| **Témy** | Multidominancia schopností, závislosť vlastností pri súťaži. |
| **Nepatrí sem** | Konkrétne tréningové dni, tabuľky váh, zoznam cvikov. |
| **Súvisiace** | `piliere`, karta Príprava na súťaž, `rozvoj`. |
| **Zaradenie** | Motivačný / koncepčný text; metódu daj do `subezne` / `treningy`. |

### Podkapitola: `02` Príprava na súťaž

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Popísať formát disciplíny: 6 cvikov, 2 min práce, 2 min medzi cvikmi, 22 min celkom. |
| **Patrí sem** | Pravidlá súťažného formátu, na čo sa atlét pripravuje. |
| **Témy** | Časové okná, štruktúra preteku, šesť stanovišť. |
| **Nepatrí sem** | Názvy konkrétnych cvikov (→ `cviky`), progressia simulácie (→ `protokoly`). |
| **Súvisiace** | `cviky`, `protokoly` Dynamika Gold, `treningy` simulácia. |
| **Zaradenie** | Formát súťaže; techniku cviku do `cviky`. |

---

## Kapitola 2 — `piliere` — Šesť pilierov

**Stav kapitoly:** COMPLETE (názvy pilierov zosúladené s referenčným plánom a tabuľkou v `rozvoj`).

**Účel kapitoly:** Definovať šesť nosných oblastí prípravy a dôsledok, ak chýbajú.

**Patrí sem:** Úvod sekcie + šesť kariet (article), každá s badge názvom piliera, párom **Prečo ju treba** / **Keď chýba**.

**Nepatrí sem:** Týždenný rozpis, tabuľky váh, návod na EMOM, zoznam doplnkov.

**Súvisiace:** `rozvoj`, `treningy`, `regeneracia`, `piliere`↔`vyziva` cez pilier Regenerácia.

### Podkapitola: Pilier — Sila

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Rezerva na opakovanie pod únavou v 2-min úseku. |
| **Témy** | Max sila vs séria, technika pri únave, váha. |
| **Nepatrí sem** | Progresia kg (→ `protokoly` Sila). |
| **Zaradenie** | Koncept; „čím sa rozvíja“ → `rozvoj` riadok Sila. |

### Podkapitola: Pilier — Dynamika

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Rýchlosť opakovaní v časovom okne, tempo súťaže. |
| **Nepatrí sem** | Tabuľka Gold simulácie (→ `protokoly`). |
| **Zaradenie** | Koncept rýchlosti v sérii. |

### Podkapitola: Pilier — Svalová vytrvalosť

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Udržať počet opakovaní počas 2 minút pod únavou. |
| **Nepatrí sem** | Počty opakovaní EMOM (→ `protokoly` EMOM). |
| **Zaradenie** | Koncept lokálnej vytrvalosti v stanovišti. |

### Podkapitola: Pilier — Kondícia

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Obnova medzi stanovišťami (2 min oddych), dýchací systém. |
| **Nepatrí sem** | Detaily intervalov (→ `treningy` Kardio, `protokoly` intervaly). |
| **Zaradenie** | Medzistanovišťový oddych a tep. |

### Podkapitola: Pilier — Aktivácia a mobilizácia

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Ľahká každodenná práca, rozsah kĺbov pre súťažné dráhy. |
| **Nepatrí sem** | Kompletná rozcvička pred tréningom (→ `pred` Rozcvička). |
| **Zaradenie** | Denný rytmus okrem ťažkých dní. |

### Podkapitola: Pilier — Regenerácia (v pilieroch)

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Celotýždenný režim: strava, doplnky, sauna, masáž, otužovanie — aby šiel ďalší tréning. |
| **Nepatrí sem** | Tabuľka doplnkov (→ `vyziva`); detail masáže v deň X (→ sekcia `regeneracia`). |
| **Zaradenie** | Filozofia regenerácie; konkrétny rozpis podľa dňa môže byť v `regeneracia`. |

---

## Kapitola 3 — `cviky` — Šesť cvikov v každej úrovni

**Účel:** Stanoviť súťažnú sestavu Gold / Silver / Bronze a vysvetliť dvojité hodnotenie náročnosti (sila vs kyslík).

### Podkapitola: Úvod sekcie (odseky pred Gold)

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Patrí sem** | Poradie cvikov, význam dvoch známok, stupnica náročnosti, poznámka o testoch atlétov. |
| **Nepatrí sem** | Postup tréningu týchto cvikov (→ `treningy`). |

### Podkapitola: Gold

| | |
| --- | --- |
| **Stav** | COMPLETE (obsah cvikov sa dopĺňa podľa referenčného vzoru) |
| **Účel** | Šesť súťažných cvikov najvyššej úrovne s popisom / obrázkom. |
| **Témy** | Názvy cvikov, náročnosť sila/kyslík, technické poznámky. |
| **Nepatrí sem** | Progressia simulácie (→ `protokoly` Dynamika Gold). |
| **Zaradenie** | Jeden cvik = jeden blok; nový cvik len ak už je v schválenej sestave úrovne. |

### Podkapitola: Silver / Bronze

| | |
| --- | --- |
| **Stav** | COMPLETE (rovnaká logika ako Gold) |
| **Účel** | Nižšie úrovne tej istej disciplíny, 6 cvikov každá. |
| **Zaradenie** | Nepreplývať cviky medzi úrovňami bez explicitného rozhodnutia. |

**Príklad vhodného obsahu:** „Zhyb nadhmatom — sila veľmi vysoká, kyslík nízky“ + vizuál.  
**Príklad nevhodného:** Týždenný EMOM rozpis.

---

## Kapitola 4 — `rozvoj` — Ako sa jednotlivé piliere rozvíjajú

| | |
| --- | --- |
| **Stav definície** | COMPLETE |
| **Účel** | Jedna tabuľka: pilier → primárny typ tréningu v appke (`app-chip`). |
| **Patrí sem** | Úvod (komplexný vs silová fáza) + `plan-table` Pilier / Čím sa rozvíja. |
| **Témy** | Silový tréning, Gold simulácia, EMOM, kardio intervaly, ľahký deň, regeneračný režim. |
| **Nepatrí sem** | Dôvody prečo pilier existuje (→ `piliere`); číselná progressia (→ `protokoly`). |
| **Súvisiace** | `piliere`, `treningy`, `subezne`. |
| **Zaradenie** | Nový riadok tabuľky len ak pribudne schválený pilier v štruktúre (inak zakázané). |

---

## Kapitola 5 — `subezne` — Ako trénovať všetko naraz

### Podkapitola: Najprv sila, potom komplex

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Variant A: 2–3 mesiace čistej sily, potom komplexný týždeň. |
| **Nepatrí sem** | Detail silového tréningu (→ `treningy` Sila). |

### Podkapitola: Komplex od začiatku

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Variant B: všetky domény od prvého týždňa pri krátkom okne. |
| **Súvisiace** | `dlzka` riadok 2–4 mesiace a 2 a menej. |

### Podkapitola: Súťažné cviky a doplnkové cviky

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Kedy povolené doplnkové / izolačné cviky; kedy len súťažná šestica. |
| **Témy** | Druhá práca po tréningu, obdobie 2–3 mesiace pred súťažou. |
| **Nepatrí sem** | Zoznam doplnkových cvikov ako katalóg (patria len ako príklady: biceps). |

### Podkapitola: Týždeň komplexného plánu

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | `plan-table` Deň / Tréning; úpravy posledný mesiac pred súťažou. |
| **Témy** | Poradie sila+Speed Fit+šprint, EMOM+tempo, ľahké kardio, simulácia, voľno. |
| **Nepatrí sem** | Výklad čo je EMOM (→ `treningy`); fáza prípravy podľa mesiacov (→ `dlzka`). |
| **Súvisiace** | `treningy`, `dlzka`. |

---

## Kapitola 6 — `dlzka` — Dĺžka prípravy

| | |
| --- | --- |
| **Stav definície** | COMPLETE |
| **Účel** | Výber vstupnej fázy podľa času do súťaže (nie návrh vlastného plánu od nuly). |
| **Patrí sem** | Tabuľka: 4+ mesiacov / 2–4 mesiace / 2 a menej + vysvetlenie prepnutia na komplex. |
| **Témy** | Kedy čistá sila, kedy komplex, krok simulácie (5 s vs 15 s). |
| **Nepatrí sem** | Detail jedného tréningu; kalendár app (→ produkt `plan-scheduler.md` je technické zadanie, nie obsah plánu). |
| **Súvisiace** | `subezne`, `protokoly`. |
| **Zaradenie** | Nový riadok tabuľky = zmena koncepcie — len po tvojom súhlase a úprave štruktúry. |

**Podkapitoly:** V oficiálnej štruktúre nie sú samostatné `h3`; tematické riadky tabuľky = logické podcelky.

---

## Kapitola 7 — `pred` — Pred tréningom

### Podkapitola: Pás na tep

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Kedy nasadiť HR pás, kompatibilita, odkaz do app (`app-chip`). |
| **Nepatrí sem** | Interpretácia zón (→ `treningy` Kardio). |

### Podkapitola: Rozcvička

| | |
| --- | --- |
| **Stav** | PARTIAL — **NEEDS CLARIFICATION** pre video / presný obsah rozcvičky |
| **Účel** | Komplexná rozcvička pred každou jednotkou; prepojenie na video v app. |
| **Patrí sem** | Popis rozsahu, placeholder na video. |
| **Nepatrí sem** | Denná mobilizácia piliera (→ pilier Aktivácia). |
| **Potrebné rozhodnutie** | Formát videa, dĺžka, či jedna univerzálna vs varianta podľa dňa. |

---

## Kapitola 8 — `treningy` — Tréningy

### Podkapitola: Sila

| | |
| --- | --- |
| **Stav** | COMPLETE (rozšírený výklad môže doplniť `.fill`) |
| **Účel** | Štruktúra silového dňa: cviky, série, % max, progresia váhy, šprint po sile. |
| **Nepatrí sem** | Tabuľka kg týždeň po týždni (→ `protokoly`). |

### Podkapitola: EMOM

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Druhý deň komplexu, 6 cvikov, opakovania/min, posledná séria, tempo po EMOM. |

### Podkapitola: Kardio

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Tri typy: šprint, tempo, ľahké kardio — kedy v týždni a logika. |
| **Nepatrí sem** | Číselné tabuľky progresie (→ `protokoly` Intervaly). |

### Podkapitola: Sprint, Speed Fit

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Speed Fit raz týždenne za silou, trať 3×10, čas. |

### Podkapitola: Týždenný rozpis v sekcii Tréningy

| | |
| --- | --- |
| **Stav** | **NEEDS CLARIFICATION** |
| **Poznámka** | Štruktúra v2: „`plan-table` v tejto alebo samostatnej podsekcii — doplniť pri špecifikácii v2.“ Referenčný plán má týždeň pod `subezne`. |
| **Potrebné rozhodnutie** | Či duplikovať/skrítiť týždeň v `treningy`, alebo ponechať len v `subezne`. **Do rozhodnutia:** nový týždenný rozpis mapuj na `subezne` → Týždeň komplexného plánu. |

---

## Kapitola 9 — `regeneracia` — Regenerácia po tréningoch

| | |
| --- | --- |
| **Stav definície** | PARTIAL — **NEEDS CLARIFICATION** |
| **Účel** | Konkrétne metódy po záťaži: masáž, sauna, červené svetlo, strečing, foam roller — frekvencia a deň. |
| **Patrí sem** | Zoznam prostriedkov + budúci rozpis (referencia má `.fill`). |
| **Nepatrí sem** | Pilier regenerácia celku (→ `piliere`); doplnky (→ `vyziva`). |
| **Potrebné rozhodnutie** | Finálna štruktúra dní / tabuľka vs odseky. |

**Oficiálne podkapitoly v štruktúre:** žiadne — obsah na úrovni sekcie.

---

## Kapitola 10 — `vyziva` — Doplnky výživy

| | |
| --- | --- |
| **Stav definície** | PARTIAL — tabuľka má riadky, hodnoty **doplním** v referencii |
| **Účel** | Prehľad doplnkov: dávka / hmotnosť, načasovanie, fáza prípravy. |
| **Patrí sem** | `plan-table` s doplnkami (kreatín, proteín, …). |
| **Nepatrí sem** | Všeobecný jedálniček; magnézium na ruky (→ `vybavenie`). |
| **Zaradenie** | Nový riadok = nový doplnok v schválenej tabuľke; odborné tvrdenia SOURCE CONTROL. |
| **Potrebné rozhodnutie** | Vyplnenie dávok a fáz (obsahová práca, nie štruktúra). |

---

## Kapitola 11 — `vybavenie` — Vybavenie pri cvičení

### Podkapitoly (oficiálne z referencie)

| Podkapitola | Stav |
| --- | --- |
| Ľahká obuv s nízkou podrážkou | COMPLETE |
| Magnézium na ruky | COMPLETE |
| Mozolníky | COMPLETE |
| Bandáže na kolená | COMPLETE |
| Oblečenie | COMPLETE |

**Účel kapitoly:** Výbava pri tréningu a súťaži, nie domáca regenerácia.

**Nepatrí sem:** HR pás (→ `pred`); doplnky perorálne (→ `vyziva`).

---

## Kapitola 12 — `protokoly` — Príklady protokolov

**Úvod sekcie:** COMPLETE — dva mesiace vs dlhšia príprava, štartovacia váha 70 %, krok kotúčov.

### Podkapitola: Sila, ako pribúda váha

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Tabuľka týždňov 1, 2, 8 — zhyb, dip, mŕtvy ťah/drep; pravidlá sérií. |

### Podkapitola: Dynamika, Gold

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Simulácia: cviky, práca/oddych, trvanie, nohy — týždne 1, 2, 8. |

### Podkapitola: Svalová vytrvalosť, EMOM

| | |
| --- | --- |
| **Stav** | PARTIAL — presné opakovania **doplním** v referencii |
| **Potrebné rozhodnutie** | Vyplnenie čísel do tabuľky (obsah, nie nová podkapitola). |

### Podkapitola: Intervaly, šprint a tempo

| | |
| --- | --- |
| **Stav** | COMPLETE |
| **Účel** | Progresia šprintových a tempových okien + odkaz na Progres v app. |

---

## Návrhy mimo oficiálnej štruktúry (neplatia automaticky)

| Návrh | Status |
| --- | --- |
| Samostatná `h3` Týždeň v `treningy` | Čaká na rozhodnutie (viď NEEDS CLARIFICATION vyššie) |
| Podkapitoly v `regeneracia` | Čaká na rozhodnutie o forme rozpisu |
| Nová hlavná sekcia | Zakázané bez úpravy `plan-profesional-2.structure.md` |

---

## Changelog architektúry

| Dátum | Zmena |
| --- | --- |
| 2026-12-15 | Prvý obsahový mapovací dokument podľa `plan-profesional-2.structure.md` a referencie `plan-profesional.html` |

---

## Synchronizácia so štruktúrou

Automatická kontrola: `tools/ai-control/validate.sh` (zhoda `id` sekcií).  
Po zmene štruktúry na tvoj pokyn: aktualizuj tento súbor a riadok v changelogu vyššie.