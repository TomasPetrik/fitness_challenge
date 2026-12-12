# Graphify v projekte (lokálny CLI)

Projekt používa [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify) — lokálnu **mapu kódu** (Dart/Flutter + Go + SQL migrácie). Kód sa parsuje na stroji (tree-sitter), bez LLM. Výstup nie je v gite; každý vývojár si graf postaví sám.

Oficiálny balík na PyPI: **`graphifyy`** (príkaz v termináli: `graphify`).

## Čo je v repozitári (commituje sa)

| Súbor | Účel |
| --- | --- |
| `.cursor/rules/graphify.mdc` | Cursor pravidlo `alwaysApply: true` — agent má pred prieskumom kódu používať graf |
| `.graphifyignore` | Čo neindexovať (videá, `*.g.dart`, …) |
| `.gitignore` → `graphify-out/` | Vygenerovaný graf sa necommituje |

## Čo je len lokálne (necommituje sa)

Po `graphify update .` v koreni repa:

| Súbor | Účel |
| --- | --- |
| `graphify-out/graph.json` | Dotazy z CLI / agenta |
| `graphify-out/GRAPH_REPORT.md` | Textový prehľad architektúry |
| `graphify-out/graph.html` | Vizualizácia v prehliadači (u veľkých rep môže byť agregovaná) |

## Jednorazová inštalácia na Macu

```bash
brew install uv
uv tool install "graphifyy[sql]"
```

PATH: `uv` doplní `~/.zshenv` (riadok s `~/.local/bin`). Ak terminál nevidí `graphify`:

```bash
source ~/.zshenv
graphify --version
```

Nový stroj / nový člen tímu:

```bash
graphify cursor install --project   # ak ešte nie je .cursor/rules/graphify.mdc
graphify update .
```

## Bežná práca v Cursore

- **Agent + model + prompt** ostávajú rovnaké. Nemusíš do každého promptu písať „použi graphify“ — pravidlo v `.cursor/rules/graphify.mdc` to tlačí automaticky, keď existuje `graphify-out/graph.json`.
- **Nový chat** po zmene pravidiel alebo reštarte Cursoru — starý chat nemusí mať aktuálne pravidlá.
- Pri **úlohách na jeden súbor / UI** agent môže ísť priamo do kódu; graf je hlavne na väzby medzi modulmi (Flutter ↔ API, sync, auth, …).

Voliteľná explicitná veta v promte (audit, keď agent graf ignoruje):

> Najprv spusti graphify query / explain, potom čítaj len ukázané súbory.

## Ako overiť, že agent graphify naozaj použil

V **Agent** chate s Cursorom:

1. Rozbaľ kroky agenta (tool calls).
2. Hľadaj **Shell** príkazy začínajúce na `graphify …` (`query`, `explain`, `def`, `callers`, `callees`, `chain`, `outline`).

**Signály, že graphify bežalo:**

- V prvých krokoch je shell s `graphify query` alebo `graphify explain`.
- Až potom **Read** konkrétnych ciest, ktoré graphify spomenul.

**Signály, že graphify obišiel:**

- Hneď na začiatku široký **Grep** / **Glob** cez celé `lib/` alebo `backend/` bez predchádzajúceho `graphify`.
- Odpoveď bez odkazov na súbory, ktoré v grafe existujú.

**Referenčný test (2025-12-10):** prompt *„Vysvetli sync tréningového plánu medzi Flutterom a Go API…“* — agent najprv spustil `graphify query` / `def` / `callees` / `callers`, potom čítal `training_plan_sync.dart`, `trainingplan/service.go`, atď. (Cursor transcript [Sync plánu test](3ab03c16-c879-4728-93ba-50e4bab8a3a7).)

### Ručná kontrola v termináli

```bash
cd /cesta/k/fitness_challenge
graphify explain "TrainingPlanSync"
graphify callers TrainingPlanSync --depth 2
```

## Kedy aktualizovať graf (`graphify update .`)

| Situácia | Update? |
| --- | --- |
| Po `git pull` s zmenami v `lib/` alebo `backend/` | **Áno** |
| Po väčšom refaktore / novom API module | **Áno** |
| Po úprave jedného widgetu, graf si nepamätal | Zvyčajne nie |
| Pred dôveryhodnou analýzou „čo pokazím zmenou X?“ | **Áno**, ak graf môže byť starý |

**Automaticky sa graf sám neaktualizuje**, pokiaľ si nenainštaluješ git hooky:

```bash
graphify hook install
```

Hooky po commite / prepnutí vetvy graf obnovia; po `git pull` je stále dobré spustiť `graphify update .` (podľa README Graphify).

V `GRAPH_REPORT.md` je commit, z ktorého bol graf stavaný — porovnaj:

```bash
git rev-parse HEAD
```

## Vizualizácia

```bash
open graphify-out/graph.html
graphify tree && open graphify-out/GRAPH_TREE.html
```

Pri veľkom grafe (> ~5000 uzlov) je `graph.html` často **agregovaný** (komunity). Detail symbolov rieš cez CLI (`graphify query`, `graphify explain`).

## Užitočné príkazy

```bash
graphify query "ako funguje sync nastavení"
graphify path "TrainingPlanSync" "MergePlans"
graphify affected "backend/internal/trainingplan/service.go"
graphify outline lib/features/backend/data/training_plan_sync.dart
```

Dokumentáciu do grafu sémanticky: v Cursore `/graphify .` alebo `/graphify ./docs --update` (môže použiť LLM v IDE pre dokumenty).

## Časté problémy

| Problém | Riešenie |
| --- | --- |
| `command not found: graphify` | `source ~/.zshenv` alebo nový terminál; PATH musí obsahovať `~/.local/bin` |
| Agent ignoruje graf | Nový chat, skontroluj `.cursor/rules/graphify.mdc` (`alwaysApply: true`), existuje `graphify-out/graph.json` |
| Graf zastaraný | `graphify update .` |
| `uv tool update-shell` hlási „already up-to-date“ ale PATH chýba | Riadok už je v `~/.zshenv` — načítaj ho `source ~/.zshenv` |

## Ďalšie voliteľné kroky

- `graphify hook install` — rebuild grafu pri commite
- `uv tool install "graphifyy[mcp]"` — lokálny MCP server nad `graph.json`
- Hostovaný [graphify.com](https://graphify.com) — zatiaľ nepoužívame (iný produkt, cloud index)

## Odkazy

- [Graphify + Cursor](https://docs.graphify.com/open-source/agents/cursor)
- [CLI overview](https://docs.graphify.com/open-source/overview)