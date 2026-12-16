#!/usr/bin/env python3
"""Migrate structure.md and plan HTML from 11 chapters (v3.0) to 9 chapters (v4.0)."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STRUCTURE = ROOT / "docs/training-program/structure.md"
HTML = ROOT / "apps/marketing/plan-profesional-2.html"
DERIVED = ROOT / "apps/marketing/plan-profesional-2.structure.md"


def migrate_structure(text: str) -> str:
    text = text.replace(
        "**Verzia štruktúry:** 3.0 (2026-12-16)\n**Schválenie:** 11 kapitol a prílohy A–F podľa zadania používateľa (nahrádza verziu 2.0 s 18 kapitolami)",
        "**Verzia štruktúry:** 4.0 (2026-12-16)\n**Schválenie:** 9 hlavných kapitol a prílohy A–F (nahrádza verziu 3.0 s 11 kapitolami; tá zasa verziu 2.0 s 18 kapitolami)",
    )
    table_old = """| 6 | `styri-piliere` | Štyri hlavné piliere tréningového programu |
| 7 | `podporna-priprava` | Podporná pohybová príprava |
| 8 | `regeneracia-unava` | Regenerácia a riadenie únavy |
| 9 | `sportova-vyziva` | Výživa a podpora športového výkonu |
| 10 | `personalizovany-plan` | Personalizovaný tréningový plán PROFESIONÁL |
| 11 | `progres-vyhodnotenie` | Sledovanie progresu a vyhodnotenie programu |"""
    table_new = """| 6 | `styri-piliere` | Štyri hlavné piliere tréningového programu |
| 7 | `regeneracia-unava` | Regenerácia a riadenie únavy |
| 8 | `personalizovany-plan` | Personalizovaný tréningový plán PROFESIONÁL |
| 9 | `progres-vyhodnotenie` | Sledovanie progresu a vyhodnotenie programu |"""
    text = text.replace(table_old, table_new)
    d_old = "| D | `priloha-vyziva` | Príloha D – Rozšírené informácie o športovej výžive a suplementácii |"
    d_new = "| D | `priloha-vyziva` | Príloha D – Výživa a podpora športového výkonu |"
    text = text.replace(d_old, d_new)

    note = (
        "Kotva formulára je samotná sekcia `personalizovany-plan`. "
        "Podporná pohybová príprava nie je samostatná hlavná kapitola; metadáta `podporna-priprava` a podriadené `id` "
        "sú v kapitole 8. Výživa nie je hlavná kapitola; obsah je príloha D (`sportova-vyziva-*` kotvy v HTML). "
    )
    if note not in text:
        text = text.replace(
            "Kotva formulára je samotná sekcia `personalizovany-plan`.",
            note.rstrip() + "\n\nKotva formulára je samotná sekcia `personalizovany-plan`.",
        )

    # Extract blocks
    podporna_m = re.search(
        r"(## 7\. Podporná pohybová príprava\n.*?)(?=\n## 8\. Regenerácia)",
        text,
        re.DOTALL,
    )
    vyziva_m = re.search(
        r"(## 9\. Výživa a podpora športového výkonu\n.*?)(?=\n## 10\. PERSONALIZOVANÝ)",
        text,
        re.DOTALL,
    )
    if not podporna_m or not vyziva_m:
        raise SystemExit("could not find podporna or vyziva sections")
    podporna_body = podporna_m.group(1)
    vyziva_body = vyziva_m.group(1)
    text = text[: podporna_m.start()] + text[podporna_m.end() :]
    vyziva_m2 = re.search(
        r"(## 9\. Výživa a podpora športového výkonu\n.*?)(?=\n## 10\. PERSONALIZOVANÝ)",
        text,
        re.DOTALL,
    )
    if not vyziva_m2:
        raise SystemExit("vyziva section missing after podporna removal")
    vyziva_body = vyziva_m2.group(1)
    text = text[: vyziva_m2.start()] + text[vyziva_m2.end() :]

    def renum_podporna(block: str) -> str:
        block = block.replace("## 7. Podporná pohybová príprava", "### Podporná pohybová príprava v tréningovej jednotke")
        block = re.sub(r"^### 7\.(\d)", r"#### 8.\1", block, flags=re.M)
        block = re.sub(r"^#### 7\.(\d+\.\d)", r"##### 8.\1", block, flags=re.M)
        block = block.replace("kapitola 8.", "kapitola 7.")
        block = block.replace("kapitola 8 ", "kapitola 7 ")
        block = block.replace("kapitola 10.", "kapitola 8.")
        block = block.replace("kapitola 10", "kapitola 8")
        block = block.replace("v rámci kapitoly 6:", "v rámci kapitoly 8:")
        block = block.replace("v rámci kapitoly 7:", "v rámci kapitoly 8:")
        return block

    podporna_body = renum_podporna(podporna_body)

    def renum_vyziva_appendix(block: str) -> str:
        block = block.replace("## 9. Výživa a podpora športového výkonu", "### Výživa a podpora športového výkonu")
        block = re.sub(r"^### 9\.(\d)", r"#### D.\1", block, flags=re.M)
        block = block.replace("kapitola 8", "príloha D")
        block = block.replace("kapitola 9", "príloha D")
        block = block.replace("v rámci kapitoly 8:", "v rámci prílohy D:")
        return block

    vyziva_body = renum_vyziva_appendix(vyziva_body)

    # Renumber main chapters 8->7, 10->8, 11->9
    text = text.replace("## 8. Regenerácia a riadenie únavy", "## 7. Regenerácia a riadenie únavy")
    text = text.replace("## 10. PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN PROFESIONÁL", "## 8. PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN PROFESIONÁL")
    text = text.replace("## 11. Sledovanie progresu a vyhodnotenie programu", "## 9. Sledovanie progresu a vyhodnotenie programu")
    text = text.replace("## Príloha D – Rozšírené informácie o športovej výžive a suplementácii", "## Príloha D – Výživa a podpora športového výkonu")

    # Subheadings in regeneracia (was 8.x -> 7.x)
    regen_start = text.find("## 7. Regenerácia")
    plan_start = text.find("## 8. PERSONALIZOVANÝ")
    progres_start = text.find("## 9. Sledovanie progresu")
    priloha_a = text.find("## Príloha A")

    head, regen, rest = text[:regen_start], text[regen_start:plan_start], text[plan_start:progres_start]
    plan, progres, tail = rest, text[progres_start:priloha_a], text[priloha_a:]

    regen = re.sub(r"^### 8\.(\d)", r"### 7.\1", regen, flags=re.M)
    plan = re.sub(r"^#### 10\.(\d+\.\d+)", r"#### 8.\1", plan, flags=re.M)
    plan = re.sub(r"^### 10\.(\d)", r"### 8.\1", plan, flags=re.M)
    progres = re.sub(r"^#### 11\.(\d+\.\d+)", r"#### 9.\1", progres, flags=re.M)
    progres = re.sub(r"^### 11\.(\d)", r"### 9.\1", progres, flags=re.M)

    # Insert podporna into plan before ### 8.9 (sutazny) or at end of 8.8
    insert_at = plan.find("### 8.9 Súťažná príprava")
    if insert_at == -1:
        insert_at = plan.find("### 10.9 Súťažná príprava")
    if insert_at == -1:
        raise SystemExit("sutazny subsection not found")
    plan = plan[:insert_at] + podporna_body + "\n\n" + plan[insert_at:]

    text = head + regen + plan + progres + tail

    # Insert vyziva into priloha D after purpose block
    priloha_d = text.find("## Príloha D – Výživa")
    if priloha_d == -1:
        raise SystemExit("priloha D not found")
    d_end = text.find("\n## Príloha E", priloha_d)
    d_section = text[priloha_d:d_end]
    # Replace placeholder D.1 with full vyziva block if vyziva has content
    d_section = re.sub(
        r"### D\.1 Rozšírené tabuľky a suplementácia\n\n- \*\*id:\*\* `priloha-vyziva-01`.*?(?=\n## )",
        vyziva_body.strip() + "\n\n### D.7 Rozšírené tabuľky a suplementácia\n\n- **id:** `priloha-vyziva-01`\n"
        "- **Účel:** Rozšírené tabuľky živín a suplementácia, ktoré v hlavnom dokumente nie sú.\n"
        "- **Stav:** NEEDS_CONTENT\n",
        d_section,
        count=1,
        flags=re.DOTALL,
    )
    if "### Výživa a podpora" not in d_section:
        # fallback: append before E
        insert = d_section.rfind("### D.1")
        if insert == -1:
            d_section = d_section + "\n" + vyziva_body
        else:
            d_section = d_section[:insert] + vyziva_body + "\n\n" + d_section[insert:]
    text = text[:priloha_d] + d_section + text[d_end:]

    # Global cross-ref fixes (old chapter numbers)
    rep = [
        ("kapitola 10.9", "kapitola 8.9"),
        ("kapitola 10.8", "kapitola 8.8"),
        ("kapitola 10.7", "kapitola 8.7"),
        ("kapitola 10.6", "kapitola 8.6"),
        ("kapitola 10.5", "kapitola 8.5"),
        ("kapitola 10.4", "kapitola 8.4"),
        ("kapitola 10.3", "kapitola 8.3"),
        ("kapitola 10.2", "kapitola 8.2"),
        ("kapitola 10.1", "kapitola 8.1"),
        ("kapitola 11.", "kapitola 9."),
        ("kapitola 11 ", "kapitola 9 "),
        ("kapitola 11\n", "kapitola 9\n"),
        ("kapitola 10 ", "kapitola 8 "),
        ("kapitola 10\n", "kapitola 8\n"),
        ("kapitola 9.", "príloha D."),
        ("kapitola 9 ", "príloha D "),
        ("kapitola 9\n", "príloha D\n"),
        ("kapitola 8.5", "kapitola 7.5"),
        ("kapitola 8.4", "kapitola 7.4"),
        ("kapitola 8.3", "kapitola 7.3"),
        ("kapitola 8.2", "kapitola 7.2"),
        ("kapitola 8.1", "kapitola 7.1"),
        ("Regenerácia ako princíp je kapitola 8", "Regenerácia ako princíp je kapitola 7"),
        ("Regenerácia po dni je kapitola 8", "Regenerácia po dni je kapitola 7"),
        ("Rozvrh je kapitola 10", "Rozvrh je kapitola 8"),
        ("Výživa je kapitola 9", "Výživa je príloha D"),
        ("Týždenná simulácia je kapitola 10.9", "Týždenná simulácia je kapitola 8.9"),
        ("Záverečné porovnanie je kapitola 11", "Záverečné porovnanie je kapitola 9"),
        ("v rámci kapitoly 10:", "v rámci kapitoly 9:"),
        ("v rámci kapitoly 9:", "v rámci kapitoly 8:", 1),  # no - too broad
    ]
    for item in rep:
        if len(item) == 2:
            text = text.replace(item[0], item[1])

    # Fix účel lines that still say "kapitola 9" for plan subsections (should be 8)
    text = re.sub(
        r"v rámci kapitoly 9: (Charakteristika|Tvorba|Tréningový|Štruktúra|Tréningové|Progresia|Prispôsobovanie|Praktické|Súťažná|Postup|Charakter|Špecifická)",
        r"v rámci kapitoly 8: \1",
        text,
    )
    text = re.sub(
        r"v rámci kapitoly 10: (Priebežné|Vyhodnotenie|Plnenie|Sledovanie|Záverečné|Porovnanie|Vyhodnotenie progresu|Identifikácia|Odporúčania|Progres|Telesná|Úprava)",
        r"v rámci kapitoly 9: \1",
        text,
    )

    mapping = """| Verzia 3.0 (11 kapitol) | Verzia 4.0 (9 kapitol) | Typ |
| --- | --- | --- |
| Kapitola 7 podporná príprava | kapitola 8, vložená podpora jednotky | zrušenie hlavnej kapitoly, presun |
| Kapitola 9 výživa | príloha D | zrušenie hlavnej kapitoly, presun |
| Kapitola 8 regenerácia | kapitola 7 | prečíslovanie |
| Kapitola 10 plán | kapitola 8 | prečíslovanie |
| Kapitola 11 progres | kapitola 9 | prečíslovanie |

Pôvodné znenie pred verziou 4.0 je v `docs/training-program/backups/2026-12-16-pred-deviatkapitolovou/`.
Pred verziou 3.0: `docs/training-program/backups/2026-12-16-pred-restrukturalizaciou/`.
"""
    text = re.sub(
        r"## Presun z verzie 2\.0\n\n.*",
        "## Presun z verzie 2.0\n\n| Pôvod | Nové miesto | Typ |\n| --- | --- | --- |\n"
        "| (pozri zálohu 2.0) | verzia 3.0, potom 4.0 | reštrukturalizácia |\n\n"
        + mapping,
        text,
        flags=re.DOTALL,
    )

    return text


def migrate_html(html: str) -> str:
    podporna_m = re.search(
        r'\n      <section id="podporna-priprava".*?</section>\n',
        html,
        re.DOTALL,
    )
    vyziva_m = re.search(
        r'\n      <section id="sportova-vyziva".*?</section>\n',
        html,
        re.DOTALL,
    )
    if not podporna_m or not vyziva_m:
        raise SystemExit("HTML sections not found")

    podporna = podporna_m.group(0)
    vyziva = vyziva_m.group(0)
    html = html[: podporna_m.start()] + html[podporna_m.end() :]
    vyziva_m = re.search(
        r'\n      <section id="sportova-vyziva".*?</section>\n',
        html,
        re.DOTALL,
    )
    vyziva = vyziva_m.group(0)
    html = html[: vyziva_m.start()] + html[vyziva_m.end() :]

    # Strip section wrappers from extracted blocks
    def inner_section(block: str, sid: str) -> str:
        block = re.sub(
            rf'<section id="{sid}"[^>]*>\s*<h2[^>]*>.*?</h2>\s*',
            "",
            block,
            count=1,
            flags=re.DOTALL,
        )
        block = block.replace("</section>\n", "")
        return block

    podporna_inner = inner_section(podporna, "podporna-priprava")
    podporna_inner = podporna_inner.replace("<h3", '<h3 class="font-headline-sm text-headline-sm uppercase"', 1)
    podporna_inner = re.sub(
        r'^<h3 id="rozcvička-priprava"',
        '<h3 id="rozcvička-priprava" class="font-headline-sm text-headline-sm uppercase"',
        podporna_inner,
        count=1,
        flags=re.M,
    )
    podporna_inner = podporna_inner.replace(
        'class="font-headline-sm text-headline-sm uppercase" class="font-headline-sm text-headline-sm uppercase"',
        'class="font-headline-sm text-headline-sm uppercase"',
    )
    podporna_inner = (
        '\n<span id="podporna-priprava"></span>\n'
        '<h3 class="font-headline-sm text-headline-sm uppercase">Podporná pohybová príprava v tréningovej jednotke</h3>\n'
        + podporna_inner
    )
    podporna_inner = re.sub(r">7\.(\d)", r">8.\1", podporna_inner)
    podporna_inner = podporna_inner.replace("kapitole 10.6", "kapitole 8.6")
    podporna_inner = podporna_inner.replace("kapitole 10.", "kapitole 8.")

    vyziva_inner = inner_section(vyziva, "sportova-vyziva")
    vyziva_inner = re.sub(r">9\.(\d)", r">D.\1", vyziva_inner)
    vyziva_inner = (
        '\n<span id="sportova-vyziva"></span>\n' + vyziva_inner
    )

    # Renumber section h2 and h3 chapter numbers
    html = html.replace(
        ">8. Regenerácia a riadenie únavy</h2>",
        ">7. Regenerácia a riadenie únavy</h2>",
    )
    html = html.replace(
        ">10. PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN PROFESIONÁL</h2>",
        ">8. PERSONALIZOVANÝ TRÉNINGOVÝ PLÁN PROFESIONÁL</h2>",
    )
    html = html.replace(
        ">11. Sledovanie progresu a vyhodnotenie programu</h2>",
        ">9. Sledovanie progresu a vyhodnotenie programu</h2>",
    )

    regen_m = re.search(r'<section id="regeneracia-unava".*?</section>', html, re.DOTALL)
    plan_m = re.search(r'<section id="personalizovany-plan".*?</section>', html, re.DOTALL)
    progres_m = re.search(r'<section id="progres-vyhodnotenie".*?</section>', html, re.DOTALL)
    if not (regen_m and plan_m and progres_m):
        raise SystemExit("main sections missing")

    regen = regen_m.group(0)
    plan = plan_m.group(0)
    progres = progres_m.group(0)
    regen = re.sub(r">8\.(\d)", r">7.\1", regen)
    plan = re.sub(r">10\.(\d)", r">8.\1", plan)
    progres = re.sub(r">11\.(\d)", r">9.\1", progres)

    insert_marker = '<h3 id="sutazny-rezim"'
    if insert_marker not in plan:
        raise SystemExit("sutazny marker missing in plan")
    plan = plan.replace(insert_marker, podporna_inner + "\n" + insert_marker, 1)

    html = html.replace(regen_m.group(0), regen)
    html = html.replace(plan_m.group(0), plan)
    html = html.replace(progres_m.group(0), progres)

    # Priloha D
    html = html.replace(
        "Príloha D – Rozšírené informácie o športovej výžive a suplementácii",
        "Príloha D – Výživa a podpora športového výkonu",
    )
    priloha_m = re.search(r'<section id="priloha-vyziva".*?</section>', html, re.DOTALL)
    if priloha_m:
        sec = priloha_m.group(0)
        sec = re.sub(
            r'<p class="fill"><strong>CONTENT_NEEDED</strong> – podrobné tabuľky.*?</p>\s*',
            "",
            sec,
            flags=re.DOTALL,
        )
        sec = sec.replace(
            "<p>Rozsiahle tabuľky živín",
            vyziva_inner + "\n<p>Rozsiahle tabuľky živín",
        )
        if vyziva_inner.strip() not in sec:
            sec = sec.replace("</h2>", "</h2>" + vyziva_inner, 1)
        html = html.replace(priloha_m.group(0), sec)

    # Part III before progres
    html = html.replace(
        '<section id="progres-vyhodnotenie"',
        '<p class="font-label-caps text-label-caps text-primary tracking-widest uppercase">Časť III – Sledovanie a vyhodnotenie</p>\n\n      <section id="progres-vyhodnotenie"',
        1,
    )
    html = html.replace(
        "Časť III – Prílohy",
        "Prílohy",
    )

    # Cross-links
    reps = [
        ("#sportova-vyziva-06", "#sportova-vyziva-06"),
        ("#sportova-vyziva", "#priloha-vyziva"),
        ("href=\"#sportova-vyziva\"", "href=\"#priloha-vyziva\""),
        ("kapitole 10.", "kapitole 8."),
        ("kapitole 11.", "kapitole 9."),
        ("kapitole 11 ", "kapitole 9 "),
        ("kapitole 10 ", "kapitole 8 "),
        ("kapitole 8.5", "kapitole 7.5"),
        ("kapitole 9,", "prílohe D,"),
        ("v kapitole 10", "v kapitole 8"),
        ("v kapitole 11", "v kapitole 9"),
        ("kapitola 10", "kapitola 8"),
        ("kapitola 11", "kapitola 9"),
        ("kapitole 8. Tu", "kapitole 7. Tu"),
        ("Regenerácia medzi dňami ostáva v kapitole 8.", "Regenerácia medzi dňami ostáva v kapitole 7."),
        ("Praktické vety ostanú v kapitole 9", "Praktické vety ostanú v prílohe D"),
        ("podkapitole 10.9", "podkapitole 8.9"),
        ("podkapitole 10.8", "podkapitole 8.8"),
        ("kapitole <span>10</span>", "kapitole <span>8</span>"),
    ]
    for a, b in reps:
        html = html.replace(a, b)

    return html


def regenerate_derived_index(html: str, structure_text: str) -> str:
    sections = re.findall(
        r'<section id="([^"]+)" class="[^"]*">\s*<h2[^>]*>([^<]+)</h2>',
        html,
    )
    lines = [
        "# Odvodený HTML index: plan-profesional-2.html",
        "",
        "**Tento súbor nie je zdroj pravdy.** Oficiálna štruktúra je [`docs/training-program/structure.md`](../../docs/training-program/structure.md).",
        "",
        "| # | `id` | Typ |",
        "| ---: | --- | --- |",
    ]
    n = 0
    for sid, title in sections:
        n += 1
        if sid.startswith("priloha"):
            label = title.strip()[:1]
        else:
            m = re.match(r"^(\d+)\.", title.strip())
            label = m.group(1) if m else str(n)
        lines.append(f"| {label} | `{sid}` | `section` |")
    lines.extend(
        [
            "",
            "## Changelog",
            "",
            "| Dátum | Zmena |",
            "| --- | --- |",
            "| 2026-12-16 | Odvodený index 9 hlavných kapitol a príloh A–F podľa `structure.md` 4.0. |",
            "| 2026-12-16 | Predchádzajúca verzia indexu: 11 kapitol (`structure.md` 3.0). |",
        ]
    )
    return "\n".join(lines) + "\n"


def main() -> None:
    st = STRUCTURE.read_text(encoding="utf-8")
    st_new = migrate_structure(st)
    STRUCTURE.write_text(st_new, encoding="utf-8")

    ht = HTML.read_text(encoding="utf-8")
    ht_new = migrate_html(ht)
    HTML.write_text(ht_new, encoding="utf-8")

    DERIVED.write_text(regenerate_derived_index(ht_new, st_new), encoding="utf-8")
    print("Migrated structure.md, plan HTML, and derived index to v4.0 (9 chapters).")


if __name__ == "__main__":
    main()