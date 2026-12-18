# Register odborných zdrojov

SOURCE CONTROL používa tento súbor ako prvý krok. Ak záznam chýba, stav je **NEEDS SOURCE**. Overenie ide externým dôveryhodným zdrojom a až potom sa sem dopíše záznam s reálnym odkazom.

## Formát položky

```markdown
### Krátky kľúč pojmu

- **Tvrdenie v programe:** čo sme napísali
- **Zdroj:** autor, rok, názov — URL alebo DOI (len skutočné)
- **Poznámka:** rozsah platnosti, obmedzenia
- **Stav:** VERIFIED | PARTIALLY VERIFIED | INDIRECT EVIDENCE | UNVERIFIED | PRACTICAL METHODOLOGY | NEEDS SOURCE
```

Stav `VERIFIED` patrí len tvrdeniu, ktorého znenie je v citovanom mieste priamo. Poznámka „text sa podľa zdroja neprepisoval“ alebo „plné znenie sa nečítalo“ stav `VERIFIED` vylučuje.

## Zakázané

Vymýšľané štúdie, autori, DOI, percentá „zo štúdie“ bez odkazu.

## Existujúce odkazy v projekte

| Oblasť | Kde |
| --- | --- |
| Metodika testov a tréningov (produkt) | `docs/03-treningovy-system.md` |
| Tabuľky prípravy | `docs/07-priklady-planov.md` |
| Upozornenie na citácie na webe | `docs/web/obsah-stranky.md` (bez vymyslených štúdií) |

## Položky registeru

### Tituly a rekordy MS IFBB Fitness Challenge 2026 v 1.1

- **Tvrdenie v programe:** 1.1, tri tituly majstra sveta a tri svetové rekordy v roku 2026.
- **Zdroj:** IFBB, výsledky MS Fitness Challenge 2026, Gold Individual — https://ifbb.com/wp-content/uploads/2026/01/ifbb-fitness-challenge-world-championships-2026-results.pdf#page=1
- **Zdroj:** IFBB, výsledky MS november 2026, SpeedFIT Individual — https://ifbb.com/wp-content/uploads/2026/01/Results_World-Championships-Fitness_Challenge_november_2026.pdf#page=5
- **Zdroj:** IFBB, výsledky MS november 2026, Gold Mixed Couples — https://ifbb.com/wp-content/uploads/2026/01/Results_World-Championships-Fitness_Challenge_november_2026.pdf#page=14
- **Zdroj:** SAFKST, príspevok o svetových rekordoch a zlate MS 2026 — https://www.facebook.com/SAFKSTOFFICIAL/posts/svetov%C3%A9-rekordy-a-zlato-ifbb-fitness-challenge-majstrovstv%C3%A1-sveta-2026-fitness-c/1447839687474761/
- **Zdroj:** SITA, tri svetové rekordy z MS — https://sita.sk/slovaci-sa-z-ms-v-santa-susanne-vracaju-s-21-medailami-a-tromi-svetovymi-rekordmi/
- **Zdroj:** Instagram (imginn), záznam z MS — https://imginn.com/p/DfLaoyMDOj8/
- **Poznámka:** odkazy od autora programu. Tituly podľa oficiálnych výsledkov IFBB; rekordy podľa SAFKST, SITA a sociálneho záznamu. Pri rozporoch platí oficiálna výsledková listina IFBB.
- **Stav:** PARTIALLY VERIFIED

### Porovnávacia tabuľka dôrazu v 1.5

- **Tvrdenie v programe:** tabuľka v 1.5 priraďuje disciplínam stupeň dôrazu na silu, silovú vytrvalosť, rýchlosť a dynamiku a kondičnú vytrvalosť.
- **Zdroj:** HYROX Singles Rulebook 2025/26, CrossFit 10 Physical Skills, IPF Technical Rules 2026, IWF The Two Lifts, IFBB Fitness Challenge Rules 2026. Adresy sú tie isté ako pri texte 1.5.
- **Poznámka:** pravidlá opisujú disciplíny, cviky, limity a hodnotenie. Stupne vysoký, stredný a nižší sú moje odborné porovnanie, nie oficiálna klasifikácia týchto organizácií a nie laboratórne meranie.
- **Stav:** PRACTICAL METHODOLOGY

### Význam zdatnosti v športoch a rozdiel Gold a SpeedFIT

- **Tvrdenie v programe:** 1.5, Gold je šesť cvikov na maximum platných opakovaní v limite; zhyby a kľuky na bradlách bez švihu a kippingu; pri Toes to Bar je povolený mierny švih. SpeedFIT je individuálne tri stanovištia, Devil Press, Pull-Ups a Lunges, desať opakovaní, rozhoduje čas.
- **Zdroj:** IFBB, Fitness Challenge Rules 2026 — https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf
- **Zdroj:** IFBB, SpeedFIT Fitness Challenge Rules 2026 — https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf
- **Poznámka:** dokumenty sú podľa zadania. Vety sa pri zápise neporovnávali s každým riadkom PDF.

- **Tvrdenie v programe:** 1.5, HYROX je osem kilometrov behu striedaných s ôsmimi stanovišťami.
- **Zdroj:** HYROX, Singles Rulebook, Season 2025/26 — https://hyrox.com/wp-content/uploads/2025/06/25_26-Singles-Rulebook_en_R1.pdf

- **Tvrdenie v programe:** 1.5, CrossFit spája silu, gymnastické prvky, rýchlosť, dynamiku a vytrvalosť.
- **Zdroj:** CrossFit, What Is Fitness? Part 1: 10 Physical Skills — https://www.crossfit.com/essentials/what-is-fitness-lecture-10-physical-skills

- **Tvrdenie v programe:** 1.5, silový trojboj je drep, tlak na lavičke a mŕtvy ťah.
- **Zdroj:** IPF, Technical Rule Book 2026 — https://www.powerlifting.sport/rules/codes/info/technical-rules

- **Tvrdenie v programe:** 1.5, vzpieranie je trh a nadhod.
- **Zdroj:** IWF, The Two Lifts — https://iwf.sport/weightlifting_/the-two-lifts/
- **Stav:** PARTIALLY VERIFIED

### Komplexný rozvoj svalových skupín

- **Tvrdenie v programe:** 1.4, schopnosti sa rozvíjajú spoločne a tréning zahŕňa hornú aj dolnú časť tela, stred tela, úchop a stabilizáciu.
- **Zdroj:** U.S. Department of Health and Human Services, Physical Activity Guidelines for Americans, 2. vydanie (2018), strana 30 — https://www.cdc.gov/physical-activity/media/pdfs/Physical_Activity_Guidelines_2nd_edition.pdf#page=30
- **Poznámka:** strana 30 je podľa zadania. Text odsekov sa podľa PDF neprepisoval.
- **Stav:** UNVERIFIED

### Štyri piliere programu PROFESIONÁL

- **Tvrdenie v programe:** 1.3, štyri oblasti sú sila, silová vytrvalosť, rýchlosť a dynamika, kondičná vytrvalosť.
- **Zdroj:** ACSM, Guidelines for Exercise Testing and Prescription, 12. vydanie, výňatok — https://www.acsm.org/wp-content/uploads/2025/03/GETP12_excerpt.pdf#page=4
- **Poznámka:** v popupe ako odborné členenie fyzickej zdatnosti. Strana 4 je podľa zadania. Odsek sa podľa PDF neprepisoval.

- **Zdroj:** Australian Sports Commission, Strength and Conditioning for Sport — https://www.ausport.gov.au/clearinghouse/evidence/strength-and-conditioning
- **Poznámka:** v popupe ako oblasti športovej prípravy.

- **Zdroj:** ACSM, The Components of Physical Fitness (2026) — https://pubmed.ncbi.nlm.nih.gov/42350265/
- **Poznámka:** v popupe ako aktualizovaný model zložiek. Záznam PubMed je podľa zadania. Plné znenie článku sa pri zápise nečítalo.
- **Stav:** PRACTICAL METHODOLOGY

### Zložky telesnej zdatnosti

- **Tvrdenie v programe:** 1.2, komplexná fyzická zdatnosť ako spojenie sily, silovej vytrvalosti, rýchlosti, výbušnosti a kondície.
- **Zdroj:** ACSM, Guidelines for Exercise Testing and Prescription, výňatok 12. vydania — https://www.acsm.org/wp-content/uploads/2025/03/GETP12_excerpt.pdf#page=4
- **Poznámka:** v popupe je uvedené ako odborné vymedzenie zložiek telesnej zdatnosti. Strana 4 je podľa zadania. Text odseku sa tomuto zdroju neprepisoval.
- **Stav:** UNVERIFIED

### Definícia telesnej zdatnosti

- **Tvrdenie v programe:** 1.2, tá istá veta o komplexnej fyzickej zdatnosti.
- **Zdroj:** U.S. Department of Health and Human Services, Physical Activity Guidelines for Americans, 2. vydanie — https://www.cdc.gov/physical-activity/media/pdfs/Physical_Activity_Guidelines_2nd_edition.pdf#page=107
- **Poznámka:** v popupe je uvedené ako definícia telesnej zdatnosti a jej zložiek. Strana 107 je podľa zadania.
- **Stav:** UNVERIFIED

### Charakteristika Fitness Challenge

- **Tvrdenie v programe:** 1.2, disciplína preveruje pripravenosť šiestimi cvikmi.
- **Zdroj:** IFBB, About Fitness Challenge — https://ifbbfitnesschallenge.com/about-fitness-challenge
- **Poznámka:** charakteristika disciplíny. Technické pravidlá stanovišť ostávajú pri https://ifbb.com/rules-ifbb-fitness-challenge
- **Stav:** PARTIALLY VERIFIED

### Disciplína Gold, Fitness Challenge

- **Tvrdenie v programe:** šesť stanovišť, 2 minúty maximálnych opakovaní a 2 minúty na výmenu; technika a váhy cvikov Gold.
- **Zdroj:** IFBB, Rules IFBB Fitness Challenge, máj 2024, platné od 30. júna 2024 — https://ifbb.com/rules-ifbb-fitness-challenge
- **Poznámka:** pri cviku špičky na hrazdu zdroj súčasne opisuje vis a vetu, že chodidlá ostávajú na zemi. Plán učí vis a dotyk hrazdy. Vetu o chodidlách na zemi neučí. Rozhodnutie 18. 12. 2026, MD-07. Poradie cvikov v tréningovom pláne nie je súťažné poradie stanovišť. Schválený súťažný model programu je 22 minút: 6 × 2 minúty práce a 5 × 2 minúty oddychu medzi cvikmi. Po poslednom cviku sa ďalší oddych nezapočítava. Rovnaký model je v pláne, v `docs/02-discipliny.md` a v účele kapitoly 2. Tréningový postup 1:00 / 1:00 pri šiestich cvikoch trvá približne 11 minút. Model, ktorý by započítal aj oddych po poslednom cviku, sa v programe nepoužíva. Rozhodnutie 18. 12. 2026.
- **Stav:** PRACTICAL METHODOLOGY

### Tréningový systém prípravy

- **Tvrdenie v programe:** cyklus, sila 70–80 %, simulácia 1:00–2:00, krok 5 s / 15 s, intervalové rebríčky.
- **Zdroj:** produktová metodika v `docs/03-treningovy-system.md` (nie externá štúdia).
- **Poznámka:** týždenné mriežky 2/4/6 mesiacov sú v `docs/07-priklady-planov.md` a do plánu v2 sa z tohto kroku neprepisujú. EMOM počty a zoznam rozcvičky podklad zámerne nedáva.
- **Stav:** PRACTICAL METHODOLOGY

### Vstupné testovanie – odhad 1RM z 3–5RM a 80 % záťaž (4.2.A)

- **Tvrdenie v programe:** tabuľka 3RM / 4RM / 5RM ako 93 / 90 / 87 % z 1RM; odhad 1RM zo submaximálneho testu; východisková silová záťaž 80 % odhadovaného 1RM.
- **Zdroj:** NSCA – Training Load Chart — https://sapiensmoves.com/wp-content/uploads/2021/08/nsca_training_percentage-load_chart-1.pdf
- **Zdroj:** Kravitz L. et al., Prediction of 1 Repetition Maximum in High-School Power Lifters, J Strength Cond Res (2003) — https://pubmed.ncbi.nlm.nih.gov/12580673/
- **Zdroj:** LeSuer D. A. et al., The Accuracy of Prediction Equations for Estimating 1-RM Performance in the Bench Press, Squat, and Deadlift, J Strength Cond Res (1997) — https://paulogentil.com/pdf/The%20Accuracy%20of%20Prediction%20Equations%20for%20Estimating%201-RM%20Performance%20in%20the%20Bench%20Press%2C%20Squat%2C%20and%20Deadlift.pdf
- **Zdroj:** ACSM, Resistance Training Prescription for Muscle Function, Hypertrophy, and Physical Performance in Healthy Adults (2026) — https://pubmed.ncbi.nlm.nih.gov/41843416/
- **Poznámka:** percentá 3–5RM sú orientačný odhad podľa NSCA chartu, nie namerané 1RM. Kravitz a LeSuer sa týkajú predikcie pri drepe a mŕtvom ťahu (LeSuer aj bench press); zhyby a dipy v nich nie sú. Pri zhyboch a dipoch sa do výpočtu berie telesná hmotnosť plus prídavok a v pláne ostáva len prídavné závažie — to je postup programu nad rámec týchto štúdií. 80 % odhadovaného 1RM nadväzuje na ACSM pri rozvoji sily. Delenie maximálneho počtu opakovaní tromi alebo štyrmi pre EMOM je metodické pravidlo programu PROFESIONÁL, nie citácia týchto zdrojov.
- **Stav:** PARTIALLY VERIFIED
