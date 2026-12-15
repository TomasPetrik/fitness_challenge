# Štruktúra: Plán pre profesionálov (v2)

> **Legacy HTML export.** Oficiálna štruktúra celého personalizovaného programu je [`docs/training-program/structure.md`](../../docs/training-program/structure.md). Obsahová mapa: [`docs/ai-control-system/CONTENT_ARCHITECTURE.md`](../../docs/ai-control-system/CONTENT_ARCHITECTURE.md).

V `plan-profesional-2.html` je teraz poradie **16 kapitol** z `docs/training-program/structure.md`. Sekcie `ucel` až `protokoly` nižšie sú predchádzajúca mapa. Ich text bol presunutý do kapitol 1–16 a v HTML už nie sú samostatné.  
Keď sa dopĺňa obsah plánu (ručne alebo cez agenta), text sa **najprv skontroluje voči tejto štruktúre** a až potom sa vloží do HTML v správnej sekcii, s príslušnými triedami a `id`.

Súvisiace súbory:

| Súbor | Úloha |
| --- | --- |
| `plan-profesional-2.html` | Zdroj HTML pre web / admin / konverziu do appky — **obsah vzniká od nuly** (Builder + workflow) |
| `packages/contracts/training-plan-view.schema.json` | JSON po segmentácii pre čítač v appky |

**Zákaz:** `plan-profesional.html` sa **nepoužíva** ako zdroj textu, tabuliek ani štruktúry pre v2. Neprepisovať z neho obsah.

---

## Pravidlá overenia pred vložením obsahu

1. **Sekcia existuje** v tabuľke nižšie (`id` + `h2`). Novú sekciu treba najprv **dopísať sem**, potom pridať `<section>` do HTML a odkaz v TOC (ak `v_toc: áno`).
2. **`id` sekcie** je len `a-z` a pomlčky, zhodné s `href="#id"` v obsahu a s kapitolou v appke (`PlanChapter.id` v Go).
3. **Poradie sekcií** v HTML musí sedieť s poradím v tomto dokumente (vrátane úvodného bloku pred prvou `<section>`).
4. **Typografia** — povinné triedy:
   - odsek: `font-body-lg text-body-lg text-on-surface-variant` (bežný text) alebo `font-body-md text-body-md` v tabuľkách
   - `h1`: `font-headline-lg text-headline-lg-mobile md:text-headline-lg uppercase text-on-surface`
   - `h2` v sekcii: `font-headline-sm text-headline-sm uppercase text-on-surface`
   - `h3`: `font-headline-sm text-headline-sm uppercase` (+ `text-primary` pri protokoloch Gold/Silver/Bronze)
   - kapsy / TOC: `font-label-caps text-label-caps uppercase tracking-widest`
   - sekcia: `scroll-mt-24 flex flex-col gap-space-md` (alebo `gap-space-lg` / `gap-space-xl` podľa riadku v štruktúre)
5. **Tabuľky rozpisu**: obal `div.plan-wrap` → `table.plan-table`; hlavičky stĺpcov v `<th>`.
6. **Odkaz na tréning v appke**: `span.app-chip` s `material-symbols-outlined` (ikona play), nie čistý text.
7. **Žiadny obsah mimo schémy**: ak text nepatrí do žiadnej podsekcie, buď sa presunie do správnej podsekcie, alebo sa tu najprv doplní nová podsekcia so stavom a popisom.

### Mapovanie do appky (kapitoly)

Každá `<section id="…">` → jedna kapitola na bočnom paneli. Farba skupiny (`group`) — ako v `catalog.planChapterGroup`:

| `id` sekcie | `group` |
| --- | ---: |
| `ucel`, `piliere` | 1 |
| `cviky`, `rozvoj` | 2 |
| `subezne`, `dlzka`, `pred` | 3 |
| `treningy` | 4 |
| `regeneracia`, `vyziva`, `vybavenie` | 5 |
| `protokoly` | 6 |

---

## Povinná HTML kostra (mimo obsahu)

Vnútri `<main>`:

```text
div.max-w-7xl (kontajner)
  header (úvod — nie <section>)
    p — badge úrovne (Professional)
    h1 — názov plánu
    p — lead
    nav.toc — odkazy #id podľa stĺpca v_toc
  section#id × N — podľa tabuľky sekcií
```

---

## Úvodný blok (`intro` v appke)

| Pole | Hodnota / pravidlo | Stav |
| --- | --- | --- |
| Badge | `Professional` | návrh (`Professional · úroveň 3`) |
| `h1` | Plán pre profesionálov | návrh |
| Lead | Jedna až dve vety: výkonnostný cieľ plánu | návrh |
| TOC | Odkazy len na sekcie s `v_toc: áno` | návrh (zatiaľ len `#ucel`) |

---

## Sekcie dokumentu

Stĺpec **Stav**: `prázdne` \| `návrh` \| `hotové`  
Stĺpec **v TOC**: zobraziť v `nav.toc` na úvode.

### 1. Účel

| | |
| --- | --- |
| **id** | `ucel` |
| **h2** | Na čo tento plán je |
| **v TOC** | áno |
| **layout** | `max-w-4xl`, `gap-space-md` |
| **Stav** | návrh |

**Podsekcie (povinné bloky):**

| Typ | Nadpis / obsah |
| --- | --- |
| odsek | Úvodná veta (primárny účel) |
| `article` × 2 v `grid md:grid-cols-2` | `01` Elitná úroveň — sila, objem, rýchlosť, dynamika, vytrvalosť |
| | `02` Príprava na súťaž — súťažné štandardy, testy, periodizácia |

---

### 2. Piliere

| | |
| --- | --- |
| **id** | `piliere` |
| **h2** | Šesť pilierov |
| **v TOC** | áno |
| **layout** | `gap-space-lg`, širší layout (bez `max-w-4xl` na sekcii) |
| **Stav** | prázdne |

**Podsekcie:** 6 pilierov (sila, dynamika, vytrvalosť, … — presné názvy doplniť pri návrhu).  
Pri každom pilieri pár **Prečo ju treba** / **Keď chýba** (`h3` + odsek).

---

### 3. Cviky

| | |
| --- | --- |
| **id** | `cviky` |
| **h2** | Šesť cvikov Gold |
| **v TOC** | áno |
| **layout** | `gap-space-lg` |
| **Stav** | návrh |

**Podsekcie:** jeden zoznam šiestich cvikov Gold v pevnom poradí. Test predpisuje čas práce a oddychu, nie počet opakovaní. Silver a Bronze do tohto plánu nepatria.

---

### 4. Rozvoj pilierov

| | |
| --- | --- |
| **id** | `rozvoj` |
| **h2** | Ako sa jednotlivé piliere rozvíjajú |
| **v TOC** | áno |
| **layout** | `max-w-4xl`, `gap-space-md` |
| **Stav** | návrh |

**Obsah:** odseky a/alebo tabuľka podľa metodiky (progressia v rámci plánu).

---

### 5. Súbežný tréning

| | |
| --- | --- |
| **id** | `subezne` |
| **h2** | Ako trénovať všetko naraz |
| **v TOC** | áno |
| **layout** | `max-w-4xl`, `gap-space-lg` |
| **Stav** | návrh |

**Podsekcie (`h3`):** podľa `docs/03-treningovy-system.md` (nie model „najprv čistá sila“):

- Šesťdňový cyklus (`plan-table`)
- Posledný mesiac (`plan-table`)
- Krok raz za týždeň

---

### 6. Dĺžka prípravy

| | |
| --- | --- |
| **id** | `dlzka` |
| **h2** | Dĺžka prípravy |
| **v TOC** | áno |
| **layout** | `gap-space-md` |
| **Stav** | návrh |

**Obsah:** 1 / 2 / 3 mesiace a poznámka pre 4 a viac. Interaktívny štart (sila 70 %, EMOM, simulácia, Speed Fit) v tejto sekcii.

---

### 7. Pred tréningom

| | |
| --- | --- |
| **id** | `pred` |
| **h2** | Pred tréningom |
| **v TOC** | nie *(v referenčnom pláne chýba v TOC — v2 rozhodnúť; predvolene **nie**)*
| **layout** | `max-w-4xl`, `gap-space-md` |
| **Stav** | návrh |

**Podsekcie (`h3`):**

1. Rozcvička — v podklade `03` je len to, že zoznam cvikov aktívneho pohybu ešte nie je určený. Pás na tep tento podklad nepredpisuje.  

---

### 8. Tréningy

| | |
| --- | --- |
| **id** | `treningy` |
| **h2** | Tréningy |
| **v TOC** | áno |
| **layout** | `gap-space-xl` |
| **Stav** | návrh |

**Podsekcie (`h3`):**

| Nadpis | Typ obsahu |
| --- | --- |
| Sila | popis + príklady |
| EMOM | popis + `app-chip`; bez vymyslených počtov opakovaní |
| Simulácia súťaže | počet cvikov, práca/oddych, nohy |
| Kardio a aktívny pohyb | tri práce; rebríčky sú v `protokoly` |
| Speed Fit | 3 pokusy, oddych 3–5 min, počty 6/5/4 → 10/8/6 |

*(Týždenný rozpis: `plan-table` v tejto alebo samostatnej podsekcii — doplniť pri špecifikácii v2.)*

---

### 9. Regenerácia

| | |
| --- | --- |
| **id** | `regeneracia` |
| **h2** | Regenerácia po tréningoch |
| **v TOC** | áno |
| **layout** | `max-w-4xl`, `gap-space-md` |
| **Stav** | návrh |

---

### 10. Doplnky výživy

| | |
| --- | --- |
| **id** | `vyziva` |
| **h2** | Doplnky výživy |
| **v TOC** | áno |
| **layout** | `gap-space-md` |
| **Stav** | prázdne |

---

### 11. Vybavenie

| | |
| --- | --- |
| **id** | `vybavenie` |
| **h2** | Vybavenie pri cvičení |
| **v TOC** | áno |
| **layout** | `gap-space-lg` |
| **Stav** | prázdne |

**Podsekcie (`h3`):** obuv, magnézium, mozolníky, bandáže, oblečenie (názvy môžu byť upresnené).

---

### 12. Protokoly

| | |
| --- | --- |
| **id** | `protokoly` |
| **h2** | Príklady protokolov |
| **v TOC** | áno |
| **layout** | `gap-space-xl` |
| **Stav** | návrh |

**Podsekcie (`h3` + tabuľky / príklady):**

- Sila, ako pribúda váha  
- Dynamika, Gold  
- Svalová vytrvalosť, EMOM  
- Intervaly, šprint a tempo  

---

## Kapitoly oficiálnej štruktúry v HTML

Za sekciou `protokoly` nasleduje 16 sekcií podľa `docs/training-program/structure.md`. Každá má viditeľnú poznámku, čo sa do nej má doplniť. Praktický rozpis Gold ostáva v sekciách vyššie.

| `id` | h2 |
| --- | --- |
| `uvod-filozofia` | 1. Filozofia komplexnej fyzickej zdatnosti |
| `system-preverovania-vykonnosti-sportovca` | 2. Fitness Challenge ako systém testovania |
| `zaklady-pripravy` | 3. Základy športovej prípravy |
| `periodizacia` | 4. Periodizácia tréningového procesu |
| `silova-priprava` | 5. Silová príprava |
| `dynamika-vybuchnost` | 6. Dynamika a výbušnosť |
| `kondicna-priprava` | 7. Kondičná príprava a vytrvalosť |
| `mobilita-prevencia` | 8. Mobilita, stabilita a prevencia zranení |
| `rozcvička-priprava` | 9. Rozcvička a príprava na tréning |
| `regeneracia-unava` | 10. Regenerácia a riadenie únavy |
| `sportova-vyziva` | 11. Športová výživa |
| `psychicka-priprava` | 12. Psychická príprava |
| `personalizovany-plan` | 13. Hlavný personalizovaný tréningový plán |
| `progres-vyhodnotenie` | 14. Sledovanie progresu a priebežné vyhodnotenie |
| `sutazny-rezim` | 15. Súťažný režim a príprava na súťaž |
| `zaverecne-testovanie` | 16. Záverečné testovanie a vyhodnotenie |

---

## Zmeny štruktúry (changelog)

| Dátum | Zmena |
| --- | --- |
| 2026-12-15 | Kostra sekcií v2; `plan-profesional-2.html` prázdny. Obsah sa nepíše z `plan-profesional.html`. |
| 2026-12-15 | `subezne` a `treningy`: podsekcie podľa `docs/03-treningovy-system.md`. |
| 2026-12-15 | Za `protokoly` pribudlo 16 kapitol z `docs/training-program/structure.md` s poznámkou, čo doplniť. |

---

## Pokyn pre agenta pri dopĺňaní obsahu

0. Inicializuj [AI Control System](../../docs/ai-control-system/README.md): `validate.sh`, [CONTENT_ARCHITECTURE](../../docs/ai-control-system/CONTENT_ARCHITECTURE.md), [CONTENT_MAPPING](../../docs/ai-control-system/CONTENT_MAPPING.md), [PLANNING](../../docs/ai-control-system/PLANNING.md), workflow a `ai-change`.
1. Prečítaj túto štruktúru a identifikuj cieľovú sekciu / podsekciu (po automatickom mappingu).
2. Skontroluj, či dodaný text **patrí sem** (téma, úroveň detailu). Ak nie, navrhni presun alebo úpravu štruktúry v tomto MD.
3. Uprav HTML len v `plan-profesional-2.html`; zachovaj triedy a `id` podľa tabuliek vyššie.
4. Po väčšej zmene sekcií aktualizuj **changelog** a stĺpec **Stav** v príslušnom riadku.
5. Nepridávaj nové top-level `<section>` bez záznamu v tomto súbore.