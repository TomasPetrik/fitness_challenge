-- +goose Up
-- Text of apps/marketing/plan-profesional-2.html with the new last days before
-- a competition (3.9.3).
-- +goose StatementBegin
UPDATE products SET plan_html = '<!DOCTYPE html>
<html class="dark" lang="sk">

<head>
  <link rel="icon" href="/favicon.ico?v=9">
  <link rel="apple-touch-icon" href="/apple-touch-icon.png?v=9">
  <meta charset="utf-8">
  <title>Plán pre profesionálov</title>
  <meta content="width=device-width, initial-scale=1.0" name="viewport">
  <link href="https://fonts.googleapis.com" rel="preconnect">
  <link crossorigin="" href="https://fonts.gstatic.com" rel="preconnect">
  <link
    href="https://fonts.googleapis.com/css2?family=Oswald:wght@500;600;700&amp;family=Plus+Jakarta+Sans:wght@400;500;600;700&amp;display=swap"
    rel="stylesheet">
  <link
    href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200"
    rel="stylesheet">
  <style>
    .plan-wrap {
      overflow-x: auto
    }

    .plan-table {
      width: 100%;
      border-collapse: collapse;
      min-width: 640px
    }

    @media (max-width:700px) {
      .plan-wrap {
        overflow-x: visible
      }

      .plan-table {
        min-width: 0
      }

      .plan-table thead {
        display: none
      }

      .plan-table,
      .plan-table tbody,
      .plan-table tr,
      .plan-table td {
        display: block;
        width: auto
      }

      .plan-table tr {
        margin: 0 0 .75rem;
        padding: .85rem 1rem;
        border: 1px solid rgba(83, 68, 52, .55);
        border-radius: .5rem;
        background: rgba(10, 14, 23, .35)
      }

      .plan-table td {
        border: 0;
        padding: .45rem 0 0;
        min-width: 0 !important;
        overflow-wrap: anywhere
      }

      .plan-table td::before {
        content: attr(data-label);
        display: block;
        margin-bottom: .15rem;
        font-family: Oswald, sans-serif;
        font-size: 12px;
        line-height: 16px;
        letter-spacing: .1em;
        text-transform: uppercase;
        color: #ffc174
      }

      .plan-form {
        grid-template-columns: 1fr
      }
    }

    .plan-table th,
    .plan-table td {
      text-align: left;
      vertical-align: top;
      padding: .85rem .9rem;
      border-bottom: 1px solid rgba(83, 68, 52, .45)
    }

    .plan-table th {
      font-family: Oswald, sans-serif;
      font-size: 13px;
      line-height: 16px;
      letter-spacing: .12em;
      text-transform: uppercase;
      color: #ffc174;
      font-weight: 600
    }

    .plan-table td {
      font-size: 14px;
      line-height: 22px
    }

    .fill {
      border: 1px dashed rgba(245, 158, 11, .55);
      border-radius: .25rem;
      padding: .85rem 1rem;
      color: #d8c3ad
    }

    .plan-exercise-figure {
      margin: .75rem 0 0;
      padding: 1rem 1.25rem;
      border-radius: .5rem;
      border: 1px solid rgba(83, 68, 52, .45);
      background: rgba(10, 14, 23, .45);
      text-align: center
    }

    .plan-exercise-sequence {
      display: flex;
      flex-direction: row;
      flex-wrap: nowrap;
      justify-content: center;
      align-items: flex-end;
      gap: .65rem;
      margin: 0;
      padding: 0;
      list-style: none
    }

    .plan-exercise-sequence li {
      flex: 1 1 0;
      min-width: 0;
      max-width: 33.333%
    }

    .plan-exercise-sequence img {
      display: block;
      width: 100%;
      height: auto;
      margin: 0 auto;
      object-fit: contain
    }

    @media (max-width: 540px) {
      .plan-exercise-sequence {
        gap: .4rem
      }
    }

    .plan-exercise-figure figcaption {
      margin-top: .65rem;
      font-size: 13px;
      line-height: 20px;
      color: #a89b8c
    }

    .app-chip {
      display: inline-flex;
      align-items: center;
      gap: .35rem;
      font-family: Oswald, sans-serif;
      font-size: 12px;
      line-height: 16px;
      letter-spacing: .08em;
      text-transform: uppercase;
      color: #0a0e17;
      background: #f59e0b;
      border-radius: 999px;
      padding: .28rem .7rem;
      font-weight: 600
    }

    .app-chip .material-symbols-outlined {
      font-size: 16px
    }

    .section-title-row {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: flex-start;
      gap: .75rem 1rem
    }

    .section-title-row h2,
    .section-title-row h3 {
      margin: 0;
      flex: 0 1 auto
    }

    .section-title-row .app-chip {
      flex: 0 0 auto
    }

    .bars {
      display: inline-flex;
      gap: 3px;
      margin-right: .4rem;
      vertical-align: middle
    }

    .bars i {
      width: 16px;
      height: 8px;
      background: #31353f;
      display: block
    }

    .bars[data-n="1"] i:nth-child(-n+1),
    .bars[data-n="2"] i:nth-child(-n+2),
    .bars[data-n="3"] i:nth-child(-n+3),
    .bars[data-n="4"] i:nth-child(-n+4) {
      background: #f59e0b
    }

    .toc a {
      color: #ffc174
    }

    .toc a:hover {
      color: #dfe2f0
    }

    .ai-change {
      background: rgba(34, 197, 94, .28);
      box-decoration-break: clone;
      -webkit-box-decoration-break: clone
    }

    details.plan-fold {
      border: 1px solid rgba(255, 193, 116, .35);
      border-radius: 12px;
      padding: .75rem 1rem
    }

    details.plan-fold > summary {
      cursor: pointer;
      font-weight: 600
    }

    details.plan-fold > summary .plan-fold-tag {
      display: inline-block;
      margin-right: .5rem;
      font-size: .75rem;
      letter-spacing: .04em;
      text-transform: uppercase;
      color: #ffc174
    }

    html.plan-hide-ai-change .ai-change {
      background: transparent;
      box-decoration-break: initial;
      -webkit-box-decoration-break: initial
    }

    .plan-sticky-bar {
      position: sticky;
      top: 0;
      z-index: 50;
      width: 100%;
      padding: .65rem 0;
      border-bottom: 1px solid rgba(83, 68, 52, .55);
      background: rgba(10, 14, 23, .92);
      -webkit-backdrop-filter: blur(10px);
      backdrop-filter: blur(10px)
    }

    .plan-sticky-bar[hidden] {
      display: none
    }

    .plan-sticky-bar__inner {
      max-width: 80rem;
      margin: 0 auto;
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: space-between;
      gap: .5rem 1rem
    }

    .plan-sticky-bar__title {
      font-family: Oswald, sans-serif;
      font-size: 13px;
      line-height: 18px;
      letter-spacing: .1em;
      text-transform: uppercase;
      color: #ffc174;
      text-decoration: none;
      font-weight: 600
    }

    .plan-sticky-bar__title:hover {
      color: #dfe2f0
    }

    .plan-sticky-bar__toggle {
      display: inline-flex;
      align-items: flex-start;
      gap: .5rem;
      font-family: "Plus Jakarta Sans", sans-serif;
      font-size: 13px;
      line-height: 18px;
      color: #d8c3ad;
      cursor: pointer;
      user-select: none
    }

    .plan-sticky-bar__toggle input {
      margin: .15rem 0 0;
      accent-color: #ffc174;
      cursor: pointer
    }

    html.has-plan-sticky-bar h2,
    html.has-plan-sticky-bar h3[id] {
      scroll-margin-top: 4.25rem
    }

    .plan-form {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
      gap: 1rem
    }

    .plan-form label,
    .plan-field {
      display: flex;
      flex-direction: column;
      gap: .35rem;
      font-size: 14px;
      line-height: 20px
    }

    .plan-field[hidden] {
      display: none
    }

    #plan-emom td:nth-child(2) {
      min-width: 16rem;
      white-space: normal;
      line-height: 1.45
    }

    #plan-emom h4 {
      margin-top: .25rem
    }


    .rm-only[hidden], .plan-ver[hidden] { display: none }
    .rm-only, .plan-ver { display: flex; gap: .5rem; align-items: center; margin-top: .35rem }
    .rm-only input, .plan-ver input { width: 5rem }
    .rm-out { display: block; margin-top: .25rem; opacity: .8 }

    .plan-form input,
    .plan-form select {
      background: #12151c;
      color: #e8e4dc;
      border: 1px solid rgba(83, 68, 52, .8);
      border-radius: .4rem;
      padding: .55rem .7rem
    }

    .plan-choice {
      display: flex;
      flex-wrap: wrap;
      gap: .5rem
    }

    .plan-choice button {
      font-family: Oswald, sans-serif;
      letter-spacing: .08em;
      text-transform: uppercase;
      background: #1c212b;
      color: #ffc174;
      border: 1px solid rgba(245, 158, 11, .45);
      border-radius: 999px;
      padding: .45rem .9rem;
      cursor: pointer
    }

    .plan-choice button[aria-pressed="true"] {
      background: #f59e0b;
      color: #0a0e17
    }

    .plan-note {
      border: 1px dashed rgba(245, 158, 11, .55);
      border-radius: .4rem;
      padding: .85rem 1rem
    }
  </style>
  <link rel="stylesheet" href="styles.css?v=13">
  <style>
    .source {
      position: relative;
      display: inline
    }

    .source-label {
      display: inline-flex;
      align-items: center;
      margin-left: .45rem;
      font-family: Oswald, sans-serif;
      font-size: 12px;
      line-height: 16px;
      letter-spacing: .08em;
      text-transform: uppercase;
      color: #0a0e17;
      background: #f5d400;
      border: 0;
      border-radius: 999px;
      padding: .22rem .6rem;
      font-weight: 600;
      cursor: pointer;
      vertical-align: .1em
    }

    .source-label:hover {
      background: #ffe14a
    }

    .source-pop {
      position: absolute;
      z-index: 20;
      right: 0;
      top: calc(100% + .4rem);
      display: flex;
      flex-direction: column;
      gap: .65rem;
      width: 18rem;
      white-space: normal;
      text-align: left;
      background: #1c212b;
      color: #f5d400;
      border: 1px solid #f5d400;
      border-radius: .4rem;
      padding: .7rem .85rem;
      font-family: "Plus Jakarta Sans", sans-serif;
      font-size: 14px;
      line-height: 20px;
      letter-spacing: 0;
      text-transform: none;
      font-weight: 500;
      text-decoration: none;
      box-shadow: 0 10px 28px rgba(0, 0, 0, .4)
    }

    .source-pop a {
      color: #f5d400;
      text-decoration: none
    }

    .source-pop a+a {
      border-top: 1px solid rgba(245, 212, 0, .35);
      padding-top: .65rem
    }

    .source-pop[hidden] {
      display: none
    }

    .toc {
      display: flex;
      flex-direction: column;
      gap: .75rem
    }

    .toc-controls {
      margin: 0
    }

    .toc-depth-toggle {
      display: inline-flex;
      align-items: flex-start;
      gap: .5rem;
      font-family: "Plus Jakarta Sans", sans-serif;
      font-size: 14px;
      line-height: 20px;
      color: #d8c3ad;
      cursor: pointer;
      user-select: none
    }

    .toc-depth-toggle input {
      margin: .2rem 0 0;
      accent-color: #ffc174;
      cursor: pointer
    }

    .toc-legend {
      margin: 0;
      font-size: 14px;
      line-height: 20px;
      color: #d8c3ad
    }

    .toc:not(.toc-draft) .toc-legend {
      display: none
    }

    html.plan-hide-author-chrome .toc-controls,
    html.plan-hide-author-chrome .toc-legend {
      display: none
    }

    .toc ol {
      list-style: none;
      margin: 0;
      padding: 0
    }

    .toc>ol {
      display: flex;
      flex-direction: column;
      gap: .85rem
    }

    @media (min-width:900px) {
      .toc>ol {
        display: block;
        columns: 2;
        column-gap: 2rem
      }

      .toc>ol>li {
        break-inside: avoid;
        margin: 0 0 .85rem
      }
    }

    .toc a {
      color: #ffc174;
      text-decoration: none
    }

    .toc>ol>li>a {
      font-family: Oswald, sans-serif;
      font-size: 15px;
      line-height: 20px;
      letter-spacing: .06em;
      text-transform: uppercase
    }

    .toc ol ol {
      margin: .3rem 0 0 .15rem;
      display: flex;
      flex-direction: column;
      gap: .15rem
    }

    .toc ol ol a {
      font-family: "Plus Jakarta Sans", sans-serif;
      font-size: 14px;
      line-height: 20px;
      letter-spacing: 0;
      text-transform: none
    }

    .toc ol ol ol {
      margin: .2rem 0 0 .35rem;
      gap: .1rem
    }

    .toc ol ol ol a {
      font-size: 13px;
      line-height: 18px;
      color: #d8c3ad
    }

    .toc.toc-draft a.toc-full {
      color: #4ade80
    }

    .toc.toc-draft a.toc-empty {
      color: #f87171
    }

    h3[id] {
      scroll-margin-top: 1.5rem
    }

    html {
      scroll-behavior: auto
    }

    #plan-scroll {
      position: fixed;
      top: 0;
      right: 0;
      bottom: 0;
      width: 14px;
      z-index: 40;
      background: #31353f;
      cursor: pointer;
      touch-action: none
    }

    #plan-scroll[hidden] {
      display: none
    }

    #plan-scroll i {
      position: absolute;
      left: 2px;
      right: 2px;
      top: 0;
      border-radius: 999px;
      background: #ffc174;
      min-height: 36px
    }
  </style>
</head>

<body class="bg-surface font-body-md text-on-surface antialiased">
  <div id="plan-scroll" hidden><i></i></div>
  <main id="plan-top" class="w-full bg-surface min-h-screen">
    <div id="plan-sticky-bar" class="plan-sticky-bar" hidden>
      <div class="plan-sticky-bar__inner w-full max-w-7xl mx-auto px-space-lg lg:px-margin">
        <a class="plan-sticky-bar__title" href="#plan-top">Plán pre profesionálov</a>
        <a class="font-label-caps text-label-caps uppercase tracking-widest text-on-surface-variant hover:text-on-surface" href="/ru/plan-profesional-2.html" hreflang="ru">RU</a>
        <label class="plan-sticky-bar__toggle" for="plan-hide-ai-change">
          <input type="checkbox" id="plan-hide-ai-change" checked>
          <span>Skryť zelené zvýraznenie obsahových zmien</span>
        </label>
      </div>
    </div>
    <div class="w-full max-w-7xl mx-auto px-space-lg lg:px-margin py-space-xl flex flex-col gap-space-xl">

      <header class="flex flex-col gap-space-md max-w-4xl">
        <p class="font-label-caps text-label-caps text-primary tracking-widest uppercase">Professional · úroveň 3</p>
        <h1 class="font-headline-lg text-headline-lg-mobile md:text-headline-lg uppercase text-on-surface">Plán pre
          profesionálov</h1>
        <p class="font-body-lg text-body-lg text-on-surface-variant">Otestuj sa, vyber disciplínu a dĺžku prípravy (1 až 4 a viac mesiacov) a program ti vygeneruje plán. Plán beží v sedemdňových týždňoch. Po každom tréningu zapíšeš výkon a na karte Progres uvidíš grafy. Dokument grafy nekreslí.</p>
        <nav class="toc toc-draft" aria-label="Obsah plánu">
          <p class="toc-controls">
            <label class="toc-depth-toggle" for="toc-show-depth-3">
              <input type="checkbox" id="toc-show-depth-3" checked>
              <span>Zobrazovať nadpisy tretej úrovne v obsahu <span class="text-on-surface-variant">(napr.&nbsp;5.2.1, 7.1.1, 3.9.1)</span></span>
            </label>
          </p>
          <p class="toc-legend">Zelená časť už má text. Červená je prázdna. Keď bude plán kompletný, farby sa skryjú.
          </p>
        </nav>
      </header>

      
            <p class="font-label-caps text-label-caps text-primary tracking-widest uppercase">Časť I – Rýchly štart: úvod, diagnostika a plán</p>

      <section id="uvod-filozofia" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
        <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">1. Úvod a filozofia tréningového programu</h2>
        <p><strong>Začni tu.</strong> Otestovanie tvojej aktuálnej formy a začiatok tréningového plánu sú v tomto dokumente zámerne úplne na začiatku. Majú tri dôvody: jednoduchosť (môžeš začať trénovať čo najskôr, bez dlhého čítania), vecnosť (najprv čísla z tvojho vlastného testu, až potom teória) a zvedavosť (hneď uvidíš, kde si a aký plán ti vyjde).</p>
        <p>Postup je krátky: <a href="#vstupna-diagnostika">kapitola 2</a> ti ukáže, ako sa otestovať. Výsledky testov zadáš ako vstup do <a href="#personalizovany-plan">kapitoly 3</a>, ktorá z nich zostaví tvoj plán na 1 až 4 a viac mesiacov. Predtým si prečítaj aspoň <a href="#uvod-filozofia-07">kapitolu 1.5</a>, lebo lekárska prehliadka je podmienka. Ak chceš, prečítaj si aj 1.1 až 1.4. Disciplíny, cviky a metodiku nájdeš až za kapitolami 2 a 3 a čítaš ich podľa potreby.</p>
<h3 id="uvod-filozofia-01" class="font-headline-sm text-headline-sm uppercase">1.1 Predstavenie tréningového programu PROFESIONÁL</h3>
        <p>Tréningový program PROFESIONÁL prepája odborné a vedecké poznatky z oblasti športového
          tréningu s mojimi celoživotnými skúsenosťami s cvičením a športovou prípravou. Vychádza aj z viac ako
          10-ročnej praxe s osobným vedením ľudí pri silových tréningoch a tréningoch s vlastnou váhou.</p>
        <p>Základom programu sú tréningové postupy, ktoré som využíval pri vlastnej príprave na
          majstrovstvá sveta IFBB Fitness Challenge. V roku 2026 sa mi podarilo získať tri tituly majstra sveta a stanoviť
          tri svetové rekordy. Tieto skúsenosti ma motivovali vytvoriť tréningový systém, ktorým chcem odovzdať svoje
          poznatky a postupy aj ďalším ľuďom. <span class="source"><button type="button" class="source-label"
              aria-expanded="false" aria-controls="source-uvod-11">zdroj</button><span class="source-pop"
              id="source-uvod-11" hidden><a
                href="https://ifbb.com/wp-content/uploads/2026/01/ifbb-fitness-challenge-world-championships-2026-results.pdf#page=1"
                target="_blank" rel="noopener noreferrer">1. miesto – Fitness Challenge Gold – Individual.</a><a
                href="https://ifbb.com/wp-content/uploads/2026/01/Results_World-Championships-Fitness_Challenge_november_2026.pdf#page=5"
                target="_blank" rel="noopener noreferrer">1. miesto – Fitness Challenge SpeedFIT – Individual.</a><a
                href="https://ifbb.com/wp-content/uploads/2026/01/Results_World-Championships-Fitness_Challenge_november_2026.pdf#page=14"
                target="_blank" rel="noopener noreferrer">1. miesto – Fitness Challenge Gold – Mixed Couples.</a><a
                href="https://www.facebook.com/SAFKSTOFFICIAL/posts/svetov%C3%A9-rekordy-a-zlato-ifbb-fitness-challenge-majstrovstv%C3%A1-sveta-2026-fitness-c/1447839687474761/"
                target="_blank" rel="noopener noreferrer">SAFKST – svetové rekordy a zlato MS 2026.</a><a
                href="https://sita.sk/slovaci-sa-z-ms-v-santa-susanne-vracaju-s-21-medailami-a-tromi-svetovymi-rekordmi/"
                target="_blank" rel="noopener noreferrer">SITA – tri svetové rekordy z MS.</a><a
                href="https://imginn.com/p/DfLaoyMDOj8/" target="_blank" rel="noopener noreferrer">Instagram – záznam z
                MS.</a></span></span></p>
        <p>Cieľom programu PROFESIONÁL je rozvíjať štyri hlavné piliere fyzickej zdatnosti – silu,
          silovú vytrvalosť, rýchlosť a dynamiku a kondičnú vytrvalosť. Ich vzájomným prepájaním program podporuje
          komplexný rozvoj fyzickej výkonnosti. Ďalším benefitom je budovanie svalovej sily a formovanie postavy ako
          prirodzený výsledok tréningového progresu.</p>
        <p>Program je navrhnutý ako personalizovaný tréningový systém, ktorý sa prispôsobuje tvojej
          aktuálnej fyzickej pripravenosti, možnostiam a individuálnym cieľom. Prostredníctvom dokumentu a mobilnej
          aplikácie získavaš tréningový plán, metodické pokyny a nástroje na sledovanie vlastného progresu.</p>
        <p>Mojím cieľom je ponúknuť ti praktický a systematický spôsob tréningu, ktorý ti pomôže
          zlepšovať výkonnosť vo Fitness Challenge aj v ďalších športových a bežných fyzických aktivitách.</p>

<h3 id="uvod-filozofia-03" class="font-headline-sm text-headline-sm uppercase">1.2 Štyri hlavné piliere fyzickej zdatnosti</h3>

<span id="uvod-filozofia-02"></span>

<p>Komplexná fyzická zdatnosť v tomto programe znamená spoločné použitie štyroch pilierov: sily, silovej vytrvalosti, rýchlosti a dynamiky a kondičnej vytrvalosti. Výbušnosť nie je samostatný pilier. Patrí do rýchlosti a dynamiky.</p>
<p>Každá z nich má pri fyzickom výkone svoju úlohu. Sila ti pomáha zvládať náročné cviky a záťaž, silová
          vytrvalosť udržať opakovaný svalový výkon, rýchlosť a dynamika umožňujú vykonávať pohyby svižne a výbušne a
          kondičná vytrvalosť pomáha zvládať dlhšie zaťaženie a opakovať výkon aj napriek únave.</p>
<p>Najlepší športovci a skutoční majstri dokážu rozvíjať všetky tieto oblasti na špičkovej úrovni. Práve ich
          vyvážený rozvoj a schopnosť využiť ich spoločne im umožňujú dosahovať výnimočné výkony. Cieľom nie je byť
          výborný iba v jednej oblasti, ale dosiahnuť všestrannú fyzickú pripravenosť, ktorá sa prejaví v rôznych
          pohybových a športových situáciách. <span class="source"><button type="button" class="source-label"
              aria-expanded="false" aria-controls="source-uvod-13">zdroj</button><span class="source-pop"
              id="source-uvod-13" hidden><a
                href="https://www.ausport.gov.au/clearinghouse/evidence/strength-and-conditioning" target="_blank"
                rel="noopener noreferrer">Australian Sports Commission – Strength and Conditioning for Sport. Oblasti
                športovej a kondičnej prípravy.</a></span></span></p>
<h3 id="uvod-filozofia-04" class="font-headline-sm text-headline-sm uppercase">1.3 Komplexný rozvoj a prepojenie pohybových schopností</h3>

<p>Komplexná fyzická zdatnosť má význam v rôznych športoch a súťažných disciplínach, pretože výkon nezávisí iba
          od jednej schopnosti. Sila, silová vytrvalosť, rýchlosť a dynamika či kondičná vytrvalosť sa navzájom
          dopĺňajú. Ak niektorá z dôležitých schopností zaostáva, môže sa stať limitujúcim faktorom aj vtedy, keď v
          ostatných oblastiach dosahuješ veľmi dobré výsledky.</p>
<p>Rovnako dôležitý je aj komplexný rozvoj svalových skupín. Tréning preto zahŕňa pohyby zamerané na hornú aj
          dolnú časť tela, stred tela, úchop a stabilizáciu. Cieľom je vytvárať vyvážený pohybový základ, ktorý využiješ
          nielen pri Fitness Challenge, ale aj v rôznych športových a bežných fyzických aktivitách.</p>
<p>Prehľad zapojených svalových skupín pri jednotlivých referenčných cvikoch je pri technike cvikov.</p>
<p>Práve na ich prepojenie sa zameriava disciplína <strong>Fitness Challenge</strong>, v ktorej si môžeš
          prakticky preveriť svoju fyzickú pripravenosť prostredníctvom šiestich rôznych cvikov. Nejde len o to, koľko
          sily máš alebo koľko opakovaní zvládneš, ale aj o to, ako dokážeš udržať výkon a zvládať únavu počas celého
          testu. <span class="source"><button type="button" class="source-label" aria-expanded="false"
              aria-controls="source-uvod-12">zdroj</button><span class="source-pop" id="source-uvod-12" hidden><a
                href="https://www.acsm.org/wp-content/uploads/2025/03/GETP12_excerpt.pdf#page=4" target="_blank"
                rel="noopener noreferrer">ACSM – Guidelines for Exercise Testing and Prescription. Odborné vymedzenie
                zložiek telesnej zdatnosti.</a><a
                href="https://www.cdc.gov/physical-activity/media/pdfs/Physical_Activity_Guidelines_2nd_edition.pdf#page=107"
                target="_blank" rel="noopener noreferrer">Physical Activity Guidelines for Americans. Definícia telesnej
                zdatnosti a jej zložiek.</a><a
                href="https://www.cdc.gov/physical-activity/media/pdfs/Physical_Activity_Guidelines_2nd_edition.pdf#page=30"
                target="_blank" rel="noopener noreferrer">Physical Activity Guidelines for Americans, 2nd edition
                (2018), strana 30.</a><a href="https://ifbbfitnesschallenge.com/about-fitness-challenge"
                target="_blank" rel="noopener noreferrer">IFBB – About Fitness Challenge. Charakteristika
                disciplíny.</a></span></span></p>
<p>Ak potrebuješ orientačné porovnanie dôrazu s inými súťažnými formátmi, je v prílohe F. Nie je to laboratórne meranie ani oficiálna klasifikácia federácií.</p>
<h3 id="uvod-filozofia-06" class="font-headline-sm text-headline-sm uppercase">1.4 Ako používať dokument a aplikáciu</h3>
<p>Dokument a aplikácia sú jeden systém. Dokument vysvetľuje metodiku a pravidlá. Aplikácia z nich zostaví tvoj plán, spúšťa tréningy a sleduje progres.</p>
<p>Poradie dokumentu je zámerne praktické: najprv diagnostika (2) a zostavenie plánu (3). Potom nasleduje vysvetlenie, prečo plán vyzerá tak, ako vyzerá: disciplíny (4), cviky a technika (5), základy tréningu (6), štyri piliere (7) a rozcvička s prevenciou (8). Za nimi je regenerácia a progres (9) a prílohy A až F.</p>
<p>Žlté značky spúšťajú v aplikácii daný typ tréningu: <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Silový tréning</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>EMOM</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Gold</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>SpeedFIT</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Šprintové intervaly</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Tempo 70–80 %</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Light cardio</span>.</p>
<h3 id="uvod-filozofia-07" class="font-headline-sm text-headline-sm uppercase">1.5 Očakávania, zodpovednosť a bezpečnosť</h3>
        <p><strong>Na čom program stojí.</strong> Program PROFESIONÁL vychádza z mojich vlastných skúseností z celoživotného cvičenia, z viac ako 10 rokov práce s ľuďmi a z prípravy na majstrovstvá sveta. Opieram sa aj o odborné zdroje uvedené pri jednotlivých kapitolách. Je to tréningový návod, nie zdravotnícka služba.</p>
        <p><strong>Pre koho je.</strong> Pre skúsených športovcov, ktorí sú zdraví. Program obsahuje maximálne testy, intenzívne intervaly a ťažké cviky.</p>
        <p><strong>Lekárska prehliadka je podmienka.</strong> Pred začatím absolvuj lekársku prehliadku vrátane posúdenia srdcovo-cievneho systému a pohybového aparátu. Nechaj si potvrdiť, že môžeš vykonávať takúto záťaž. Až po potvrdení zdravotného stavu lekárom môžeš program využívať naplno, vrátane maximálnych testov. Prehliadku opakuj podľa odporúčania lekára a pri každej zmene zdravotného stavu. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-acsm-screen">zdroj</button><a class="source-pop" id="source-acsm-screen" href="https://doi.org/10.1249/MSS.0000000000000664" target="_blank" rel="noopener noreferrer" hidden>Riebe et al. (2015). Updating ACSM’s Recommendations for Exercise Preparticipation Health Screening. Medicine &amp; Science in Sports &amp; Exercise, 47(11), 2473–2479.</a></span></p>
        <p><strong>Tvoja zodpovednosť.</strong> Trénuj podľa svojho zdravotného stavu a možností. Pri bolesti na hrudi, ostrej bolesti, závrate, nevoľnosti, nezvyčajnej dýchavičnosti alebo necitlivosti tréning ukonči a vyhľadaj lekára. Dodržiavaj techniku, poradie tréningov a čas na regeneráciu. Výsledky sa líšia podľa genetiky, skúseností aj dôslednosti.</p>
        <p><strong>Vyhlásenie.</strong> Používaním programu potvrdzuješ, že si absolvoval lekársku prehliadku, že ti lekár potvrdil zdravotnú spôsobilosť na takúto záťaž a že program používaš na vlastnú zodpovednosť. Program nenahrádza lekárske posúdenie ani zdravotnú starostlivosť. Autor nezodpovedá za škody vzniknuté nedodržaním týchto podmienok, v rozsahu, v ktorom to umožňuje právny poriadok.</p>
      
      </section>

 <section id="vstupna-diagnostika" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">2. Vstupné testovanie a stanovenie tréningovej úrovne</h2>

 <h3 id="vstupna-diagnostika-01" class="font-headline-sm text-headline-sm uppercase">2.1 Účel vstupného testovania</h3>
 <p>Vstupné testovanie zisťuje aktuálnu výkonnosť športovca pred programom PROFESIONÁL a dáva východiskové údaje pre personalizovaný plán.</p>
 <p>Zisťujú sa najmä:</p>
 <ol class="list-none pl-0 font-body-lg text-body-lg space-y-space-sm">
 <li><strong>1.</strong> Pohlavie a vek.</li>
 <li><strong>2.</strong> Tréningové skúsenosti a športová minulosť.</li>
 <li><strong>3.</strong> Pravidelnosť a frekvencia doterajšieho tréningu.</li>
 <li><strong>4.</strong> Aktuálna telesná hmotnosť (pri zhyboch a dipoch vstupuje do výpočtu prídavnej záťaže).</li>
 <li><strong>5.</strong> Potvrdenie lekárskej prehliadky a zdravotný stav (pozri 1.5).</li>
 </ol>
 <p>Tieto údaje sa používajú pri dĺžke prípravy, tréningových parametroch a individuálnej záťaži.</p>

 <span id="vstupna-diagnostika-02"></span>

 <h3 id="vstupna-diagnostika-03" class="font-headline-sm text-headline-sm uppercase">2.2 Testovanie výkonnosti a stanovenie vstupných hodnôt</h3>
 <p>Pred programom sa otestuje výkonnosť v cvikoch Fitness Challenge Gold. Test má tri časti:</p>
 <ol class="list-none pl-0 font-body-lg text-body-lg space-y-space-sm">
 <li><strong>1.</strong> Testovanie maximálnej sily.</li>
 <li><strong>2.</strong> Testovanie silovej vytrvalosti a overenie v EMOM.</li>
 <li><strong>3.</strong> Testovanie rýchlosti (SpeedFIT).</li>
 </ol>
 <p>Počítajú sa iba technicky platné opakovania. Test sa ukončí pri strate správnej techniky. Ak sa text techniky a oficiálny dokument rozchádzajú, platí oficiálny dokument.</p>
 <p>Podmienky testu majú byť pri opakovanom meraní rovnaké: hmotnosť pomôcok, technické kritériá, spôsob zápisu, primerané prestávky medzi pokusmi a dostatočná regenerácia pred testom. Inak sa výsledky nedajú porovnávať ani použiť na sledovanie progresu.</p>
 <p><strong>Rozloženie testov.</strong> Testy rozlož na tri dni, medzi nimi aspoň jeden deň ľahký pohyb alebo voľno. Doplnenie po teste je len odporúčanie, nie povinnosť ani priorita.</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Deň</th>
 <th>Testy</th>
 <th>Voliteľné doplnenie po teste</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1</td>
 <td>3–5RM: zhyby so záťažou, dipy so záťažou, mŕtvy ťah alebo drep</td>
 <td>2–3 série po 5 opakovaní na približne 70–80 % odhadovaného 1RM, oddych 2–3 minúty, rezerva aspoň 2 opakovania. Je to krátky technický objem, nie ďalší test.</td>
 </tr>
 <tr>
 <td>2</td>
 <td>Maximum za minútu: drep s príťahom, výpady, zdvihy nôh k hrazde, angličáky. Maximum v sérii: zhyby, dipy</td>
 <td>10–15 minút ľahkého kardia v druhej zóne a mobilita</td>
 </tr>
 <tr>
 <td>3</td>
 <td>SpeedFIT hneď po rozcvičke, potom overovací EMOM (5 minút na cvik)</td>
 <td>10–15 minút ľahkého kardia</td>
 </tr>
 </tbody>
 </table>
 </div>

<h3 id="vstupna-diagnostika-11" class="font-headline-sm text-headline-sm uppercase">2.2.1 A. Testovanie maximálnej sily</h3>
 <p>Cieľom je východisková záťaž pre silové cviky. Testuje sa 3–5RM: najvyššia záťaž, s ktorou športovec zvládne 3 až 5 technicky správnych opakovaní.</p>
 <p>Postup: primeraná rozcvička, postupné zvyšovanie hmotnosti, zápis najvyššej záťaže v rozsahu 3–5 opakovaní, koniec pri strate techniky.</p>
 <p>Testujú sa zhyby so záťažou, dipy so záťažou a mŕtvy ťah alebo drep podľa zamerania programu. Pri príprave na 1 až 3 mesiace sa z dolných končatín vyberie jeden cvik. Pri príprave na 4 a viac mesiacov potrebuješ oba, lebo silová fáza má v týždni mŕtvy ťah aj drep. Druhý z nich otestuj v iný deň, aby únava neskreslila výsledok. Ak tabuľka nižšie uvádza oba, ide o ilustráciu výpočtu, nie o pokyn testovať oba naraz.</p>
 <p>Z 3–5RM sa odhadne 1RM. Ide o orientačný odhad, nie o namerané maximum. Presnosť sa líši podľa cviku a športovca. Východisková pracovná záťaž je 80&nbsp;% tohto odhadu.</p>
 <p>Odhadované 1RM a telesnú hmotnosť zadávaš do kalkulačky, nie pracovnú záťaž. Aplikácia dopočíta 80 %.</p>
 <p><strong>Orientačný vzťah k 1RM:</strong></p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Výsledok testovania</th>
 <th>Podiel z 1RM</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>3RM</td>
 <td>93&nbsp;%</td>
 </tr>
 <tr>
 <td>4RM</td>
 <td>90&nbsp;%</td>
 </tr>
 <tr>
 <td>5RM</td>
 <td>87&nbsp;%</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>Percentá sú orientačné podľa NSCA Training Load Chart. Štúdie o predikcii 1RM sa týkajú najmä drepu a mŕtveho ťahu. Odporúčanie záťaže od približne 80&nbsp;% 1RM pri rozvoji sily je v prehľade ACSM. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-vstup-1rm">zdroj</button><span class="source-pop" id="source-vstup-1rm" hidden><a href="https://sapiensmoves.com/wp-content/uploads/2021/08/nsca_training_percentage-load_chart-1.pdf" target="_blank" rel="noopener noreferrer">NSCA – Training Load Chart: orientačný vzťah 3–5RM k percentu 1RM (3RM približne 93&nbsp;%, 4RM 90&nbsp;%, 5RM 87&nbsp;%).</a><a href="https://pubmed.ncbi.nlm.nih.gov/12580673/" target="_blank" rel="noopener noreferrer">Kravitz et al. (2003) – Prediction of 1 Repetition Maximum in High-School Power Lifters (PubMed).</a><a href="https://paulogentil.com/pdf/The%20Accuracy%20of%20Prediction%20Equations%20for%20Estimating%201-RM%20Performance%20in%20the%20Bench%20Press%2C%20Squat%2C%20and%20Deadlift.pdf" target="_blank" rel="noopener noreferrer">LeSuer et al. (1997) – The Accuracy of Prediction Equations for Estimating 1-RM Performance (drep, mŕtvy ťah, bench press).</a><a href="https://pubmed.ncbi.nlm.nih.gov/41843416/" target="_blank" rel="noopener noreferrer">ACSM (2026) – Resistance Training Prescription for Muscle Function, Hypertrophy, and Physical Performance (PubMed).</a></span></span></p>
 <p><strong>Výpočet.</strong> Medzivýsledky sa nezaokrúhľujú. Konečná hodnota sa zaokrúhli na najbližší povolený kotúč: zhyby a dipy na 1,25 kg, mŕtvy ťah a drep na 2,5 kg.</p>
 <p>Pri drepe a mŕtvom ťahu je testovaná hmotnosť celková hmotnosť činky. Odhad 1RM = testovaná hmotnosť ÷ príslušný podiel (pri 5RM delenie 0,87). Pracovná záťaž = 80&nbsp;% tohto odhadu. V pláne sa uvádza celková hmotnosť činky vrátane kotúčov.</p>
 <p>Pri zhyboch a dipoch vstupuje do výpočtu telesná hmotnosť spolu s prídavným závažím. Odhad 1RM systému = (telesná hmotnosť + prídavok) ÷ podiel. Odhadované 1RM prídavku = odhad 1RM systému − telesná hmotnosť. Pracovná prídavná záťaž = 80&nbsp;% odhadu 1RM systému − telesná hmotnosť. V tabuľke aj v pláne sa uvádza iba prídavné závažie, nie hmotnosť tela.</p>
 <p><strong>Príklad.</strong> Telesná hmotnosť 80&nbsp;kg, všetky testy sú 5RM (87&nbsp;% odhadovaného 1RM):</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Testovaný cvik</th>
 <th>Výsledok testu (5RM)</th>
 <th>Odhadované 1RM</th>
 <th>Výpočet 80&nbsp;% (nezaokrúhlený)</th>
 <th>Východisková tréningová záťaž</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Zhyby so záťažou</td>
 <td>20&nbsp;kg</td>
 <td>35&nbsp;kg prídavné</td>
 <td>(80 + 20) ÷ 0,87 × 0,80 − 80</td>
 <td><strong>12,5&nbsp;kg</strong></td>
 </tr>
 <tr>
 <td>Dipy so záťažou</td>
 <td>30&nbsp;kg</td>
 <td>46&nbsp;kg prídavné</td>
 <td>(80 + 30) ÷ 0,87 × 0,80 − 80</td>
 <td><strong>21,25&nbsp;kg</strong></td>
 </tr>
 <tr>
 <td>Mŕtvy ťah</td>
 <td>180&nbsp;kg</td>
 <td>207&nbsp;kg</td>
 <td>180 ÷ 0,87 × 0,80</td>
 <td><strong>165&nbsp;kg</strong></td>
 </tr>
 <tr>
 <td>Drep</td>
 <td>140&nbsp;kg</td>
 <td>161&nbsp;kg</td>
 <td>140 ÷ 0,87 × 0,80</td>
 <td><strong>127,5&nbsp;kg</strong></td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>Pri zhyboch vychádza 11,95 kg a v aplikácii 12,5 kg. Pri dipoch vychádza 21,15 kg a v aplikácii 21,25 kg. Mŕtvy ťah vychádza 165 kg a drep 127,5 kg. Mŕtvy ťah a drep v jednom príklade sú len ukážka; pri príprave na 1 až 3 mesiace ostane v pláne jeden z nich.</p>

 <h3 id="vstupna-diagnostika-12" class="font-headline-sm text-headline-sm uppercase">2.2.2 B. Testovanie silovej vytrvalosti</h3>
 <p>Test zisťuje počet technicky platných opakovaní. Z neho sa vypočíta východiskový počet pre EMOM. Delenie tromi alebo štyrmi je metodické pravidlo programu PROFESIONÁL, nie univerzálny vedecký vzorec. Výsledok sa zaokrúhľuje nadol na celé číslo.</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Cvik</th>
 <th>Testovanie</th>
 <th>Výpočet</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Zhyby</td>
 <td>Maximum v jednej neprerušenej sérii</td>
 <td>Výsledok ÷ 3</td>
 </tr>
 <tr>
 <td>Drep s príťahom</td>
 <td>Maximum za 1 minútu, stále rovnaká hmotnosť kettlebellu</td>
 <td>Výsledok ÷ 3</td>
 </tr>
 <tr>
 <td>Dipy</td>
 <td>Maximum v jednej sérii, najviac 1 minúta</td>
 <td>Výsledok ÷ 3</td>
 </tr>
 <tr>
 <td>Výpady</td>
 <td>Maximum za 1 minútu; každé dokončené vykročenie je jedno opakovanie, nohy sa striedajú</td>
 <td>Výsledok ÷ 3</td>
 </tr>
 <tr>
 <td>Zdvihy nôh k hrazde</td>
 <td>Maximum za 1 minútu</td>
 <td>Výsledok ÷ 4</td>
 </tr>
 <tr>
 <td>Angličáky s jednoručkami</td>
 <td>Maximum za 1 minútu, stále rovnaká hmotnosť jednoručiek</td>
 <td>Výsledok ÷ 4, najviac 5</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>Pri zhyboch, dipoch a Toes to Bar platia kritériá techniky cvikov a oficiálnych pravidiel Gold. Tento text nové súťažné kritériá nestanovuje.</p>
 <p><strong>Príklad výpočtu referencie</strong> (ešte nie overená tréningová hodnota):</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Cvik</th>
 <th>Výsledok testu</th>
 <th>Výpočet</th>
 <th>Vypočítaná referencia</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Zhyby</td>
 <td>9</td>
 <td>9 ÷ 3</td>
 <td><strong>3</strong></td>
 </tr>
 <tr>
 <td>Drep s príťahom</td>
 <td>30</td>
 <td>30 ÷ 3</td>
 <td><strong>10</strong></td>
 </tr>
 <tr>
 <td>Dipy</td>
 <td>15</td>
 <td>15 ÷ 3</td>
 <td><strong>5</strong></td>
 </tr>
 <tr>
 <td>Výpady</td>
 <td>24</td>
 <td>24 ÷ 3</td>
 <td><strong>8</strong></td>
 </tr>
 <tr>
 <td>Zdvihy nôh k hrazde</td>
 <td>20</td>
 <td>20 ÷ 4</td>
 <td><strong>5</strong></td>
 </tr>
 <tr>
 <td>Angličáky s jednoručkami</td>
 <td>16</td>
 <td>16 ÷ 4</td>
 <td><strong>4</strong></td>
 </tr>
 </tbody>
 </table>
 </div>
 <p><strong>Overovací EMOM.</strong> Každý cvik sa overuje samostatným päťminútovým EMOM. Šesť cvikov sa v jednom päťminútovom intervale nespája. Na začiatku každej minúty športovec vykoná vypočítaný počet opakovaní daného cviku a zvyšok minúty odpočíva. Rovnaký počet sa snaží udržať vo všetkých piatich minútach. Ak to pri správnej technike nezvládne, východiskový počet sa zníži. Do plánu ide overená hodnota, nie nevyhnutne prvý výpočet.</p>
 <p>EMOM ako tréningový formát (práca na začiatku minúty, oddych do ďalšej minúty) je spôsob organizácie záťaže. Konkrétne delenie výsledku testu tromi alebo štyrmi ostáva pravidlom tohto programu.</p>

 <h3 id="vstupna-diagnostika-13" class="font-headline-sm text-headline-sm uppercase">2.2.3 C. Testovanie rýchlosti</h3>
 <p>Test SpeedFIT: Devil Press, Pull-Ups a Lunges po 10 technicky správnych opakovaní, meria sa čas. Jeden pokus po úplnom zotavení. Výsledok je východisková hodnota na porovnanie v 9.10.</p>

<h3 id="vstupna-diagnostika-09" class="font-headline-sm text-headline-sm uppercase">2.3 Vyhodnotenie výsledkov a stanovenie východiskových hodnôt</h3>
 <p>Po testoch sa zapíšu východiskové hodnoty pre silu aj silovú vytrvalosť. Vyhodnotenie zahŕňa:</p>
 <ol class="list-none pl-0 font-body-lg text-body-lg space-y-space-sm">
 <li><strong>1.</strong> Výsledky testov maximálnej sily (3–5RM).</li>
 <li><strong>2.</strong> Odhadované 1RM a z neho vypočítané pracovné záťaže.</li>
 <li><strong>3.</strong> Maximálny počet opakovaní v jednotlivých cvikoch.</li>
 <li><strong>4.</strong> Vypočítané referenčné počty pre EMOM.</li>
 <li><strong>5.</strong> Výsledok samostatného päťminútového overovacieho EMOM pri každom cviku.</li>
 </ol>
 <p>Vypočítané čísla sú východisko. Upravia sa, ak športovec pri danej záťaži alebo počte opakovaní neudrží techniku. Záťaže, počty opakovaní, série a intenzita blokov majú sedieť s aktuálnou výkonnosťou a nechať priestor na postupné zvyšovanie náročnosti.</p>
 <p>Hodnoty sa zadávajú do personalizovaného plánu a sú východiskom na sledovanie progresu.</p>

 <span id="psychicka-priprava-01"></span>
 </section>

 <section id="personalizovany-plan" class="scroll-mt-24 flex flex-col gap-space-md">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">3. Personalizovaný tréningový plán PROFESIONÁL</h2>
<span id="periodizacia"></span>

<span id="psychicka-priprava"></span>


<h3 id="periodizacia-09" class="font-headline-sm text-headline-sm uppercase">3.1 Zostav si tréningový plán</h3>
          <div class="flex flex-col gap-space-md max-w-5xl">
            <h3 class="font-headline-sm text-headline-sm uppercase">Tvoj štart</h3>
            <p>Tu si vygeneruješ plán. Vyber disciplínu (Gold, Silver alebo Bronze) a dĺžku prípravy (1, 2, 3 alebo 4 a viac mesiacov), zadaj pohlavie, telesnú hmotnosť a výsledky testov z tvojho testovania. Po každej zmene sa nižšie automaticky prepočítajú tabuľky všetkých tréningov: sila, EMOM, simulácia Gold, SpeedFIT a cardio. Maximá zadáš buď ako odhadované 1RM, alebo ako výsledok testu 3–5RM (váha a počet opakovaní), z ktorého sa 1RM prepočíta. Pri zhyboch a dipoch zadávaš prídavné závažie. Pri šiestich cvikoch silovej vytrvalosti zadávaš výsledok testu z 2.2.2 B. Štart EMOM sa z neho vypočíta podľa tej istej tabuľky: výsledok ÷ 3, pri zdvihoch nôh a angličákoch ÷ 4, zaokrúhlené nadol, najmenej 1. Angličáky idú najviac na 5 za minútu. Ak vypočítaný počet v overovacom EMOM neudržíš päť minút, doplň overený počet. Je nepovinný a počíta sa nižšia z oboch hodnôt. Čísla v poliach sú príklad.</p>
            <div class="plan-choice" id="plan-months" role="group" aria-label="Dĺžka prípravy">
              <button type="button" data-months="1" aria-pressed="false">1 mesiac</button>
              <button type="button" data-months="2" aria-pressed="true">2 mesiace</button>
              <button type="button" data-months="3" aria-pressed="false">3 mesiace</button>
              <button type="button" data-months="4" aria-pressed="false">4 a viac</button>
            </div>
            <div class="plan-form">
              <label class="plan-field" id="plan-extra-wrap" hidden>Mesiacov spolu
                <input id="plan-extra" type="number" min="4" max="12" value="4">
              </label>
              <label><span>Disciplína</span>
                <select id="plan-disc">
                  <option value="g" selected>Gold</option>
                  <option value="s">Silver</option>
                  <option value="b">Bronze</option>
                </select>
              </label>
              <label><span>Pohlavie (určuje váhy)</span>
                <select id="plan-sex">
                  <option value="m">Muž</option>
                  <option value="f">Žena</option>
                </select>
              </label>
              <label>Telesná hmotnosť (kg)
                <input id="plan-bw" type="number" min="30" step="0.5" value="80">
              </label>
              <label>Zadávam maximá ako
                <select id="plan-mode">
                  <option value="1rm" selected>1RM (odhad)</option>
                  <option value="rm">Test 3–5RM (prepočítam na 1RM)</option>
                </select>
              </label>
              <label><span class="lbl-max">Odhadované 1RM zhybov, prídavné závažie (kg)</span>
                <input id="plan-max-pull" type="number" min="0" step="0.5" value="40">
                <span class="rm-only" hidden><input id="plan-reps-pull" type="number" min="1" max="10" step="1" value="5" aria-label="Opakovania zhyby"> opakovaní</span>
                <small class="rm-out" id="plan-out-pull"></small>
              </label>
              <label><span class="lbl-max">Odhadované 1RM dipov, prídavné závažie (kg)</span>
                <input id="plan-max-dip" type="number" min="0" step="0.5" value="80">
                <span class="rm-only" hidden><input id="plan-reps-dip" type="number" min="1" max="10" step="1" value="5" aria-label="Opakovania dipy"> opakovaní</span>
                <small class="rm-out" id="plan-out-dip"></small>
              </label>
              <label><span class="lbl-max">Odhadované 1RM mŕtveho ťahu (kg)</span>
                <input id="plan-max-dl" type="number" min="0" step="0.5" value="180">
                <span class="rm-only" hidden><input id="plan-reps-dl" type="number" min="1" max="10" step="1" value="5" aria-label="Opakovania mŕtvy ťah"> opakovaní</span>
                <small class="rm-out" id="plan-out-dl"></small>
              </label>
              <label class="plan-field" id="plan-squat-wrap" hidden><span class="lbl-max">Odhadované 1RM drepu (kg)</span>
                <input id="plan-max-squat" type="number" min="0" step="0.5" value="160">
                <span class="rm-only" hidden><input id="plan-reps-squat" type="number" min="1" max="10" step="1" value="5" aria-label="Opakovania drep"> opakovaní</span>
                <small class="rm-out" id="plan-out-squat"></small>
              </label>
              <label><span>Zhyby, test: maximum v jednej neprerušenej sérii</span>
                <input id="plan-pull-reps" type="number" min="1" max="99" value="9">
                <span class="plan-ver" id="plan-ver-wrap-pu"><input id="plan-ver-pu" type="number" min="1" max="99" step="1" aria-label="Overený počet za minútu, zhyby, nepovinné"> overený počet (nepovinné)</span>
                <small class="rm-out" id="plan-start-pu"></small>
              </label>
              <label><span>Dipy, test: maximum v jednej sérii, najviac 1 minúta</span>
                <input id="plan-dip-reps" type="number" min="1" max="99" value="15">
                <span class="plan-ver" id="plan-ver-wrap-dip"><input id="plan-ver-dip" type="number" min="1" max="99" step="1" aria-label="Overený počet za minútu, dipy, nepovinné"> overený počet (nepovinné)</span>
                <small class="rm-out" id="plan-start-dip"></small>
              </label>
              <label><span>Angličáky s jednoručkami, test: maximum za 1 minútu</span>
                <input id="plan-dp" type="number" min="1" max="99" value="16">
                <span class="plan-ver" id="plan-ver-wrap-dp"><input id="plan-ver-dp" type="number" min="1" max="99" step="1" aria-label="Overený počet za minútu, angličáky, nepovinné"> overený počet (nepovinné)</span>
                <small class="rm-out" id="plan-start-dp"></small>
              </label>
              <label><span>Drep s príťahom, test: maximum za 1 minútu</span>
                <input id="plan-sq" type="number" min="1" max="99" value="30">
                <span class="plan-ver" id="plan-ver-wrap-sq"><input id="plan-ver-sq" type="number" min="1" max="99" step="1" aria-label="Overený počet za minútu, drep s príťahom, nepovinné"> overený počet (nepovinné)</span>
                <small class="rm-out" id="plan-start-sq"></small>
              </label>
              <label><span>Zdvihy nôh k hrazde, test: maximum za 1 minútu</span>
                <input id="plan-ttb" type="number" min="1" max="99" value="20">
                <span class="plan-ver" id="plan-ver-wrap-ttb"><input id="plan-ver-ttb" type="number" min="1" max="99" step="1" aria-label="Overený počet za minútu, zdvihy nôh, nepovinné"> overený počet (nepovinné)</span>
                <small class="rm-out" id="plan-start-ttb"></small>
              </label>
              <label><span>Výpady, test: maximum za 1 minútu</span>
                <input id="plan-lunge" type="number" min="1" max="99" value="24">
                <span class="plan-ver" id="plan-ver-wrap-lun"><input id="plan-ver-lun" type="number" min="1" max="99" step="1" aria-label="Overený počet za minútu, výpady, nepovinné"> overený počet (nepovinné)</span>
                <small class="rm-out" id="plan-start-lun"></small>
              </label>
            </div>
            <p id="plan-phase" class="plan-note" hidden></p>
          </div>

          <p class="plan-note" id="plan-orient"><strong>Tabuľky sú orientačné.</strong> Progresovať sa nedá do nekonečna. Ak v niektorom týždni záťaž (silovú alebo kondičnú) už nezvládaš zvýšiť, je v poriadku od toho týždňa ju len udržiavať. Dokonca ju môžeš znížiť na predošlú úroveň a tú držať. Pri udržiavaní drž intenzitu (váhu, tempo, čas v okne), aj keď je menej sérií alebo opakovaní.</p>
          <h3 id="personalizovany-plan-sila" class="font-headline-sm text-headline-sm uppercase">3.1.1 Silový tréning</h3>
          <p>Silový tréning je prvý tréning v cykle: tri cviky, 3–5 sérií po 3–5 opakovaní. Váha rastie raz za týždeň. V silovej fáze je každý štvrtý týždeň odľahčenie. V silovej fáze je sila trikrát do týždňa a váha z tabuľky platí pre všetky silové tréningy daného týždňa. Rozpis cvikov je v 3.5. Pri príprave na 4 a viac mesiacov sa preto zadáva aj drep.</p>
          <div id="plan-strength" class="plan-wrap bg-surface-container-low rounded-lg"></div>
          <h3 id="personalizovany-plan-emom" class="font-headline-sm text-headline-sm uppercase">3.1.2 EMOM</h3>
          <p>EMOM je druhý hlavný tréning týždňa. V komplexnej fáze je v deň 3 a v polovičnej dĺžke v deň 6. Na začiatku každej minúty urobíš pevný počet opakovaní a zvyšok minúty oddychuješ. Cviky pribúdajú rovnako ako v simulácii. Pri raste platí pravidlo jednej veci: v jednom týždni rastie buď dĺžka bloku, alebo počet opakovaní, nikdy oboje naraz.</p>
          <div id="plan-emom" class="plan-wrap bg-surface-container-low rounded-lg"></div>
          <h3 id="personalizovany-plan-sim" class="font-headline-sm text-headline-sm uppercase">3.1.3 Simulácia Gold</h3>
          <p>Simulácia je v komplexnej fáze v deň 5 a v poslednom mesiaci v deň 4. Rastú dve veci naraz: počet cvikov (3 až 6) a čas práce aj oddychu (1:00 až 2:00). Posledné dva týždne je v simulácii všetkých šesť cvikov v súťažnom poradí.</p>
          <div id="plan-sim" class="plan-wrap bg-surface-container-low rounded-lg"></div>
          <h3 id="personalizovany-plan-speed" class="font-headline-sm text-headline-sm uppercase">3.1.4 SpeedFIT</h3>
          <p>SpeedFIT ide v dni 1 hneď po sile. Tri pokusy s oddychom 3–5 minút. Číslo je počet opakovaní na každom z troch stanovíšť (angličáky, zhyby, výpady).</p>
          <div id="plan-speed" class="plan-wrap bg-surface-container-low rounded-lg"></div>
          <h3 id="personalizovany-plan-cardio" class="font-headline-sm text-headline-sm uppercase">3.1.5 Cardio</h3>
          <p>Šprintové intervaly idú po sile a stredne ťažké intervaly po EMOM. Ľahké kardio v druhej zóne (30–60 minút) tabuľku nemá.</p>
          <p><strong>Šprintové intervaly (15 minút po sile)</strong></p>
          <div id="plan-sprint" class="plan-wrap bg-surface-container-low rounded-lg"></div>
          <p><strong>Stredne ťažké intervaly (30 minút po EMOM)</strong></p>
          <div id="plan-tempo" class="plan-wrap bg-surface-container-low rounded-lg"></div>

<h3 id="periodizacia-01" class="font-headline-sm text-headline-sm uppercase">3.2 Charakteristika individuálneho plánu a zodpovednosť športovca</h3>

<p>Personalizovaný tréningový plán je produkt programu PROFESIONÁL. Vzniká zo vstupných údajov a testu, skladá štyri piliere z a v aplikácii sa z neho stane rozvrh, ktorý vieš posunúť len tak, aby ostala nadväznosť. Súťažná príprava je pokračovanie toho istého plánu, nie druhý systém.</p>

 <p>Plán má tri základné fázy:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Silová fáza</strong> (len pri príprave na 4 a viac mesiacov). Tri rôzne silové tréningy s doplnkovými cvikmi, tri dni ľahkého kardia alebo aktívneho pohybu a jeden deň voľna.</li>
 <li><strong>Komplexná fáza</strong> (posledné 3 mesiace, alebo celá príprava pri kratšej dĺžke). Sedemdňový týždeň so silou, EMOM a simuláciou, simulácia rastie z 1:00 / 1:00 na 2:00 / 2:00.</li>
 <li><strong>Posledný mesiac.</strong> Sedemdňový týždeň s dvomi simuláciami (3.5).</li>
 </ul>
 <p>Odľahčovací týždeň je týždeň so zníženou záťažou, ktorý pomáha zvládnuť únavu. Podrobnosti sú v 3.7.2.</p>
 
<h3 id="psychicka-priprava-02" class="font-headline-sm text-headline-sm uppercase">3.2.1 Disciplína a návyky pri dodržaní plánu</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Vopred si vyber pevný čas tréningu a zapíš ho do kalendára.</li>
 <li>Ak sa nedá plný tréning, urob skrátenú verziu: radšej kratší tréning ako žiadny.</li>
 <li>Zapisuj každý tréning hneď po ňom.</li>
 <li>Pripravuj si veci večer vopred.</li>
 <li>Neprecenuj motiváciu, spoliehaj sa na rutinu.</li>
 <li>Neskipuj voľný deň a regeneráciu, sú súčasťou plánu.</li>
 </ul>
 
<h3 id="periodizacia-06" class="font-headline-sm text-headline-sm uppercase">3.3 Tvorba individuálneho tréningového plánu</h3>
 <p class="max-w-4xl">Vo všetkých fázach sa opakuje sedem dní, takže rozvrh sedí na kalendárny týždeň. Silová fáza, komplexná fáza a posledný mesiac majú každá vlastný týždeň.</p>
 
<h3 id="periodizacia-05" class="font-headline-sm text-headline-sm uppercase">3.4 Tréningový rozvrh a frekvencia</h3>
 <p>Týždne všetkých fáz sú v tabuľkách nižšie. Simulácia Gold je v komplexnej fáze raz týždenne, v deň 5. V poslednom mesiaci je v deň 4 a druhýkrát v deň 5 ľahším tempom. Silová fáza simuláciu nemá. Samostatný test navyše netreba. Vstupný test je na začiatku dokumentu a záverečný na konci.</p>
 
 
<h3 id="periodizacia-07" class="font-headline-sm text-headline-sm uppercase">3.5 Štruktúra tréningového týždňa</h3>
 <h3 class="font-headline-sm text-headline-sm uppercase">Komplexná fáza</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Deň</th>
 <th>Tréning</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1</td>
 <td>Sila, potom SpeedFIT (3 série, oddych 3–5 minút), potom 15 minút šprint intervalov</td>
 </tr>
 <tr>
 <td>2</td>
 <td>Rehab + ľahké kardio 30–60 minút</td>
 </tr>
 <tr>
 <td>3</td>
 <td>EMOM + 30 minút stredne ťažkých intervalov</td>
 </tr>
 <tr>
 <td>4</td>
 <td>Rehab + ľahké kardio 30–60 minút + masáž</td>
 </tr>
 <tr>
 <td>5</td>
 <td>Simulácia súťaže</td>
 </tr>
 <tr>
 <td>6</td>
 <td>Sila + EMOM, oboje s polovičným počtom sérií</td>
 </tr>
 <tr>
 <td>7</td>
 <td>Voľno</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>Rehab je ľahká mobilita, aktivačné a kompenzačné cviky bez únavy (8.5). V deň 6 drž váhu aj počty opakovaní daného týždňa a skráť len objem: v sile polovicu sérií, napríklad 3 namiesto 5, v EMOM polovicu minút na každý cvik, napríklad 5 namiesto 10. Nepárny počet zaokrúhli nahor. SpeedFIT a šprinty v deň 6 nie sú.</p>
 <h3 class="font-headline-sm text-headline-sm uppercase">Posledný mesiac</h3>
 <p>Posledný mesiac má sedem dní, takže sa opakuje presne po týždni. Má dve simulácie týždenne, takže je najbližšie k súťaži. Ľahký deň je len jeden, preto druhú simuláciu naozaj choď ľahšie. Ak výkon klesá alebo sa únava hromadí, daj v deň 5 namiesto druhej simulácie ľahké kardio.</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Deň</th>
 <th>Tréning</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1</td>
 <td>Sila, potom SpeedFIT (3 pokusy, oddych 3–5 minút), potom 15 minút šprint intervalov</td>
 </tr>
 <tr>
 <td>2</td>
 <td>EMOM + 30 minút stredne ťažkých intervalov</td>
 </tr>
 <tr>
 <td>3</td>
 <td>Aktívny pohyb + ľahké kardio 30–60 minút + masáž (stačí každý druhý týždeň)</td>
 </tr>
 <tr>
 <td>4</td>
 <td>Simulácia súťaže</td>
 </tr>
 <tr>
 <td>5</td>
 <td>Simulácia súťaže, trochu ľahšie tempo: rovnaké cviky a časy ako v deň 4, ale s rezervou, nie na maximum</td>
 </tr>
 <tr>
 <td>6</td>
 <td>Sila 3 série po 3 opakovania s váhou daného týždňa, potom EMOM s polovičnou dĺžkou bloku na cvik</td>
 </tr>
 <tr>
 <td>7</td>
 <td>40 minút stredne ťažkých intervalov + aktívny pohyb</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>Polovičný EMOM znamená polovicu minút na každý cvik, počet opakovaní za minútu ostáva. Namiesto 10 minút ideš 5. Nepárny počet zaokrúhli nahor, napríklad zo 7 na 4. SpeedFIT a šprinty v deň 6 nie sú. V deň 7 použi prácu a okno z tabuľky stredne ťažkých intervalov (3.1.5), len dlhšie.</p>
 <p class="ai-change">Ak plán končí súťažou, posledné štyri dni pred ňou idú podľa 3.9.3.</p>
 <h3 class="font-headline-sm text-headline-sm uppercase">Silová fáza (pre prípravu na 4 a viac mesiacov)</h3>
 <p>Sila je trikrát do týždňa a medzi silovými tréningami je vždy ľahký deň. Každý silový tréning je iný: najprv hlavné cviky, potom doplnkové.</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Deň</th>
 <th>Tréning</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1</td>
 <td>Silový tréning A + doplnkové cviky</td>
 </tr>
 <tr>
 <td>2</td>
 <td>Ľahké kardio 30–60 minút alebo aktívny pohyb</td>
 </tr>
 <tr>
 <td>3</td>
 <td>Silový tréning B + doplnkové cviky</td>
 </tr>
 <tr>
 <td>4</td>
 <td>Ľahké kardio 30–60 minút alebo aktívny pohyb</td>
 </tr>
 <tr>
 <td>5</td>
 <td>Silový tréning C + doplnkové cviky</td>
 </tr>
 <tr>
 <td>6</td>
 <td>Ľahké kardio 30–60 minút alebo aktívny pohyb</td>
 </tr>
 <tr>
 <td>7</td>
 <td>Voľno</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>Hlavné cviky: 3–5 sérií po 3–5 opakovaní, oddych 3 minúty, váha z tabuľky 3.1.1 pre daný týždeň. Doplnkové cviky z prílohy C: 3 série po 6–10 opakovaní, rezerva 2–3 opakovania. Ak je cvik s vlastnou váhou v tomto rozsahu príliš ľahký, pridaj záťaž. Ak sa medzi silovými tréningami nestíhaš zotaviť, zníž hlavné cviky na 3 série a váhu drž.</p>
 <h3 class="font-headline-sm text-headline-sm uppercase">Variant 1: tréningy podľa zamerania</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Tréning</th>
 <th>Hlavné cviky</th>
 <th>Doplnkové cviky</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>A</td>
 <td>Zhyby, mŕtvy ťah</td>
 <td>Príťahy v ľahu, biceps curl, sed-ľah so záťažou</td>
 </tr>
 <tr>
 <td>B</td>
 <td>Dipy, drep</td>
 <td>Military press, dipy na lavičke, švih kettlebellom</td>
 </tr>
 <tr>
 <td>C</td>
 <td>Zhyby, dipy, mŕtvy ťah</td>
 <td>Dipy na kruhoch, zhyby podhmatom, výpady s jednoručkami</td>
 </tr>
 </tbody>
 </table>
 </div>
 <h3 class="font-headline-sm text-headline-sm uppercase">Variant 2: vždy tri hlavné cviky</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Tréning</th>
 <th>Hlavné cviky</th>
 <th>Doplnkové cviky</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>A</td>
 <td>Zhyby, dipy, mŕtvy ťah</td>
 <td>Príťahy v ľahu, military press, sed-ľah so záťažou</td>
 </tr>
 <tr>
 <td>B</td>
 <td>Zhyby, dipy, drep</td>
 <td>Biceps curl, dipy na kruhoch, švih kettlebellom</td>
 </tr>
 <tr>
 <td>C</td>
 <td>Zhyby, dipy a striedavo mŕtvy ťah (nepárny týždeň) alebo drep (párny týždeň)</td>
 <td>Kliky, výpady s jednoručkami, trh kettlebellom</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>Vo variante 2 je mŕtvy ťah aj drep v týždni aspoň raz. Zhyby a dipy sú v ňom trikrát, preto je náročnejší na lakte a ramená. Ak si nie si istý, začni variantom 1. Doplnkové cviky sa v rámci týždňa neopakujú. V odľahčovacom týždni zníž aj ich objem približne na polovicu.</p>
 <p>Váha v sile rastie týždeň po týždni a každý štvrtý týždeň je odľahčenie.</p>
 
<h3 id="periodizacia-10" class="font-headline-sm text-headline-sm uppercase">3.6 Zaradenie tréningových modulov</h3>
 <p>Deň 1 spája silu, SpeedFIT a šprint. EMOM a tempo idú spolu v komplexnej fáze v deň 3 a v poslednom mesiaci v deň 2. Kratšia sila s polovičným EMOM je v komplexnej fáze aj v poslednom mesiaci v deň 6. Všetky väzby sú v tabuľkách týždňa.</p>
 
<h3 id="periodizacia-03" class="font-headline-sm text-headline-sm uppercase">3.7 Progresia a periodizácia tréningového plánu</h3>


 <p class="max-w-4xl">Váha v sile a krok simulácie sa menia raz za týždeň. Keď je v týždni tá istá jednotka viackrát, všetky opakovania držia čísla toho týždňa.</p>
 
<h3 id="periodizacia-02" class="font-headline-sm text-headline-sm uppercase">3.7.1 Tréningové fázy</h3>
 <p class="max-w-4xl">Simulácia začína na 1:00 / 1:00 a končí na 2:00 / 2:00. Ideálny krok je 5 sekúnd týždenne. Pri kratšej príprave je krok väčší a čas sa rozdelí rovnomerne. Plný formát 2:00 / 2:00 držíš 1 až 4 týždne, optimálne 2. Dlhšie nemá veľký zmysel, kratšie ako týždeň je málo na adaptáciu.</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Dĺžka</th>
 <th>Ako príprava ide</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1 mesiac</td>
 <td>4 týždne. Krok je 15 sekúnd a posledný týždeň skočí na 2:00 / 2:00. Je to jediný týždeň na plnom formáte.</td>
 </tr>
 <tr>
 <td>2 mesiace</td>
 <td>8 týždňov. Čas je rozdelený plynulo, krok 10 sekúnd. Posledné 2 týždne sú 2:00 / 2:00.</td>
 </tr>
 <tr>
 <td>3 mesiace</td>
 <td>12 týždňov. Krok sa blíži k 5 sekundám. Posledné 2 týždne sú 2:00 / 2:00.</td>
 </tr>
 <tr>
 <td>4 a viac mesiacov</td>
 <td>Najprv čisto silová fáza a ľahké kardio. Doplnkové cviky sú v nej v poriadku. Posledné 3 mesiace sú komplexný plán.</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>Pri príprave na 4 a viac mesiacov sú v úvodnej silovej fáze doplnkové cviky v poriadku. V komplexnom pláne ostáva práca na súťažných cvikoch.</p>

<h3 id="periodizacia-04" class="font-headline-sm text-headline-sm uppercase">3.7.2 Regulačné a odľahčovacie obdobia</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Silová fáza (4+ mesiacov):</strong> každý štvrtý týždeň odľahčenie, približne polovičný objem (menej sérií), rovnaká váha alebo nižšia.</li>
 <li><strong>Komplexná fáza:</strong> odľahčovací týždeň sa nepridáva, lebo simulácia rastie týždeň po týždni. Ak sa únava hromadí, podrž čísla toho týždňa.</li>
 <li><strong>Pred súťažou:</strong> posledné dni znižuj objem, intenzitu drž. Presné rozloženie je v 3.9.3.</li>
 </ul>

<h3 id="periodizacia-12" class="font-headline-sm text-headline-sm uppercase">3.7.3 Orientačný progres: kedy záťaž len udržiavaš</h3>
 <p>Týždenné čísla v tabuľkách (aj v kalkulačke) sú orientačné. Progresovať sa nedá do nekonečna. Telo sa prispôsobuje a prírastky sa postupne spomaľujú. Je preto možné, že od určitého týždňa už záťaž (silovú alebo kondičnú) nepôjde posúvať. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-progres-01">zdroj</button><span class="source-pop" id="source-progres-01" hidden><a href="https://sfu.ca/~ryand/kin343/ACSMresistance.pdf" target="_blank" rel="noopener noreferrer">Ratamess et al. (2009). Progression Models in Resistance Training for Healthy Adults. Medicine &amp; Science in Sports &amp; Exercise (ACSM Position Stand).</a><a href="https://pubmed.ncbi.nlm.nih.gov/33629972" target="_blank" rel="noopener noreferrer">Spiering et al. (2021). Maintaining physical performance: the minimal dose of exercise needed to preserve endurance and strength over time. Journal of Strength and Conditioning Research, 35(5), 1449–1458.</a></span></span></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Nezvládneš čísla týždňa:</strong> opakuj čísla predchádzajúceho týždňa. Ak ani tie nejdú technicky čisto, vráť sa na úroveň posledného týždňa, ktorý si zvládol dobre.</li>
 <li><strong>Od určitého týždňa už len udržiavaš:</strong> je to v poriadku. Záťaž nechaj na úrovni, ktorú zvládaš, a ďalej ju nezvyšuj.</li>
 <li><strong>Pri únave alebo stagnácii</strong> záťaž zníž na predošlú úroveň tréningu a tú udržiavaj. Čísla potom opäť zvyšuj len ak sa cítiš dobre.</li>
 <li><strong>Pri udržiavaní drž intenzitu</strong> (váha, tempo, čas v okne), aj keď znížiš počet sérií alebo opakovaní. Intenzita je pri udržiavaní dôležitejšia ako objem.</li>
 </ul>
 <p>Platí to hlavne pri dlhšej príprave (3 mesiace a viac) a pri silovej fáze, kde už blízko k 90 % tvojho 1RM nemá zmysel pridávať ďalej. Súťažné čísla (simulácia 2:00 / 2:00 so šiestimi cvikmi) sú cieľ, nie povinnosť, ktorú musíš splniť každý týždeň. Ak nie si na čísla pripravený, dôležitejšie je prísť na súťaž čerstvý a technicky čistý.</p>
 
<h3 id="periodizacia-08" class="font-headline-sm text-headline-sm uppercase">3.8 Používanie plánu v mobilnej aplikácii</h3>

<p><strong>Personalizovaný tréningový plán</strong></p>
<p>Program PROFESIONÁL sa prispôsobuje tvojej aktuálnej fyzickej pripravenosti, možnostiam a cieľom. Po vyplnení
 vstupných parametrov v aplikácii sa vytvorí individuálny plán s obsahom jednotlivých tréningov.</p>
<p><strong>Tréningový rozvrh</strong></p>
<p>Aplikácia vytvorí odporúčaný rozvrh tréningov a regenerácie. Môžeš si ho upraviť podľa svojich časových
 možností, no odporúčame zachovať navrhnuté poradie a rozloženie tréningov, aby bola dodržaná ich nadväznosť a
 dostatočný priestor na regeneráciu.</p>
<p><strong>Sledovanie progresu</strong></p>
<p>Počas programu môžeš sledovať absolvované tréningy, tréningovú záťaž a svoj výkonnostný progres. Vstupné a
 výstupné testy ti umožnia porovnať výsledky a vyhodnotiť zmeny vo fyzickej a kondičnej pripravenosti.</p>

 <p>Aplikácia zobrazí kalendár s plánovanými tréningami. Nedobieháš dva tréningy v jeden deň. Ak vynecháš 3 a viac dní, zopakuj čísla posledného týždňa.</p>
 <p><strong>Keď vynecháš deň,</strong> ber ho tak, akoby si si vybral deň voľna, ľahkého kardia alebo stredne ťažkého kardia. Vynechaný hlavný tréning presuň na najbližší takýto deň v tom istom týždni. Celý rozvrh sa neposúva.</p>
 <p><strong>Prednosť majú</strong> simulácia súťaže, EMOM a sila, v tomto poradí. V silovej fáze sú to tri silové tréningy.</p>
 <p><strong>Vypadnúť môže</strong> ľahké kardio, stredne ťažké intervaly, šprinty a SpeedFIT.</p>
 <p><strong>Ak sa hlavný tréning do týždňa nezmestí,</strong> vynechaj ho. Do ďalšieho týždňa ho neprenášaš.</p>
 <p><strong>V poslednom mesiaci</strong> sú na presun dva dni: deň 3 (ľahké kardio) a deň 7 (stredne ťažké intervaly). Tréning z dní 1 a 2 presuň na deň 3, neskorší na deň 7. Ak vypadnú dva a nezmestia sa oba, ako prvú vynechaj silu z dňa 1, lebo sila je aj v deň 6. Druhá, ľahšia simulácia z dňa 5 sa nenahrádza.</p>
 

<h3 id="sutazny-rezim" class="font-headline-sm text-headline-sm uppercase">3.9 Súťažná príprava a súťažný režim</h3>

<p>Bežné obdobie končí prechodom na súťažnú prípravu. Časy simulácie, týždeň posledného mesiaca a zápis v aplikácii sú tu. Regenerácia medzi dňami ostáva samostatná. Oddychová fáza medzi stanovišťami je súčasť súťažného formátu.</p>
<h3 id="periodizacia-11" class="font-headline-sm text-headline-sm uppercase">3.9.1 Simulácia Fitness Challenge</h3>
 <p>Súťažný formát Gold má šesť stanovíšť po 2 minúty práce a 2 minúty oddychu. Do tohto formátu sa dostaneš postupne a naraz rastú dve veci: čas a počet cvikov.</p>
 <p>Čas práce a oddychu rastie z 1:00 / 1:00 na 2:00 / 2:00. V režime 1:00 / 1:00 trvá simulácia šiestich cvikov približne 11 minút, v režime 2:00 / 2:00 približne 22 minút.</p>
 <p>Počet cvikov rastie z 3 na 6. Posledné dva týždne prípravy je v simulácii už všetkých šesť cvikov v súťažnom poradí.</p>
 <p><strong>Pravidlá výberu a poradia cvikov</strong></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>3 cviky: na začiatku vždy zhyby, ďalšie dva ľubovoľné.</li>
 <li>4 cviky: zhyby, potom noha (výpady alebo drep s príťahom), potom ľubovoľné dva.</li>
 <li>5 cvikov: zhyby, noha, dipy a zvyšné dva (zdvihy nôh a angličáky).</li>
 <li>6 cvikov: súťažné poradie.</li>
 </ul>
 <p>Pri 3 až 5 cvikoch je vždy len jedna noha. Výpady a drep s príťahom sa striedajú a kalkulačka cviky rozloží tak, aby sa postupne vystriedali všetky. Pri príprave na 3 mesiace začínaš napríklad: zhyby, drep s príťahom, dipy; zhyby, výpady, zdvihy nôh; zhyby, dipy, angličáky; zhyby, výpady, dipy, angličáky.</p>

<h3 id="sutazny-rezim-02" class="font-headline-sm text-headline-sm uppercase">3.9.2 Špecifická príprava na súťaž</h3>
 <article id="simulacia" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="flex flex-wrap items-center gap-space-sm">
 <span class="app-chip"><span class="material-symbols-outlined"
 aria-hidden="true">play_arrow</span>Gold</span>
 </div>
 <p>Počas simulácie ťa appka drží v jednom tréningu: časovač, aktuálny cvik, pauza a hneď zápis opakovaní. Zápis nie je samostatná obrazovka po tréningu.</p>
 <p>Zostava rastie od troch do šiestich cvikov a súčasne rastie čas z 1:00 / 1:00 na 2:00 / 2:00. Posledné 2 týždne je v simulácii všetkých šesť cvikov v súťažnom poradí. Plný čas 2:00 / 2:00 držíš 1 až 4 týždne, optimálne 2. Test nepredpisuje opakovania. Zapíšeš, koľko si v danom čase stihol.</p>
 <p>Pravidlá výberu cvikov v tréningu sú v 3.9.1.</p>
 </article>

<h3 id="sutazny-rezim-01" class="font-headline-sm text-headline-sm uppercase">3.9.2.1 Charakter súťažného obdobia</h3>
 <p>Posledný týždeň pred štartom je o pripravenosti, nie o ďalšom budovaní. Trénuješ kratšie, ale dobre. Dôležité je spánok, jedlo, kontrola pomôcok a plán dňa súťaže. Žiadne nové cviky a žiadne experimenty.</p>
 
<h3 id="sutazny-rezim-04" class="font-headline-sm text-headline-sm uppercase">3.9.2.2 Nácvik súťažných štandardov</h3>
 <p>Pred súťažou si nacvič techniku presne podľa súťažných štandardov: rovnaký rozsah, rovnaké zastavenia, rovnaké pomôcky. Opakovanie, ktoré by rozhodca neuznal, sa nepočíta ani v tréningu.</p>

<h3 id="sutazny-rezim-03" class="font-headline-sm text-headline-sm uppercase">3.9.3 Úprava tréningu pred súťažou</h3>
 <p>Posledný mesiac ide sedemdňový týždeň podľa 3.5. <span class="ai-change">Posledné štyri dni pred súťažou majú pevné poradie:</span></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><span class="ai-change">4 dni pred súťažou: ľahké kardio 30–60 minút v druhej srdcovej zóne.</span></li>
 <li><span class="ai-change">3 dni pred súťažou: sila a šprinty. V sile ostáva váha a počet sérií klesne na polovicu, napríklad 3 namiesto 5. SpeedFIT vynechaj.</span></li>
 <li><span class="ai-change">2 dni pred súťažou: posledný celý test, šesť cvikov v režime 2:00 / 2:00, približne 22 minút. Choď na 90 %, nie na maximum.</span></li>
 <li><span class="ai-change">Deň pred súťažou: ľahká mobilita a 30 minút ľahkého kardia v druhej srdcovej zóne.</span> Pomôcky a plán dňa maj pripravené.</li>
 </ul>
 <p class="ai-change">EMOM v týchto dňoch už nie je. Únava po ťažkej sile a po šprintoch môže doznievať až 72 hodín, preto sú naposledy tri dni pred súťažou. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-sutaz-unava">zdroj</button><a class="source-pop" id="source-sutaz-unava" href="https://pubmed.ncbi.nlm.nih.gov/30067591/" target="_blank" rel="noopener noreferrer" hidden>Thomas et al. (2018). Neuromuscular Fatigue and Recovery after Heavy Resistance, Jump, and Sprint Training. Medicine &amp; Science in Sports &amp; Exercise, 50(12), 2526–2535.</a></span></p>
 <p class="ai-change">Pred súťažou sa znižuje objem a intenzita ostáva. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-sutaz-objem">zdroj</button><a class="source-pop" id="source-sutaz-objem" href="https://pubmed.ncbi.nlm.nih.gov/17762369/" target="_blank" rel="noopener noreferrer" hidden>Bosquet et al. (2007). Effects of tapering on performance: a meta-analysis. Medicine &amp; Science in Sports &amp; Exercise, 39(8), 1358–1365.</a></span> Presné poradie dní vychádza z vlastnej súťažnej praxe.</p>

<h3 id="sutazny-rezim-05" class="font-headline-sm text-headline-sm uppercase">3.9.4 Súťažné tempo a rozloženie výkonu</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Najčastejšia chyba je príliš rýchly začiatok. Začni tempom, ktoré vieš držať, a nakoniec pridaj.</li>
 <li>Využi cvičenie bez prerušenia, ale aj prestávky, keď treba. V Gold si môžeš v rámci 2 minút oddýchnuť, ale čas beží.</li>
 <li><strong>Walking Lunges:</strong> činka ostáva na pleciach celé 2 minúty, preto sa nezastavuj na dlhú pauzu.</li>
 <li><strong>Pull-Ups a Dips:</strong> radšej kratšie série s krátkou pauzou ako zlyhanie.</li>
 <li><strong>Devil Press</strong> je posledný, keď si najviac unavený. Drž techniku, nespoliehaj sa na švih.</li>
 <li>V 2-minútovej oddychovej fáze sa prejdi, dýchaj, napi sa a pripravuj sa na ďalší cvik.</li>
 <li><strong>SpeedFIT:</strong> 3 stanovištia po 10 opakovaní. Rozhodni sa vopred, ako rozložíš pull-upy (jedna alebo dve série).</li>
 </ul>
 
<h3 id="psychicka-priprava-03" class="font-headline-sm text-headline-sm uppercase">3.9.5 Mentálna príprava, koncentrácia a zvládanie tlaku</h3>
 <p>Súťaž preveruje hlavu rovnako ako telo. Mentálna príprava sa trénuje rovnako ako sila: pravidelne a v malých dávkach. Základné nástroje: cieľ pre dnešný tréning, krátka rutina pred štartom, sebahovor, predstava (vizualizácia) výkonu, dýchanie a zameranie pozornosti na to, čo vieš ovplyvniť.</p>
 
<h3 id="psychicka-priprava-04" class="font-headline-sm text-headline-sm uppercase">3.9.5.1 Stres a zvládanie tlaku</h3>
 <p>Nervozita pred štartom je normálna. Telo sa pripravuje na výkon. Pomáha:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>pomalý dlhý výdych (napr. nádych na 4, výdych na 6),</li>
 <li>stála rutina pred štartom,</li>
 <li>simulácia súťažných podmienok na tréningu (časovač, rozhodca, diváci),</li>
 <li>zameranie na úlohu a nie na výsledok.</li>
 </ul>
 
<h3 id="psychicka-priprava-05" class="font-headline-sm text-headline-sm uppercase">3.9.5.2 Psychická odolnosť pri vysokointenzívnom výkone</h3>
 <p>Naučiť sa zvládať nepohodlie znamená rozlíšiť ho od varovného signálu. Únava, pálenie a ťažký dych patria k výkonu. Ostrá bolesť, závrat alebo nevoľnosť nie, vtedy ukonči (1.5). Pomáha:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>deliť výkon na malé kúsky (ďalšie opakovanie, ďalších 10 sekúnd),</li>
 <li>mať jednu krátku vetu na ťažké chvíle,</li>
 <li>trénovať v ťažkých úsekoch simulácie.</li>
 </ul>
 
<h3 id="sutazny-rezim-06" class="font-headline-sm text-headline-sm uppercase">3.9.6 Príprava medzi disciplínami</h3>
 <p>Oddychová fáza medzi stanovišťami je súčasť súťažného formátu. Nie je to regenerácia medzi tréningovými dňami.</p>
 
<h3 id="sutazny-rezim-07" class="font-headline-sm text-headline-sm uppercase">3.9.7 Záverečná príprava a súťažný režim</h3>
 <p>Posledný týždeň už len upevňuješ formu: súťažné poradie, tempo a rutinu. Časovač ťa v aplikácii vedie celou simuláciou až po záverečný zápis.</p>

</section>


 <p class="font-label-caps text-label-caps text-primary tracking-widest uppercase">Časť II – Metodika: disciplíny, cviky a tréning</p>

 <section id="system-preverovania-vykonnosti-sportovca" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">4. Fitness Challenge – športová disciplína</h2>
<h3 id="system-preverovania-vykonnosti-sportovca-01"
 class="font-headline-sm text-headline-sm uppercase">4.1 Charakteristika športovej disciplíny</h3>
 <p ><strong>Fitness Challenge</strong> je športová disciplína zameraná na preverovanie
 komplexnej fyzickej zdatnosti. Spája <strong>silu, silovú vytrvalosť, rýchlosť a dynamiku aj kondičnú
 vytrvalosť</strong>. Súťažný formát pozostáva z dvoch samostatných disciplín – <strong>Fitness Challenge
 Gold</strong> a <strong>SpeedFIT</strong>. Každá z nich má vlastné pravidlá, spôsob hodnotenia a kladie
 dôraz na inú kombináciu pohybových schopností.</p>
 <p ><strong>Fitness Challenge Gold</strong> je <strong>silovo-vytrvalostná disciplína</strong>,
 v ktorej rozhoduje počet platných opakovaní vykonaných na šiestich stanovištiach v stanovenom časovom limite.
 <strong>SpeedFIT</strong> je <strong>rýchlostná disciplína</strong>, v ktorej je cieľom čo najrýchlejšie
 zvládnuť tri stanovištia s predpísaným počtom technicky správnych opakovaní.</p>
 <p >Obe disciplíny sa navzájom dopĺňajú a spolu predstavujú komplexný spôsob preverovania
 fyzickej pripravenosti športovca. Podrobnejšie charakteristiky jednotlivých disciplín sú uvedené v
 nasledujúcich podkapitolách.</p>
 <p>Fitness Challenge má úrovne Gold, Silver a Bronze. Plán je vysvetlený na disciplíne Gold, ale dá sa použiť aj pre Silver a Bronze: disciplínu zvolíš v kalkulačke. Cviky a váhy sa pri týchto úrovniach líšia, presné podmienky sú v oficiálnych pravidlách IFBB (príloha B).</p>

 
<h3 id="system-preverovania-vykonnosti-sportovca-02"
 class="font-headline-sm text-headline-sm uppercase">4.2 Fitness Challenge Gold – silovo-vytrvalostná disciplína</h3>
 <p ><strong>Fitness Challenge Gold</strong> je <strong>silovo-vytrvalostná disciplína</strong>,
 ktorá pozostáva zo šiestich stanovíšť. Na každom stanovišti sa vykonáva iný silový alebo komplexný cvik a
 cieľom je dosiahnuť čo najvyšší počet platných opakovaní v <strong>dvojminútovom časovom limite</strong>.</p>
 <p >Jednotlivé stanovištia sa absolvujú v <strong>pevne stanovenom poradí</strong>. Počas
 aktívnej fázy môžeš cvičenie kedykoľvek prerušiť a po oddychu pokračovať až do uplynutia časového limitu.
 Medzi jednotlivými stanovišťami nasleduje <strong>dvojminútová oddychová fáza</strong>, ktorá slúži na
 zotavenie a presun k ďalšiemu cviku.</p>
 <p >Gold kladie najväčší dôraz na <strong>silovú vytrvalosť</strong>, pričom významnú úlohu
 zohráva aj samotná sila a kondičná pripravenosť. Počas testu musíš opakovane zvládať silovo náročné pohyby,
 udržiavať techniku a podávať výkon aj napriek postupujúcej únave.</p>
 <p >Každý cvik má vlastné technické požiadavky a kritériá platného opakovania. Ich dodržiavanie
 je nevyhnutné na uznanie dosiahnutého výkonu. Technické prevedenie sa riadi pravidlami IFBB a môže sa líšiť
 podľa konkrétneho cviku.</p>

 
<h3 id="system-preverovania-vykonnosti-sportovca-03"
 class="font-headline-sm text-headline-sm uppercase">4.3 SpeedFIT – rýchlostná disciplína</h3>
 <p ><strong>SpeedFIT</strong> je <strong>rýchlostná disciplína</strong>, v ktorej rozhoduje čas
 potrebný na absolvovanie troch stanovíšť. Súťaž pozostáva z cvikov <strong>Devil Press, Pull-Ups a
 Lunges</strong>. Na každom stanovišti je potrebné vykonať <strong>desať technicky správnych
 opakovaní</strong>.</p>
 <p >Cieľom je zvládnuť všetky tri stanovištia v čo najkratšom čase. Na rozdiel od Fitness
 Challenge Gold, kde sa počas časového limitu počíta počet platných opakovaní, v SpeedFIT rozhoduje
 <strong>rýchlosť dokončenia celej zostavy</strong>.</p>
 <p >Táto disciplína kladie najväčší dôraz na <strong>rýchlosť a dynamiku pohybu</strong>.
 Dôležitá je schopnosť vykonávať jednotlivé cviky svižne, plynulo a efektívne, pričom musí byť zachovaná
 požadovaná technika. Významnú úlohu zohráva aj sila a schopnosť zvládnuť intenzívne zaťaženie počas krátkeho
 časového úseku.</p>

 
<h3 id="system-preverovania-vykonnosti-sportovca-06" class="font-headline-sm text-headline-sm uppercase">4.4 Súťažný systém, poradie stanovíšť a časové limity</h3>

<span id="system-preverovania-vykonnosti-sportovca-04"></span>

<span id="system-preverovania-vykonnosti-sportovca-05"></span>

<span id="system-preverovania-vykonnosti-sportovca-07"></span>

<span id="system-preverovania-vykonnosti-sportovca-08"></span>


 <p >Fitness Challenge prepája rôzne pohybové schopnosti do jedného športového výkonu. Gold a
 SpeedFIT pritom preverujú fyzickú pripravenosť odlišným spôsobom. Gold kladie dôraz predovšetkým na
 <strong>silovú vytrvalosť</strong>, zatiaľ čo SpeedFIT preveruje najmä <strong>rýchlosť a dynamiku
 pohybu</strong>.</p>
 <p >V individuálnej kategórii Fitness Challenge Gold rozhoduje <strong>celkový počet platných
 opakovaní</strong> dosiahnutých na všetkých šiestich stanovištiach. <span>Pri rovnakom počte opakovaní rozhoduje počet opakovaní v rozhodujúcom cviku danej úrovne: pri Gold Burpees &amp; Devil Press, pri Silver Kettlebell Snatches, pri Bronze Kettlebell Swings.</span></p>
 <p >Nasledujúca tabuľka porovnáva, aký dôraz sa v jednotlivých disciplínach kladie na
 <strong>štyri hlavné piliere fyzickej zdatnosti</strong>.</p>

 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Disciplína</th>
 <th>Sila</th>
 <th>Silová vytrvalosť</th>
 <th>Rýchlosť a dynamika</th>
 <th>Kondičná vytrvalosť</th>
 <th>Dĺžka zaťaženia</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td><strong>Fitness Challenge Gold</strong></td>
 <td>Vysoká</td>
 <td>Veľmi vysoká</td>
 <td>Stredná</td>
 <td>Vysoká</td>
 <td>Približne 22 minút</td>
 </tr>
 <tr>
 <td><strong>Fitness Challenge SpeedFIT</strong></td>
 <td>Vysoká</td>
 <td>Stredná</td>
 <td>Veľmi vysoká</td>
 <td>Nižšia až stredná</td>
 <td>Približne 1 – 2 minúty</td>
 </tr>
 </tbody>
 </table>
 </div>

 <p >Poznámka: Hodnotenie vyjadruje orientačný dôraz jednotlivých disciplín na štyri hlavné
 piliere fyzickej zdatnosti. Dĺžka zaťaženia predstavuje približné trvanie samotného súťažného výkonu. <span
 class="source"><button type="button" class="source-label" aria-expanded="false"
 aria-controls="source-ifbb-fc">zdroj</button><span class="source-pop" id="source-ifbb-fc" hidden><a
 href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf"
 target="_blank" rel="noopener noreferrer">Oficiálne pravidlá Gold 2026.</a><a
 href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf"
 target="_blank" rel="noopener noreferrer">Oficiálne pravidlá SpeedFIT 2026.</a><a
 href="https://ifbb.com/rules-ifbb-fitness-challenge" target="_blank" rel="noopener noreferrer">IFBB,
 Rules IFBB Fitness Challenge, máj 2024, platné od 30. júna 2024.</a></span></span></p>

 

 <p >Šesť referenčných cvikov Fitness Challenge Gold zapája rôzne svalové skupiny a pohybové
 schopnosti. Každý z nich má vlastné technické požiadavky a podmienky platného opakovania.</p>
 <p>Podrobný opis cvikov, ich správne prevedenie a zapojené svalové skupiny sú pri technike cvikov.</p>

 

 <p >V súťažnom režime Fitness Challenge Gold sa začína na prvom stanovišti a pokračuje sa v
 pevne stanovenom poradí až po šieste. Všetci účastníci prechádzajú jednotlivými stanovišťami podľa časového
 signálu.</p>
 <p ><span>Súťažné poradie je uvedené nižšie.</span> V tréningovej príprave sa poradie môže
 líšiť podľa aktuálneho tréningového zamerania.</p>

 
<p>V súťaži Fitness Challenge Gold je poradie šiestich stanovíšť pevne stanovené. Jednotlivé
 cviky sa absolvujú v nasledujúcom poradí:</p>
 <ol class="list-none pl-0 font-body-lg text-body-lg space-y-space-sm">
 <li><strong>1.</strong> Zhyby (Pull-Ups)</li>
 <li><strong>2.</strong> Drep s príťahom (Kettlebell Squat &amp; Pull)</li>
 <li><strong>3.</strong> Dipy (Dips)</li>
 <li><strong>4.</strong> Výpady (Walking Lunges)</li>
 <li><strong>5.</strong> Zdvihy nôh k hrazde (Toes to Bar)</li>
 <li><strong>6.</strong> Angličáky s jednoručkami (Devil Press)</li>
 </ol>

 <p >Každé stanovište v súťažnom formáte Fitness Challenge Gold pozostáva z dvoch časových
 úsekov:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Aktívna fáza – 2 minúty:</strong> cieľom je vykonať čo najviac platných opakovaní. Cvičenie môžeš
 počas intervalu prerušiť a následne pokračovať.</li>
 <li ><strong>Oddychová fáza – 2 minúty:</strong> slúži na oddych, presun na ďalšie stanovište
 a prípravu na nasledujúci cvik.</li>
 </ul>
 <p >Pri šiestich stanovištiach trvá celý test približne <strong>22 minút</strong>. Zahŕňa 12
 minút aktívneho cvičenia a 10 minút oddychu medzi jednotlivými stanovišťami. Po dokončení posledného cviku sa
 už ďalšia oddychová fáza nezapočítava.</p>

 

 <p>Simulácia sa robí v každom cykle. Postupné predlžovanie času je súčasť prípravy.</p>

 
<h3 id="system-preverovania-vykonnosti-sportovca-09" class="font-headline-sm text-headline-sm uppercase">4.5 Súťažné pravidlá a formát disciplín</h3>

<p>Súťažné pravidlá určujú, čo sa v Gold a SpeedFIT počíta ako platný výkon: stanovištia, časové limity, pevné poradie a spôsob hodnotenia. Časy a poradie stanovíšť sú vyššie. Technické podmienky opakovania sú pri cvikoch a v prílohe B. Ak sa text tohto programu a oficiálny dokument rozchádzajú, platí oficiálny dokument.</p>
<p>Súťažné poradie šiestich cvikov Gold je pevné a všetci prechádzajú stanovištia podľa časového signálu. V tréningovej príprave sa poradie, počet cvikov a dĺžka práce s oddychom môžu líšiť. Ten postup, vrátane pravidla, že pri štyroch alebo piatich cvikoch je na druhej pozícii vždy Walking Lunges alebo Kettlebell Squat &amp; Pull, je v pravidlách simulácie.</p>
 </section>

 <section id="referencne-cviky" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="section-title-row">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">5. Referenčné cviky a technika ich prevedenia</h2>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Video katalog</span>
 </div>

 <p>Šesť referenčných cvikov Fitness Challenge zapája svalové skupiny celého tela. Každý cvik má svoje hlavné pohybové svaly, ktoré zabezpečujú vykonanie pohybu, a pomocné a stabilizačné svaly, ktoré sa podieľajú na jeho kontrole a správnom prevedení.</p>

 <p>Rozloženie zaťaženia sa môže meniť podľa techniky, rozsahu pohybu, tempa a telesných proporcií. Nasledujúci prehľad preto uvádza hlavné a významné pomocné svalové skupiny, nie ich nemenné poradie podľa miery aktivácie. Je to súhrn, nie samostatný teoretický rozbor.</p>

 <h3 id="referencne-cviky-07" class="font-headline-sm text-headline-sm uppercase">5.1 Prehľad referenčných cvikov a ich pohybových nárokov</h3>

 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Názov cviku</th>
 <th>Hlavné svalové skupiny</th>
 <th>Pomocné a stabilizačné svaly</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td><strong>Zhyby (Pull-Ups)</strong></td>
 <td>Široký sval chrbta, biceps, svaly predlaktia.</td>
 <td>Trapézový sval, rombické svaly, zadná časť deltového svalu, svaly rotátorovej manžety a brušné svalstvo.</td>
 </tr>
 <tr>
 <td><strong>Drep s príťahom (Kettlebell Squat &amp; Pull)</strong></td>
 <td>Štvorhlavý sval stehna, sedacie svaly, široký sval chrbta a svaly hornej časti chrbta.</td>
 <td>Zadné stehenné svaly, biceps, deltové svaly, predlaktia a svaly stredu tela.</td>
 </tr>
 <tr>
 <td><strong>Dipy (Dips)</strong></td>
 <td>Triceps, veľký prsný sval a predná časť deltového svalu.</td>
 <td>Predný pílovitý sval, trapézový sval, svaly rotátorovej manžety a svalstvo stredu tela.</td>
 </tr>
 <tr>
 <td><strong>Výpady (Walking Lunges)</strong></td>
 <td>Štvorhlavý sval stehna, veľký a stredný sedací sval.</td>
 <td>Zadné stehenné svaly, priťahovače stehien, lýtkové svaly a svaly stredu tela.</td>
 </tr>
 <tr>
 <td><strong>Zdvihy nôh k hrazde (Toes to Bar)</strong></td>
 <td>Priamy brušný sval, šikmé brušné svaly a ohýbače bedrového kĺbu.</td>
 <td>Široký sval chrbta, svaly ramenného pletenca, predlaktia a úchopové svalstvo.</td>
 </tr>
 <tr>
 <td><strong>Angličáky s jednoručkami (Devil Press)</strong></td>
 <td>Sedacie svaly, zadné a predné stehenné svaly, svaly ramien a chrbta.</td>
 <td>Prsné svaly, triceps, trapézový sval, brušné svalstvo, predlaktia a úchopové svalstvo.</td>
 </tr>
 </tbody>
 </table>
 </div>

 <p><strong>Súhrnné zhodnotenie</strong></p>
 <p>Jednotlivé referenčné cviky sa navzájom dopĺňajú a vytvárajú pestrú kombináciu ťahových, tlakových, drepových, výpadových a celotelových pohybov. Zatiaľ čo Pull-Ups a Dips kladú dôraz najmä na hornú časť tela, Walking Lunges rozvíjajú dolné končatiny a Toes to Bar preveruje predovšetkým silu a kontrolu stredu tela. Kettlebell Squat &amp; Pull a Devil Press prepájajú viacero svalových skupín do jedného komplexného pohybu.</p>

 <p>Vďaka tejto kombinácii sa do tréningu zapájajú svaly celého tela. Výsledkom je všestrannejší pohybový základ, v ktorom sa rozvíja nielen sila jednotlivých svalových skupín, ale aj ich vzájomná spolupráca.</p>

 <h3 id="referencne-cviky-08" class="font-headline-sm text-headline-sm uppercase">5.2 Technika cvikov</h3>

 <p>V tejto časti sú jednotlivé referenčné cviky podrobne rozobraté z hľadiska správnej techniky vykonania. Každý opis obsahuje východiskovú polohu, priebeh pohybu a podmienky správneho dokončenia opakovania. Súčasťou jednotlivých cvikov je aj obrazová sekvencia zachytávajúca priebeh jedného opakovania.</p>

 <div class="section-title-row">
 <h3 id="referencne-cviky-01" class="font-headline-sm text-headline-sm uppercase">5.2.1 Zhyby (Pull-Ups)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>VIDEO</span>
 </div>
 <p><strong>Štart:</strong> vis na nadhmat na šírku ramien, lakte úplne vystreté. V štarte sa zastav na 1 sekundu.<br><strong>Vykonanie:</strong> príťah, kým brada neprejde nad hrazdu.<br><strong>Koniec:</strong> návrat do štartu s úplne vystretými lakťami.<br><strong>Neplatné opakovanie:</strong> švih alebo hojdanie sa.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Sekvencia jedného opakovania Pull-Ups">
 <li><img src="img/exercises/gold-pullup-1.png" alt="Pull-Ups, fáza 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-pullup-2.png" alt="Pull-Ups, fáza 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-pullup-3.png" alt="Pull-Ups, fáza 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Tri zábery z video ukážky v aplikácii (priebeh jedného opakovania zľava doprava).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-02" class="font-headline-sm text-headline-sm uppercase">5.2.2 Drep s príťahom (Kettlebell Squat &amp; Pull)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>VIDEO</span>
 </div>
 <p><strong>Váha:</strong> kettlebell 32 kg muži, 24 kg ženy.<br><strong>Štart:</strong> stoj, chodidlá na šírku ramien alebo o niečo širšie, kettlebell oboma rukami pred telom.<br><strong>Vykonanie:</strong> kettlebell ide dole, kým sa jeho dno nedotkne zeme, potom príťah k stredu alebo hornej časti hrudníka.<br><strong>Koniec:</strong> kettlebell sa vráti do štartu.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Sekvencia jedného opakovania Kettlebell Squat and Pull">
 <li><img src="img/exercises/gold-squat-pull-1.png" alt="Kettlebell Squat &amp; Pull, fáza 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-squat-pull-2.png" alt="Kettlebell Squat &amp; Pull, fáza 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-squat-pull-3.png" alt="Kettlebell Squat &amp; Pull, fáza 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Tri zábery z video ukážky v aplikácii (priebeh jedného opakovania zľava doprava).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-03" class="font-headline-sm text-headline-sm uppercase">5.2.3 Dipy (Dips)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>VIDEO</span>
 </div>
 <p><strong>Štart:</strong> hore na bradlách, lakte úplne vystreté.<br><strong>Vykonanie:</strong> dole do polohy lakťov v 90°.<br><strong>Koniec:</strong> návrat do štartu, hore sa zastav aspoň na 1 sekundu. Nohy sú pred oporou rúk.<br><strong>Neplatné opakovanie:</strong> švih.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Sekvencia jedného opakovania Dips">
 <li><img src="img/exercises/gold-dips-1.png" alt="Dips, fáza 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-dips-2.png" alt="Dips, fáza 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-dips-3.png" alt="Dips, fáza 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Tri zábery z video ukážky v aplikácii (priebeh jedného opakovania zľava doprava).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-04" class="font-headline-sm text-headline-sm uppercase">5.2.4 Výpady (Walking Lunges)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>VIDEO</span>
 </div>
 <p><strong>Váha:</strong> činka 50 kg muži, 30 kg ženy.<br><strong>Štart:</strong> chodidlá spolu, činka na pleciach. Rozhodcovia môžu pomôcť činku zdvihnúť.<br><strong>Vykonanie:</strong> chôdza vo výpadoch s ohybom 90° v oboch kolenách. Koleno zadnej nohy sa pri každom opakovaní dotkne zeme, inak sa opakovanie nepočíta.<br><strong>Koniec:</strong> opakovanie je hotové, keď sú kolená, bedrá a trup znova úplne vystreté.<br>Činka ostáva na pleciach celé 2 minúty, inak sa cvik končí.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Sekvencia jedného opakovania Walking Lunges">
 <li><img src="img/exercises/gold-lunge-1.png" alt="Walking Lunges, fáza 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-lunge-2.png" alt="Walking Lunges, fáza 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-lunge-3.png" alt="Walking Lunges, fáza 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Tri zábery z video ukážky v aplikácii (priebeh jedného opakovania zľava doprava).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-05" class="font-headline-sm text-headline-sm uppercase">5.2.5 Zdvihy nôh k hrazde (Toes to Bar)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>VIDEO</span>
 </div>
 <p><strong>Štart:</strong> vis z hrazdy v ľubovoľnom pohodlnom úchope. Povolený je mierny švih.<br><strong>Vykonanie:</strong> nohy idú hore, kým sa obe špičky naraz nedotknú hrazdy.<br><strong>Koniec:</strong> päty alebo kolená pri návrate zreteľne prejdú za zvislú líniu hrazdy, potom začína ďalšie opakovanie.<br><strong>Neplatné opakovanie:</strong> špičky minú hrazdu alebo sa jej dotknú oddelene; päty alebo kolená pri návrate neprejdú za hrazdu. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-ttb-2026">zdroj</button><a class="source-pop" id="source-ttb-2026" href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer" hidden>IFBB – Oficiálne technické pravidlá Fitness Challenge Gold 2026, Toes to Bar.</a></span></p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Sekvencia jedného opakovania Toes to Bar">
 <li><img src="img/exercises/gold-toes-to-bar-1.png" alt="Toes to Bar, fáza 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-toes-to-bar-2.png" alt="Toes to Bar, fáza 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-toes-to-bar-3.png" alt="Toes to Bar, fáza 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Tri zábery z video ukážky v aplikácii (priebeh jedného opakovania zľava doprava).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-06" class="font-headline-sm text-headline-sm uppercase">5.2.6 Angličáky s jednoručkami (Devil Press)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>VIDEO</span>
 </div>
 <p><strong>Váha:</strong> jednoručky 15 kg muži, 10 kg ženy.<br><strong>Štart:</strong> stoj, jednoručky na zemi tesne vedľa chodidiel.<br><strong>Vykonanie:</strong> angličák s oporou o jednoručky dole do 90°, hrudník sa môže dotknúť zeme. Návrat do stoja, potom príťah a tlak, kým nie sú ruky vystreté nad hlavou. Jednoručky sa medzi opakovaniami vrátia na zem.<br><strong>Neplatné opakovanie:</strong> trh jednoručiek alebo nedodržanie pokynov.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Sekvencia jedného opakovania Devil Press">
 <li><img src="img/exercises/gold-devil-press-1.png" alt="Devil Press, fáza 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-devil-press-2.png" alt="Devil Press, fáza 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="img/exercises/gold-devil-press-3.png" alt="Devil Press, fáza 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Tri zábery z video ukážky v aplikácii (priebeh jedného opakovania zľava doprava).</figcaption>
 </figure>

 <h3 id="referencne-cviky-09" class="font-headline-sm text-headline-sm uppercase">5.3 Súťažné technické štandardy IFBB</h3>
 <p>Technické prevedenie jednotlivých cvikov a kritériá platného opakovania vychádzajú z oficiálnych pravidiel IFBB Fitness Challenge. Tieto pravidlá určujú požiadavky na začiatočnú a konečnú polohu, rozsah pohybu, priebeh opakovania aj podmienky, pri ktorých sa opakovanie uznáva alebo vyhodnotí ako neplatné.</p>

 <p>Pri nácviku a vykonávaní jednotlivých cvikov je potrebné dodržiavať technické požiadavky stanovené pre každý pohyb. Podrobné oficiálne pravidlá a technické štandardy nájdeš v dokumentoch IFBB:</p>

 <p>
 <span class="source">
 <button type="button" class="source-label" aria-expanded="false" aria-controls="source-fc-technique">oficiálne zdroje IFBB</button>
 <span class="source-pop" id="source-fc-technique" hidden>
 <a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer">Oficiálne technické pravidlá Fitness Challenge Gold 2026.</a>
 <a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf" target="_blank" rel="noopener noreferrer">Oficiálne technické pravidlá SpeedFIT 2026.</a>
 <a href="https://ifbb.com/rules-ifbb-fitness-challenge" target="_blank" rel="noopener noreferrer">IFBB – Rules IFBB Fitness Challenge.</a>
 </span>
 </span>
 </p>

 <p>Technické pravidlá sa medzi cvikmi nezovšeobecňujú. Pri zhyboch a kľukoch na bradlách sa vyžaduje striktne kontrolované prevedenie bez švihu a kippingu. Pri ostatných cvikoch platia osobitné technické požiadavky, napríklad pri Toes to Bar je povolený mierny švih alebo kipping.</p>
<span id="system-preverovania-vykonnosti-sportovca-10"></span>
<h3 id="referencne-cviky-10" class="font-headline-sm text-headline-sm uppercase">5.4 Poradie cvikov v tréningovej príprave</h3>
 <p>Poradie cvikov v tréningovej príprave nemusí byť rovnaké ako oficiálne súťažné poradie Fitness Challenge Gold. Jeho zmena sleduje tri hlavné ciele:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Zlepšenie výkonnosti v záverečných cvikoch:</strong> Presúvaním cvikov zo záveru na začiatok tréningu vytvárame priestor na ich kvalitnejšie precvičenie bez výrazného vplyvu predchádzajúcej únavy.</li>
 <li><strong>Rozloženie záťaže na nohy:</strong> Drep s príťahom aj Výpady sú náročné na dolné končatiny a spotrebu kyslíka. Pri 3 až 5 cvikoch preto zaraďujeme vždy len jeden z nich. Pri 4 a 5 cvikoch je to druhý cvik v poradí a striedajú sa (pozri 3.9.1). Pri šiestich cvikoch idú oba v súťažnom poradí.</li>
 <li><strong>Zachovanie súťažnej pripravenosti:</strong> Zmena tréningového poradia neznamená zmenu súťažného poradia. Jej cieľom je rozvíjať jednotlivé cviky v kvalitnejších podmienkach a následne ich zvládnuť aj v oficiálnom súťažnom poradí.</li>
 </ul>
 
 </section>

 <section id="zaklady-pripravy" class="scroll-mt-24 flex flex-col gap-space-md">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">6. Základy športového tréningu a riadenie záťaže</h2>
 <p>Tréningový program PROFESIONÁL je postavený na rozvoji štyroch pilierov fyzickej zdatnosti: sily, silovej vytrvalosti, rýchlosti a dynamiky a kondičnej vytrvalosti. Ich rozvoj si vyžaduje pravidelný tréning, primeranú záťaž a dostatočný priestor na regeneráciu.</p>
 <p>Táto kapitola vysvetľuje základné princípy, podľa ktorých je tréning zostavený a riadený. Konkrétne metódy, cviky a dávkovanie jednotlivých pilierov sú v metodike pilierov. Rozloženie tréningov v rámci prípravy je v pláne.</p>

<h3 id="zaklady-pripravy-01" class="font-headline-sm text-headline-sm uppercase">6.1 Základné princípy športového tréningu</h3>
 <p>Tréning má zmysel vtedy, keď má každá jeho časť jasný účel. Nie každý tréning musí priniesť okamžité zlepšenie výsledku v konkrétnom cviku. Niektoré jednotky rozvíjajú výkonnosť, iné pomáhajú udržať pravidelnosť, zvládnuť celkovú záťaž alebo podporiť regeneráciu.</p>
 <p>Pri zostavovaní tréningu sa uplatňuje niekoľko základných princípov:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Špecifickosť:</strong> Trénuješ predovšetkým tie pohyby a schopnosti, ktoré potrebuješ pri svojom športovom výkone. Preto má príprava na Fitness Challenge obsahovať hlavne samotné súťažné cviky a podobné pohybové úlohy.</li>
 <li><strong>Postupné zvyšovanie záťaže:</strong> Aby sa výkonnosť mohla zlepšovať, tréning musí postupne vytvárať primeranú výzvu. Náročnosť sa môže meniť napríklad záťažou, počtom opakovaní, objemom práce alebo dĺžkou oddychu.</li>
 <li><strong>Individualizácia:</strong> Rovnaký tréning nemusí byť rovnako náročný pre každého. Dávkovanie preto vychádza z aktuálnej výkonnosti a schopností športovca.</li>
 <li><strong>Pravidelnosť a regenerácia:</strong> Výsledky sa budujú dlhodobo. Pravidelný tréning musí byť vyvážený oddychom, aby bolo možné zvládať ďalšie jednotky bez zbytočného hromadenia únavy.</li>
 </ul>
 <p>Tieto princípy sa navzájom dopĺňajú. Cieľom nie je absolvovať čo najviac tréningu, ale vytvoriť takú záťaž, ktorú dokážeš kvalitne zvládať a postupne na nej stavať.</p>
 
<h3 id="zaklady-pripravy-02" class="font-headline-sm text-headline-sm uppercase">6.2 Adaptácia organizmu na tréning</h3>
 <p>Tréning predstavuje podnet, na ktorý organizmus reaguje. Ak sa primeraná záťaž pravidelne opakuje a športovec má dostatok času na zotavenie, môže sa postupne zlepšovať jeho schopnosť zvládať danú pohybovú úlohu.</p>
 <p>Samotné absolvovanie náročného tréningu ešte neznamená, že sa výkonnosť automaticky zvýšila. Rozhodujúce je, ako organizmus zvláda opakovanú záťaž v dlhšom období.</p>
 <p>Preto je dôležité sledovať nielen výsledky jednotlivých tréningov, ale aj ich vývoj. Ak sa pri porovnateľných podmienkach zlepšuje počet opakovaní, zvládnutá záťaž alebo kvalita prevedenia, môže to byť známkou pozitívneho vývoja výkonnosti.</p>
 <p>Naopak, ak sa únava dlhodobo hromadí a výkon sa zhoršuje, je potrebné prehodnotiť celkovú tréningovú záťaž a priestor na regeneráciu.</p>
 <p>V programe PROFESIONÁL sa preto tréningové výsledky zaznamenávajú a vyhodnocujú v súvislosti s ďalšou prípravou. Jednotlivý slabší alebo lepší výsledok sám osebe ešte neznamená dlhodobú zmenu výkonnosti.</p>
 
<h3 id="zaklady-pripravy-04" class="font-headline-sm text-headline-sm uppercase">6.3 Tréningová záťaž a jej riadenie</h3>
 <p>Tréningová záťaž vyjadruje, koľko práce športovec počas tréningu vykoná a aká náročná táto práca pre neho je. Pri jej hodnotení je potrebné rozlišovať medzi plánovanou záťažou a tým, čo športovec skutočne zvládol.</p>
 <p>V praxi sa sledujú najmä tieto parametre:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Intenzita</strong> vyjadruje náročnosť vykonávanej práce. Pri silovom tréningu ju možno vyjadriť použitou hmotnosťou, pri intervaloch napríklad rýchlosťou alebo úsilím.</li>
 <li><strong>Objem</strong> predstavuje celkové množstvo vykonanej práce. Môže sa vyjadrovať počtom sérií, opakovaní, časom práce alebo počtom absolvovaných úsekov.</li>
 <li><strong>Frekvencia</strong> určuje, ako často sa tréning alebo konkrétny druh zaťaženia opakuje.</li>
 <li><strong>Oddych</strong> je čas určený na zotavenie medzi sériami, intervalmi alebo tréningovými jednotkami.</li>
 <li><strong>Hustota tréningu</strong> vyjadruje pomer času práce a oddychu. Pri rovnakom objeme môže kratší oddych zvýšiť náročnosť tréningu.</li>
 </ul>
 <p>Tieto parametre spolu súvisia. Ak zvýšiš objem práce a zároveň skrátiš oddych, tréning bude náročnejší, aj keď použitá hmotnosť zostane rovnaká.</p>
 <p>Pri hodnotení tréningu preto nestačí sledovať iba jeden údaj. Dôležité je pozerať sa na celkovú vykonanú prácu a na to, ako ju športovec zvládol.</p>
 
<span id="zaklady-pripravy-08"></span>
 <p>Intenzita, objem, frekvencia a oddych určujú, akú záťaž budeš počas prípravy zvládať. Ich nastavenie musí zodpovedať cieľu konkrétneho tréningu aj tvojej aktuálnej výkonnosti.</p>
 <p>Pri rozvoji sily môže byť rozhodujúca použitá hmotnosť a kvalita jednotlivých opakovaní. Pri silovej vytrvalosti zohráva väčšiu úlohu aj počet opakovaní a schopnosť udržať ich počas opakovaných sérií. Pri kondičnom tréningu sa mení najmä dĺžka pracovných úsekov, ich intenzita a čas na oddych.</p>
 <p>Nie je preto vhodné posudzovať náročnosť tréningu iba podľa toho, koľko kilogramov zdvíhaš alebo koľko opakovaní vykonáš. Rovnaký počet opakovaní môže predstavovať rozdielnu záťaž podľa tempa, techniky, prestávok a celkového kontextu tréningu.</p>
 <p>Konkrétne nastavenie týchto parametrov pre jednotlivé piliere je v metodike pilierov. Ich rozloženie v rámci tréningového týždňa je súčasťou plánu.</p>
<span id="zaklady-pripravy-03"></span>
 
<h3 id="silova-priprava-05" class="font-headline-sm text-headline-sm uppercase">6.4 RIR a RPE – riadenie intenzity</h3>
 <p>Pri tréningu nie je vždy možné riadiť intenzitu iba podľa hmotnosti alebo počtu opakovaní. Dôležité je aj to, aké náročné bolo vykonanie série a koľko rezervy športovcovi zostalo.</p>
 <p>Na tento účel sa používajú dve označenia: RIR a RPE.</p>
 <p><strong>RIR (Repetitions in Reserve)</strong> vyjadruje počet ďalších technicky správnych opakovaní, ktoré by si ešte dokázal vykonať po skončení série.</p>
 <p>Príklady:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>RIR 2:</strong> Po skončení série by si zvládol ešte približne dve opakovania.</li>
 <li><strong>RIR 1:</strong> Zostalo by ti ešte jedno opakovanie.</li>
 <li><strong>RIR 0:</strong> Ďalšie technicky správne opakovanie už nedokážeš vykonať.</li>
 </ul>
 <p><strong>RPE (Rate of Perceived Exertion)</strong> vyjadruje subjektívne vnímanú náročnosť vykonanej práce. Používa sa na hodnotenie náročnosti série, tréningového bloku alebo celej tréningovej jednotky. Pri každom hodnotení musí byť jasné, čo práve posudzuješ.</p>
 <p>RPE sa udáva na škále 1–10. 10 je maximálne úsilie. Orientačne platí: RPE 10 = RIR 0, RPE 9 = RIR 1, RPE 8 = RIR 2 a RPE 5 = RIR 5. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-zourdos-rpe">zdroj</button><a class="source-pop" id="source-zourdos-rpe" href="https://pubmed.ncbi.nlm.nih.gov/26049792/" target="_blank" rel="noopener noreferrer" hidden>Zourdos et al. (2016). Novel Resistance Training–Specific Rating of Perceived Exertion Scale Measuring Repetitions in Reserve. J Strength Cond Res, 30(1), 267–275.</a></span></p>
 <p>RIR a RPE pomáhajú lepšie prispôsobiť tréning aktuálnej výkonnosti. Rovnaká predpísaná záťaž totiž nemusí byť každý deň rovnako náročná.</p>
 <p>V programe PROFESIONÁL sa tieto ukazovatele využívajú podľa charakteru konkrétneho tréningu. Ich praktické použitie pri jednotlivých metódach je v metodike pilierov.</p>
 
<h3 id="zaklady-pripravy-05" class="font-headline-sm text-headline-sm uppercase">6.5 Energetické nároky Fitness Challenge – stručný prehľad</h3>
 <p>Gold je opakovaná intenzívna záťaž: šesť dvojminútových úsekov práce a päť dvojminútových oddychov, spolu približne 22 minút. SpeedFIT je krátky intenzívny výkon trvajúci približne 1–2 minúty. Podiel jednotlivých energetických systémov sa tu nerozoberá.</p>
<span id="zaklady-pripravy-06"></span>
<span id="zaklady-pripravy-07"></span>

 </section>

 <section id="styri-piliere" class="scroll-mt-24 flex flex-col gap-space-md">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">7. Štyri hlavné piliere tréningového programu</h2>
<h3 id="silova-priprava" class="font-headline-sm text-headline-sm uppercase">7.1 Sila – metodika a tréningové využitie</h3>

<p>RIR a RPE ako spôsob riadenia intenzity sú v základoch tréningu. Vzťah maximálnej sily a silovej vytrvalosti sa neopakuje v každom pilieri.</p>
<h3 id="silova-priprava-01" class="font-headline-sm text-headline-sm uppercase">7.1.1 Základy silového tréningu</h3>
 <p>Sila je schopnosť vyvinúť čo najväčšie úsilie proti odporu. Pri Fitness Challenge ju potrebuješ v každom cviku, nielen v tých so záťažou. Silnejší športovec robí rovnaké opakovanie s nižším podielom svojho maxima, a preto sa pri ňom únava hromadí pomalšie. Sila preto podporuje aj silovú vytrvalosť.</p>
 <p>Silový tréning v programe je krátky a ťažký. Má málo opakovaní, dlhý oddych a presnú techniku. Cieľom nie je vyčerpať sa, ale zdvihnúť kvalitne čo najviac. Prvé zlepšenia sa tvoria hlavne v nervovom systéme: lepšie zapájanie svalových vlákien a koordinácia. Preto sila rastie aj bez veľkého nárastu svalov.</p>
 
<h3 id="silova-priprava-02" class="font-headline-sm text-headline-sm uppercase">7.1.2 Maximálna a relatívna sila</h3>
 <p>Štartovacia váha v appke je 80 % odhadovaného maxima (1RM) v každom cviku. Odhad 1RM sa počíta zo vstupného silového testu. Pri zhyboch a dipoch sa 80 % počíta z celkovej hmotnosti (telo + záťaž) a do plánu ide len prídavné závažie. Výsledok sa zaokrúhli na najbližší povolený kotúč: zhyby a dipy po 1,25 kg, mŕtvy ťah a drep po 2,5 kg. Keď surová hodnota padne presne medzi dva kotúče, berie sa nižší.</p>
 
<h3 id="silova-priprava-03" class="font-headline-sm text-headline-sm uppercase">7.1.3 Metódy silového tréningu</h3>
 <p>Program používa jednu základnú metódu: rovnaká váha vo všetkých sériách. Máš 3 cviky, 3–5 sérií, 3–5 opakovaní a oddych 3 minúty. Je to jednoduché, dá sa dobre sledovať a rýchlo vidíš, či sa zlepšuješ.</p>
 <p>Kedy váhu držať a kedy pridať:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Ak zvládneš všetky série a všetky opakovania technicky čisto a ostáva ti rezerva (RIR 2 a viac), nasledujúci týždeň pridaj krok.</li>
 <li>Ak v niektorej sérii nedosiahneš 3 opakovania alebo sa pokazí technika, ďalší týždeň ostaň na rovnakej váhe.</li>
 <li>Ak sa to stane dvakrát za sebou, váhu zníž o jeden krok.</li>
 </ul>
 <p>Zhyby a dipy so záťažou robíš tak ako v súťaži: bez švihu, s plným rozsahom. Pri mŕtvom ťahu alebo drepe drž neutrálny chrbát.</p>
 <p>80 % je štart. Prvé týždne sú ľahšie, aby si nacvičil techniku. Váha rastie, kým sa nedostaneš do pásma 3–5RM (približne 87–93 % 1RM).</p>

<h3 id="silova-priprava-04" class="font-headline-sm text-headline-sm uppercase">7.1.4 Tréningové parametre a dávkovanie</h3>
 <p>Tri cviky, 3–5 sérií, 3–5 opakovaní, oddych 3 minúty. Štartovacia váha je 80 % odhadovaného 1RM. Zhyby a dipy sa zaokrúhlia na 1,25 kg, mŕtvy ťah na 2,5 kg. Odhadované maximá a telesnú hmotnosť zadávaš do kalkulačky.</p>
 
<h3 id="silova-priprava-06" class="font-headline-sm text-headline-sm uppercase">7.1.5 Výber a účel doplnkových silových cvičení</h3>
 <p>Silový tréning má tri cviky: zhyby so záťažou, dipy so záťažou a mŕtvy ťah. Namiesto mŕtveho ťahu môže ísť drep, podľa zamerania programu. V silovej fáze sú v týždni oba a doplnkové cviky pre každý tréning sú v 3.5. Oba idú po 2,5 kg. Doplnkové cviky (príloha C) používaš len v silovej fáze pri príprave na 4 a viac mesiacov.</p>

<h3 id="silova-priprava-07" class="font-headline-sm text-headline-sm uppercase">7.1.6 Progresia a rozvoj sily</h3>
 <p>Príklad, ako váha rastie počas 8 týždňov, pri telesnej hmotnosti 80 kg a odhadovanom 1RM 40 kg (zhyby, prídavné), 80 kg (dipy, prídavné) a 180 kg (mŕtvy ťah). Zhyb začína na 16,25 kg a po 1,25 kg týždenne končí na 25 kg. Dip začína na 47,5 kg a po 2,5 kg týždenne končí na 65 kg. Mŕtvy ťah začína na 145 kg a po 2,5 kg týždenne končí na 162,5 kg. Krok je 1,25 až 2,5 kg. Krok 1,25 kg je len pri zhyboch a dipoch. Mŕtvy ťah a drep idú po 2,5 kg. Váhu pridávaš len vtedy, keď zvládneš všetky série technicky čisto (pozri 7.1.3).</p>
 
<h3 id="silova-vytrvalost" class="font-headline-sm text-headline-sm uppercase">7.2 Silová vytrvalosť – metodika a tréningové využitie</h3>

<span id="silova-vytrvalost-02"></span>

<p>EMOM je konkrétna metóda silovej vytrvalosti. Jej dávkovanie a modul v aplikácii sú nižšie v tomto pilieri. Kondičné intervaly na bicykli a veslovaní patria do kondičnej vytrvalosti, nie sem.</p>
 <p>Silová vytrvalosť je schopnosť opakovať silový výkon aj pri narastajúcej únave. V Gold je to najdôležitejší pilier: na každom stanovišti máš 2 minúty a rozhoduje počet platných opakovaní. Rozvíja sa v dvoch podobách: ako objem v krátkych blokoch (EMOM) a ako simulácia celého súťažného režimu.</p>
 
<h3 id="silova-vytrvalost-01" class="font-headline-sm text-headline-sm uppercase">7.2.1 Základy silovej vytrvalosti</h3>
 <p>Silová vytrvalosť závisí od sily, od schopnosti znášať únavu a od efektívnosti pohybu. Čím lepšia technika, tým menej energie minieš na jedno opakovanie. Preto sa cvičí vždy s rovnakým prevedením, ktoré by uznal rozhodca.</p>
 <p>Dôležité je rozlíšiť maximum a pracovnú hodnotu. Test ukáže, koľko dokážeš za minútu. Do tréningu ide len zlomok (delíš 3 alebo 4), aby si mohol držať kvalitu opakovane.</p>
 
<h3 id="silova-vytrvalost-03" class="font-headline-sm text-headline-sm uppercase">7.2.2 Metódy rozvoja silovej vytrvalosti</h3>
 <p>Program používa dve metódy:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>EMOM</strong>. Na začiatku každej minúty urobíš pevný počet opakovaní a zvyšok minúty odpočívaš. Rozvíja objem a udržanie techniky pri únave.</li>
 <li><strong>Simulácia Gold</strong>. Postupne 3 až 6 cvikov a časy práce a oddychu od 1:00 / 1:00 po 2:00 / 2:00. Rozvíja prechod medzi cvikmi, zvládanie času a pacing.</li>
 </ul>
 <p>Obe metódy sa dopĺňajú: EMOM buduje objem, simulácia učí podať výkon v súťažnom formáte.</p>
 
<h3 id="silova-vytrvalost-04" class="font-headline-sm text-headline-sm uppercase">7.2.3 Intervalové a opakované zaťaženie</h3>
 <p>Opakovaná silová práca v minútach je EMOM. Kondičné intervaly na bicykli a veslovaní patria do kondičnej vytrvalosti.</p>
 
<h3 id="silova-vytrvalost-05" class="font-headline-sm text-headline-sm uppercase">7.2.4 EMOM – metodika</h3>
 <article id="emom" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="flex flex-wrap items-center gap-space-sm">
 <span class="app-chip"><span class="material-symbols-outlined"
 aria-hidden="true">play_arrow</span>EMOM</span>
 </div>
 <p>Druhý hlavný tréning týždňa. EMOM znamená, že na začiatku každej minúty urobíš pevný počet opakovaní a zvyšok minúty oddychuješ. Každý zo šiestich cvikov ide v samostatnom bloku, na začiatku prípravy 5 minút, v závere až 10. Poradie: zhyby, angličáky s jednoručkami, dipy, zdvihy nôh k hrazde, drep s príťahom k hrudníku, výpady. Záťaž je rovnaká ako v súťaži. Po EMOM nasleduje 30 minút intervalov, okrem polovičného EMOM v deň 6 (3.5).</p>
 </article>

<h3 id="silova-vytrvalost-06" class="font-headline-sm text-headline-sm uppercase">7.2.5 Progresia silovej vytrvalosti</h3>
 <p>V EMOM rastie dĺžka bloku na cvik (od 5 minút, približne o 1 minútu za dva týždne) aj počet opakovaní v minúte. <strong>V jednom týždni však rastie vždy len jedna z týchto dvoch vecí.</strong> Keď prejdeš na dlhší blok, počty opakovaní nechaj rovnaké ako minulý týždeň. Zvyšovať ich začni až v ďalšom týždni. Dôvod je jednoduchý: dlhší blok aj viac opakovaní naraz je prudký skok záťaže. Postupné zvyšovanie jednej veci je bezpečnejšie a ľahšie sa riadi. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-emom-prog-01">zdroj</button><span class="source-pop" id="source-emom-prog-01" hidden><a href="https://sfu.ca/~ryand/kin343/ACSMresistance.pdf" target="_blank" rel="noopener noreferrer">Ratamess et al. (2009). Progression Models in Resistance Training for Healthy Adults. Medicine &amp; Science in Sports &amp; Exercise (ACSM Position Stand).</a><a href="https://pmc.ncbi.nlm.nih.gov/articles/PMC4789704" target="_blank" rel="noopener noreferrer">Gabbett (2016). The training–injury prevention paradox: should athletes be training smarter and harder? British Journal of Sports Medicine, 50(5), 273–280.</a></span></span></p>
 <p>Pri zhyboch platí: ďalší tréning číslo podrž alebo pridaj 1. Pri novom cviku začni na štartovacom čísle. Druhou cestou rastu je simulácia, v ktorej pribúdajú cviky a čas.</p>

<h3 id="dynamika-vybuchnost" class="font-headline-sm text-headline-sm uppercase">7.3 Rýchlosť a dynamika – metodika a tréningové využitie</h3>

<p>Výbušnosť, plyometria a dynamické prevedenie referenčných pohybov patria do tohto piliera. Nie sú samostatný hlavný pilier.</p>
 <p>Rýchlosť a dynamika je schopnosť vykonať pohyb svižne a s vysokou silou za krátky čas. V SpeedFIT rozhoduje čas dokončenia troch stanovíšť. V Gold pomáha pri cvikoch, ktoré majú dynamický prvok, hlavne pri Devil Press a Toes to Bar. Výbušnosť a plyometria patria sem.</p>
 
<h3 id="dynamika-vybuchnost-01" class="font-headline-sm text-headline-sm uppercase">7.3.1 Základy dynamiky a výbušnosti</h3>
 <p>Výbušnosť je schopnosť vyvinúť veľkú silu v krátkom čase. Závisí od sily, ale aj od rýchlosti zapojenia svalov. Preto sa rozvíja len vtedy, keď si čerstvý, s malým počtom opakovaní a plným úsilím. V pláne sú dve takéto miesta: krátka aktivácia na začiatku dňa 1 a SpeedFIT hneď po silovom tréningu. Po sile si ešte čerstvý, preto je to jediné miesto, kde sa SpeedFIT robí. V únavných tréningoch (Gold, EMOM) sa SpeedFIT nerobí.</p>
 <p>Pravidlo: čím vyššia rýchlosť, tým kratšia séria a dlhší oddych. Ak spomalíš, séria sa končí.</p>

<h3 id="dynamika-vybuchnost-02" class="font-headline-sm text-headline-sm uppercase">7.3.2 Metódy rozvoja výbušnosti</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Dynamický úmysel:</strong> aj pri ľahšej záťaži sa snažíš pohyb vykonať čo najrýchlejšie (ale s technikou).</li>
 <li><strong>Plyometria:</strong> skoky a odrazy, ktoré využívajú rýchle natiahnutie a stiahnutie svalu (7.3.3).</li>
 <li><strong>Hody a švihy:</strong> hod loptou, kettlebell swing, kde sa záťaž urýchľuje.</li>
 <li><strong>Rýchle opakovanie s pauzou:</strong> niekoľko opakovaní, potom dlhý oddych, aby si každé mohol urobiť v plnej rýchlosti.</li>
 </ul>
 
<h3 id="dynamika-vybuchnost-03" class="font-headline-sm text-headline-sm uppercase">7.3.3 Plyometrický tréning</h3>
 <p>Plyometria sú skoky a odrazy: drep s výskokom, skok na debnu, skok do diaľky z miesta, hod medicinbalom, kettlebell swing. Do plánu sa nezaraďuje ako samostatný deň, aby sa nenarušil rozvrh týždňa. Robí sa ako krátka aktivácia na začiatku dňa 1, pred silou, keď si ešte nezaťažený.</p>
 <p>Dávkovanie: 2–3 série po 3–5 opakovaní, oddych 1–2 minúty medzi sériami. Skáčeš len v dobrej technike a mäkko pristávaš. Ak máš bolesť kĺbov alebo si veľmi unavený, vynechaj to.</p>
 
<h3 id="dynamika-vybuchnost-04" class="font-headline-sm text-headline-sm uppercase">7.3.4 Rýchlostná a akceleračná príprava</h3>
 <p>Akcelerácia je rozbeh a schopnosť rýchlo naberať rýchlosť. Trénuje sa krátkymi štartmi na bicykli, veslárskom trenažéri alebo behom, približne 5–10 sekúnd na maximum a s plným zotavením. Šprint po sile (15 minút) v dni 1 je kondičný interval a patrí do kondičnej vytrvalosti. Sem patria len krátke štarty v aktivácii, ak ich zaradíš.</p>
 
<h3 id="dynamika-vybuchnost-05" class="font-headline-sm text-headline-sm uppercase">7.3.5 Dynamické prevedenie referenčných pohybov</h3>
 <p>Súťažné pravidlá obmedzujú, kde môže byť pohyb dynamický:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Pull-Ups a Dips:</strong> striktne, bez švihu a kippingu. Dynamika je len rýchly a kontrolovaný zdvih hore. Dole ide pohyb kontrolovane.</li>
 <li><strong>Devil Press:</strong> rýchla extenzia bedier pri vynesení jednoručiek. Trh sa neuznáva, preto výbušnosť musí vychádzať z nôh a trupu, nie zo švihu.</li>
 <li><strong>Kettlebell Squat &amp; Pull:</strong> rýchly návrat z drepu, príťah plynulý.</li>
 <li><strong>Toes to Bar:</strong> povolený je mierny švih alebo kipping, takže tu sa dá využiť rytmus tela.</li>
 <li><strong>Walking Lunges:</strong> vyvážená kadencia. Činka ostáva celých 2 minúty na pleciach, preto tu rozhoduje stabilný rytmus, nie výbušnosť.</li>
 </ul>
 
<h3 id="dynamika-vybuchnost-06" class="font-headline-sm text-headline-sm uppercase">7.3.6 Progresia rýchlosti a dynamiky</h3>
 <p>Číslo v tabuľke je počet opakovaní na každom z troch stanovíšť (angličáky, zhyby, výpady) v danom pokuse. Rovnaký počet ide na všetkých troch. Medzi pokusmi je oddych 3–5 minút. Na začiatku prípravy sú počty v pokusoch 1 / 2 / 3 rovné 6 / 5 / 4. Na konci prípravy sú 10 / 8 / 5. Medzitýždne sú v tabuľke nižšie.</p>
 
<h3 id="kondicna-priprava" class="font-headline-sm text-headline-sm uppercase">7.4 Kondičná vytrvalosť – metodika a tréningové využitie</h3>

<p>Stručný rámec energetických nárokov je v základoch tréningu. Sem patrí praktické riadenie kondičnej práce.</p>
<h3 id="kondicna-priprava-01" class="font-headline-sm text-headline-sm uppercase">7.4.1 Základy kondičnej prípravy</h3>
 <p>Kondičná práca ide na bicykli alebo veslárskom trenažéri. Sú tri druhy: šprinty po sile, tempo po EMOM a ľahké kardio. Prvé dva majú progres, ľahké kardio nie.</p>

<h3 id="kondicna-priprava-02" class="font-headline-sm text-headline-sm uppercase">7.4.2 Aeróbny tréning</h3>
 <article id="kardio" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <p>Aktívny pohyb je ľahký blok okolo 30 minút (rozcvička, mobilita, aktivácia, strečing). Ľahké kardio je 30–60 minút v druhej srdcovej zóne, pred aktívnym pohybom alebo po ňom. V aplikácii je to typ Light cardio a progres sa pri ňom nesleduje. Druhá zóna je orientačne tempo, pri ktorom dýchaš pokojne a vieš hovoriť celými vetami (približne 60–70 % maximálneho tepu).</p>
 </article>

<h3 id="kondicna-priprava-03" class="font-headline-sm text-headline-sm uppercase">7.4.3 Anaeróbna kapacita a energetické systémy</h3>
 <p>Dávkovanie maximálneho šprintu a práce na 70 až 80 percent je v intervalovom tréningu. Fyziologický podiel energetických systémov sa tu nerozoberá.</p>
 
<h3 id="kondicna-priprava-04" class="font-headline-sm text-headline-sm uppercase">7.4.4 Intervalový tréning</h3>
 <p>Šprinty ideš v dni 1 po sile a SpeedFIT, keď máš ešte dosť síl na kvalitný šprint. Trvajú 15 minút: šprint okolo 10 sekúnd na maximum a zvyšok okna oddychuješ. Okno sa skracuje z 3:00 na 2:00, šprint ostáva rovnaký. Počítajú sa len celé okná. V dňoch s ťažkým mŕtvym ťahom je lepší bicykel než veslársky trenažér. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Šprintové intervaly</span></p>
 <p>Po EMOM ide 30 minút stredne ťažkých intervalov: 15–30 sekúnd na 70–80 % tvojho maximálneho úsilia (orientačne RPE 7–8), nie šprint na doraz. Najprv predlžuješ prácu, potom skracuješ okno. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Tempo 70–80 %</span></p>

<h3 id="kondicna-priprava-05" class="font-headline-sm text-headline-sm uppercase">7.4.5 Riadenie kondičnej záťaže</h3>
 <p>Po sile sa skracuje oddych. Po EMOM sa najprv predĺži práca a potom skráti okno. Ľahké kardio progres nemá.
 Čísla sú v tabuľkách plánu.</p>
 
<h3 id="kondicna-priprava-06" class="font-headline-sm text-headline-sm uppercase">7.4.6 Oddych medzi opakovanými úsekmi výkonu</h3>
 <p>Oddych medzi úsekmi je zvyšok okna: pri šprinte skoro celé okno, pri tempe okno mínus práca. S postupom sa okno skracuje, a tým aj oddych. Ľahké kardio sa oddychom neriadi.</p>

<h3 id="styri-piliere-05" class="font-headline-sm text-headline-sm uppercase">7.5 Vzájomné prepájanie štyroch pilierov</h3>
<p>Štyri piliere sa v cykle dopĺňajú. Deň 1 rozvíja silu, rýchlosť a dynamiku (SpeedFIT) a anaeróbnu kapacitu (šprinty). EMOM a tempo rozvíjajú silovú a kondičnú vytrvalosť. Dni s ľahkým kardiom sú regenerácia a aeróbny základ. Simulácia spojí všetky štyri piliere.</p>
 <details class="plan-fold">
 <summary><span class="plan-fold-tag">Referenčná tabuľka</span>Prehľad typov práce</summary>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Práca</th>
 <th>Čím sa rozvíja</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Sila</td>
 <td>Tri cviky, 3–5 sérií, 3–5 opakovaní, záťaž 80 % odhadovaného 1RM. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Silový tréning</span></td>
 </tr>
 <tr>
 <td>Simulácia</td>
 <td>Počet cvikov rastie z 3 na 6. Čas práce a oddychu ide od 1:00 / 1:00 po 2:00 / 2:00. Opakovania si zapíšeš sám. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Gold</span></td>
 </tr>
 <tr>
 <td>EMOM</td>
 <td>Cviky pribúdajú ako v simulácii. Na začiatku 5 minút na cvik, v závere až 10. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>EMOM</span></td>
 </tr>
 <tr>
 <td>Šprint po sile</td>
 <td>15 minút. Šprint okolo 10 sekúnd na maximum, oddych do konca okna. Okno sa skracuje z 3:00 na 2:00. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Šprintové intervaly</span></td>
 </tr>
 <tr>
 <td>Tempo po EMOM</td>
 <td>30 minút. 15–30 sekúnd na 70–80 % maxima, nie šprint na doraz. Najprv sa predĺži práca, potom sa skráti okno. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Tempo 70–80 %</span></td>
 </tr>
 <tr>
 <td>Aktívny pohyb a ľahké kardio</td>
 <td>Rozcvička, mobilizácia, aktivácia a strečing, okolo 30 minút, a 30–60 minút v druhej srdcovej zóne. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Light cardio</span></td>
 </tr>
 </tbody>
 </table>
 </div>
 </details>
<h3 id="styri-piliere-06" class="font-headline-sm text-headline-sm uppercase">7.6 Tréningové moduly aplikácie</h3>

<p>Štyri piliere sú fyzické schopnosti. Tréningové moduly SILA, EMOM, SpeedFIT a Cardio sú praktické formy v aplikácii. Neplatí, že jeden modul patrí práve jednému pilieru. Dávkovanie EMOM je v 7.2.4, SpeedFIT v 7.3.6 a 7.6.3, kondičné intervaly a ľahké kardio v 7.4. Silový modul vypĺňa tabuľku zo zadaných maxím.</p>
<h3 id="silova-priprava-08" class="font-headline-sm text-headline-sm uppercase">7.6.1 SILA</h3>
 <article id="sila" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="flex flex-wrap items-center gap-space-sm">
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Silový
 tréning</span>
 </div>
 </article>
 
<h3 id="silova-vytrvalost-07" class="font-headline-sm text-headline-sm uppercase">7.6.2 EMOM</h3>
 <p>Modul EMOM spustíš žltou značkou. Aplikácia ťa vedie minútu po minúte: na začiatku minúty ukáže cvik a počet opakovaní, zvyšok minúty oddychuješ a po bloku zapíšeš výkon.</p>

<h3 id="dynamika-vybuchnost-07" class="font-headline-sm text-headline-sm uppercase">7.6.3 SpeedFIT</h3>
 <article id="speedfit" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="flex flex-wrap items-center gap-space-sm">
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>SpeedFIT</span>
 </div>
 <p>Tri pokusy, medzi nimi oddych 3–5 minút. Na každom stanovišti (angličáky, zhyby, výpady) sú počty v pokusoch 1 / 2 / 3 na začiatku prípravy 6 / 5 / 4. Na konci prípravy sú 10 / 8 / 5. Medzitýždne sú v tabuľke plánu.</p>
 </article>
 
<h3 id="kondicna-priprava-07" class="font-headline-sm text-headline-sm uppercase">7.6.4 Cardio</h3>
 <p>Modul Cardio má tri typy: šprintové intervaly (po sile), stredne ťažké intervaly (po EMOM) a Light cardio. Prvé dva majú progres a graf, Light cardio nie.</p>

</section>

 <section id="podporna-priprava" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">8. Štruktúra tréningovej jednotky</h2>
 <p>Táto kapitola hovorí o jednej tréningovej jednotke: ako ju pripraviť a ako ju uzavrieť. Rozvrh týždňa je v pláne. Regenerácia medzi dňami je na konci dokumentu. Mobilita, stabilita ani kompenzačné cvičenia nie sú záruka, že k zraneniu nedôjde.</p>
 <span id="mobilita-prevencia"></span>

<span id="rozcvička-priprava"></span>

<h3 id="rozcvička-priprava-01" class="font-headline-sm text-headline-sm uppercase">8.1 Účel a princípy rozcvičenia</h3>
 <p>Rozcvička pripraví telo a hlavu na výkon. Zvýši teplotu svalov, zlepší pohyblivosť kĺbov, zapojí svaly, ktoré budeš potrebovať, a nacvičí pohyb pri nízkej záťaži. Princípy:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>postupne od ľahkého k ťažšiemu,</li>
 <li>od všeobecného k špecifickému,</li>
 <li>nikdy nie do únavy,</li>
 <li>obsah podľa dňa: pred silou iná ako pred EMOM.</li>
 </ul>
 <p>Rozcvička nie je záruka, že sa nezraníš. Znižuje len zbytočné riziko.</p>
 
<h3 id="rozcvička-priprava-02" class="font-headline-sm text-headline-sm uppercase">8.2 Všeobecné a špecifické rozcvičenie</h3>
 <article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
 <p>Ľahký blok aktívneho pohybu je rozcvička, mobilizácia, aktivácia a strečing, okolo 30 minút.</p>
 </article>

<h3 id="rozcvička-priprava-03" class="font-headline-sm text-headline-sm uppercase">8.2.1 Špecifické rozcvičenie</h3>
 <p>Špecifická rozcvička používa pohyby dnešného tréningu pri nízkej záťaži a vo vlnách:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Prázdne alebo ľahké opakovania cviku (napr. zhyb bez záťaže, drep len s tyčou).</li>
 <li>Postupné zvyšovanie váhy pred pracovnými sériami (napr. 40 %, 60 %, 80 % pracovnej váhy, 2–3 opakovania).</li>
 <li>Skúška technického kritéria (rozsah, zastavenie v štarte).</li>
 </ul>
 <p>Pred EMOM a simuláciou stačí 2–3 minúty ľahkej práce na každom cviku, ktorý bude v poradí.</p>
 
<h3 id="rozcvička-priprava-04" class="font-headline-sm text-headline-sm uppercase">8.3 Príprava na Fitness Challenge</h3>
 <p>Pred simuláciou a testom:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>všetky pomôcky sú pripravené a majú správnu váhu (kettlebell 32/24 kg, činka na výpady 50/30 kg, jednoručky 15/10 kg, kotúč 10 kg na Toes to Bar),</li>
 <li>poradie stanovíšť je rovnaké ako v pláne,</li>
 <li>rozcvička trvá dosť dlho na zahriatie, ale nezaťažuje; úplne posledné ľahké opakovania sú blízko štartu,</li>
 <li>jedlo a pitie si skúšaš v tréningu, nie prvýkrát v deň súťaže,</li>
 <li>minimálne deň pred testom nerobíš ťažký tréning.</li>
 </ul>
 
<h3 id="mobilita-prevencia-01" class="font-headline-sm text-headline-sm uppercase">8.4 Mobilita, flexibilita a stabilita</h3>
 <p>Mobilita je rozsah pohybu v kĺbe, ktorý vieš aktívne využiť. Flexibilita je pasívna dĺžka svalu. Stabilita je schopnosť udržať polohu pod záťažou. Pre Fitness Challenge potrebuješ najmä:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>plecia (vis, tlak nad hlavu),</li>
 <li>hrudnú chrbticu (Toes to Bar, Devil Press),</li>
 <li>bedrá a členky (drep, výpady),</li>
 <li>zápästia a úchop.</li>
 </ul>
 <p>Krátka mobilita pred tréningom a dlhšia v dňoch 3 a 6 (aktívny pohyb) stačí. Stretching nie je cieľ sám osebe.</p>
 
<h3 id="mobilita-prevencia-05" class="font-headline-sm text-headline-sm uppercase">8.4.1 Mobilita a stabilita pri referenčných cvikoch</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Cvik</th>
 <th>Čo musí fungovať</th>
 <th>Čo si pripraviť</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Pull-Ups</td>
 <td>plný vis, pohyb lopatky</td>
 <td>plecia, úchop, široký sval chrbta</td>
 </tr>
 <tr>
 <td>Drep s príťahom</td>
 <td>hlboký drep, rovný chrbát</td>
 <td>členky, bedrá, chrbát</td>
 </tr>
 <tr>
 <td>Dips</td>
 <td>plecia v extenzii</td>
 <td>predná strana ramena, lopatky</td>
 </tr>
 <tr>
 <td>Výpady</td>
 <td>hlboký výpad, stabilita kolena</td>
 <td>ohýbače bedra, členok, sedacie svaly</td>
 </tr>
 <tr>
 <td>Zdvihy nôh k hrazde</td>
 <td>vis, flexia bedra, kontrola trupu</td>
 <td>hrudná chrbtica, brušné svaly, úchop</td>
 </tr>
 <tr>
 <td>Angličáky s jednoručkami</td>
 <td>tlak nad hlavu, bedrový záves</td>
 <td>plecia, zápästia, bedrá</td>
 </tr>
 </tbody>
 </table>
 </div>
 
<h3 id="mobilita-prevencia-02" class="font-headline-sm text-headline-sm uppercase">8.4.2 Stabilita a koordinácia</h3>
 <p>Stabilita trupu znamená držať telo pevné, kým sa hýbu končatiny. Koordinácia je správne načasovanie pohybov. Cvičíš ich tak, že počas ťažkých cvikov pevne dýchaš a stuhneš trup (brušný korzet) a že pri Devil Press a Toes to Bar nacvičuješ rytmus pri nízkej záťaži. Jednostranné cviky (výpady, výpady vzad) zlepšujú aj stabilitu kolena a bedra.</p>
 
<h3 id="mobilita-prevencia-04" class="font-headline-sm text-headline-sm uppercase">8.5 Aktivácia, koordinácia a kompenzačné cvičenia</h3>
 <p>Aktivačné a kompenzačné cviky ber ako doplnok k rozcvičke, najmä pri slabšom článku (plecia, bedrá, členky). Stačí 5–10 minút ľahkej záťaže bez únavy. Katalóg doplnkových cvikov je v prílohe C.</p>

<h3 id="rozcvička-priprava-05" class="font-headline-sm text-headline-sm uppercase">8.6 Záverečná časť tréningu</h3>
 <p>Záver trvá 5–10 minút:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>ľahká chôdza alebo pomalé tempo, kým sa dych upokojí,</li>
 <li>pár pokojných nádychov a výdychov,</li>
 <li>ľahká mobilita zaťažených oblastí,</li>
 <li>zápis výkonu a pocit z tréningu (RPE),</li>
 <li>pitie a jedlo podľa prílohy D.</li>
 </ul>
 
 
<h3 id="mobilita-prevencia-03" class="font-headline-sm text-headline-sm uppercase">8.7 Bezpečnostné zásady a obmedzenia kompenzačných cvičení</h3>

<p>Táto časť nehovorí, že program zaručí predchádzanie zraneniam. Kompenzačné cvičenie a technika referenčných cvikov znižujú zbytočné riziko len v rozsahu, v ktorom sú popísané. Zdravotné varovanie je v úvode.</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Techniku nikdy neobetuj kvôli počtu opakovaní.</li>
 <li>Pri ostrej bolesti, závrate, nevoľnosti alebo necitlivosti tréning ukonči (pozri 1.5).</li>
 <li>Zvyšuj záťaž po malých krokoch podľa plánu.</li>
 <li>Pri ťažkých cvikoch (mŕtvy ťah, drep, výpady s činkou) maj istenie alebo stojan.</li>
 <li>Pri nemoci s horúčkou netestuj ani netrénuj intenzívne.</li>
 <li>Postupne si zvykaj na hrazdu a bradlá, aby si nepoškodil dlane.</li>
 <li>Kompenzačné cviky sú doplnok, nenahrádzajú zdravotné vyšetrenie.</li>
 </ul>
 
 </section>

 <section id="progres-vyhodnotenie" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">9. Regenerácia a sledovanie progresu</h2>
<span id="regeneracia-unava"></span>
<p>Regenerácia a sledovanie progresu sú v jednej kapitole, pretože obe patria k tomu, čo nasleduje po tréningu. Spôsob úpravy plánu je v pláne. Tu sa číta, či je úprava potrebná a podľa akých výsledkov.</p>
<h3 id="regeneracia-unava-01" class="font-headline-sm text-headline-sm uppercase">9.1 Základy regenerácie</h3>
 <p>Tréning je podnet. Telo sa zlepšuje, keď má čas sa zotaviť. Regenerácia prebieha medzi sériami, medzi tréningami a medzi fázami. Najdôležitejšie sú spánok, jedlo, voda, primeraná záťaž a nízky stres. Regeneračné pomôcky (masáž, ľahké kardio) pomáhajú, ale nenahradia spánok.</p>
 
<h3 id="regeneracia-unava-02" class="font-headline-sm text-headline-sm uppercase">9.2 Spánok a odpočinok</h3>
 <p>Väčšina dospelých potrebuje aspoň 7 hodín spánku. Pomáha pravidelný čas, tmavá a chladná izba, menej obrazoviek pred spaním a kofeín skôr počas dňa. Ak spíš chronicky málo, výkon aj regenerácia klesajú, a to sa nedá nahradiť tréningom. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-watson-sleep">zdroj</button><a class="source-pop" id="source-watson-sleep" href="https://doi.org/10.5665/sleep.4716" target="_blank" rel="noopener noreferrer" hidden>Watson et al. (2015). Recommended Amount of Sleep for a Healthy Adult: A Joint Consensus Statement of the American Academy of Sleep Medicine and Sleep Research Society. SLEEP, 38(6), 843–844.</a></span></p>
 
<h3 id="regeneracia-unava-03" class="font-headline-sm text-headline-sm uppercase">9.3 Monitorovanie únavy</h3>
 <p>Sleduj:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>subjektívny pocit (spánok, nálada, bolesť svalov, energia),</li>
 <li>RPE tréningu (6.4),</li>
 <li>pokles tepu medzi úsekmi (9.6),</li>
 <li>zmenu výkonu pri podobných tréningoch.</li>
 </ul>
 <p>Varovné znaky: výkon klesá dva týždne za sebou, zlý spánok, dlhodobá únava, podráždenosť, bolesť, ktorá nezmizne. Vtedy zníž záťaž a prehodnoť regeneráciu.</p>
 
<h3 id="regeneracia-unava-04" class="font-headline-sm text-headline-sm uppercase">9.4 Regeneračné metódy</h3>
 <p>Základ je spánok, jedlo a voda (9.1, 9.2, príloha D). V pláne máš ešte ľahké kardio v druhej zóne, aktívny pohyb a masáž. Ďalšie metódy, napríklad studená voda alebo kompresné oblečenie, nie sú nutnosť. Ich účinok je malý a dôkazy sú nejednoznačné.</p>

<h3 id="regeneracia-unava-05" class="font-headline-sm text-headline-sm uppercase">9.5 Riadenie tréningovej a súťažnej únavy</h3>

<span id="regeneracia-unava-06"></span>
 <p>Ľahké kardio v druhej zóne slúži regenerácii a do grafu progresu sa nedáva. V komplexnej fáze je v dni 2 a 4 spolu s rehabom, v deň 4 aj s masážou. V poslednom mesiaci je v deň 3 a masáž stačí každý druhý týždeň. V silovej fáze je v dni 2, 4 a 6.</p>

<h3 id="progres-vyhodnotenie-01" class="font-headline-sm text-headline-sm uppercase">9.6 Priebežné sledovanie tréningov v aplikácii</h3>
 <p>Výkon z každého tréningu sa zapisuje hneď po ňom. Simulácia Gold je zároveň pravidelný test: robí sa približne raz týždenne (pozri 3.4). V poslednom mesiaci sa ako test berie deň 4, nie ľahšia simulácia v deň 5. Vstupný test je na začiatku dokumentu a záverečný nižšie. Samostatný test navyše nie je potrebný.</p>
 <p>Z ukončeného tréningu sa berie výkon. Keď sa ten istý typ zopakuje, hodnoty idú do grafu na karte Progres.
 Sila ukazuje objem (váha krát súčet opakovaní). EMOM ukazuje objem opakovaní každého cviku. Gold ukazuje dĺžku
 práce a zapísané opakovania. SpeedFIT ukazuje čas. Kardio intervaly ukazujú dĺžku a priemerný tep, ak je v
 zázname. Ľahké kardio v druhej zóne sa do grafu progresu nedáva. Vedľa objemu je priemer poklesu tepu medzi
 úsekmi: špička úseku mínus tep v okamihu, keď začne ďalší. Posledný úsek pokles nemá.</p>
 
<h3 id="progres-vyhodnotenie-04" class="font-headline-sm text-headline-sm uppercase">9.7 Vyhodnotenie tréningovej záťaže a plnenia plánu</h3>


 <p>Objem a tep, z ktorých sa záťaž číta, sú v priebežnom sledovaní.</p>
 
<h3 id="progres-vyhodnotenie-02" class="font-headline-sm text-headline-sm uppercase">9.7.1 Plnenie tréningového plánu</h3>
 <p><strong>Dochádzka:</strong> ak absolvuješ aspoň 4 z 5 plánovaných tréningov, plán funguje. Ak menej, zjednoduš plán alebo zmeň rozvrh.</p>
 <p>Rozhodnutie o ďalšom týždni:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>objem rastie a tep sa po úsekoch zotavuje rýchlejšie → pokračuj podľa plánu,</li>
 <li>objem stagnuje jeden týždeň → podrž čísla,</li>
 <li>objem klesá dva týždne a únava rastie → zníž záťaž o jeden krok.</li>
 </ul>

<h3 id="progres-vyhodnotenie-03" class="font-headline-sm text-headline-sm uppercase">9.8 Sledovanie výkonnosti v referenčných cvikoch</h3>
 <p>Koľko opakovaní v danom čase stihneš, si zapíšeš sám. Tie počty idú do sledovania progresu. Plán ti ich nepredpisuje.</p>

<h3 id="zaverecne-testovanie-01" class="font-headline-sm text-headline-sm uppercase">9.9 Záverečné testovanie</h3>
 <p>Záverečný test ukáže, ako si sa zlepšil. Podmienky musia byť rovnaké ako pri vstupnom teste. Skladá sa z troch častí: simulácia Gold 2:00 / 2:00 (celkové opakovania), SpeedFIT (čas) a silové testy zo vstupnej diagnostiky (3–5RM a maximum za minútu). Ak sa pripravuješ na súťaž, záverečným testom je samotná súťaž a silové testy rob najneskôr 10–14 dní pred ňou.</p>

<h3 id="zaverecne-testovanie-02" class="font-headline-sm text-headline-sm uppercase">9.9.1 Záverečné testovanie šiestich referenčných cvikov</h3>
 <p>Záverečný test šiestich cvikov je simulácia Gold 2:00 / 2:00 v súťažnom poradí: zhyby, drep s príťahom, dipy, výpady, zdvihy nôh, angličáky. Zapíš opakovania na každom stanovišti aj celkový súčet.</p>

<h3 id="zaverecne-testovanie-03" class="font-headline-sm text-headline-sm uppercase">9.10 Porovnanie so vstupnou diagnostikou</h3>
 <p>Porovnaj záverečný test so vstupným za rovnakých podmienok. Porovnávaš:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>3–5RM a odhadované 1RM,</li>
 <li>referenčné počty a EMOM každého cviku,</li>
 <li>celkový počet opakovaní v Gold,</li>
 <li>čas SpeedFIT.</li>
 </ul>
 <p>Pri každom údaji vypočítaj rozdiel a percentuálnu zmenu. Jeden výsledok nehovorí všetko, pozri sa na trend.</p>
 <p>Gold porovnávaj v opakovaniach za minútu práce (prvá simulácia 1:00 vs. záverečná 2:00). Únava je pri dlhšom úseku väčšia, preto ber výsledok orientačne.</p>
 
<h3 id="zaverecne-testovanie-04" class="font-headline-sm text-headline-sm uppercase">9.11 Vyhodnotenie progresu a ďalšie odporúčania</h3>
 <p>Na záver prípravy zhodnoť, čo sa podarilo, čo nie, a čo robiť ďalej. Neposudzuj sa len podľa jedného čísla. Pozri sa na výkon, techniku aj pocit.</p>
 
<h3 id="zaverecne-testovanie-05" class="font-headline-sm text-headline-sm uppercase">9.11.1 Identifikácia zostávajúcich rezerv</h3>
 <p>Porovnaj cviky navzájom. Cvik, ktorý zaostáva za ostatnými, je limitujúci faktor. Zistíš ho podľa najnižšieho pomeru výkonu k cieľu alebo podľa toho, kde ti výkon najviac padá pri únave.</p>
 
<h3 id="progres-vyhodnotenie-05" class="font-headline-sm text-headline-sm uppercase">9.11.2 Progres jednotlivých pohybových schopností</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Schopnosť</th>
 <th>Čo sledovať</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Sila</td>
 <td>objem v silovom tréningu, odhad 1RM</td>
 </tr>
 <tr>
 <td>Silová vytrvalosť</td>
 <td>objem EMOM, opakovania v Gold</td>
 </tr>
 <tr>
 <td>Rýchlosť a dynamika</td>
 <td>čas SpeedFIT</td>
 </tr>
 <tr>
 <td>Kondičná vytrvalosť</td>
 <td>pokles tepu medzi úsekmi, dĺžka práce</td>
 </tr>
 </tbody>
 </table>
 </div>
 
<h3 id="progres-vyhodnotenie-06" class="font-headline-sm text-headline-sm uppercase">9.11.3 Telesná kompozícia – voliteľné hodnotenie</h3>
 <p>Je voliteľná a nie je cieľ programu. Ak ju sleduješ, rob to rovnakým spôsobom v rovnakých podmienkach (ráno, nalačno). Jednotlivé meranie je len orientačné. Ak ťa sledovanie stresuje alebo sa na čísla fixuješ, prestaň a poraď sa s odborníkom.</p>
 
<h3 id="zaverecne-testovanie-06" class="font-headline-sm text-headline-sm uppercase">9.11.4 Odporúčania pre ďalšie tréningové obdobie</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Po súťaži:</strong> 1–2 týždne ľahký pohyb, potom nová silová fáza.</li>
 <li><strong>Bez súťaže:</strong> podrž výkonnosť a vyber ďalší cieľ.</li>
 <li><strong>Ak zaostáva jeden cvik:</strong> zaraď doplnkové cviky z prílohy C v ďalšej silovej fáze.</li>
 </ul>
 
<h3 id="progres-vyhodnotenie-07" class="font-headline-sm text-headline-sm uppercase">9.11.5 Kedy výsledky hovoria o úprave plánu</h3>
 <p>Tu sa z grafov, testov a únavy posúdi, či je úprava plánu potrebná. Samotné pravidlá, ako sa plán mení, sú v pláne.</p>
 <p>Plán uprav, keď:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>výkon klesá dva týždne alebo viac,</li>
 <li>únava a zlý spánok pretrvávajú,</li>
 <li>test ukáže, že vstupné počty boli príliš vysoké alebo nízke,</li>
 <li>technika sa pri záťaži rozpadá.</li>
 </ul>
 <p>Ako sa to robí, je v 3.1. Rozhodnutie na každý týždeň je v 9.7.1.</p>
 
 </section>

 <section id="priloha-testy" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Príloha A – Testovacie protokoly a hodnotiace tabuľky</h2>
<p>Sem patria testovacie protokoly a hodnotiace tabuľky. Krátky postup vstupu je na začiatku dokumentu. <span>Protokoly A.1 až A.5 sú nižšie. Hranice kategórií podľa pohlavia a veku sa doplnia, keď budú zadané.</span></p>
<h3 id="vstupna-diagnostika-04" class="font-headline-sm text-headline-sm uppercase">A.1 Referenčné hodnoty a výkonnostné parametre</h3>
 <p>Referenčné hodnoty sú vstupné údaje: telesná hmotnosť, 3–5RM, odhad 1RM, referenčné počty EMOM, čas SpeedFIT a počet opakovaní v Gold. Do tabuľky sa zapisujú pri vstupe a pri záveri. Hranice kategórií podľa pohlavia a veku v tejto prílohe zatiaľ nie sú.</p>
 
<h3 id="vstupna-diagnostika-05" class="font-headline-sm text-headline-sm uppercase">A.2 Hodnotenie sily a relatívnej sily</h3>
 <p>Relatívna sila = zdvihnutá záťaž ÷ telesná hmotnosť. Pri zhyboch a dipoch sa počíta celkom (telo + závažie) ÷ telesná hmotnosť. Protokol je v 2.2.1. Hranice kategórií podľa pohlavia a veku sa doplnia, keď budú zadané.</p>
 
<h3 id="vstupna-diagnostika-06" class="font-headline-sm text-headline-sm uppercase">A.3 Hodnotenie silovej vytrvalosti</h3>
 <p>Protokol: tabuľka v 2.2.2 (max za minútu, výpočet ÷ 3 alebo ÷ 4, overovací 5-minútový EMOM). Vyhodnotenie: porovnaj vypočítanú referenciu s overenou hodnotou a s predchádzajúcim testom.</p>
 
<h3 id="vstupna-diagnostika-07" class="font-headline-sm text-headline-sm uppercase">A.4 Hodnotenie rýchlosti a dynamiky</h3>
 <p>Test SpeedFIT: 3 stanovištia (Devil Press, Pull-Ups, Lunges), 10 opakovaní, čas. Voliteľne skok do diaľky z miesta alebo výskok. Rovnaké podmienky pri každom meraní.</p>
 
<h3 id="vstupna-diagnostika-08" class="font-headline-sm text-headline-sm uppercase">A.5 Hodnotenie kondičnej vytrvalosti</h3>
 <p>Môžeš použiť simuláciu Gold 2:00 / 2:00 (celkové opakovania) a pokles tepu medzi úsekmi v kardio intervaloch. Voliteľne test šprintu 10 s na maximum.</p>
 
 </section>

 <section id="priloha-ifbb" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Príloha B – Oficiálne technické pravidlá IFBB</h2>
<h3 id="priloha-ifbb-01" class="font-headline-sm text-headline-sm uppercase">B.1 Oficiálne dokumenty IFBB</h3>

<p>Súťažné pravidlá a technické štandardy sú v oficiálnych dokumentoch IFBB. Pri cvikoch sú sústredené spolu s tým, že sa medzi cvikmi nezovšeobecňujú. Tu sú odkazy na tie isté dokumenty.</p>

 <p>Súťažné pravidlá a technické požiadavky Fitness Challenge vychádzajú z oficiálnych predpisov IFBB. Každý cvik
 má stanovené technické podmienky a kritériá platného opakovania, ktoré je potrebné dodržiavať počas
 testovania. <span class="source"><button type="button" class="source-label" aria-expanded="false"
 aria-controls="source-fc-28">zdroj</button><span class="source-pop" id="source-fc-28" hidden><a
 href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf"
 target="_blank" rel="noopener noreferrer">Oficiálne pravidlá Gold 2026.</a><a
 href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf"
 target="_blank" rel="noopener noreferrer">Oficiálne pravidlá SpeedFIT 2026.</a></span></span></p>
 <p>Podrobné technické prevedenie jednotlivých cvikov a kritériá platného opakovania sú pri technike cvikov. <span class="app-chip"><span class="material-symbols-outlined"
 aria-hidden="true">play_arrow</span>video katalogu</span></p>
 
<ul>
<li><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer">Oficiálne technické pravidlá Fitness Challenge Gold 2026.</a></li>
<li><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf" target="_blank" rel="noopener noreferrer">Oficiálne technické pravidlá SpeedFIT 2026.</a></li>
<li><a href="https://ifbb.com/rules-ifbb-fitness-challenge" target="_blank" rel="noopener noreferrer">IFBB – Rules IFBB Fitness Challenge.</a></li>
</ul>
 </section>

 <section id="priloha-cviky" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Príloha C – Katalóg doplnkových cvikov</h2>
<h3 id="priloha-cviky-01" class="font-headline-sm text-headline-sm uppercase">C.1 Katalóg doplnkových cvikov</h3>

<p>Používajú sa v silovej fáze (4 a viac mesiacov). Rozdelenie do tréningov je v 3.5. Náhrada mŕtveho ťahu drepom ostáva v 7.1.5.</p>
<p>Základom sú cviky z úrovní Silver a Bronze, doplnené o klasické posilňovacie cviky. Ak v rozpise v 3.5 potrebuješ náhradu, vyber cvik, ktorý podporuje to isté a v danom týždni ho ešte nemáš.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Cvik</th>
 <th>Podporuje</th>
 <th>Poznámka</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Príťahy v ľahu</td>
 <td>Pull-Ups</td>
 <td>Silver, ťahová sila</td>
 </tr>
 <tr>
 <td>Zhyby podhmatom</td>
 <td>Pull-Ups</td>
 <td>Bronze s pätami na zemi, v príprave aj vo voľnom vise</td>
 </tr>
 <tr>
 <td>Biceps curl</td>
 <td>Pull-Ups</td>
 <td>klasický cvik, biceps a úchop</td>
 </tr>
 <tr>
 <td>Dipy na lavičke</td>
 <td>Dips</td>
 <td>Silver, triceps</td>
 </tr>
 <tr>
 <td>Dipy na kruhoch</td>
 <td>Dips</td>
 <td>klasický cvik, tlaková sila a stabilita ramien</td>
 </tr>
 <tr>
 <td>Kliky</td>
 <td>Dips, Devil Press</td>
 <td>Bronze, tlaková sila</td>
 </tr>
 <tr>
 <td>Military press</td>
 <td>Devil Press</td>
 <td>klasický cvik, tlak nad hlavu</td>
 </tr>
 <tr>
 <td>Drepy s hex osou</td>
 <td>Squat &amp; Pull, Lunges</td>
 <td>Silver, dolné končatiny</td>
 </tr>
 <tr>
 <td>Drep s kettlebellom</td>
 <td>Squat &amp; Pull</td>
 <td>Bronze, dolné končatiny</td>
 </tr>
 <tr>
 <td>Výpady s jednoručkami</td>
 <td>Lunges</td>
 <td>Silver, jednostranná sila</td>
 </tr>
 <tr>
 <td>Výpady vzad</td>
 <td>Lunges</td>
 <td>Bronze, jednostranná sila</td>
 </tr>
 <tr>
 <td>Sed-ľah so záťažou</td>
 <td>Toes to Bar</td>
 <td>Silver, stred tela</td>
 </tr>
 <tr>
 <td>Sed-ľah</td>
 <td>Toes to Bar</td>
 <td>Bronze, stred tela</td>
 </tr>
 <tr>
 <td>Trh kettlebellom</td>
 <td>Devil Press</td>
 <td>Silver, dynamika a bedrový záves</td>
 </tr>
 <tr>
 <td>Švih kettlebellom</td>
 <td>Devil Press</td>
 <td>Bronze, bedrový záves</td>
 </tr>
 </tbody>
 </table>
</div>
 </section>

 <section id="priloha-vyziva" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Príloha D – Výživa a podpora športového výkonu</h2>
 <p>Výživa a suplementácia sú doplnkový obsah. Nie sú povinná súčasť hlavnej tréningovej metodiky.</p>
<span id="sportova-vyziva"></span>

 <h3 id="sportova-vyziva-01" class="font-headline-sm text-headline-sm uppercase">D.1 Základy športovej výživy</h3>
 <p>Výživa podporuje tréning a regeneráciu. Základ je pravidelné, pestré jedlo z kvalitných potravín a dosť tekutín. Nie je to náhrada za tréning ani spánok. Pri zdravotných problémoch sa poraď s lekárom alebo odborníkom na výživu. Dávky sa sem nedopĺňajú, kým nie sú zadané.</p>
 
<h3 id="sportova-vyziva-02" class="font-headline-sm text-headline-sm uppercase">D.2 Bielkoviny, sacharidy a tuky</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Bielkoviny</strong> pomáhajú obnove a stavbe svalov (mäso, ryby, vajcia, mliečne výrobky, strukoviny).</li>
 <li><strong>Sacharidy</strong> sú hlavné palivo pri intenzívnej práci (ryža, zemiaky, ovocie, pečivo, cestoviny).</li>
 <li><strong>Tuky</strong> sú dôležité pre hormóny a vitamíny (olivový olej, orechy, ryby).</li>
 </ul>
 
<h3 id="sportova-vyziva-03" class="font-headline-sm text-headline-sm uppercase">D.3 Hydratácia</h3>
 <p>Pi pravidelne počas dňa, nie len pri tréningu. Orientačne ti pomôže farba moču. Pri dlhšom alebo horúcom tréningu pridaj minerály. Neprepíjaj sa.</p>
 
<h3 id="sportova-vyziva-04" class="font-headline-sm text-headline-sm uppercase">D.4 Výživa pred tréningom a po tréningu</h3>

<span id="sportova-vyziva-05"></span>
 <p><strong>Pred:</strong> 2–4 hodiny vopred normálne jedlo so sacharidmi, s bielkovinami a menej tuku a vlákniny. Tesne pred tréningom malý ľahký snack.</p>
 <p><strong>Po:</strong> jedlo s bielkovinami a sacharidmi v nasledujúcich hodinách.</p>
 <p><strong>Súťaž:</strong> všetko si vyskúšaj vopred v tréningu.</p>
 
<h3 id="sportova-vyziva-06" class="font-headline-sm text-headline-sm uppercase">D.5 Suplementácia</h3>
 <p>Doplnky sú voliteľné. Najlepšie preskúmané: kreatín monohydrát, kofeín, proteín ako pohodlný zdroj bielkovín, vitamín D pri preukázanom nedostatku. Pri doplnkoch kontroluj zloženie a certifikáciu. Ak súťažíš v disciplíne s antidopingovými pravidlami, over zoznam zakázaných látok. Dávky sa sem nedopĺňajú, kým nie sú zadané. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-supplements">zdroj</button><span class="source-pop" id="source-supplements" hidden><a href="https://doi.org/10.1186/s12970-017-0173-z" target="_blank" rel="noopener noreferrer">Kreider et al. (2017). ISSN position stand: safety and efficacy of creatine supplementation. J Int Soc Sports Nutr.</a><a href="https://doi.org/10.1186/s12970-020-00383-4" target="_blank" rel="noopener noreferrer">Guest et al. (2021). ISSN position stand: caffeine and exercise performance. J Int Soc Sports Nutr.</a><a href="https://doi.org/10.1136/bjsports-2018-099027" target="_blank" rel="noopener noreferrer">Maughan et al. (2018). IOC consensus statement: dietary supplements and the high-performance athlete. Br J Sports Med, 52(7), 439–455.</a></span></span></p>
 
<h3 id="sportova-vyziva-07" class="font-headline-sm text-headline-sm uppercase">D.6 Telesná kompozícia a úprava telesnej hmotnosti</h3>

<span id="sportova-vyziva-08"></span>
 <p>Zmeny hmotnosti rob pomaly a mimo bezprostrednej súťažnej prípravy. Výkon je dôležitejší ako číslo na váhe. Vyhni sa extrémnym diétam a prudkému chudnutiu, hlavne pred súťažou.</p>
 
<p><span>Prehľad živín a doplnkov bez dávok je v D.7.</span> Dávky sa sem nedopĺňajú, kým nie sú zadané.</p>
 
<h3 id="priloha-vyziva-01" class="font-headline-sm text-headline-sm uppercase">D.7 Rozšírené tabuľky a suplementácia</h3>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Živina</th>
 <th>Úloha</th>
 <th>Zdroje</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Bielkoviny</td>
 <td>obnova a stavba svalov</td>
 <td>mäso, ryby, vajcia, strukoviny</td>
 </tr>
 <tr>
 <td>Sacharidy</td>
 <td>palivo</td>
 <td>ryža, ovocie, pečivo</td>
 </tr>
 <tr>
 <td>Tuky</td>
 <td>hormóny, vitamíny</td>
 <td>oleje, orechy, ryby</td>
 </tr>
 </tbody>
 </table>
</div>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Doplnok</th>
 <th>Účel</th>
 <th>Dôkazy</th>
 <th>Poznámka</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Kreatín</td>
 <td>sila, krátky výkon</td>
 <td>silné</td>
 <td>pite dostatok vody</td>
 </tr>
 <tr>
 <td>Kofeín</td>
 <td>pozornosť, výkon</td>
 <td>dobré</td>
 <td>vplyv na spánok</td>
 </tr>
 <tr>
 <td>Proteín</td>
 <td>doplnenie bielkovín</td>
 <td>dobré</td>
 <td>nie je nutnosť</td>
 </tr>
 <tr>
 <td>Vitamín D</td>
 <td>pri nedostatku</td>
 <td>podľa testu</td>
 <td>podľa lekára</td>
 </tr>
 </tbody>
 </table>
</div>

</section>

 <section id="priloha-slovnik" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Príloha E – Odborný slovník</h2>
<h3 id="priloha-slovnik-01" class="font-headline-sm text-headline-sm uppercase">E.1 Odborný slovník</h3>

<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Pojem</th>
 <th>Význam</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1RM / 3–5RM</td>
 <td>najvyššia záťaž na 1 opakovanie / na 3–5 opakovaní</td>
 </tr>
 <tr>
 <td>RIR</td>
 <td>počet opakovaní v rezerve</td>
 </tr>
 <tr>
 <td>RPE</td>
 <td>vnímaná náročnosť na škále 1–10, 10 je maximum (pozri 6.4)</td>
 </tr>
 <tr>
 <td>EMOM</td>
 <td>každú minútu, na jej začiatku pevný počet opakovaní</td>
 </tr>
 <tr>
 <td>Gold / SpeedFIT</td>
 <td>silovo-vytrvalostná / rýchlostná disciplína Fitness Challenge</td>
 </tr>
 <tr>
 <td>Gold / Silver / Bronze</td>
 <td>úrovne Fitness Challenge. Plán je vysvetlený na Gold a dá sa použiť aj pre Silver a Bronze</td>
 </tr>
 <tr>
 <td>Simulácia</td>
 <td>súťažný okruh s 3 až 6 cvikmi v časoch práce a oddychu 1:00 / 1:00 až 2:00 / 2:00</td>
 </tr>
 <tr>
 <td>Okno</td>
 <td>celý časový úsek jedného intervalu (práca + oddych)</td>
 </tr>
 <tr>
 <td>Objem / intenzita / hustota / frekvencia</td>
 <td>pozri 6.3</td>
 </tr>
 <tr>
 <td>Kipping</td>
 <td>švih telom na podporu pohybu (povolený len pri Toes to Bar)</td>
 </tr>
 <tr>
 <td>Odľahčovací týždeň</td>
 <td>týždeň so zníženou záťažou</td>
 </tr>
 <tr>
 <td>Druhá srdcová zóna</td>
 <td>ľahká aeróbna práca, orientačne 60–70 % maximálneho tepu, vieš hovoriť celými vetami</td>
 </tr>
 </tbody>
 </table>
</div>
 </section>

 <section id="priloha-zaznamy" class="scroll-mt-24 flex flex-col gap-space-md">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Príloha F – Tréningové záznamy a pomocné tabuľky</h2>
<h3 id="priloha-zaznamy-01" class="font-headline-sm text-headline-sm uppercase">F.1 Porovnanie dôrazu športov a disciplín</h3>

<span id="uvod-filozofia-05"></span>

<p>Tabuľka bola v úvode. V úvode ostáva len to, čo charakterizuje program. Gold a SpeedFIT ako disciplíny sú v metodike.</p>
<p>Rozdielne nároky na fyzickú pripravenosť môžeme vidieť aj na známych súťažných formátoch.
 <strong>HYROX</strong> kladie veľký dôraz na kondičnú vytrvalosť a schopnosť opakovane zvládať beh a fyzicky
 náročné stanovištia. Jeho formát pozostáva z ôsmich kilometrov behu, ktoré sa striedajú s ôsmimi funkčnými
 disciplínami. <strong>CrossFit</strong> kombinuje široké spektrum schopností – od maximálnej sily a
 gymnastických prvkov až po rýchlosť, dynamiku a vytrvalosť. V <strong>silovom trojboji</strong> je rozhodujúca
 predovšetkým maximálna sila v drepe, tlaku na lavičke a mŕtvom ťahu. <strong>Vzpieranie</strong> pozostáva z
 trhu a nadhodu, pri ktorých sa okrem sily uplatňuje aj rýchlosť, výbušnosť, koordinácia a technická presnosť.
 </p>
<p>Cieľom komplexného tréningu nie je dosiahnuť rovnakú úroveň všetkých schopností bez ohľadu na šport alebo
 súťaž, ale rozvíjať ich tak, aby zodpovedali konkrétnym výkonnostným požiadavkám. Práve spojenie disciplín
 Gold a SpeedFIT umožňuje preveriť širšie spektrum fyzických schopností a ukázať, ako dokážeš využiť silu,
 vytrvalosť, rýchlosť a dynamiku v rôznych pohybových situáciách. <span class="source"><button type="button"
 class="source-label" aria-expanded="false" aria-controls="source-uvod-15">zdroj</button><span
 class="source-pop" id="source-uvod-15" hidden><a
 href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf"
 target="_blank" rel="noopener noreferrer">IFBB – Fitness Challenge Rules 2026. Pravidlá Gold, technické
 štandardy šiestich cvikov a individuálny SpeedFIT.</a><a
 href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf"
 target="_blank" rel="noopener noreferrer">IFBB – SpeedFIT Fitness Challenge Rules 2026. Tri stanovištia
 a súťažný formát.</a><a
 href="https://hyrox.com/wp-content/uploads/2025/06/25_26-Singles-Rulebook_en_R1.pdf" target="_blank"
 rel="noopener noreferrer">HYROX – Singles Rulebook, Season 2025/26. Osem kilometrov behu a osem
 stanovišť.</a><a href="https://www.crossfit.com/essentials/what-is-fitness-lecture-10-physical-skills"
 target="_blank" rel="noopener noreferrer">CrossFit – What Is Fitness? Part 1: 10 Physical Skills.</a><a
 href="https://www.powerlifting.sport/rules/codes/info/technical-rules" target="_blank"
 rel="noopener noreferrer">IPF – Technical Rule Book 2026. Drep, tlak na lavičke a mŕtvy ťah.</a><a
 href="https://iwf.sport/weightlifting_/the-two-lifts/" target="_blank" rel="noopener noreferrer">IWF –
 The Two Lifts. Trh a nadhod.</a></span></span></p>
<p><strong>Porovnávacia tabuľka</strong></p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Šport / disciplína</th>
 <th>Sila</th>
 <th>Silová vytrvalosť</th>
 <th>Rýchlosť a dynamika</th>
 <th>Kondičná vytrvalosť</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>HYROX</td>
 <td>Stredná</td>
 <td>Vysoká</td>
 <td>Stredná</td>
 <td>Veľmi vysoká</td>
 </tr>
 <tr>
 <td>CrossFit</td>
 <td>Vysoká</td>
 <td>Vysoká</td>
 <td>Vysoká</td>
 <td>Vysoká</td>
 </tr>
 <tr>
 <td>Silový trojboj</td>
 <td>Veľmi vysoká</td>
 <td>Nízka</td>
 <td>Nižšia</td>
 <td>Nízka</td>
 </tr>
 <tr>
 <td>Vzpieranie</td>
 <td>Vysoká</td>
 <td>Nízka</td>
 <td>Veľmi vysoká</td>
 <td>Nízka</td>
 </tr>
 <tr>
 <td>Fitness Challenge Gold</td>
 <td>Vysoká</td>
 <td>Veľmi vysoká</td>
 <td>Stredná</td>
 <td>Vysoká</td>
 </tr>
 <tr>
 <td>Fitness Challenge SpeedFIT</td>
 <td>Vysoká</td>
 <td>Stredná</td>
 <td>Veľmi vysoká</td>
 <td>Nižšia až stredná</td>
 </tr>
 </tbody>
 </table>
 </div>
<p>Orientačné odborné hodnotenie nárokov jednotlivých disciplín, nie výsledky priameho laboratórneho merania.
 </p>
<p>Oficiálne pravidlá opisujú disciplíny, ich cviky, časové limity a spôsob hodnotenia. Rozdelenie na vysoký,
 stredný a nižší dôraz je moje odborné porovnanie podľa charakteru záťaže, nie oficiálna klasifikácia
 jednotlivých organizácií. <span class="source"><button type="button" class="source-label"
 aria-expanded="false" aria-controls="source-uvod-15-tabulka">zdroj</button><span class="source-pop"
 id="source-uvod-15-tabulka" hidden><a
 href="https://hyrox.com/wp-content/uploads/2025/06/25_26-Singles-Rulebook_en_R1.pdf" target="_blank"
 rel="noopener noreferrer">HYROX – Singles Rulebook 2025/26.</a><a
 href="https://www.crossfit.com/essentials/what-is-fitness-lecture-10-physical-skills" target="_blank"
 rel="noopener noreferrer">CrossFit – 10 Physical Skills.</a><a
 href="https://www.powerlifting.sport/rules/codes/info/technical-rules" target="_blank"
 rel="noopener noreferrer">IPF – Technical Rules 2026.</a><a
 href="https://iwf.sport/weightlifting_/the-two-lifts/" target="_blank" rel="noopener noreferrer">IWF –
 The Two Lifts.</a><a
 href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf"
 target="_blank" rel="noopener noreferrer">IFBB – Fitness Challenge Rules 2026.</a></span></span></p>
<h3 id="priloha-zaznamy-02" class="font-headline-sm text-headline-sm uppercase">F.2 Tréningové záznamy</h3>

<p>Priebežný zápis tréningu, objem a grafy robí aplikácia. Táto príloha ich neopakuje. Pomocná tabuľka sem patrí len vtedy, keď dopĺňa niečo, čo aplikácia nezapíše.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Údaj</th>
 <th>Hodnota</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Dátum, telesná hmotnosť</td>
 <td></td>
 </tr>
 <tr>
 <td>3–5RM: zhyby / dipy / mŕtvy ťah alebo drep (záťaž a počet opakovaní)</td>
 <td></td>
 </tr>
 <tr>
 <td>Maximum za minútu: drep s príťahom / výpady / zdvihy nôh k hrazde / angličáky</td>
 <td></td>
 </tr>
 <tr>
 <td>Maximum v sérii: zhyby / dipy</td>
 <td></td>
 </tr>
 <tr>
 <td>Overovací EMOM (5 min): vypočítaný a overený počet pri každom cviku</td>
 <td></td>
 </tr>
 <tr>
 <td>SpeedFIT: čas</td>
 <td></td>
 </tr>
 </tbody>
 </table>
</div>
 </section>

    </div>
  </main>

  <script>
    (function () {
      var months = 2;
      var buttons = document.querySelectorAll("#plan-months button");
      var extraWrap = document.getElementById("plan-extra-wrap");
      function num(id) { return Number(document.getElementById(id).value); }
      function clampN(id, lo, hi, def) {
        var v = Number(document.getElementById(id).value);
        if (!isFinite(v) || document.getElementById(id).value === "") v = def;
        return Math.min(hi, Math.max(lo, Math.round(v)));
      }
      function max1rm(idW, idR, idOut, body, bw) {
        var w = Math.max(0, num(idW) || 0);
        var rmMode = document.getElementById("plan-mode").value === "rm";
        if (!rmMode) { document.getElementById(idOut).textContent = ""; return w; }
        var r = clampN(idR, 1, 10, 5);
        var b = body ? bw : 0;
        var one = (b + w) * (1 + r / 30) - b;
        one = Math.round(one * 2) / 2;
        document.getElementById(idOut).textContent = "→ 1RM ≈ " + one + " kg";
        return one;
      }
      function roundPlate(kg, step) {
        var q = kg / step;
        var lower = Math.floor(q + 1e-9) * step;
        var mid = lower + step / 2;
        if (Math.abs(kg - mid) < 1e-6) return lower;
        return Math.round(q) * step;
      }
      function clock(sec) {
        var m = Math.floor(sec / 60);
        var s = sec % 60;
        return m + ":" + (s < 10 ? "0" : "") + s;
      }
      function lerp(start, end, i, n) {
        if (n <= 1) return end;
        return Math.round(start + (end - start) * i / (n - 1));
      }
      function complexWeeks() {
        if (months >= 4) return 12;
        return months * 4;
      }
      function simTimes(weeks) {
        if (weeks === 4) return [60, 75, 90, 120];
        var hold = weeks >= 8 ? 2 : 1;
        var intervals = weeks - hold;
        var times = [];
        for (var i = 0; i < weeks; i++) {
          if (i >= weeks - hold) times.push(120);
          else times.push(Math.round((60 + (60 / intervals) * i) / 5) * 5);
        }
        for (var j = 1; j < times.length; j++) {
          if (times[j] < times[j - 1]) times[j] = times[j - 1];
        }
        for (var k = weeks - hold; k < weeks; k++) times[k] = 120;
        return times;
      }
      var ORDER = ["pu", "sq", "dip", "lun", "ttb", "dp"];
      var LEG = { sq: true, lun: true };
      var NAMES = {
        g: { pu: "Zhyby", sq: "Drep s príťahom", dip: "Dipy", lun: "Výpady", ttb: "Zdvihy nôh k hrazde", dp: "Angličáky s jednoručkami" },
        s: { pu: "Zhyby", sq: "Drep s príťahom", dip: "Dipy", lun: "Výpady", ttb: "Zdvihy nôh k hrazde", dp: "Kettlebell Snatches" },
        b: { pu: "Zhyby", sq: "Drep s príťahom", dip: "Dipy", lun: "Výpady", ttb: "Zdvihy nôh k hrazde", dp: "Kettlebell Swings" }
      };
      function countSchedule(weeks) {
        var full = 2;
        var counts = [];
        var ramp = weeks - full;
        for (var i = 0; i < ramp; i++) {
          counts.push(ramp === 1 ? 3 : Math.round(3 + 2 * i / (ramp - 1)));
        }
        for (var j = 0; j < Math.min(full, weeks); j++) counts.push(6);
        return counts;
      }
      function choosePair(cands, used, last, k, oneLeg) {
        var sorted = cands.slice().sort(function (a, b) {
          if (used[a] !== used[b]) return used[a] - used[b];
          var la = last[a] === undefined ? -1 : last[a];
          var lb = last[b] === undefined ? -1 : last[b];
          if (la !== lb) return la - lb;
          return ORDER.indexOf(a) - ORDER.indexOf(b);
        });
        var picked = [];
        var hasLeg = false;
        for (var i = 0; i < sorted.length && picked.length < k; i++) {
          var id = sorted[i];
          if (oneLeg && LEG[id] && hasLeg) continue;
          if (LEG[id]) hasLeg = true;
          picked.push(id);
        }
        return picked.sort(function (a, b) { return ORDER.indexOf(a) - ORDER.indexOf(b); });
      }
      function planExercises(weeks) {
        var counts = countSchedule(weeks);
        var used = { pu: 0, sq: 0, dip: 0, lun: 0, ttb: 0, dp: 0 };
        var last = {};
        var opening3 = [["sq", "dip"], ["lun", "ttb"], ["dip", "dp"]];
        var n3 = 0;
        var first4 = true;
        var lastLeg = null;
        var plan = [];
        for (var w = 0; w < weeks; w++) {
          var n = counts[w];
          var list;
          if (n >= 6) {
            list = ORDER.slice();
          } else if (n === 3) {
            var rest = n3 < opening3.length ? opening3[n3] : choosePair(["sq", "dip", "lun", "ttb", "dp"], used, last, 2, true);
            n3++;
            list = ["pu"].concat(rest);
          } else {
            var leg = (n === 4 && first4) ? "lun" : (lastLeg === "lun" ? "sq" : (lastLeg === "sq" ? "lun" : "sq"));
            if (n === 4) {
              var others = first4 ? ["dip", "dp"] : choosePair(["dip", "ttb", "dp"], used, last, 2, false);
              first4 = false;
              list = ["pu", leg].concat(others);
            } else {
              list = ["pu", leg, "dip", "ttb", "dp"];
            }
          }
          list.forEach(function (id) {
            used[id]++;
            last[id] = w;
            if (LEG[id]) lastLeg = id;
          });
          plan.push(list);
        }
        return plan;
      }
      function table(headers, rows) {
        var html = "<table class=\\"plan-table\\"><thead><tr>";
        headers.forEach(function (h) { html += "<th>" + h + "</th>"; });
        html += "</tr></thead><tbody>";
        rows.forEach(function (row) {
          html += "<tr>";
          row.forEach(function (cell, index) {
            html += "<td data-label=\\"" + headers[index] + "\\">" + cell + "</td>";
          });
          html += "</tr>";
        });
        return html + "</tbody></table>";
      }
      var EM_ORDER = ["pu", "dp", "dip", "ttb", "sq", "lun"];
      function render() {
        var weeks = complexWeeks();
        var total = weeks;
        var strengthWeeks = 0;
        var phase = document.getElementById("plan-phase");
        if (months >= 4) {
          var totalM = Math.max(4, num("plan-extra") || 4);
          var sm = totalM - 3;
          total = totalM * 4;
          strengthWeeks = total - weeks;
          var word = sm === 1 ? "mesiac" : (sm < 5 ? "mesiace" : "mesiacov");
          phase.hidden = false;
          phase.textContent = "Pri " + totalM + " mesiacoch ide najprv " + sm + " " + word + " silová fáza a ľahké kardio (doplnkové cviky sú v nej v poriadku). Potom nasledujú 3 mesiace komplexného plánu. Tabuľka sily platí pre celú prípravu, ostatné tabuľky pre posledných 12 týždňov.";
        } else {
          phase.hidden = true;
        }
        var bw = num("plan-bw") || 80;
        var rmOn = document.getElementById("plan-mode").value === "rm";
        document.querySelectorAll(".rm-only").forEach(function (el) { el.hidden = !rmOn; });
        var lbl = document.querySelectorAll(".lbl-max");
        var base = ["zhybov, prídavné závažie (kg)", "dipov, prídavné závažie (kg)", "mŕtveho ťahu (kg)", "drepu (kg)"];
        lbl.forEach(function (el, k) {
          el.textContent = (rmOn ? "Váha z testu 3–5RM " : "Odhadované 1RM ") + base[k];
        });
        var sex = document.getElementById("plan-sex").value;
        var disc = document.getElementById("plan-disc").value;
        var gold = disc === "g";
        var names = NAMES[disc];
        var angKg = sex === "f" ? 10 : 15;
        var kbKg = sex === "f" ? 24 : 32;
        var barKg = sex === "f" ? 30 : 50;
        var other = "podľa pravidiel úrovne";

        // 1) SILA
        var lifts = [
          { name: "Zhyby (prídavné)", max: max1rm("plan-max-pull", "plan-reps-pull", "plan-out-pull", true, bw), step: 1.25, inc: 1.25, body: true },
          { name: "Dipy (prídavné)", max: max1rm("plan-max-dip", "plan-reps-dip", "plan-out-dip", true, bw), step: 1.25, inc: 2.5, body: true },
          { name: "Mŕtvy ťah", max: max1rm("plan-max-dl", "plan-reps-dl", "plan-out-dl", false, bw), step: 2.5, inc: 2.5, body: false }
        ];
        // Drep je v týždni povinný len v silovej fáze (3.5).
        document.getElementById("plan-squat-wrap").hidden = !strengthWeeks;
        if (strengthWeeks) {
          lifts.push({ name: "Drep", max: max1rm("plan-max-squat", "plan-reps-squat", "plan-out-squat", false, bw), step: 2.5, inc: 2.5, body: false });
        }
        lifts.forEach(function (l) {
          var b = l.body ? bw : 0;
          l.start = Math.max(0, roundPlate(0.8 * (b + l.max) - b, l.step));
          l.cap = Math.max(l.start, roundPlate(0.9 * (b + l.max) - b, l.step));
        });
        var prog = 0;
        var rowsS = [];
        for (var w = 0; w < total; w++) {
          var deload = w < strengthWeeks && (w + 1) % 4 === 0;
          var row = [w + 1];
          if (strengthWeeks) row.push(w < strengthWeeks ? "Silová" : "Komplexná");
          var p = deload ? Math.max(prog - 1, 0) : prog;
          lifts.forEach(function (l) { row.push(Math.min(l.start + p * l.inc, l.cap) + " kg"); });
          row.push(deload ? "2 × 3–5 (odľahčenie)" : "3–5 × 3–5");
          rowsS.push(row);
          if (!deload) prog++;
        }
        var hS = ["Týždeň"];
        if (strengthWeeks) hS.push("Fáza");
        document.getElementById("plan-strength").innerHTML =
          table(hS.concat(lifts.map(function (l) { return l.name; }), ["Série × opakovania"]), rowsS) +
          "<p class=\\"plan-note\\">Oddych medzi sériami 3 minúty. Váhu pridávaj, len ak zvládneš všetky série technicky čisto, inak ostaň na rovnakej. Cieľ je približne 90 % 1RM, nad to sa váha nezvyšuje. Ak váhu nezvládaš pridať, drž ju alebo zníž na predošlú a udržiavaj.</p>";

        // spoločné údaje pre komplexný plán
        // Štart EMOM = výsledok testu ÷ 3 alebo ÷ 4, nadol (tabuľka v 2.2.2 B).
        // Nižší overený počet má prednosť. Angličáky sú najviac 5 za minútu.
        var DP_MAX = 5;
        function emomStart(id, key, def, divisor) {
          var start = Math.max(1, Math.floor(clampN(id, 1, 99, def) / divisor));
          var verified = Math.round(num("plan-ver-" + key));
          if (verified >= 1) start = Math.min(start, verified);
          if (key === "dp") start = Math.min(start, DP_MAX);
          var byFeel = key === "dp" && !gold;
          document.getElementById("plan-ver-wrap-" + key).hidden = byFeel;
          document.getElementById("plan-start-" + key).textContent = byFeel
            ? "→ EMOM podľa výkonu"
            : "→ štart EMOM (÷ " + divisor + (key === "dp" ? ", najviac " + DP_MAX : "") + "): " + start + " za minútu";
          return start;
        }
        var pullStart = emomStart("plan-pull-reps", "pu", 9, 3);
        var dipStart = emomStart("plan-dip-reps", "dip", 15, 3);
        var ttb = emomStart("plan-ttb", "ttb", 20, 4);
        var lungeStart = emomStart("plan-lunge", "lun", 24, 3);
        var dpStart = emomStart("plan-dp", "dp", 16, 4);
        var sqStart = emomStart("plan-sq", "sq", 30, 3);
        var half = Math.floor(weeks / 2);
        var em0 = { pu: pullStart, dp: dpStart, dip: dipStart, ttb: ttb, sq: sqStart, lun: lungeStart };
        var em1 = { pu: pullStart + half, dp: Math.min(DP_MAX, dpStart + half), dip: dipStart + half, ttb: ttb + half, sq: sqStart + half, lun: Math.max(lungeStart, Math.min(16, lungeStart * 2)) };
        var nMin = Math.min(5, Math.floor((weeks - 1) / 2));
        var minStep = {};
        var lastT = 0;
        for (var kk = 1; kk <= nMin; kk++) {
          var tt = Math.max(lastT + 1, Math.round(kk * (weeks - 1) / (nMin + 1)));
          minStep[tt] = true;
          lastT = tt;
        }
        var repSteps = weeks - 1 - nMin;
        var minsNow = 5, repsDone = 0, minsArr = [], repIdx = [], emomWhat = [];
        for (var q = 0; q < weeks; q++) {
          if (q === 0) { emomWhat.push("Štart"); }
          else if (minStep[q]) { minsNow++; emomWhat.push("Dlhší blok o 1 min, opakovania držíš"); }
          else { repsDone++; emomWhat.push("Viac opakovaní, blok rovnaký"); }
          minsArr.push(minsNow);
          repIdx.push(repsDone);
        }
        var times = simTimes(weeks);
        var exPlan = planExercises(weeks);
        var sim = [], emom = [], speed = [], sprint = [], tempo = [];
        var SW = [180, 165, 150, 135, 120];
        var TW = [15, 20, 20, 25, 25, 30, 30, 30];
        var TWIN = [180, 180, 165, 165, 150, 150, 135, 120];
        for (var i = 0; i < weeks; i++) {
          var week = i + 1;
          var list = exPlan[i];
          sim.push([week, list.length, list.map(function (id) { return names[id]; }).join(" → "), clock(times[i])]);
          var mins = minsArr[i];
          var ordered = EM_ORDER.filter(function (id) { return list.indexOf(id) >= 0; });
          emom.push([week, ordered.map(function (id) {
            return names[id] + " " + ((id === "dp" && !gold) ? "(podľa výkonu)" : lerp(em0[id], em1[id], repIdx[i], repSteps + 1));
          }).join(" · "), mins + " min", ordered.length * mins + " min", emomWhat[i] + ((i > 0 && exPlan[i].length > exPlan[i - 1].length) ? "; pribudol cvik" : "")]);
          speed.push([week, lerp(6, 10, i, weeks), lerp(5, 8, i, weeks), lerp(4, 5, i, weeks)]);
          var sw = SW[lerp(0, 4, i, weeks)];
          sprint.push([week, clock(sw), "10 s na maximum", clock(sw - 10), Math.floor(900 / sw)]);
          var ti = lerp(0, 7, i, weeks);
          tempo.push([week, TW[ti] + " s na 70–80 %", clock(TWIN[ti]), clock(TWIN[ti] - TW[ti]), Math.floor(1800 / TWIN[ti])]);
        }
        document.getElementById("plan-emom").innerHTML =
          table(["Týždeň", "Cviky a opakovania za minútu (v poradí EMOM)", "Dĺžka bloku na cvik", "Spolu", "Čo sa zmenilo"], emom) +
          "<p class=\\"plan-note\\">EMOM používa v každom týždni tie isté cviky ako simulácia. Poslednú minútu každého bloku choď na maximum. V jednom týždni rastie len jedna vec: buď dĺžka bloku, alebo počet opakovaní. Keď sa blok predĺži, opakovania ostávajú rovnaké a zvyšujú sa až v ďalšom týždni. Ak niečo nezvládaš zvýšiť, drž čísla predošlého týždňa.</p>" +
          table(["Cvik", "Záťaž", "Posledná minúta bloku"], [
            ["Zhyby", gold ? "vlastná váha" : other, "maximum"],
            [names.dp, gold ? angKg + " kg" : other, "maximum"],
            ["Dipy", gold ? "vlastná váha" : other, "pridaj 5–10 a viac"],
            ["Zdvihy nôh k hrazde", gold ? "kotúč 10 kg" : other, "pridaj 5–10"],
            ["Drep s príťahom", gold ? "kettlebell " + kbKg + " kg" : other, "30 sekúnd na maximum"],
            ["Výpady", gold ? "činka " + barKg + " kg" : other, "pridaj 4–6"]
          ]);
        document.getElementById("plan-sim").innerHTML = table(["Týždeň", "Počet cvikov", "Cviky", "Čas práce a oddychu"], sim) +
          "<p class=\\"plan-note\\">Ak nezvládaš ďalší krok času alebo cviku, opakuj predošlý týždeň a udržiavaj ho.</p>" +
          (gold ? "" : "<p class=\\"plan-note\\">Pri úrovni Silver a Bronze sa cviky a váhy líšia od Gold. Presné podmienky sú v oficiálnych pravidlách IFBB (príloha B).</p>");
        document.getElementById("plan-speed").innerHTML = table(
          ["Týždeň", "Pokus 1 (opakovaní na stanovište)", "Pokus 2 (opakovaní na stanovište)", "Pokus 3 (opakovaní na stanovište)"], speed) +
          "<p class=\\"plan-note\\">Ak nezvládaš vyšší počet opakovaní, drž číslo predošlého týždňa a udržiavaj.</p>";
        document.getElementById("plan-sprint").innerHTML =
          table(["Týždeň", "Okno", "Šprint", "Oddych", "Šprintov za 15 min"], sprint) +
          "<p class=\\"plan-note\\">Ak nezvládaš kratšie okno, ostaň pri tom, ktoré zvládaš, a udržiavaj ho.</p>";
        document.getElementById("plan-tempo").innerHTML =
          table(["Týždeň", "Práca", "Každé", "Oddych", "Úsekov za 30 min"], tempo) +
          "<p class=\\"plan-note\\">Ak nezvládaš dlhšiu prácu alebo kratšie okno, drž predošlý týždeň a udržiavaj.</p>";
      }
      buttons.forEach(function (button) {
        button.addEventListener("click", function () {
          months = Number(button.getAttribute("data-months"));
          buttons.forEach(function (b) { b.setAttribute("aria-pressed", b === button ? "true" : "false"); });
          extraWrap.hidden = months < 4;
          render();
        });
      });
      document.querySelectorAll("#personalizovany-plan input, #personalizovany-plan select, .plan-form input, .plan-form select").forEach(function (el) {
        el.addEventListener("input", render);
        el.addEventListener("change", render);
      });
      render();
      document.querySelectorAll("table.plan-table").forEach(function (tbl) {
        var heads = Array.prototype.map.call(tbl.querySelectorAll("thead th"), function (th) {
          return th.textContent.trim();
        });
        tbl.querySelectorAll("tbody tr").forEach(function (tr) {
          Array.prototype.forEach.call(tr.children, function (td, index) {
            if (!td.getAttribute("data-label") && heads[index]) td.setAttribute("data-label", heads[index]);
          });
        });
      });
    })();
  </script>


 <script>
 (function () {
 function closeSources() {
 document.querySelectorAll(".source-pop").forEach(function (pop) { pop.setAttribute("hidden", ""); });
 document.querySelectorAll(".source-label").forEach(function (button) { button.setAttribute("aria-expanded", "false"); });
 }
 function place(pop, button) {
 var box = button.getBoundingClientRect();
 var width = Math.min(300, window.innerWidth - 16);
 var left = box.right - width;
 if (left < 8) left = 8;
 if (left + width > window.innerWidth - 8) left = window.innerWidth - 8 - width;
 var top = box.bottom + 6;
 pop.style.position = "fixed";
 pop.style.left = left + "px";
 pop.style.right = "auto";
 pop.style.width = width + "px";
 pop.style.top = top + "px";
 var height = pop.getBoundingClientRect().height;
 if (top + height > window.innerHeight - 8) pop.style.top = Math.max(8, box.top - height - 6) + "px";
 }
 document.querySelectorAll(".source-label").forEach(function (button) {
 button.addEventListener("click", function (event) {
 event.stopPropagation();
 var pop = document.getElementById(button.getAttribute("aria-controls"));
 var willOpen = pop.hasAttribute("hidden");
 closeSources();
 if (willOpen) {
 pop.removeAttribute("hidden");
 button.setAttribute("aria-expanded", "true");
 place(pop, button);
 }
 });
 });
 document.addEventListener("click", function (event) {
 if (event.target.closest && event.target.closest(".source-pop")) return;
 closeSources();
 });
 document.addEventListener("keydown", function (event) {
 if (event.key === "Escape") closeSources();
 });
 })();
 </script>
 <script>
 (function () {
 function headingNumberDepth(text) {
 var m = (text || "").replace(/\\s+/g, " ").trim().match(/^(\\d+(?:\\.\\d+)*)/);
 if (!m) return 2;
 return m[1].split(".").length;
 }
 function hasContent(el) {
 if (!el || el.nodeType !== 1) return false;
 if (el.tagName === "H3" && el.id) return false;
 if (el.classList.contains("fill")) return false;
 if (el.tagName === "TABLE" || el.tagName === "OL" || el.tagName === "UL") return true;
 if (el.tagName === "P") {
 var text = (el.textContent || "").replace(/\\s+/g, " ").trim();
 if (!text || text === "CONTENT_NEEDED" || text.indexOf("CONTENT_NEEDED") === 0) return false;
 if (text.indexOf("Ešte sa doplní") === 0) return false;
 return true;
 }
 var kids = el.children;
 for (var i = 0; i < kids.length; i++) {
 if (hasContent(kids[i])) return true;
 }
 return false;
 }
 function blockAfterHeading(heading) {
 var row = heading.parentElement;
 if (row && row.classList && row.classList.contains("section-title-row")) return row.nextElementSibling;
 return heading.nextElementSibling;
 }
 function h3InElement(el) {
 if (!el || el.nodeType !== 1) return null;
 if (el.tagName === "H3" && el.id) return el;
 if (el.classList && el.classList.contains("section-title-row")) {
 return el.querySelector("h3[id]");
 }
 return null;
 }
 function subsectionHasContent(heading) {
 var depth = headingNumberDepth(heading.textContent);
 var node = blockAfterHeading(heading);
 while (node) {
 if (node.tagName === "H2") break;
 var innerH3 = h3InElement(node);
 if (innerH3 && headingNumberDepth(innerH3.textContent) <= depth) break;
 if (!innerH3 && node.tagName === "H3" && node.id) {
 if (headingNumberDepth(node.textContent) <= depth) break;
 }
 if (hasContent(node)) return true;
 node = node.nextElementSibling;
 }
 return false;
 }
 function sectionH3Headings(section) {
 var out = [];
 Array.prototype.forEach.call(section.children, function (el) {
 if (el.tagName === "H3" && el.id) out.push(el);
 else if (el.classList && el.classList.contains("section-title-row")) {
 var h3 = el.querySelector("h3[id]");
 if (h3) out.push(h3);
 }
 });
 return out;
 }
 var nav = document.querySelector("nav.toc");
 if (!nav) return;
 var depthToggle = document.getElementById("toc-show-depth-3");
 var depthStorageKey = "plan-profesional-toc-depth-3";

 function showThirdLevelInToc() {
 return !depthToggle || depthToggle.checked;
 }

 function buildToc() {
 var oldList = nav.querySelector(":scope > ol");
 if (oldList) oldList.remove();
 nav.classList.add("toc-draft");

 var list = document.createElement("ol");
 var emptyCount = 0;
 var includeDepth3 = showThirdLevelInToc();

 document.querySelectorAll("main section[id]").forEach(function (section) {
 var h2 = section.querySelector("h2");
 if (!h2) return;
 var item = document.createElement("li");
 var link = document.createElement("a");
 link.href = "#" + section.id;
 link.textContent = h2.textContent.replace(/\\s+/g, " ").trim();
 var subs = document.createElement("ol");
 var anyFull = false;
 var h3s = sectionH3Headings(section);
 var groupNest = null;
 for (var i = 0; i < h3s.length; i++) {
 var h3 = h3s[i];
 var depth = headingNumberDepth(h3.textContent);
 if (depth >= 3 && !includeDepth3) continue;
 var nextDepth = 0;
 for (var j = i + 1; j < h3s.length; j++) {
 var nd = headingNumberDepth(h3s[j].textContent);
 if (nd >= 3 && !includeDepth3) continue;
 nextDepth = nd;
 break;
 }
 var full = subsectionHasContent(h3);
 if (full) anyFull = true;
 else emptyCount += 1;
 var sub = document.createElement("li");
 var subLink = document.createElement("a");
 subLink.href = "#" + h3.id;
 subLink.textContent = h3.textContent.replace(/\\s+/g, " ").trim();
 subLink.className = full ? "toc-full" : "toc-empty";
 sub.appendChild(subLink);
 if (depth >= 3) {
 if (groupNest) groupNest.appendChild(sub);
 else subs.appendChild(sub);
 } else {
 groupNest = null;
 subs.appendChild(sub);
 if (includeDepth3 && nextDepth >= 3) {
 groupNest = document.createElement("ol");
 sub.appendChild(groupNest);
 }
 }
 }
 link.className = anyFull ? "toc-full" : "toc-empty";
 if (!anyFull) emptyCount += 1;
 item.appendChild(link);
 if (subs.childElementCount) item.appendChild(subs);
 list.appendChild(item);
 });
 nav.appendChild(list);
 if (emptyCount === 0) nav.classList.remove("toc-draft");
 }

 try {
 var savedDepth = localStorage.getItem(depthStorageKey);
 if (depthToggle && savedDepth !== null) depthToggle.checked = savedDepth === "1";
 } catch (e) { /* ignore */ }

 buildToc();

 if (depthToggle) {
 depthToggle.addEventListener("change", function () {
 try {
 localStorage.setItem(depthStorageKey, depthToggle.checked ? "1" : "0");
 } catch (e) { /* ignore */ }
 buildToc();
 });
 }
 })();
 </script>
 <script>
 (function () {
 var track = document.getElementById("plan-scroll");
 var thumb = track.querySelector("i");
 var drag = null;
 function metrics() {
 var el = document.scrollingElement;
 var max = Math.max(0, el.scrollHeight - el.clientHeight);
 var trackH = track.clientHeight || window.innerHeight;
 var thumbH = max === 0 ? trackH : Math.max(36, trackH * el.clientHeight / el.scrollHeight);
 return { el: el, max: max, thumbH: thumbH, travel: Math.max(1, trackH - thumbH) };
 }
 function paint() {
 var m = metrics();
 track.hidden = m.max === 0;
 if (m.max === 0) return;
 thumb.style.height = m.thumbH + "px";
 thumb.style.transform = "translateY(" + (m.el.scrollTop / m.max) * m.travel + "px)";
 }
 track.addEventListener("pointerdown", function (e) {
 var m = metrics();
 var box = thumb.getBoundingClientRect();
 var onThumb = e.clientY >= box.top && e.clientY <= box.bottom;
 if (!onThumb) {
 var ratio = (e.clientY - track.getBoundingClientRect().top - m.thumbH / 2) / m.travel;
 m.el.scrollTo({ top: Math.min(m.max, Math.max(0, ratio * m.max)), behavior: "instant" });
 }
 drag = { y: e.clientY, top: m.el.scrollTop };
 track.setPointerCapture(e.pointerId);
 e.preventDefault();
 });
 track.addEventListener("pointermove", function (e) {
 if (!drag) return;
 var m = metrics();
 m.el.scrollTo({ top: drag.top + (e.clientY - drag.y) * (m.max / m.travel), behavior: "instant" });
 });
 function endDrag() { drag = null; }
 track.addEventListener("pointerup", endDrag);
 track.addEventListener("pointercancel", endDrag);
 addEventListener("scroll", paint, { passive: true });
 addEventListener("resize", paint);
 paint();
 })();
 </script>
 <script>
 (function () {
 function applyHide(hidden) {
 document.documentElement.classList.toggle("plan-hide-ai-change", hidden);
 }
 function authorMode() {
 var host = location.hostname;
 if (host === "localhost" || host === "127.0.0.1") return true;
 return /(?:^|[?&])author(?:=1)?(?:&|$)/.test(location.search);
 }
 if (!authorMode()) {
 applyHide(true);
 document.documentElement.classList.add("plan-hide-author-chrome");
 return;
 }
 if (!document.querySelector(".ai-change")) return;
 var bar = document.getElementById("plan-sticky-bar");
 var hideToggle = document.getElementById("plan-hide-ai-change");
 var storageKey = "plan-profesional-hide-ai-change";
 if (!bar || !hideToggle) return;
 bar.hidden = false;
 document.documentElement.classList.add("has-plan-sticky-bar");
 try {
 var saved = localStorage.getItem(storageKey);
 if (saved === "0") hideToggle.checked = false;
 } catch (e) { /* ignore */ }
 applyHide(hideToggle.checked);
 hideToggle.addEventListener("change", function () {
 applyHide(hideToggle.checked);
 try {
 localStorage.setItem(storageKey, hideToggle.checked ? "1" : "0");
 } catch (e) { /* ignore */ }
 });
 })();
 </script>
</body>

</html>'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';
-- +goose StatementEnd

-- +goose Down
-- The previous text is in 0042_professional_plan_html_2.sql.
SELECT 1;
