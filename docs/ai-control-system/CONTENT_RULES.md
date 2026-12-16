# Pravidlá obsahu a zmien

## Hierarchia pri zaradení obsahu

1. `docs/training-program/structure.md` — `id`, hierarchia (kapitola / podkapitola / podpodkapitola), účel, hranice, pravidlá zaraďovania  
2. `CONTENT_ARCHITECTURE.md` — postup zaraďovania, nie druhá štruktúra  
3. `plan-profesional-2.structure.md` — odvodený HTML index  
4. Tento súbor a workflow — ako zapisovať  

## Rozsah súborov

| Súbor | Úloha |
| --- | --- |
| `apps/marketing/plan-profesional-2.html` | **Jediný** cieľový súbor na nový obsah v2 |
| `docs/training-program/structure.md` | Jediná štruktúra (zmena kapitol len na výslovný pokyn) |
| `apps/marketing/plan-profesional-2.structure.md` | Odvodený index sekcií HTML |
| `apps/marketing/plan-profesional.html` | Nepoužívať ako zdroj textu pre v2 |
| `docs/ai-control-system/CONTENT_CHANGELOG.md` | Evidencia každej AI zmeny obsahu |

Produktové poznámky `docs/01`–`08` nie sú automaticky súčasťou tohto workflow, pokiaľ používateľ výslovne nepožiada o iný rozsah.

## Nadpisy v `plan-profesional-2.html`

- **Kapitola:** `section[id]` + `h2` (text môže byť v `div.section-title-row` s príslušenstvom, napr. žltá značka).
- **Podkapitola:** `h3[id="…-NN"]` s číslom `X.Y` v texte nadpisu.
- **Podpodkapitola:** ďalší `h3[id]` s číslom `X.Y.Z` (v HTML zostáva `h3`, nie `h4`), zaradený pod skupinovú podkapitolu `X.Y` v obsahu aj v úvode (TOC). Príklad: 3.2 Technika cvikov (`referencne-cviky-08`) a 3.2.1–3.2.6 (`referencne-cviky-01` až `06`).
- Stav prázdnej časti v úvode: červená / zelená podľa obsahu pod príslušným nadpisom, vrátane vnorenej úrovne.

## Zelené zvýraznenie (CHANGE CONTROL)

### HTML plán

Pred novou úpravou **zo súboru zlož všetky staré `ai-change`**. Zelená platí len pre text, ktorý táto úprava pridala alebo prepísala.

Reštrukturalizácia schválená 16. 12. 2026 (verzia štruktúry 3.0) je výnimka: trieda `ai-change` sa pri nej nevkladá. Platí len pre túto úlohu. Ďalší nový text ju dostane znova.

Triedu dávaj na konkrétny odsek, vetu (`span`) alebo novú tabuľku. Nedávaj ju na rodiča, v ktorom ostal nezmenený text, lebo sa zafarbí celý blok.

Použi triedu **`ai-change`**:

```html
<p class="font-body-lg text-body-lg text-on-surface-variant ai-change">
  Celý nový odsek.
</p>

<p class="font-body-lg text-body-lg text-on-surface-variant">
  Pôvodný text
  <span class="ai-change">iba nová vložená časť</span>
  pokračovanie bez zvýraznenia.
</p>

<h3 class="font-headline-sm text-headline-sm uppercase text-primary ai-change">Nová podkapitola</h3>
```

Štýl v `plan-profesional-2.html` (web + zdroj):

```css
.ai-change{background:rgba(34,197,94,.28);box-decoration-break:clone;-webkit-box-decoration-break:clone}
```

### Aplikácia (natívny čítač)

Backend (`catalog.BuildPlanView`) mapuje:

- `p.ai-change`, nadpisy s `ai-change` → blok s `highlight: true`
- `span.ai-change` → inline časť `type: "change"`

Flutter reader zobrazí zelené pozadie. Po vydaní backendu je potrebný deploy API (pozri `.cursor/rules/deploy-backend.mdc`).

### Markdown (mimo HTML plánu)

Ak raz bude obsah v `.md`, použij inline HTML:

`<span class="ai-change" style="background:rgba(34,197,94,.28)">text</span>`

## Žltý štítok zdroja (SOURCE CONTROL)

Platí, keď odsek cituje zdroj s adresou na webe. Pravidlo je vo [WORKFLOW.md](WORKFLOW.md), fáza 6.

Na koniec odseku, nie do samostatnej vety:

```html
<span class="source">
  <button type="button" class="source-label" aria-expanded="false" aria-controls="source-id">zdroj</button>
  <a class="source-pop" id="source-id" href="https://priklad.sk/cesta" target="_blank" rel="noopener noreferrer" hidden>Názov zdroja, rok.</a>
</span>
```

Štítok je žltý. Klik na neho ukáže popup pri štítku. Klik na riadok v popupe otvorí jeho `href`. Viac zdrojov k jednému odseku je jeden štítok a v popupe viac odkazov. `id` popupu je v celej stránke len raz. Nový štítok v tejto úprave dostane `ai-change`. Text názvu zdroja, ak už v pláne bol, nie.

## Evidencia (minimálny záznam)

Každá zmena v `CONTENT_CHANGELOG.md`:

- dátum a čas (UTC alebo lokálny — konzistentne),
- sekcia (`id` / názov),
- miesto (nadpis, odsek),
- typ: `add` | `edit` | `remove`,
- stručný popis,
- skrátený používateľský príkaz,
- výsledky modulov (PASS/WARNING/FAIL),
- potvrdenie `ai-change` v HTML.

## Zakázané bez výslovného pokynu

- Zmena hlavnej štruktúry (pozri STRUCTURE.md).
- Hromadné prepisovanie existujúceho textu „pre štýl“.
- Falošné citácie a vedecké zdroje.
- Označenie celého dokumentu ako nového.
- Úpravy `plan-profesional.html` ako produkčného v2 súboru.