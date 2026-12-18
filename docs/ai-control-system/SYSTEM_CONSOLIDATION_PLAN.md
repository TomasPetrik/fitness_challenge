# Plán konsolidácie riadiaceho systému PROFESIONÁL

**Dátum:** 2026-12-18  
**Fáza:** 4 prebehla 18. 12. 2026 po súhlase dokončiť zvyšok. C-04 a model 22 minút boli hotové skôr. Šablónové účely (C-10) a spory O-02 a O-05 ostávajú.  
**Čo plán nemení:** schválený model 22 minút, štyri piliere, dávky, výpočty, `id`, HTML plán, backend, databázu.

Autorita po konsolidácii ostáva tá, ktorú systém už má. Nemení sa na novú pyramídu.

| Poradie | Dokument | Autorita |
| --- | --- | --- |
| 1 | `docs/training-program/structure.md` | Názvy, poradie, čísla, `id`, metadáta kapitol |
| 2 | `CONTENT_ARCHITECTURE.md` | Ako sa téma zaraďuje. Definície neopakuje |
| 3 | `CONTENT_MAPPING.md` | Postup mapy a štyri výstupy |
| 4 | `WORKFLOW.md` | Poradie práce |
| 5 | `CONTENT_RULES.md` | Ako sa zapisuje a čo je zakázané |
| 6 | `SOURCE_INDEX.md` | Odborné zdroje a stav overenia |
| 7 | `METHODOLOGY_DECISIONS.md` | Vlastné metodické rozhodnutia (nový, až po súhlase) |
| 8 | `TERMINOLOGY.md` | Pojmy pre agenta |
| 9 | `AGENTS.md` a `.cursor/rules` | Čo načítať podľa typu úlohy |
| 10 | `plan-profesional-2.structure.md` a HTML | Odvodený index a text pre čitateľa |
| — | Legacy a zálohy | Nie sú pokyn |

## Súbory

| Súbor | Akcia | Čo a prečo |
| --- | --- | --- |
| `structure.md` | upraviť | Záverečnú tabuľku 4.0 označiť ako históriu. Doplniť jednu vetu o kroku 4.2 (kapitola 7 je znova štruktúra jednotky, regenerácia je v kapitole 9). Opraviť klamlivé čísla v účeloch (C-05) a odkazy na kapitolu 11 (C-03). `id` nemeniť. Šablóny „Rozvinúť túto časť“ v tejto vlne neprepisovať (C-10). |
| `structure.md` čísla 8.9, 9.11, dve `D.1`, úroveň kapitoly 7 | upraviť až po samostatnom súhlase | C-04 mení viditeľné čísla. Bez súhlasu sa nerobí. HTML sa v tom istom kroku nespája, kým nie je zoznam nadpisov. |
| `CONTENT_ARCHITECTURE.md` | upraviť | Pravidlo 8 (priebežný test nie je 2.4). Jedna veta: pilier nie je modul. Changelog 4.0 ostáva ako história. |
| `CONTENT_MAPPING.md` | ponechať | Sedí s postupom. |
| `CONTENT_RULES.md` | ponechať | Zápis a `ai-change` sú v poriadku. |
| `WORKFLOW.md` | upraviť | Veta o verzii 4.0 a podpore v kapitole 8 sa zmení na 4.2 a kapitolu 7. Do kroku 9 doplniť kontrolu terminológie (odkaz na `TERMINOLOGY.md`) a spustenie `validate.sh`. Nový modul sa nezakladá. |
| `WORKFLOW_RULES.md` | ponechať | Len odkaz. Validátor ho vyžaduje (C-15). |
| `PLANNING.md` | ponechať | |
| `MODULE_REGISTRY.md` | ponechať | STYLE, QUALITY, APPROVAL ostávajú vypnuté. |
| `STRUCTURE.md` | ponechať | Už je len odkaz na štruktúru. |
| `STRUCTURE_ALIGNMENT.md` | upraviť | Stavová veta na 4.2 a dátum 2026-12-18. Súbor nezlučovať, je to jedna obrazovka a majú na ňu odkazy v audite. |
| `RESTRUCTURE_MAP_18_TO_9.md` | označiť ako LEGACY | Titulok: mapa cieľovej verzie 4.0 z 16. 12. 2026, nie aktuálne zaraďovanie. Pod tabuľku tri vety, čo 4.2 zmenilo (kapitola 7, kapitola 9, výživa ostáva príloha D). Riadky mapy neprepisovať. |
| `SOURCE_INDEX.md` | upraviť | Doplniť stavy overenia k existujúcim položkám podľa poznámok, ktoré už v súbore sú. Položku Gold prepísať tak, aby neluhala o dnešnom HTML (C-02). Nové citácie nevymýšľať. Samostatný evidence register nezakladať. |
| `METHODOLOGY_DECISIONS.md` | vytvoriť | Len rozhodnutia, ktoré už v projekte sú: 22 minút, štyri piliere, delenie testu tromi alebo štyrmi, päťminútový overovací EMOM, 80 % odhadovaného 1RM ako postup programu. Znenie sa berie z existujúcej vety, nie z novej metodiky. Prázdne ID pre rozhodnutia, ktoré v textoch nie sú (pevná dávka EMOM, maximálna posledná minúta), sa nezakladajú, kým ich používateľ nediktuje. |
| `PROGRAM_CONCEPT.md` | vytvoriť | Krátky záväzný rámec, ktorý dnes žije len v zadaní: pokročilý športovec, Gold ako východisko, 22 minút, štyri piliere verzus moduly SILA / EMOM / SpeedFIT / Cardio, prenos z iných športov, šesť kategórií dôkazu. Bez opakovania kapitol. |
| `TERMINOLOGY.md` | upraviť | Pojmy zo zadania, ktoré už v štruktúre sú (sila, silová vytrvalosť, rýchlosť a dynamika, kondičná vytrvalosť, EMOM, RIR, RPE, modul, pilier). Každý pojem: kde sa definuje (`id`). SpeedFIT ako názov disciplíny v pláne; Speed Fit ako názov v produktovom `docs/02` a na obrazovke. Nezjednocovať dizajn obrazovky v tejto úlohe. |
| `STYLE_GUIDE.md` | upraviť | Odstrániť odkaz na neexistujúcu sekciu indexu. Modul ostáva vypnutý. |
| `USAGE.md` | upraviť | Príklad `piliere` nahradiť `styri-piliere`. |
| `README.md` AI Control | upraviť | Doplniť riadky: koncepcia, metodické rozhodnutia, auditové súbory, legacy. Nerozmnožovať obsah. |
| `GRAPHIFY.md` | ponechať | |
| `CONTENT_CHANGELOG.md` | ponechať | História. Pri fáze 4 pribudne jeden záznam, ak sa mení text plánu. Úprava riadiacich markdownov sa do changelogu obsahu plánu nepíše, ak sa HTML nedotkne. |
| Tri archívy architektúry | označiť ako LEGACY | Banner: verzia 4.2, nepoužívať na zaraďovanie. V legacy mape v2 jednou vetou zrušiť platnosť vnútornej tabuľky priorít. Text kapitol nemazať. |
| Zálohy `docs/training-program/backups/` | ponechať | Už sú mimo aktívnej cesty. |
| `migrate_structure_v4.py` | ponechať | Jednorazový skript. Do README nástrojov jednou vetou, že nie je validátor. |
| `validate.sh` | upraviť | Tri úzke kontroly z C-11 na aktívnych súboroch, až keď budú vety opravené. |
| `AGENTS.md` | upraviť | Cesta k Go testom. V inicializácii jeden riadok: pri obsahu plánu načítať `PROGRAM_CONCEPT.md` a `TERMINOLOGY.md`. |
| `.cursor/rules/ai-control-system.mdc` | upraviť | V bootstrap pridať `PROGRAM_CONCEPT.md`. Metodiku do always-on pravidla nevkladať celú. |
| `.cursor/rules/training-plan-builder.mdc` | upraviť | Kapitola 11 → kapitola 9 pre grafy. |
| `TRAINING_PLAN_BUILDER.md` | upraviť | „1–11“ → „1–9 a prílohy A–F“. |
| Ostatné Cursor pravidlá | ponechať | Deploy, dizajn, graphify, produktová doména sa s metodikou plánu nemiešajú. |
| `plan-profesional-2.html` | nemeniť v tejto konsolidácii | Text, dávky a výpočty sa neprepisujú. |
| `plan-profesional-2.structure.md` | ponechať | Už je 4.2. |
| `EVIDENCE_REGISTER.md` | nevytvárať | Rozšíri sa `SOURCE_INDEX.md`. |
| Skills | vytvoriť štyri | Pozri nižšie. Nespúšťajú sa samy. |

## Nové súbory, ktoré plán povoľuje

Len tieto tri, a až po súhlase:

1. `docs/ai-control-system/PROGRAM_CONCEPT.md` — záväzný rámec pre agenta.
2. `docs/ai-control-system/METHODOLOGY_DECISIONS.md` — rozhodnutia, ktoré už v textoch sú.
3. Štyri skills v `.cursor/skills/` repozitára.

Audit, táto mapa a tento plán ostávajú ako záznam fázy 1–3. Nie sú druhý workflow.

## Skills

Každý skill má rozsah, vstupy, postup, kritériá a výstup. Všeobecné zákazy (nevymýšľať citácie, nemeniť `id`, nespúšťať STYLE) sa nekopírujú. Skill odkáže na `PROGRAM_CONCEPT.md`, `SOURCE_INDEX.md` a `WORKFLOW.md`.

| Skill | Kedy | Čo nerobí |
| --- | --- | --- |
| `scientific-verification` | Používateľ požiada overiť tvrdenie alebo zdroj | Nepíše kapitolu. Neoznačí VERIFIED bez prečítaného miesta v zdroji. |
| `methodology-audit` | Používateľ požiada audit metodickej logiky | Nemeniť dávky. Rozpor označí. |
| `training-methodology` | Úprava dávky, progresie, EMOM, pilierov | Nespúšťa sa pri obyčajnom preklepe. Nepriraďuje modul k pilieru 1:1. |
| `chapter-editor` | Redakcia jednej podkapitoly | Nerobí hromadný štýl. STYLE ostáva vypnutý. Nový text dostane `ai-change` podľa `CONTENT_RULES.md`. |

## Poradie fázy 4, ak príde súhlas

1. Hierarchia: `PROGRAM_CONCEPT.md`, bannery legacy, `STRUCTURE_ALIGNMENT.md`, `RESTRUCTURE_MAP`, `WORKFLOW.md`, `AGENTS.md`, pravidlo AI Control.
2. Architektúra: pravidlo 8 a veta o pilieri a module.
3. Štruktúra a builder: klamlivé účely, odkazy na kapitolu 11, `TRAINING_PLAN_BUILDER.md`, pravidlo builderu. Číslovanie C-04 len ak je v súhlase výslovne.
4. Zdroje a rozhodnutia: stavy v `SOURCE_INDEX.md`, `METHODOLOGY_DECISIONS.md`. PDF IFBB sa otvorí len ak súhlas povie, že sa má rozdiel zapísať. Model 22 minút sa pri tom nemení.
5. Terminológia a `STYLE_GUIDE.md`, `USAGE.md`.
6. Skills.
7. `validate.sh` a `run_tests.sh`.
8. Legacy bannery, ak neboli v kroku 1.

Po každej skupine: `validate.sh` a `structure_guard_test.sh`. Go test čítača po skupine, ktorá nesiahne na HTML, netreba znova. Ak sa HTML nedotkne, test čítača ostáva posledný známy PASS z 18. 12. 2026.

## Čo súhlas musí povedať

Plán sa berie ako schválený, keď používateľ povie, že fáza 4 môže ísť podľa tohto súboru. Osobitne treba slovo áno alebo nie pri:

1. Zrovnať čísla a úrovne nadpisov (C-04), alebo to nechať na neskôr.
2. Či sa v tej istej fáze má otvoriť PDF IFBB a zapísať rozdiel voči modelu 22 minút (O-01), bez zmeny modelu.

Ostatné body sú oprava riadiacich viet, nie zmena metodiky.

## Čo ostane otvorené aj po fáze 4

- O-02 Toes to Bar a veta o chodidlách na zemi.
- O-05 položky, pri ktorých sa celé znenie nečítalo, ostanú bez stavu VERIFIED.
- Šablónové účely (C-10) sa dopĺňajú postupne pri práci na kapitole.
- Príloha E sa nenaplní celým slovníkom v tejto vlne.
- HTML plán sa neprepisuje.
