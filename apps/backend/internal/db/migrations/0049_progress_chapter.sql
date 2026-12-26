-- +goose Up
-- Chapter 9 describes the Progress tab as it is now: strength by the estimated
-- maximum, recovery 60 seconds after the effort, and the weekly advice.
-- +goose StatementBegin
UPDATE products SET plan_html = '<!DOCTYPE html>
<html class="dark" lang="sk">

<head>
  <link rel="icon" href="/favicon.ico?v=9">
  <link rel="apple-touch-icon" href="/apple-touch-icon.png?v=9">
  <meta charset="utf-8">
  <title>Program PROFESIONÁL</title>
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
  </style>
  <link rel="stylesheet" href="/styles.css?v=14">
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
        <a class="plan-sticky-bar__title" href="#plan-top">Program PROFESIONÁL</a>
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
        <h1 class="font-headline-lg text-headline-lg-mobile md:text-headline-lg uppercase text-on-surface">Program PROFESIONÁL</h1>
        <p class="font-body-lg text-body-lg text-on-surface-variant">Program ťa naučí, ako sa otestovať, ako trénovať a prečo. Tvoj vlastný plán s váhami a dátumami ti z výsledkov testov zostaví aplikácia. Plán beží v sedemdňových týždňoch. Po každom tréningu zapíšeš výkon a na karte Progres uvidíš grafy. Dokument grafy nekreslí.</p>
        <nav class="toc toc-draft" aria-label="Obsah programu">
          <p class="toc-controls">
            <label class="toc-depth-toggle" for="toc-show-depth-3">
              <input type="checkbox" id="toc-show-depth-3" checked>
              <span>Zobrazovať nadpisy tretej úrovne v obsahu <span class="text-on-surface-variant">(napr.&nbsp;5.2.1, 7.1.1, 3.8.1)</span></span>
            </label>
          </p>
          <p class="toc-legend">Zelená časť už má text. Červená je prázdna. Keď bude program kompletný, farby sa skryjú.
          </p>
        </nav>
      </header>

      
            <p class="font-label-caps text-label-caps text-primary tracking-widest uppercase">Časť I – Rýchly štart: úvod, diagnostika a plán</p>

      <section id="uvod-filozofia" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
        <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">1. Úvod a filozofia tréningového programu</h2>
        <p><strong>Začni tu.</strong> Otestovanie tvojej aktuálnej formy a vysvetlenie, ako sa skladá tréningový plán, sú v tomto dokumente zámerne úplne na začiatku. Majú tri dôvody: jednoduchosť (môžeš začať trénovať čo najskôr, bez dlhého čítania), vecnosť (najprv čísla z tvojho vlastného testu, až potom teória) a zvedavosť (hneď uvidíš, kde si a aký plán ti vyjde).</p>
        <p>Postup je krátky: <a href="#vstupna-diagnostika">kapitola 2</a> ti ukáže, ako sa otestovať. Výsledky testov zadáš v aplikácii na obrazovke Plán na mieru a tá z nich zostaví tvoj plán na 1 až 4 a viac mesiacov. <a href="#personalizovany-plan">Kapitola 3</a> vysvetľuje, ako sa taký plán skladá a prečo. Pred testovaním si prečítaj aspoň <a href="#uvod-filozofia-07">kapitolu 1.5</a>, lebo lekárska prehliadka je podmienka. Ak chceš, prečítaj si aj 1.1 až 1.4. Disciplíny, cviky a metodiku nájdeš až za kapitolami 2 a 3 a čítaš ich podľa potreby.</p>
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
<p>Dokument a aplikácia sú jeden systém. Dokument vysvetľuje metodiku a pravidlá. Aplikácia z nich a z tvojich testov zostaví plán na mieru, spúšťa tréningy a sleduje progres.</p>
<p>Poradie dokumentu je zámerne praktické: najprv diagnostika (2) a stavba plánu (3). Potom nasleduje vysvetlenie, prečo plán vyzerá tak, ako vyzerá: disciplíny (4), cviky a technika (5), základy tréningu (6), štyri piliere (7) a rozcvička s prevenciou (8). Za nimi je regenerácia a progres (9) a prílohy A až F.</p>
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
 <p>Odhadované 1RM a telesnú hmotnosť zadávaš v aplikácii na obrazovke Plán na mieru, nie pracovnú záťaž. Aplikácia dopočíta 80 %.</p>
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
 <p>Hodnoty sa zadávajú v aplikácii na obrazovke Plán na mieru a sú východiskom na sledovanie progresu.</p>

 <span id="psychicka-priprava-01"></span>
 </section>

 <section id="personalizovany-plan" class="scroll-mt-24 flex flex-col gap-space-md">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">3. Ako sa skladá tréningový plán</h2>
<p>Táto kapitola vysvetľuje, ako sa plán skladá a prečo. Tvoj vlastný plán s konkrétnymi váhami, opakovaniami a dátumami si vytvoríš v aplikácii na obrazovke <strong>Plán na mieru</strong>: zadáš výsledky testov z <a href="#vstupna-diagnostika">kapitoly 2</a>, vyberieš disciplínu a dĺžku prípravy a nastavíš si tréningové dni.</p>
<span id="periodizacia"></span>

<span id="psychicka-priprava"></span>


<h3 id="periodizacia-01" class="font-headline-sm text-headline-sm uppercase">3.1 Charakteristika individuálneho plánu a zodpovednosť športovca</h3>

<p>Personalizovaný tréningový plán je produkt programu PROFESIONÁL. Vzniká zo vstupných údajov a testu, skladá štyri piliere z a v aplikácii sa z neho stane rozvrh, ktorý vieš posunúť len tak, aby ostala nadväznosť. Súťažná príprava je pokračovanie toho istého plánu, nie druhý systém.</p>

 <p>Plán má tri základné fázy:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Silová fáza</strong> (len pri príprave na 4 a viac mesiacov). Tri rôzne silové tréningy s doplnkovými cvikmi, tri dni ľahkého kardia alebo aktívneho pohybu a jeden deň voľna.</li>
 <li><strong>Komplexná fáza</strong> (posledné 3 mesiace, alebo celá príprava pri kratšej dĺžke). Sedemdňový týždeň so silou, EMOM a simuláciou, simulácia rastie z 1:00 / 1:00 na 2:00 / 2:00.</li>
 <li><strong>Posledný mesiac.</strong> Sedemdňový týždeň s dvomi simuláciami (3.4).</li>
 </ul>
 <p>Odľahčovací týždeň je týždeň so zníženou záťažou, ktorý pomáha zvládnuť únavu. Podrobnosti sú v 3.6.2.</p>
 
<h3 id="psychicka-priprava-02" class="font-headline-sm text-headline-sm uppercase">3.1.1 Disciplína a návyky pri dodržaní plánu</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Vopred si vyber pevný čas tréningu a zapíš ho do kalendára.</li>
 <li>Ak sa nedá plný tréning, urob skrátenú verziu: radšej kratší tréning ako žiadny.</li>
 <li>Zapisuj každý tréning hneď po ňom.</li>
 <li>Pripravuj si veci večer vopred.</li>
 <li>Neprecenuj motiváciu, spoliehaj sa na rutinu.</li>
 <li>Neskipuj voľný deň a regeneráciu, sú súčasťou plánu.</li>
 </ul>
 
<h3 id="periodizacia-06" class="font-headline-sm text-headline-sm uppercase">3.2 Tvorba individuálneho tréningového plánu</h3>
 <p class="max-w-4xl">Vo všetkých fázach sa opakuje sedem dní, takže rozvrh sedí na kalendárny týždeň. Silová fáza, komplexná fáza a posledný mesiac majú každá vlastný týždeň.</p>
 
<h3 id="periodizacia-05" class="font-headline-sm text-headline-sm uppercase">3.3 Tréningový rozvrh a frekvencia</h3>
 <p>Týždne všetkých fáz sú v tabuľkách nižšie. Simulácia Gold je v komplexnej fáze raz týždenne, v deň 5. V poslednom mesiaci je v deň 4 a druhýkrát v deň 5 ľahším tempom. Silová fáza simuláciu nemá. Samostatný test navyše netreba. Vstupný test je na začiatku dokumentu a záverečný na konci.</p>
 
 
<h3 id="periodizacia-07" class="font-headline-sm text-headline-sm uppercase">3.4 Štruktúra tréningového týždňa</h3>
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
 <p>Polovičný EMOM znamená polovicu minút na každý cvik, počet opakovaní za minútu ostáva. Namiesto 10 minút ideš 5. Nepárny počet zaokrúhli nahor, napríklad zo 7 na 4. SpeedFIT a šprinty v deň 6 nie sú. V deň 7 použi prácu a okno stredne ťažkých intervalov daného týždňa, len dlhšie.</p>
 <p>Ak plán končí súťažou, posledné štyri dni pred ňou idú podľa 3.8.3.</p>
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
 <p>Hlavné cviky: 3–5 sérií po 3–5 opakovaní, oddych 3 minúty, váha pre daný týždeň z plánu na mieru. Doplnkové cviky z prílohy C: 3 série po 6–10 opakovaní, rezerva 2–3 opakovania. Ak je cvik s vlastnou váhou v tomto rozsahu príliš ľahký, pridaj záťaž. Ak sa medzi silovými tréningami nestíhaš zotaviť, zníž hlavné cviky na 3 série a váhu drž.</p>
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
 
<h3 id="periodizacia-10" class="font-headline-sm text-headline-sm uppercase">3.5 Zaradenie tréningových modulov</h3>
 <p>Deň 1 spája silu, SpeedFIT a šprint. EMOM a tempo idú spolu v komplexnej fáze v deň 3 a v poslednom mesiaci v deň 2. Kratšia sila s polovičným EMOM je v komplexnej fáze aj v poslednom mesiaci v deň 6. Všetky väzby sú v tabuľkách týždňa.</p>
 <p>Ako jednotlivé tréningy rastú:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Silový tréning:</strong> tri cviky, 3–5 sérií po 3–5 opakovaní. Váha rastie raz za týždeň. V silovej fáze je sila trikrát do týždňa a jedna váha platí pre všetky silové tréningy daného týždňa.</li>
 <li><strong>EMOM:</strong> na začiatku každej minúty urobíš pevný počet opakovaní a zvyšok minúty oddychuješ. Cviky pribúdajú rovnako ako v simulácii. V jednom týždni rastie buď dĺžka bloku, alebo počet opakovaní, nikdy oboje naraz.</li>
 <li><strong>Simulácia Gold:</strong> rastú dve veci naraz: počet cvikov (3 až 6) a čas práce aj oddychu (1:00 až 2:00).</li>
 <li><strong>SpeedFIT:</strong> ide v dni 1 hneď po sile. Tri pokusy s oddychom 3–5 minút.</li>
 <li><strong>Cardio:</strong> šprintové intervaly (15 minút) idú po sile a stredne ťažké intervaly (30 minút) po EMOM. Ľahké kardio v druhej zóne trvá 30–60 minút.</li>
 </ul>
 <p>Čísla pre každý týždeň sú v tvojom pláne na mieru.</p>
 
<h3 id="periodizacia-03" class="font-headline-sm text-headline-sm uppercase">3.6 Progresia a periodizácia tréningového plánu</h3>


 <p class="max-w-4xl">Váha v sile a krok simulácie sa menia raz za týždeň. Keď je v týždni tá istá jednotka viackrát, všetky opakovania držia čísla toho týždňa.</p>
 
<h3 id="periodizacia-02" class="font-headline-sm text-headline-sm uppercase">3.6.1 Tréningové fázy</h3>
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

<h3 id="periodizacia-04" class="font-headline-sm text-headline-sm uppercase">3.6.2 Regulačné a odľahčovacie obdobia</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Silová fáza (4+ mesiacov):</strong> každý štvrtý týždeň odľahčenie, približne polovičný objem (menej sérií), rovnaká váha alebo nižšia.</li>
 <li><strong>Komplexná fáza:</strong> odľahčovací týždeň sa nepridáva, lebo simulácia rastie týždeň po týždni. Ak sa únava hromadí, podrž čísla toho týždňa.</li>
 <li><strong>Pred súťažou:</strong> posledné dni znižuj objem, intenzitu drž. Presné rozloženie je v 3.8.3.</li>
 </ul>

<h3 id="periodizacia-12" class="font-headline-sm text-headline-sm uppercase">3.6.3 Orientačný progres: kedy záťaž len udržiavaš</h3>
 <p>Týždenné čísla z plánu na mieru sú orientačné. Progresovať sa nedá do nekonečna. Telo sa prispôsobuje a prírastky sa postupne spomaľujú. Je preto možné, že od určitého týždňa už záťaž (silovú alebo kondičnú) nepôjde posúvať. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-progres-01">zdroj</button><span class="source-pop" id="source-progres-01" hidden><a href="https://sfu.ca/~ryand/kin343/ACSMresistance.pdf" target="_blank" rel="noopener noreferrer">Ratamess et al. (2009). Progression Models in Resistance Training for Healthy Adults. Medicine &amp; Science in Sports &amp; Exercise (ACSM Position Stand).</a><a href="https://pubmed.ncbi.nlm.nih.gov/33629972" target="_blank" rel="noopener noreferrer">Spiering et al. (2021). Maintaining physical performance: the minimal dose of exercise needed to preserve endurance and strength over time. Journal of Strength and Conditioning Research, 35(5), 1449–1458.</a></span></span></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Nezvládneš čísla týždňa:</strong> opakuj čísla predchádzajúceho týždňa. Ak ani tie nejdú technicky čisto, vráť sa na úroveň posledného týždňa, ktorý si zvládol dobre.</li>
 <li><strong>Od určitého týždňa už len udržiavaš:</strong> je to v poriadku. Záťaž nechaj na úrovni, ktorú zvládaš, a ďalej ju nezvyšuj.</li>
 <li><strong>Pri únave alebo stagnácii</strong> záťaž zníž na predošlú úroveň tréningu a tú udržiavaj. Čísla potom opäť zvyšuj len ak sa cítiš dobre.</li>
 <li><strong>Pri udržiavaní drž intenzitu</strong> (váha, tempo, čas v okne), aj keď znížiš počet sérií alebo opakovaní. Intenzita je pri udržiavaní dôležitejšia ako objem.</li>
 </ul>
 <p>Platí to hlavne pri dlhšej príprave (3 mesiace a viac) a pri silovej fáze, kde už blízko k 90 % tvojho 1RM nemá zmysel pridávať ďalej. Súťažné čísla (simulácia 2:00 / 2:00 so šiestimi cvikmi) sú cieľ, nie povinnosť, ktorú musíš splniť každý týždeň. Ak nie si na čísla pripravený, dôležitejšie je prísť na súťaž čerstvý a technicky čistý.</p>
 
<h3 id="periodizacia-08" class="font-headline-sm text-headline-sm uppercase">3.7 Používanie plánu v mobilnej aplikácii</h3>

<p><strong>Personalizovaný tréningový plán</strong></p>
<p>Program PROFESIONÁL sa prispôsobuje tvojej aktuálnej fyzickej pripravenosti, možnostiam a cieľom. Po vyplnení
 vstupných parametrov na obrazovke Plán na mieru sa vytvorí individuálny plán s obsahom jednotlivých tréningov.</p>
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
 

<h3 id="sutazny-rezim" class="font-headline-sm text-headline-sm uppercase">3.8 Súťažná príprava a súťažný režim</h3>

<p>Bežné obdobie končí prechodom na súťažnú prípravu. Časy simulácie, týždeň posledného mesiaca a zápis v aplikácii sú tu. Regenerácia medzi dňami ostáva samostatná. Oddychová fáza medzi stanovišťami je súčasť súťažného formátu.</p>
<h3 id="periodizacia-11" class="font-headline-sm text-headline-sm uppercase">3.8.1 Simulácia Fitness Challenge</h3>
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
 <p>Pri 3 až 5 cvikoch je vždy len jedna noha. Výpady a drep s príťahom sa striedajú a aplikácia cviky rozloží tak, aby sa postupne vystriedali všetky. Pri príprave na 3 mesiace začínaš napríklad: zhyby, drep s príťahom, dipy; zhyby, výpady, zdvihy nôh; zhyby, dipy, angličáky; zhyby, výpady, dipy, angličáky.</p>

<h3 id="sutazny-rezim-02" class="font-headline-sm text-headline-sm uppercase">3.8.2 Špecifická príprava na súťaž</h3>
 <article id="simulacia" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="flex flex-wrap items-center gap-space-sm">
 <span class="app-chip"><span class="material-symbols-outlined"
 aria-hidden="true">play_arrow</span>Gold</span>
 </div>
 <p>Počas simulácie ťa appka drží v jednom tréningu: časovač, aktuálny cvik, pauza a hneď zápis opakovaní. Zápis nie je samostatná obrazovka po tréningu.</p>
 <p>Zostava rastie od troch do šiestich cvikov a súčasne rastie čas z 1:00 / 1:00 na 2:00 / 2:00. Posledné 2 týždne je v simulácii všetkých šesť cvikov v súťažnom poradí. Plný čas 2:00 / 2:00 držíš 1 až 4 týždne, optimálne 2. Test nepredpisuje opakovania. Zapíšeš, koľko si v danom čase stihol.</p>
 <p>Pravidlá výberu cvikov v tréningu sú v 3.8.1.</p>
 </article>

<h3 id="sutazny-rezim-01" class="font-headline-sm text-headline-sm uppercase">3.8.2.1 Charakter súťažného obdobia</h3>
 <p>Posledný týždeň pred štartom je o pripravenosti, nie o ďalšom budovaní. Trénuješ kratšie, ale dobre. Dôležité je spánok, jedlo, kontrola pomôcok a plán dňa súťaže. Žiadne nové cviky a žiadne experimenty.</p>
 
<h3 id="sutazny-rezim-04" class="font-headline-sm text-headline-sm uppercase">3.8.2.2 Nácvik súťažných štandardov</h3>
 <p>Pred súťažou si nacvič techniku presne podľa súťažných štandardov: rovnaký rozsah, rovnaké zastavenia, rovnaké pomôcky. Opakovanie, ktoré by rozhodca neuznal, sa nepočíta ani v tréningu.</p>

<h3 id="sutazny-rezim-03" class="font-headline-sm text-headline-sm uppercase">3.8.3 Úprava tréningu pred súťažou</h3>
 <p>Posledný mesiac ide sedemdňový týždeň podľa 3.4. Posledné štyri dni pred súťažou majú pevné poradie:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>4 dni pred súťažou: ľahké kardio 30–60 minút v druhej srdcovej zóne.</li>
 <li>3 dni pred súťažou: sila a šprinty. V sile ostáva váha a počet sérií klesne na polovicu, napríklad 3 namiesto 5. SpeedFIT vynechaj.</li>
 <li>2 dni pred súťažou: posledný celý test, šesť cvikov v režime 2:00 / 2:00, približne 22 minút. Choď na 90 %, nie na maximum.</li>
 <li>Deň pred súťažou: ľahká mobilita a 30 minút ľahkého kardia v druhej srdcovej zóne. Pomôcky a plán dňa maj pripravené.</li>
 </ul>
 <p>EMOM v týchto dňoch už nie je. Únava po ťažkej sile a po šprintoch môže doznievať až 72 hodín, preto sú naposledy tri dni pred súťažou. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-sutaz-unava">zdroj</button><a class="source-pop" id="source-sutaz-unava" href="https://pubmed.ncbi.nlm.nih.gov/30067591/" target="_blank" rel="noopener noreferrer" hidden>Thomas et al. (2018). Neuromuscular Fatigue and Recovery after Heavy Resistance, Jump, and Sprint Training. Medicine &amp; Science in Sports &amp; Exercise, 50(12), 2526–2535.</a></span></p>
 <p>Pred súťažou sa znižuje objem a intenzita ostáva. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-sutaz-objem">zdroj</button><a class="source-pop" id="source-sutaz-objem" href="https://pubmed.ncbi.nlm.nih.gov/17762369/" target="_blank" rel="noopener noreferrer" hidden>Bosquet et al. (2007). Effects of tapering on performance: a meta-analysis. Medicine &amp; Science in Sports &amp; Exercise, 39(8), 1358–1365.</a></span> Presné poradie dní vychádza z vlastnej súťažnej praxe.</p>

<h3 id="sutazny-rezim-05" class="font-headline-sm text-headline-sm uppercase">3.8.4 Súťažné tempo a rozloženie výkonu</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Najčastejšia chyba je príliš rýchly začiatok. Začni tempom, ktoré vieš držať, a nakoniec pridaj.</li>
 <li>Využi cvičenie bez prerušenia, ale aj prestávky, keď treba. V Gold si môžeš v rámci 2 minút oddýchnuť, ale čas beží.</li>
 <li><strong>Walking Lunges:</strong> činka ostáva na pleciach celé 2 minúty, preto sa nezastavuj na dlhú pauzu.</li>
 <li><strong>Pull-Ups a Dips:</strong> radšej kratšie série s krátkou pauzou ako zlyhanie.</li>
 <li><strong>Devil Press</strong> je posledný, keď si najviac unavený. Drž techniku, nespoliehaj sa na švih.</li>
 <li>V 2-minútovej oddychovej fáze sa prejdi, dýchaj, napi sa a pripravuj sa na ďalší cvik.</li>
 <li><strong>SpeedFIT:</strong> 3 stanovištia po 10 opakovaní. Rozhodni sa vopred, ako rozložíš pull-upy (jedna alebo dve série).</li>
 </ul>
 
<h3 id="psychicka-priprava-03" class="font-headline-sm text-headline-sm uppercase">3.8.5 Mentálna príprava, koncentrácia a zvládanie tlaku</h3>
 <p>Súťaž preveruje hlavu rovnako ako telo. Mentálna príprava sa trénuje rovnako ako sila: pravidelne a v malých dávkach. Základné nástroje: cieľ pre dnešný tréning, krátka rutina pred štartom, sebahovor, predstava (vizualizácia) výkonu, dýchanie a zameranie pozornosti na to, čo vieš ovplyvniť.</p>
 
<h3 id="psychicka-priprava-04" class="font-headline-sm text-headline-sm uppercase">3.8.5.1 Stres a zvládanie tlaku</h3>
 <p>Nervozita pred štartom je normálna. Telo sa pripravuje na výkon. Pomáha:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>pomalý dlhý výdych (napr. nádych na 4, výdych na 6),</li>
 <li>stála rutina pred štartom,</li>
 <li>simulácia súťažných podmienok na tréningu (časovač, rozhodca, diváci),</li>
 <li>zameranie na úlohu a nie na výsledok.</li>
 </ul>
 
<h3 id="psychicka-priprava-05" class="font-headline-sm text-headline-sm uppercase">3.8.5.2 Psychická odolnosť pri vysokointenzívnom výkone</h3>
 <p>Naučiť sa zvládať nepohodlie znamená rozlíšiť ho od varovného signálu. Únava, pálenie a ťažký dych patria k výkonu. Ostrá bolesť, závrat alebo nevoľnosť nie, vtedy ukonči (1.5). Pomáha:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>deliť výkon na malé kúsky (ďalšie opakovanie, ďalších 10 sekúnd),</li>
 <li>mať jednu krátku vetu na ťažké chvíle,</li>
 <li>trénovať v ťažkých úsekoch simulácie.</li>
 </ul>
 
<h3 id="sutazny-rezim-06" class="font-headline-sm text-headline-sm uppercase">3.8.6 Príprava medzi disciplínami</h3>
 <p>Oddychová fáza medzi stanovišťami je súčasť súťažného formátu. Nie je to regenerácia medzi tréningovými dňami.</p>
 
<h3 id="sutazny-rezim-07" class="font-headline-sm text-headline-sm uppercase">3.8.7 Záverečná príprava a súťažný režim</h3>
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
 <p>Fitness Challenge má úrovne Gold, Silver a Bronze. Program je vysvetlený na disciplíne Gold, ale dá sa použiť aj pre Silver a Bronze: disciplínu zvolíš na obrazovke Plán na mieru. Cviky a váhy sa pri týchto úrovniach líšia, presné podmienky sú v oficiálnych pravidlách IFBB (príloha B).</p>

 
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
 <li><strong>Rozloženie záťaže na nohy:</strong> Drep s príťahom aj Výpady sú náročné na dolné končatiny a spotrebu kyslíka. Pri 3 až 5 cvikoch preto zaraďujeme vždy len jeden z nich. Pri 4 a 5 cvikoch je to druhý cvik v poradí a striedajú sa (pozri 3.8.1). Pri šiestich cvikoch idú oba v súťažnom poradí.</li>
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
 <p>Tri cviky, 3–5 sérií, 3–5 opakovaní, oddych 3 minúty. Štartovacia váha je 80 % odhadovaného 1RM. Zhyby a dipy sa zaokrúhlia na 1,25 kg, mŕtvy ťah na 2,5 kg. Odhadované maximá a telesnú hmotnosť zadávaš na obrazovke Plán na mieru.</p>
 
<h3 id="silova-priprava-06" class="font-headline-sm text-headline-sm uppercase">7.1.5 Výber a účel doplnkových silových cvičení</h3>
 <p>Silový tréning má tri cviky: zhyby so záťažou, dipy so záťažou a mŕtvy ťah. Namiesto mŕtveho ťahu môže ísť drep, podľa zamerania programu. V silovej fáze sú v týždni oba a doplnkové cviky pre každý tréning sú v 3.4. Oba idú po 2,5 kg. Doplnkové cviky (príloha C) používaš len v silovej fáze pri príprave na 4 a viac mesiacov.</p>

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
 <p>Druhý hlavný tréning týždňa. EMOM znamená, že na začiatku každej minúty urobíš pevný počet opakovaní a zvyšok minúty oddychuješ. Každý zo šiestich cvikov ide v samostatnom bloku, na začiatku prípravy 5 minút, v závere až 10. Poradie: zhyby, angličáky s jednoručkami, dipy, zdvihy nôh k hrazde, drep s príťahom k hrudníku, výpady. Záťaž je rovnaká ako v súťaži. Po EMOM nasleduje 30 minút intervalov, okrem polovičného EMOM v deň 6 (3.4).</p>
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
 <p>Číslo v tabuľke je počet opakovaní na každom z troch stanovíšť (angličáky, zhyby, výpady) v danom pokuse. Rovnaký počet ide na všetkých troch. Medzi pokusmi je oddych 3–5 minút. Na začiatku prípravy sú počty v pokusoch 1 / 2 / 3 rovné 6 / 5 / 4. Na konci prípravy sú 10 / 8 / 5. Počty na týždne medzi tým ukáže tvoj plán na mieru.</p>
 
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
 Čísla na každý týždeň ukáže tvoj plán na mieru.</p>
 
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

<p>Štyri piliere sú fyzické schopnosti. Tréningové moduly SILA, EMOM, SpeedFIT a Cardio sú praktické formy v aplikácii. Neplatí, že jeden modul patrí práve jednému pilieru. Dávkovanie EMOM je v 7.2.4, SpeedFIT v 7.3.6 a 7.6.3, kondičné intervaly a ľahké kardio v 7.4. Váhy pre silový modul počíta aplikácia zo zadaných maxím.</p>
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
 <p>Tri pokusy, medzi nimi oddych 3–5 minút. Na každom stanovišti (angličáky, zhyby, výpady) sú počty v pokusoch 1 / 2 / 3 na začiatku prípravy 6 / 5 / 4. Na konci prípravy sú 10 / 8 / 5. Počty na týždne medzi tým ukáže tvoj plán na mieru.</p>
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
<p>Regenerácia a sledovanie progresu sú v jednej kapitole, pretože obe patria k tomu, čo nasleduje po tréningu. Spôsob úpravy plánu je v kapitole 3. Tu sa číta, či je úprava potrebná a podľa akých výsledkov.</p>
<h3 id="regeneracia-unava-01" class="font-headline-sm text-headline-sm uppercase">9.1 Základy regenerácie</h3>
 <p>Tréning je podnet. Telo sa zlepšuje, keď má čas sa zotaviť. Regenerácia prebieha medzi sériami, medzi tréningami a medzi fázami. Najdôležitejšie sú spánok, jedlo, voda, primeraná záťaž a nízky stres. Regeneračné pomôcky (masáž, ľahké kardio) pomáhajú, ale nenahradia spánok.</p>
 
<h3 id="regeneracia-unava-02" class="font-headline-sm text-headline-sm uppercase">9.2 Spánok a odpočinok</h3>
 <p>Väčšina dospelých potrebuje aspoň 7 hodín spánku. Pomáha pravidelný čas, tmavá a chladná izba, menej obrazoviek pred spaním a kofeín skôr počas dňa. Ak spíš chronicky málo, výkon aj regenerácia klesajú, a to sa nedá nahradiť tréningom. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-watson-sleep">zdroj</button><a class="source-pop" id="source-watson-sleep" href="https://doi.org/10.5665/sleep.4716" target="_blank" rel="noopener noreferrer" hidden>Watson et al. (2015). Recommended Amount of Sleep for a Healthy Adult: A Joint Consensus Statement of the American Academy of Sleep Medicine and Sleep Research Society. SLEEP, 38(6), 843–844.</a></span></p>
 
<h3 id="regeneracia-unava-03" class="font-headline-sm text-headline-sm uppercase">9.3 Monitorovanie únavy</h3>
 <p>Sleduj:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>subjektívny pocit (spánok, nálada, bolesť svalov, energia),</li>
 <li>RPE tréningu (6.4),</li>
 <li><span class="ai-change">pokles tepu po úseku</span> (9.6),</li>
 <li>zmenu výkonu pri podobných tréningoch.</li>
 </ul>
 <p>Varovné znaky: výkon klesá dva týždne za sebou, zlý spánok, dlhodobá únava, podráždenosť, bolesť, ktorá nezmizne. Vtedy zníž záťaž a prehodnoť regeneráciu.</p>
 
<h3 id="regeneracia-unava-04" class="font-headline-sm text-headline-sm uppercase">9.4 Regeneračné metódy</h3>
 <p>Základ je spánok, jedlo a voda (9.1, 9.2, príloha D). V pláne máš ešte ľahké kardio v druhej zóne, aktívny pohyb a masáž. Ďalšie metódy, napríklad studená voda alebo kompresné oblečenie, nie sú nutnosť. Ich účinok je malý a dôkazy sú nejednoznačné.</p>

<h3 id="regeneracia-unava-05" class="font-headline-sm text-headline-sm uppercase">9.5 Riadenie tréningovej a súťažnej únavy</h3>

<span id="regeneracia-unava-06"></span>
 <p>Ľahké kardio v druhej zóne slúži regenerácii a do grafu progresu sa nedáva. V komplexnej fáze je v dni 2 a 4 spolu s rehabom, v deň 4 aj s masážou. V poslednom mesiaci je v deň 3 a masáž stačí každý druhý týždeň. V silovej fáze je v dni 2, 4 a 6.</p>

<h3 id="progres-vyhodnotenie-01" class="font-headline-sm text-headline-sm uppercase">9.6 Priebežné sledovanie tréningov v aplikácii</h3>
 <p>Výkon z každého tréningu sa zapisuje hneď po ňom. Simulácia Gold je zároveň pravidelný test: robí sa približne raz týždenne (pozri 3.3). V poslednom mesiaci sa ako test berie deň 4, nie ľahšia simulácia v deň 5. Vstupný test je na začiatku dokumentu a záverečný nižšie. Samostatný test navyše nie je potrebný.</p>
 <p>Z ukončeného tréningu sa berie výkon. Keď sa ten istý typ zopakuje, hodnoty idú do grafu na karte Progres. <span class="ai-change">Každý graf porovnáva len to, čo sa porovnať dá:</span></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg ai-change">
 <li><strong>Sila:</strong> odhad maxima (1RM) z váhy a opakovaní každej série podľa tabuľky v 2.2.1. Objem (váha krát súčet opakovaní) je v detaile cviku pod ním.</li>
 <li><strong>EMOM:</strong> súčet opakovaní každého cviku za celý blok.</li>
 <li><strong>Simulácia (Gold):</strong> opakovania za minútu práce, lebo simulácia sa počas prípravy predlžuje. Opakovania spolu a dĺžka tréningu sú v detaile.</li>
 <li><strong>SpeedFIT:</strong> čas najlepšieho pokusu dňa. Porovnávajú sa len pokusy s rovnakým počtom opakovaní.</li>
 <li><strong>Kardio intervaly:</strong> pokles tepu po úseku.</li>
 </ul>
 <p class="ai-change">Pri sile a EMOM vidíš v grafe aj plán na daný týždeň. V sile je minimum 3 opakovania v každej sérii s plánovanou váhou a výborný výsledok je 5. V EMOM je výborný výsledok plán daného týždňa a minimum je plán spred dvoch týždňov.</p>
 <p class="ai-change">Zotavenie ukazuje pokles tepu: špička úseku mínus tep 60 sekúnd po jeho konci, priemer za celý tréning. Ak je prestávka kratšia ako 60 sekúnd, pokles sa nepočíta. Výnimkou je EMOM, kde sa tep číta tesne pred začiatkom ďalšej minúty.</p>
 <p>Ľahké kardio v druhej zóne sa do grafu progresu nedáva.</p>
 
<h3 id="progres-vyhodnotenie-04" class="font-headline-sm text-headline-sm uppercase">9.7 Vyhodnotenie tréningovej záťaže a plnenia plánu</h3>


 <p><span class="ai-change">Výkon a tep</span>, z ktorých sa záťaž číta, sú v priebežnom sledovaní.</p>
 
<h3 id="progres-vyhodnotenie-02" class="font-headline-sm text-headline-sm uppercase">9.7.1 Plnenie tréningového plánu</h3>
 <p><strong>Dochádzka:</strong> ak absolvuješ aspoň 4 z 5 plánovaných tréningov, plán funguje. Ak menej, zjednoduš plán alebo zmeň rozvrh.</p>
 <p>Rozhodnutie o ďalšom týždni. <span class="ai-change">Výkon je pri sile odhad maxima, pri EMOM súčet opakovaní:</span></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><span class="ai-change">výkon rastie</span> a tep sa po úsekoch zotavuje rýchlejšie → pokračuj podľa plánu,</li>
 <li><span class="ai-change">výkon stagnuje</span> jeden týždeň → podrž čísla,</li>
 <li><span class="ai-change">výkon klesá</span> dva týždne a únava rastie → zníž záťaž o jeden krok.</li>
 </ul>
 <p class="ai-change">Túto radu ti pre jednotlivé cviky ukáže aplikácia na karte Progres. Kým plníš plán daného týždňa, malý pokles nie je dôvod záťaž znížiť: ťažšia váha s menším počtom opakovaní odhad maxima trochu zníži, aj keď ideš podľa plánu. Únavu aplikácia nepozná, tú posúď sám.</p>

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
 <td><span class="ai-change">odhad 1RM a objem v silovom tréningu</span></td>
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
 <td><span class="ai-change">pokles tepu po úseku</span>, dĺžka práce</td>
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
 <p>Tu sa z grafov, testov a únavy posúdi, či je úprava plánu potrebná. Samotné pravidlá, ako sa plán mení, sú v kapitole 3.</p>
 <p>Plán uprav, keď:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>výkon klesá dva týždne alebo viac,</li>
 <li>únava a zlý spánok pretrvávajú,</li>
 <li>test ukáže, že vstupné počty boli príliš vysoké alebo nízke,</li>
 <li>technika sa pri záťaži rozpadá.</li>
 </ul>
 <p>Kedy čísla držať alebo znížiť, je v 3.6.3. Nové výsledky testov zadáš v aplikácii na obrazovke Plán na mieru. Rozhodnutie na každý týždeň je v 9.7.1.</p>
 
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
 <p>Môžeš použiť simuláciu Gold 2:00 / 2:00 (celkové opakovania) a <span class="ai-change">pokles tepu po úseku</span> v kardio intervaloch. Voliteľne test šprintu 10 s na maximum.</p>
 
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

<p>Používajú sa v silovej fáze (4 a viac mesiacov). Rozdelenie do tréningov je v 3.4. Náhrada mŕtveho ťahu drepom ostáva v 7.1.5.</p>
<p>Základom sú cviky z úrovní Silver a Bronze, doplnené o klasické posilňovacie cviky. Ak v rozpise v 3.4 potrebuješ náhradu, vyber cvik, ktorý podporuje to isté a v danom týždni ho ešte nemáš.</p>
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
 <td>úrovne Fitness Challenge. Program je vysvetlený na Gold a dá sa použiť aj pre Silver a Bronze</td>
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
-- +goose StatementBegin
UPDATE products SET plan_html_ru = '<!DOCTYPE html>
<html class="dark" lang="ru">

<head>
  <link rel="icon" href="/favicon.ico?v=9">
  <link rel="apple-touch-icon" href="/apple-touch-icon.png?v=9">
  <meta charset="utf-8">
  <title>Программа PROFESIONÁL</title>
  <meta content="width=device-width, initial-scale=1.0" name="viewport">
  <link href="https://fonts.googleapis.com" rel="preconnect">
  <link crossorigin="" href="https://fonts.gstatic.com" rel="preconnect">
  <link href="https://fonts.googleapis.com/css2?family=Oswald:wght@500;600;700&amp;family=Plus+Jakarta+Sans:wght@400;500;600;700&amp;display=swap" rel="stylesheet">
  <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" rel="stylesheet">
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
  </style>
  <link rel="stylesheet" href="/styles.css?v=14">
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
        <a class="plan-sticky-bar__title" href="#plan-top">Программа PROFESIONÁL</a>
        <a class="font-label-caps text-label-caps uppercase tracking-widest text-on-surface-variant hover:text-on-surface" href="/plan-profesional-2.html" hreflang="sk">SK</a>
        <label class="plan-sticky-bar__toggle" for="plan-hide-ai-change">
          <input type="checkbox" id="plan-hide-ai-change" checked>
          <span>Скрыть зелёную подсветку изменений содержания</span>
        </label>
      </div>
    </div>
    <div class="w-full max-w-7xl mx-auto px-space-lg lg:px-margin py-space-xl flex flex-col gap-space-xl">

      <header class="flex flex-col gap-space-md max-w-4xl">
        <p class="font-label-caps text-label-caps text-primary tracking-widest uppercase">Professional · уровень 3</p>
        <h1 class="font-headline-lg text-headline-lg-mobile md:text-headline-lg uppercase text-on-surface">Программа PROFESIONÁL</h1>
        <p class="font-body-lg text-body-lg text-on-surface-variant">Программа научит тебя, как себя проверить, как тренироваться и почему. Твой персональный план с весами и датами по результатам тестов соберёт приложение. План идёт циклом: шесть дней, в последнем месяце четыре. После каждой тренировки запишешь результат, а на вкладке Прогресс увидишь графики. Документ графики не рисует.</p>
        <nav class="toc toc-draft" aria-label="Содержание программы">
          <p class="toc-controls">
            <label class="toc-depth-toggle" for="toc-show-depth-3">
              <input type="checkbox" id="toc-show-depth-3" checked>
              <span>Показывать заголовки третьего уровня в содержании <span class="text-on-surface-variant">(напр.&nbsp;5.2.1, 7.1.1, 3.8.1)</span></span>
            </label>
          </p>
          <p class="toc-legend">Зелёная часть уже с текстом. Красная пустая. Когда программа будет готова, цвета скроются.
          </p>
        </nav>
      </header>

      
            <p class="font-label-caps text-label-caps text-primary tracking-widest uppercase">Часть I – Быстрый старт: введение, диагностика и план</p>

      <section id="uvod-filozofia" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
        <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">1. Введение и философия тренировочной программы</h2>
        <p><strong>Начни здесь.</strong> Проверка твоей текущей формы и объяснение того, как строится тренировочный план, в этом документе специально стоят в самом начале. На то три причины: простота (можешь начать тренироваться как можно раньше, без долгого чтения), конкретика (сначала цифры из твоего собственного теста, и только потом теория) и любопытство (сразу увидишь, где ты и какой план тебе выйдет).</p>
        <p>Порядок короткий: <a href="#vstupna-diagnostika">глава 2</a> покажет, как себя проверить. Результаты тестов введёшь в приложении на экране «Персональный план», и оно соберёт из них твой план на 1–4 месяца и больше. <a href="#personalizovany-plan">Глава 3</a> объясняет, как строится такой план и почему. Перед тестированием прочитай хотя бы <a href="#uvod-filozofia-07">главу 1.5</a>, потому что медосмотр — условие. Если хочешь, прочитай ещё 1.1–1.4. Дисциплины, упражнения и методику найдёшь уже после глав 2 и 3 и читаешь их по необходимости.</p>
<h3 id="uvod-filozofia-01" class="font-headline-sm text-headline-sm uppercase">1.1 Представление тренировочной программы PROFESIONÁL</h3>
        <p>Тренировочная программа PROFESIONÁL соединяет профессиональные и научные знания из области спортивной тренировки с моим многолетним опытом упражнений и спортивной подготовки. Она опирается и на более чем 10-летнюю практику личного ведения людей на силовых тренировках и тренировках с собственным весом.</p>
        <p>Основа программы — тренировочные методы, которые я использовал при собственной подготовке к чемпионату мира IFBB Fitness Challenge. В 2026 году мне удалось завоевать три титула чемпиона мира и установить три мировых рекорда. Этот опыт мотивировал меня создать тренировочную систему, которой я хочу передать свои знания и методы и другим людям. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-uvod-11">источник</button><span class="source-pop" id="source-uvod-11" hidden><a href="https://ifbb.com/wp-content/uploads/2026/01/ifbb-fitness-challenge-world-championships-2026-results.pdf#page=1" target="_blank" rel="noopener noreferrer">1-е место – Fitness Challenge Gold – Individual.</a><a href="https://ifbb.com/wp-content/uploads/2026/01/Results_World-Championships-Fitness_Challenge_november_2026.pdf#page=5" target="_blank" rel="noopener noreferrer">1-е место – Fitness Challenge SpeedFIT – Individual.</a><a href="https://ifbb.com/wp-content/uploads/2026/01/Results_World-Championships-Fitness_Challenge_november_2026.pdf#page=14" target="_blank" rel="noopener noreferrer">1-е место – Fitness Challenge Gold – Mixed Couples.</a><a href="https://www.facebook.com/SAFKSTOFFICIAL/posts/svetov%C3%A9-rekordy-a-zlato-ifbb-fitness-challenge-majstrovstv%C3%A1-sveta-2026-fitness-c/1447839687474761/" target="_blank" rel="noopener noreferrer">SAFKST – мировые рекорды и золото ЧМ 2026.</a><a href="https://sita.sk/slovaci-sa-z-ms-v-santa-susanne-vracaju-s-21-medailami-a-tromi-svetovymi-rekordmi/" target="_blank" rel="noopener noreferrer">SITA – три мировых рекорда с ЧМ.</a><a href="https://imginn.com/p/DfLaoyMDOj8/" target="_blank" rel="noopener noreferrer">Instagram – запись с ЧМ.</a></span></span></p>
        <p>Цель программы PROFESIONÁL — развивать четыре главных столпа физической формы: силу, силовую выносливость, скорость и динамику и кондиционную выносливость. Связывая их между собой, программа поддерживает комплексное развитие физической работоспособности. Ещё один плюс — набор мышечной силы и формирование фигуры как естественный результат тренировочного прогресса.</p>
        <p>Программа задумана как персональная тренировочная система, которая подстраивается под твою текущую физическую готовность, возможности и личные цели. Через документ и мобильное приложение ты получаешь тренировочный план, методические указания и инструменты, чтобы следить за своим прогрессом.</p>
        <p>Моя цель — дать тебе практичный и системный способ тренироваться, который поможет улучшать результат в Fitness Challenge и в других спортивных и обычных физических занятиях.</p>

<h3 id="uvod-filozofia-03" class="font-headline-sm text-headline-sm uppercase">1.2 Четыре главных столпа физической формы</h3>

<span id="uvod-filozofia-02"></span>

<p>Комплексная физическая форма в этой программе значит совместное использование четырёх столпов: силы, силовой выносливости, скорости и динамики и кондиционной выносливости. Взрывность — не отдельный столп. Она входит в скорость и динамику.</p>
<p>У каждой из них в физическом результате своя роль. Сила помогает тебе справляться с трудными упражнениями и нагрузкой, силовая выносливость — держать повторную мышечную работу, скорость и динамика позволяют выполнять движения быстро и взрывно, а кондиционная выносливость помогает выдерживать более длинную нагрузку и повторять результат даже несмотря на усталость.</p>
<p>Лучшие спортсмены и настоящие мастера умеют развивать все эти области на высоком уровне. Именно их сбалансированное развитие и умение использовать их вместе позволяют добиваться исключительных результатов. Цель — не быть отличным только в одной области, а достичь разносторонней физической готовности, которая проявится в разных двигательных и спортивных ситуациях. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-uvod-13">источник</button><span class="source-pop" id="source-uvod-13" hidden><a href="https://www.ausport.gov.au/clearinghouse/evidence/strength-and-conditioning" target="_blank" rel="noopener noreferrer">Australian Sports Commission – Strength and Conditioning for Sport. Области спортивной и кондиционной подготовки.</a></span></span></p>
<h3 id="uvod-filozofia-04" class="font-headline-sm text-headline-sm uppercase">1.3 Комплексное развитие и связь двигательных способностей</h3>

<p>Комплексная физическая форма важна в разных видах спорта и соревновательных дисциплинах, потому что результат зависит не только от одной способности. Сила, силовая выносливость, скорость и динамика и кондиционная выносливость дополняют друг друга. Если какая-то важная способность отстаёт, она может стать ограничивающим фактором даже тогда, когда в остальных областях у тебя очень хорошие результаты.</p>
<p>Так же важно комплексное развитие мышечных групп. Поэтому тренировка включает движения на верхнюю и нижнюю часть тела, середину тела, хват и стабилизацию. Цель — создать сбалансированную двигательную базу, которую ты используешь не только в Fitness Challenge, но и в разных спортивных и обычных физических занятиях.</p>
<p>Обзор задействованных мышечных групп в отдельных эталонных упражнениях есть при технике упражнений.</p>
<p>Именно на их связь направлена дисциплина <strong>Fitness Challenge</strong>, в которой ты можешь на практике проверить свою физическую готовность через шесть разных упражнений. Речь не только о том, сколько у тебя силы или сколько повторений ты сделаешь, но и о том, как ты умеешь держать результат и справляться с усталостью на протяжении всего теста. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-uvod-12">источник</button><span class="source-pop" id="source-uvod-12" hidden><a href="https://www.acsm.org/wp-content/uploads/2025/03/GETP12_excerpt.pdf#page=4" target="_blank" rel="noopener noreferrer">ACSM – Guidelines for Exercise Testing and Prescription. Профессиональное определение составляющих физической формы.</a><a href="https://www.cdc.gov/physical-activity/media/pdfs/Physical_Activity_Guidelines_2nd_edition.pdf#page=107" target="_blank" rel="noopener noreferrer">Physical Activity Guidelines for Americans. Определение физической формы и её составляющих.</a><a href="https://www.cdc.gov/physical-activity/media/pdfs/Physical_Activity_Guidelines_2nd_edition.pdf#page=30" target="_blank" rel="noopener noreferrer">Physical Activity Guidelines for Americans, 2nd edition (2018), страница 30.</a><a href="https://ifbbfitnesschallenge.com/about-fitness-challenge" target="_blank" rel="noopener noreferrer">IFBB – About Fitness Challenge. Характеристика дисциплины.</a></span></span></p>
<p>Если тебе нужно ориентировочное сравнение акцента с другими соревновательными форматами, оно в приложении F. Это не лабораторное измерение и не официальная классификация федераций.</p>
<h3 id="uvod-filozofia-06" class="font-headline-sm text-headline-sm uppercase">1.4 Как пользоваться документом и приложением</h3>
<p>Документ и приложение — одна система. Документ объясняет методику и правила. Приложение соберёт из них и из твоих тестов персональный план, запускает тренировки и следит за прогрессом.</p>
<p>Порядок документа специально практичный: сначала диагностика (2) и построение плана (3). Потом идёт объяснение, почему план выглядит так, как выглядит: дисциплины (4), упражнения и техника (5), основы тренировки (6), четыре столпа (7) и разминка с профилактикой (8). За ними восстановление и прогресс (9) и приложения A–F.</p>
<p>Жёлтые метки запускают в приложении данный тип тренировки: <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Силовая тренировка</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>EMOM</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Gold</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>SpeedFIT</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Спринтовые интервалы</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Темп 70–80 %</span> <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Лёгкое кардио</span>.</p>
<h3 id="uvod-filozofia-07" class="font-headline-sm text-headline-sm uppercase">1.5 Ожидания, ответственность и безопасность</h3>
        <p><strong>На чём стоит программа.</strong> Программа PROFESIONÁL опирается на мой собственный опыт многолетних тренировок, на более чем 10 лет работы с людьми и на подготовку к чемпионату мира. Я опираюсь и на профессиональные источники, указанные при отдельных главах. Это тренировочное руководство, а не медицинская услуга.</p>
        <p><strong>Для кого она.</strong> Для опытных спортсменов, которые здоровы. В программе есть максимальные тесты, интенсивные интервалы и тяжёлые упражнения.</p>
        <p><strong>Медосмотр — условие.</strong> Перед началом пройди медосмотр, включая оценку сердечно-сосудистой системы и опорно-двигательного аппарата. Пусть тебе подтвердят, что ты можешь выполнять такую нагрузку. Только после подтверждения состояния здоровья врачом ты можешь пользоваться программой полностью, включая максимальные тесты. Повторяй осмотр по рекомендации врача и при каждом изменении состояния здоровья. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-acsm-screen">источник</button><a class="source-pop" id="source-acsm-screen" href="https://doi.org/10.1249/MSS.0000000000000664" target="_blank" rel="noopener noreferrer" hidden>Riebe et al. (2015). Updating ACSM’s Recommendations for Exercise Preparticipation Health Screening. Medicine &amp; Science in Sports &amp; Exercise, 47(11), 2473–2479.</a></span></p>
        <p><strong>Твоя ответственность.</strong> Тренируйся по своему состоянию здоровья и возможностям. При боли в груди, острой боли, головокружении, тошноте, необычной одышке или онемении закончи тренировку и обратись к врачу. Соблюдай технику, порядок тренировок и время на восстановление. Результаты отличаются из-за генетики, опыта и последовательности.</p>
        <p><strong>Заявление.</strong> Пользуясь программой, ты подтверждаешь, что прошёл медосмотр, что врач подтвердил тебе медицинскую пригодность к такой нагрузке и что ты пользуешься программой на свой страх и риск. Программа не заменяет медицинскую оценку и медицинскую помощь. Автор не отвечает за ущерб, возникший из-за несоблюдения этих условий, в той мере, в какой это допускает правопорядок.</p>
      
      </section>

 <section id="vstupna-diagnostika" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">2. Входное тестирование и определение тренировочного уровня</h2>

 <h3 id="vstupna-diagnostika-01" class="font-headline-sm text-headline-sm uppercase">2.1 Цель входного тестирования</h3>
 <p>Входное тестирование выясняет текущую работоспособность спортсмена перед программой PROFESIONÁL и даёт исходные данные для персонального плана.</p>
 <p>Выясняют прежде всего:</p>
 <ol class="list-none pl-0 font-body-lg text-body-lg space-y-space-sm">
 <li><strong>1.</strong> Пол и возраст.</li>
 <li><strong>2.</strong> Тренировочный опыт и спортивное прошлое.</li>
 <li><strong>3.</strong> Регулярность и частота прежних тренировок.</li>
 <li><strong>4.</strong> Текущая масса тела (при подтягиваниях и отжиманиях на брусьях входит в расчёт дополнительного веса).</li>
 <li><strong>5.</strong> Подтверждение медосмотра и состояние здоровья (см. 1.5).</li>
 </ol>
 <p>Эти данные используют при длительности подготовки, тренировочных параметрах и индивидуальной нагрузке.</p>

 <span id="vstupna-diagnostika-02"></span>

 <h3 id="vstupna-diagnostika-03" class="font-headline-sm text-headline-sm uppercase">2.2 Тестирование работоспособности и определение входных значений</h3>
 <p>Перед программой проверяют работоспособность в упражнениях Fitness Challenge Gold. Тест состоит из трёх частей:</p>
 <ol class="list-none pl-0 font-body-lg text-body-lg space-y-space-sm">
 <li><strong>1.</strong> Тестирование максимальной силы.</li>
 <li><strong>2.</strong> Тестирование силовой выносливости и проверка в EMOM.</li>
 <li><strong>3.</strong> Тестирование скорости (SpeedFIT).</li>
 </ol>
 <p>Считаются только технически засчитанные повторения. Тест заканчивают при потере правильной техники. Если текст техники и официальный документ расходятся, действует официальный документ.</p>
 <p>Условия теста при повторном измерении должны быть одинаковыми: масса снарядов, технические критерии, способ записи, разумные паузы между попытками и достаточное восстановление перед тестом. Иначе результаты нельзя сравнивать и использовать для слежения за прогрессом.</p>
 <p><strong>Распределение тестов.</strong> Разложи тесты на три дня, между ними хотя бы один день лёгкого движения или отдыха. Дополнение после теста — только рекомендация, не обязанность и не приоритет.</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>День</th>
 <th>Тесты</th>
 <th>Необязательное дополнение после теста</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1</td>
 <td>3–5RM: подтягивания с весом, отжимания на брусьях с весом, становая тяга или присед</td>
 <td>2–3 подхода по 5 повторений примерно на 70–80 % расчётного 1RM, отдых 2–3 минуты, запас хотя бы 2 повторения. Это короткий технический объём, а не ещё один тест.</td>
 </tr>
 <tr>
 <td>2</td>
 <td>Максимум за минуту: присед и тяга, выпады, носки к перекладине, бёрпи и жим. Максимум в подходе: подтягивания, отжимания на брусьях</td>
 <td>10–15 минут лёгкого кардио во второй зоне и мобильность</td>
 </tr>
 <tr>
 <td>3</td>
 <td>SpeedFIT сразу после разминки, потом проверочный EMOM (5 минут на упражнение)</td>
 <td>10–15 минут лёгкого кардио</td>
 </tr>
 </tbody>
 </table>
 </div>

<h3 id="vstupna-diagnostika-11" class="font-headline-sm text-headline-sm uppercase">2.2.1 A. Тестирование максимальной силы</h3>
 <p>Цель — исходная нагрузка для силовых упражнений. Тестируют 3–5RM: самый большой вес, с которым спортсмен сделает 3–5 технически правильных повторений.</p>
 <p>Порядок: разумная разминка, постепенное увеличение веса, запись самого большого веса в диапазоне 3–5 повторений, конец при потере техники.</p>
 <p>Тестируют подтягивания с весом, отжимания на брусьях с весом и становую тягу или присед в зависимости от направленности программы. В конкретном плане из упражнений на ноги выбирают одно. Если таблица ниже указывает оба, это иллюстрация расчёта, а не указание тестировать оба сразу.</p>
 <p>Из 3–5RM оценивают 1RM. Это ориентировочная оценка, а не измеренный максимум. Точность зависит от упражнения и спортсмена. Исходная рабочая нагрузка — 80&nbsp;% этой оценки.</p>
 <p>Расчётный 1RM и массу тела вводишь в приложении на экране «Персональный план», а не рабочую нагрузку. Приложение досчитает 80 %.</p>
 <p><strong>Ориентировочная связь с 1RM:</strong></p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Результат тестирования</th>
 <th>Доля от 1RM</th>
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
 <p>Проценты ориентировочные по NSCA Training Load Chart. Исследования предсказания 1RM касаются в основном приседа и становой тяги. Рекомендация нагрузки примерно от 80&nbsp;% 1RM при развитии силы есть в обзоре ACSM. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-vstup-1rm">источник</button><span class="source-pop" id="source-vstup-1rm" hidden><a href="https://sapiensmoves.com/wp-content/uploads/2021/08/nsca_training_percentage-load_chart-1.pdf" target="_blank" rel="noopener noreferrer">NSCA – Training Load Chart: ориентировочная связь 3–5RM с процентом 1RM (3RM примерно 93&nbsp;%, 4RM 90&nbsp;%, 5RM 87&nbsp;%).</a><a href="https://pubmed.ncbi.nlm.nih.gov/12580673/" target="_blank" rel="noopener noreferrer">Kravitz et al. (2003) – Prediction of 1 Repetition Maximum in High-School Power Lifters (PubMed).</a><a href="https://paulogentil.com/pdf/The%20Accuracy%20of%20Prediction%20Equations%20for%20Estimating%201-RM%20Performance%20in%20the%20Bench%20Press%2C%20Squat%2C%20and%20Deadlift.pdf" target="_blank" rel="noopener noreferrer">LeSuer et al. (1997) – The Accuracy of Prediction Equations for Estimating 1-RM Performance (присед, становая тяга, bench press).</a><a href="https://pubmed.ncbi.nlm.nih.gov/41843416/" target="_blank" rel="noopener noreferrer">ACSM (2026) – Resistance Training Prescription for Muscle Function, Hypertrophy, and Physical Performance (PubMed).</a></span></span></p>
 <p><strong>Расчёт.</strong> Промежуточные результаты не округляют. Итоговое значение округляют до ближайшего разрешённого блина: подтягивания и отжимания на брусьях до 1,25 кг, становая тяга и присед до 2,5 кг.</p>
 <p>В приседе и становой тяге тестовый вес — полный вес штанги. Оценка 1RM = тестовый вес ÷ соответствующая доля (при 5RM деление на 0,87). Рабочая нагрузка = 80&nbsp;% этой оценки. В плане указывают полный вес штанги вместе с блинами.</p>
 <p>В подтягиваниях и отжиманиях на брусьях в расчёт входит вес тела вместе с дополнительным весом. Оценка 1RM системы = (вес тела + добавка) ÷ доля. Оценка 1RM добавки = оценка 1RM системы − вес тела. Рабочий дополнительный вес = 80&nbsp;% оценки 1RM системы − вес тела. В таблице и в плане указывают только дополнительный вес, не вес тела.</p>
 <p><strong>Пример.</strong> Вес тела 80&nbsp;кг, все тесты — 5RM (87&nbsp;% оценочного 1RM):</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Тестируемое упражнение</th>
 <th>Результат теста (5RM)</th>
 <th>Расчётный 1RM</th>
 <th>Расчёт 80&nbsp;% (без округления)</th>
 <th>Исходная тренировочная нагрузка</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Подтягивания с весом</td>
 <td>20&nbsp;kg</td>
 <td>35&nbsp;кг доп.</td>
 <td>(80 + 20) ÷ 0,87 × 0,80 − 80</td>
 <td><strong>12,5&nbsp;kg</strong></td>
 </tr>
 <tr>
 <td>Отжимания на брусьях с весом</td>
 <td>30&nbsp;kg</td>
 <td>46&nbsp;кг доп.</td>
 <td>(80 + 30) ÷ 0,87 × 0,80 − 80</td>
 <td><strong>21,25&nbsp;kg</strong></td>
 </tr>
 <tr>
 <td>Становая тяга</td>
 <td>180&nbsp;kg</td>
 <td>207&nbsp;kg</td>
 <td>180 ÷ 0,87 × 0,80</td>
 <td><strong>165&nbsp;kg</strong></td>
 </tr>
 <tr>
 <td>Присед</td>
 <td>140&nbsp;kg</td>
 <td>161&nbsp;kg</td>
 <td>140 ÷ 0,87 × 0,80</td>
 <td><strong>127,5&nbsp;kg</strong></td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>При подтягиваниях выходит 11,95 кг, а в приложении 12,5 кг. При отжиманиях на брусьях выходит 21,15 кг, а в приложении 21,25 кг. Становая тяга выходит 165 кг, а присед 127,5 кг. Становая тяга и присед в одном примере — только иллюстрация; в плане останется упражнение по направленности.</p>

 <h3 id="vstupna-diagnostika-12" class="font-headline-sm text-headline-sm uppercase">2.2.2 B. Тестирование силовой выносливости</h3>
 <p>Тест выясняет число технически засчитанных повторений. Из него считают исходное число для EMOM. Деление на три или на четыре — методическое правило программы PROFESIONÁL, а не универсальная научная формула. Результат округляют вниз до целого числа.</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Упражнение</th>
 <th>Тестирование</th>
 <th>Расчёт</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Подтягивания</td>
 <td>Максимум в одном непрерывном подходе</td>
 <td>Результат ÷ 3</td>
 </tr>
 <tr>
 <td>Присед и тяга</td>
 <td>Максимум за 1 минуту, всё время одинаковый вес гири</td>
 <td>Результат ÷ 3</td>
 </tr>
 <tr>
 <td>Отжимания на брусьях</td>
 <td>Максимум в одном подходе, не больше 1 минуты</td>
 <td>Результат ÷ 3</td>
 </tr>
 <tr>
 <td>Выпады</td>
 <td>Максимум за 1 минуту; каждый завершённый шаг — одно повторение, ноги чередуются</td>
 <td>Результат ÷ 3</td>
 </tr>
 <tr>
 <td>Носки к перекладине</td>
 <td>Максимум за 1 минуту</td>
 <td>Результат ÷ 4</td>
 </tr>
 <tr>
 <td>Бёрпи и жим с гантелями</td>
 <td>Максимум за 1 минуту, всё время одинаковый вес гантелей</td>
 <td>Результат ÷ 4</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>При подтягиваниях, отжиманиях на брусьях и Toes to Bar действуют критерии техники упражнений и официальных правил Gold. Этот текст новые соревновательные критерии не устанавливает.</p>
 <p><strong>Пример расчёта ориентира</strong> (ещё не проверенное тренировочное значение):</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Упражнение</th>
 <th>Результат теста</th>
 <th>Расчёт</th>
 <th>Рассчитанный ориентир</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Подтягивания</td>
 <td>9</td>
 <td>9 ÷ 3</td>
 <td><strong>3</strong></td>
 </tr>
 <tr>
 <td>Присед и тяга</td>
 <td>30</td>
 <td>30 ÷ 3</td>
 <td><strong>10</strong></td>
 </tr>
 <tr>
 <td>Отжимания на брусьях</td>
 <td>15</td>
 <td>15 ÷ 3</td>
 <td><strong>5</strong></td>
 </tr>
 <tr>
 <td>Выпады</td>
 <td>24</td>
 <td>24 ÷ 3</td>
 <td><strong>8</strong></td>
 </tr>
 <tr>
 <td>Носки к перекладине</td>
 <td>20</td>
 <td>20 ÷ 4</td>
 <td><strong>5</strong></td>
 </tr>
 <tr>
 <td>Бёрпи и жим с гантелями</td>
 <td>16</td>
 <td>16 ÷ 4</td>
 <td><strong>4</strong></td>
 </tr>
 </tbody>
 </table>
 </div>
 <p><strong>Проверочный EMOM.</strong> Каждое упражнение проверяют отдельным пятиминутным EMOM. Шесть упражнений в одном пятиминутном интервале не соединяют. В начале каждой минуты спортсмен делает рассчитанное число повторений данного упражнения, а остаток минуты отдыхает. То же число он старается держать во всех пяти минутах. Если при правильной технике это не получается, исходное число снижают. В план идёт проверенное значение, не обязательно первый расчёт.</p>
 <p>EMOM как тренировочный формат (работа в начале минуты, отдых до следующей минуты) — способ организации нагрузки. Конкретное деление результата теста на три или на четыре остаётся правилом этой программы.</p>

 <h3 id="vstupna-diagnostika-13" class="font-headline-sm text-headline-sm uppercase">2.2.3 C. Тестирование скорости</h3>
 <p>Тест SpeedFIT: Devil Press, Pull-Ups и Lunges по 10 технически правильных повторений, измеряют время. Одна попытка после полного восстановления. Результат — исходное значение для сравнения в 9.10.</p>

<h3 id="vstupna-diagnostika-09" class="font-headline-sm text-headline-sm uppercase">2.3 Оценка результатов и определение исходных значений</h3>
 <p>После тестов записывают исходные значения и для силы, и для силовой выносливости. Оценка включает:</p>
 <ol class="list-none pl-0 font-body-lg text-body-lg space-y-space-sm">
 <li><strong>1.</strong> Результаты тестов максимальной силы (3–5RM).</li>
 <li><strong>2.</strong> Расчётный 1RM и рабочие нагрузки, посчитанные из него.</li>
 <li><strong>3.</strong> Максимальное число повторений в отдельных упражнениях.</li>
 <li><strong>4.</strong> Рассчитанные ориентировочные числа для EMOM.</li>
 <li><strong>5.</strong> Результат отдельного пятиминутного проверочного EMOM по каждому упражнению.</li>
 </ol>
 <p>Рассчитанные числа — исходная точка. Их поправят, если спортсмен при данной нагрузке или числе повторений не удержит технику. Нагрузки, число повторений, подходы и интенсивность блоков должны совпадать с текущей работоспособностью и оставлять место для постепенного роста сложности.</p>
 <p>Значения вводят в персональный план, и они служат исходной точкой для слежения за прогрессом.</p>

 <span id="psychicka-priprava-01"></span>
 </section>

 <section id="personalizovany-plan" class="scroll-mt-24 flex flex-col gap-space-md">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">3. Как строится тренировочный план</h2>
<p>Эта глава объясняет, как строится план и почему. Твой персональный план с конкретными весами, повторениями и датами ты создашь в приложении на экране <strong>«Персональный план»</strong>: введи результаты тестов из <a href="#vstupna-diagnostika">главы 2</a>, выбери дисциплину и длительность подготовки и настрой тренировочные дни.</p>
<span id="periodizacia"></span>

<span id="psychicka-priprava"></span>


<h3 id="periodizacia-01" class="font-headline-sm text-headline-sm uppercase">3.1 Характеристика индивидуального плана и ответственность спортсмена</h3>

<p>Персональный тренировочный план — продукт программы PROFESIONÁL. Он появляется из входных данных и теста, собирает четыре столпа из и в приложении из него станет расписание, которое ты можешь сдвинуть только так, чтобы осталась последовательность. Соревновательная подготовка — продолжение того же плана, а не вторая система.</p>

 <p>У плана три основные фазы:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Силовая фаза</strong> (только при подготовке на 4 месяца и больше). Сила, лёгкое кардио и дополнительные упражнения.</li>
 <li><strong>Комплексная фаза</strong> (последние 3 месяца или вся подготовка при более короткой длительности). Все шесть дней цикла, симуляция растёт с 1:00 / 1:00 до 2:00 / 2:00.</li>
 <li><strong>Последний месяц.</strong> Четырёхдневный цикл, симуляция чаще.</li>
 </ul>
 <p>Разгрузочная неделя — это неделя со сниженной нагрузкой, которая помогает справиться с усталостью. Подробности в 3.6.2.</p>
 
<h3 id="psychicka-priprava-02" class="font-headline-sm text-headline-sm uppercase">3.1.1 Дисциплина и привычки при соблюдении плана</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Заранее выбери фиксированное время тренировки и запиши его в календарь.</li>
 <li>Если полная тренировка не получается, сделай укороченную версию: лучше короткая тренировка, чем никакой.</li>
 <li>Записывай каждую тренировку сразу после неё.</li>
 <li>Готовь вещи заранее вечером.</li>
 <li>Не переоценивай мотивацию, опирайся на рутину.</li>
 <li>Не пропускай выходной и восстановление, они часть плана.</li>
 </ul>
 
<h3 id="periodizacia-06" class="font-headline-sm text-headline-sm uppercase">3.2 Составление индивидуального тренировочного плана</h3>
 <p class="max-w-4xl">В начале подготовки повторяются шесть дней. В последний месяц перед соревнованием повторяются четыре дня. Симуляция будет чаще. Выходного и необязательного шестого дня в этом цикле нет.</p>
 
<h3 id="periodizacia-05" class="font-headline-sm text-headline-sm uppercase">3.3 Тренировочное расписание и частота</h3>
 <p>Шестидневный и четырёхдневный циклы — в таблицах ниже. Симуляция Gold всегда на четвёртый день цикла. В шестидневном цикле ты делаешь её примерно раз в неделю, а в последний месяц каждые четыре дня. Отдельный тест сверху не нужен. Входной тест в начале документа, итоговый — в конце.</p>
 
 
<h3 id="periodizacia-07" class="font-headline-sm text-headline-sm uppercase">3.4 Структура тренировочной недели</h3>
 <h3 class="font-headline-sm text-headline-sm uppercase">Шестидневный цикл</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>День</th>
 <th>Тренировка</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1</td>
 <td>Сила, потом SpeedFIT (3 попытки, отдых 3–5 минут), потом 15 минут спринтерских интервалов</td>
 </tr>
 <tr>
 <td>2</td>
 <td>EMOM + 30 минут среднетяжёлых интервалов</td>
 </tr>
 <tr>
 <td>3</td>
 <td>Активное движение + лёгкое кардио 30–60 минут</td>
 </tr>
 <tr>
 <td>4</td>
 <td>Симуляция соревнования</td>
 </tr>
 <tr>
 <td>5</td>
 <td>Выходной</td>
 </tr>
 <tr>
 <td>6</td>
 <td>По желанию: активное движение + лёгкое кардио 30–60 минут, или массаж</td>
 </tr>
 </tbody>
 </table>
 </div>
 <h3 class="font-headline-sm text-headline-sm uppercase">Последний месяц</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>День</th>
 <th>Тренировка</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1</td>
 <td>Сила, потом SpeedFIT (3 попытки, отдых 3–5 минут), потом 15 минут спринтерских интервалов</td>
 </tr>
 <tr>
 <td>2</td>
 <td>EMOM + 30 минут среднетяжёлых интервалов</td>
 </tr>
 <tr>
 <td>3</td>
 <td>Активное движение + лёгкое кардио 30–60 минут + массаж (хватит каждый второй цикл)</td>
 </tr>
 <tr>
 <td>4</td>
 <td>Симуляция соревнования</td>
 </tr>
 </tbody>
 </table>
 </div>
 <h3 class="font-headline-sm text-headline-sm uppercase">Силовая фаза (для подготовки на 4 и больше месяцев)</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>День</th>
 <th>Тренировка</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1</td>
 <td>Сила: подтягивания, отжимания на брусьях, становая тяга или присед, 3–5 подходов по 3–5 повторений</td>
 </tr>
 <tr>
 <td>2</td>
 <td>Активное движение + лёгкое кардио 30–60 минут</td>
 </tr>
 <tr>
 <td>3</td>
 <td>Дополнительная сила (приложение C): 3–4 упражнения, 3 подхода по 6–10 повторений, запас 2–3 повторения, сосредоточься на самом слабом упражнении</td>
 </tr>
 <tr>
 <td>4</td>
 <td>Лёгкое кардио 30–60 минут</td>
 </tr>
 <tr>
 <td>5</td>
 <td>Выходной</td>
 </tr>
 <tr>
 <td>6</td>
 <td>По желанию: активное движение или массаж</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>Вес в силе растёт неделю за неделей, и каждая четвёртая неделя — разгрузка.</p>
 
<h3 id="periodizacia-10" class="font-headline-sm text-headline-sm uppercase">3.5 Включение тренировочных модулей</h3>
 <p>День 1 соединяет силу, SpeedFIT и спринт. День 2 соединяет EMOM и темп. Обе связки есть в таблицах недели.</p>
 <p>Как растут отдельные тренировки:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Силовая тренировка:</strong> три упражнения, 3–5 подходов по 3–5 повторений. Вес растёт раз в неделю. В силовой фазе каждая четвёртая неделя — разгрузка.</li>
 <li><strong>EMOM:</strong> в начале каждой минуты сделаешь фиксированное число повторений, а остаток минуты отдыхаешь. Упражнения прибавляются так же, как в симуляции.</li>
 <li><strong>Симуляция Gold:</strong> растут две вещи сразу: число упражнений (3–6) и время работы и отдыха (1:00–2:00).</li>
 <li><strong>SpeedFIT:</strong> идёт в день 1 сразу после силы. Три попытки с отдыхом 3–5 минут.</li>
 <li><strong>Кардио:</strong> спринтовые интервалы (15 минут) идут после силы, а среднетяжёлые интервалы (30 минут) после EMOM. Лёгкое кардио во второй зоне длится 30–60 минут.</li>
 </ul>
 <p>Цифры на каждую неделю есть в твоём персональном плане.</p>
 
<h3 id="periodizacia-03" class="font-headline-sm text-headline-sm uppercase">3.6 Прогрессия и периодизация тренировочного плана</h3>


 <p class="max-w-4xl">Вес в силе и шаг симуляции меняются раз в неделю. Когда последний месяц принесёт ту же единицу дважды за одну неделю, второе повторение держит цифры этой недели.</p>
 
<h3 id="periodizacia-02" class="font-headline-sm text-headline-sm uppercase">3.6.1 Тренировочные фазы</h3>
 <p class="max-w-4xl">Симуляция начинается с 1:00 / 1:00 и заканчивается на 2:00 / 2:00. Идеальный шаг — 5 секунд в неделю. При более короткой подготовке шаг больше, и время делится равномерно. Полный формат 2:00 / 2:00 ты держишь 1–4 недели, оптимально 2. Дольше нет большого смысла, короче недели мало для адаптации.</p>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Длительность</th>
 <th>Как идёт подготовка</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1 месяц</td>
 <td>4 недели. Шаг 15 секунд, и последняя неделя прыгает на 2:00 / 2:00. Это единственная неделя на полном формате.</td>
 </tr>
 <tr>
 <td>2 месяца</td>
 <td>8 недель. Время распределено плавно, шаг 10 секунд. Последние 2 недели — 2:00 / 2:00.</td>
 </tr>
 <tr>
 <td>3 месяца</td>
 <td>12 недель. Шаг близок к 5 секундам. Последние 2 недели — 2:00 / 2:00.</td>
 </tr>
 <tr>
 <td>4 и больше месяцев</td>
 <td>Сначала чисто силовая фаза и лёгкое кардио. Дополнительные упражнения в ней нормальны. Последние 3 месяца — комплексный план.</td>
 </tr>
 </tbody>
 </table>
 </div>
 <p>При подготовке на 4 и больше месяцев в начальной силовой фазе дополнительные упражнения нормальны. В комплексном плане остаётся работа над соревновательными упражнениями.</p>

<h3 id="periodizacia-04" class="font-headline-sm text-headline-sm uppercase">3.6.2 Регулирующие и разгрузочные периоды</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Силовая фаза (4+ месяцев):</strong> каждую четвёртую неделю разгрузка, примерно половинный объём (меньше подходов), тот же вес или ниже.</li>
 <li><strong>Комплексная фаза:</strong> разгрузочная неделя не добавляется, потому что симуляция растёт неделю за неделей. Если усталость копится, удержи цифры этой недели.</li>
 <li><strong>Перед соревнованием:</strong> в последние дни снижай объём, интенсивность держи. Точное распределение в 3.8.3.</li>
 </ul>

<h3 id="periodizacia-12" class="font-headline-sm text-headline-sm uppercase">3.6.3 Ориентировочный прогресс: когда нагрузку только удерживаешь</h3>
 <p>Недельные цифры из персонального плана ориентировочные. Прогрессировать бесконечно нельзя. Тело адаптируется, и прирост постепенно замедляется. Поэтому возможно, что с какой-то недели нагрузку (силовую или кондиционную) уже не получится поднимать. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-progres-01">источник</button><span class="source-pop" id="source-progres-01" hidden><a href="https://sfu.ca/~ryand/kin343/ACSMresistance.pdf" target="_blank" rel="noopener noreferrer">Ratamess et al. (2009). Progression Models in Resistance Training for Healthy Adults. Medicine &amp; Science in Sports &amp; Exercise (ACSM Position Stand).</a><a href="https://pubmed.ncbi.nlm.nih.gov/33629972" target="_blank" rel="noopener noreferrer">Spiering et al. (2021). Maintaining physical performance: the minimal dose of exercise needed to preserve endurance and strength over time. Journal of Strength and Conditioning Research, 35(5), 1449–1458.</a></span></span></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Не справляешься с цифрами недели:</strong> повтори цифры предыдущей недели. Если и они не идут технически чисто, вернись на уровень последней недели, которую ты хорошо осилил.</li>
 <li><strong>С какой-то недели ты уже только удерживаешь:</strong> это нормально. Оставь нагрузку на уровне, который ты тянешь, и дальше её не повышай.</li>
 <li><strong>При усталости или застое</strong> снизь нагрузку до предыдущего уровня тренировки и удерживай его. Цифры потом снова повышай, только если чувствуешь себя хорошо.</li>
 <li><strong>При удержании держи интенсивность</strong> (вес, темп, время в окне), даже если снизишь число подходов или повторений. Интенсивность при удержании важнее объёма.</li>
 </ul>
 <p>Это особенно верно при более длинной подготовке (3 месяца и больше) и в силовой фазе, где уже близко к 90 % твоего 1RM нет смысла добавлять дальше. Соревновательные цифры (симуляция 2:00 / 2:00 с шестью упражнениями) — цель, а не обязанность, которую ты должен выполнить каждую неделю. Если ты к цифрам не готов, важнее прийти на соревнование свежим и технически чистым.</p>
 
<h3 id="periodizacia-08" class="font-headline-sm text-headline-sm uppercase">3.7 Использование плана в мобильном приложении</h3>

<p><strong>Персонализированный тренировочный план</strong></p>
<p>Программа PROFESIONÁL подстраивается под твою текущую физическую готовность, возможности и цели. После заполнения входных параметров на экране «Персональный план» создаётся индивидуальный план с содержанием отдельных тренировок.</p>
<p><strong>Тренировочное расписание</strong></p>
<p>Приложение составит рекомендуемое расписание тренировок и восстановления. Ты можешь его подправить под своё время, но советуем сохранить предложенный порядок и расклад тренировок, чтобы держалась их связка и было достаточно места на восстановление.</p>
<p><strong>Отслеживание прогресса</strong></p>
<p>Во время программы ты можешь следить за пройденными тренировками, тренировочной нагрузкой и своим прогрессом в результатах. Входной и выходной тесты позволят сравнить результаты и оценить изменения в физической и кондиционной готовности.</p>

 <p>Приложение покажет календарь с запланированными тренировками. Тренировку можно перенести, но порядок дней в цикле остаётся. Если пропустишь день, сдвинь весь цикл. Две тренировки в один день не догоняешь. Если пропустишь 3 и больше дней, повтори цифры последней недели. <span>В шестидневном цикле проще всего переносить выходной день (5) и необязательный (6).</span></p>
 

<h3 id="sutazny-rezim" class="font-headline-sm text-headline-sm uppercase">3.8 Соревновательная подготовка и соревновательный режим</h3>

<p>Обычный период заканчивается переходом к соревновательной подготовке. Времена симуляции, четырёхдневный цикл последнего месяца и запись в приложении — здесь. Восстановление между днями остаётся отдельным. Фаза отдыха между станциями — часть соревновательного формата.</p>
<h3 id="periodizacia-11" class="font-headline-sm text-headline-sm uppercase">3.8.1 Симуляция Fitness Challenge</h3>
 <p>Соревновательный формат Gold — шесть станций по 2 минуты работы и 2 минуты отдыха. К этому формату ты приходишь постепенно, и сразу растут две вещи: время и число упражнений.</p>
 <p>Время работы и отдыха растёт с 1:00 / 1:00 до 2:00 / 2:00. В режиме 1:00 / 1:00 симуляция шести упражнений длится примерно 11 минут, в режиме 2:00 / 2:00 примерно 22 минуты.</p>
 <p>Число упражнений растёт с 3 до 6. Последние две недели подготовки в симуляции уже все шесть упражнений в соревновательном порядке.</p>
 <p><strong>Правила выбора и порядка упражнений</strong></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>3 упражнения: в начале всегда подтягивания, следующие два любые.</li>
 <li>4 упражнения: подтягивания, потом ноги (выпады или присед с тягой), потом любые два.</li>
 <li>5 упражнений: подтягивания, ноги, отжимания на брусьях и оставшиеся два (подъёмы ног и бёрпи).</li>
 <li>6 упражнений: соревновательный порядок.</li>
 </ul>
 <p>При 3–5 упражнениях всегда только одна нога. Выпады и присед с тягой чередуются, и приложение раскладывает упражнения так, чтобы постепенно сменились все. При подготовке на 3 месяца ты начинаешь, например: подтягивания, присед с тягой, отжимания на брусьях; подтягивания, выпады, подъёмы ног; подтягивания, отжимания на брусьях, бёрпи; подтягивания, выпады, отжимания на брусьях, бёрпи.</p>

<h3 id="sutazny-rezim-02" class="font-headline-sm text-headline-sm uppercase">3.8.2 Специальная подготовка к соревнованию</h3>
 <article id="simulacia" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="flex flex-wrap items-center gap-space-sm">
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Gold</span>
 </div>
 <p>Во время симуляции приложение держит тебя в одной тренировке: таймер, текущее упражнение, пауза и сразу запись повторений. Запись — не отдельный экран после тренировки.</p>
 <p>Комплекс растёт от трёх до шести упражнений, и одновременно растёт время с 1:00 / 1:00 до 2:00 / 2:00. Последние 2 недели в симуляции все шесть упражнений в соревновательном порядке. Полное время 2:00 / 2:00 ты держишь 1–4 недели, оптимально 2. Тест не задаёт повторения. Ты запишешь, сколько успел за данное время.</p>
 <p>Правила выбора упражнений на тренировке — в 3.8.1.</p>
 </article>

<h3 id="sutazny-rezim-01" class="font-headline-sm text-headline-sm uppercase">3.8.2.1 Характер соревновательного периода</h3>
 <p>Последняя неделя перед стартом — про готовность, а не про дальнейшее наращивание. Тренируешься короче, но хорошо. Важны сон, еда, проверка инвентаря и план дня соревнования. Никаких новых упражнений и никаких экспериментов.</p>
 
<h3 id="sutazny-rezim-04" class="font-headline-sm text-headline-sm uppercase">3.8.2.2 Отработка соревновательных стандартов</h3>
 <p>Перед соревнованием отработай технику точно по соревновательным стандартам: тот же диапазон, те же остановки, тот же инвентарь. Повторение, которое судья бы не засчитал, не считается и на тренировке.</p>

<h3 id="sutazny-rezim-03" class="font-headline-sm text-headline-sm uppercase">3.8.3 Корректировка тренировки перед соревнованием</h3>
 <p>Последний месяц идёт четырёхдневный цикл. В последние 7–10 дней перед соревнованием упрости план:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Последняя полная симуляция 2:00 / 2:00 примерно за 7–10 дней до соревнования.</li>
 <li>В силе вес остаётся, а число подходов падает примерно вдвое.</li>
 <li>EMOM сократи до 5-минутных блоков, а темп после EMOM пропусти.</li>
 <li>За два дня до соревнования только лёгкое движение и пара активационных повторений.</li>
 <li>За день до соревнования выходной или 20 минут ходьбы. Инвентарь и план дня держи готовыми.</li>
 </ul>

<h3 id="sutazny-rezim-05" class="font-headline-sm text-headline-sm uppercase">3.8.4 Соревновательный темп и раскладка усилия</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Самая частая ошибка — слишком быстрый старт. Начни темпом, который можешь держать, и в конце добавь.</li>
 <li>Используй работу без остановки, но и паузы, когда нужно. В Gold ты можешь отдохнуть в пределах 2 минут, но время идёт.</li>
 <li><strong>Walking Lunges:</strong> штанга остаётся на плечах все 2 минуты, поэтому не останавливайся на долгую паузу.</li>
 <li><strong>Pull-Ups и Dips:</strong> лучше короткие подходы с короткой паузой, чем отказ.</li>
 <li><strong>Devil Press</strong> идёт последним, когда ты больше всего устал. Держи технику, не полагайся на мах.</li>
 <li>В 2-минутной фазе отдыха пройдись, дыши, попей и готовься к следующему упражнению.</li>
 <li><strong>SpeedFIT:</strong> 3 станции по 10 повторений. Реши заранее, как разложишь подтягивания (один или два подхода).</li>
 </ul>
 
<h3 id="psychicka-priprava-03" class="font-headline-sm text-headline-sm uppercase">3.8.5 Ментальная подготовка, концентрация и работа с давлением</h3>
 <p>Соревнование проверяет голову так же, как тело. Ментальную подготовку тренируют так же, как силу: регулярно и маленькими дозами. Базовые инструменты: цель на сегодняшнюю тренировку, короткая рутина перед стартом, саморазговор, представление (визуализация) результата, дыхание и фокус внимания на том, на что ты можешь повлиять.</p>
 
<h3 id="psychicka-priprava-04" class="font-headline-sm text-headline-sm uppercase">3.8.5.1 Стресс и работа с давлением</h3>
 <p>Нервозность перед стартом нормальна. Тело готовится к работе. Помогает:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>медленный длинный выдох (например, вдох на 4, выдох на 6),</li>
 <li>постоянная рутина перед стартом,</li>
 <li>симуляция соревновательных условий на тренировке (таймер, судья, зрители),</li>
 <li>фокус на задаче, а не на результате.</li>
 </ul>
 
<h3 id="psychicka-priprava-05" class="font-headline-sm text-headline-sm uppercase">3.8.5.2 Психическая устойчивость при высокоинтенсивной работе</h3>
 <p>Научиться справляться с дискомфортом — значит отличить его от тревожного сигнала. Усталость, жжение и тяжёлое дыхание относятся к работе. Острая боль, головокружение или тошнота — нет, тогда остановись (1.5). Помогает:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>делить работу на маленькие куски (следующее повторение, следующие 10 секунд),</li>
 <li>иметь одну короткую фразу на тяжёлые моменты,</li>
 <li>тренироваться на тяжёлых отрезках симуляции.</li>
 </ul>
 
<h3 id="sutazny-rezim-06" class="font-headline-sm text-headline-sm uppercase">3.8.6 Подготовка между дисциплинами</h3>
 <p>Фаза отдыха между станциями — часть соревновательного формата. Это не восстановление между тренировочными днями.</p>
 
<h3 id="sutazny-rezim-07" class="font-headline-sm text-headline-sm uppercase">3.8.7 Заключительная подготовка и соревновательный режим</h3>
 <p>В последнюю неделю ты уже только закрепляешь форму: соревновательный порядок, темп и рутину. Таймер в приложении ведёт тебя через всю симуляцию до итоговой записи.</p>

</section>


 <p class="font-label-caps text-label-caps text-primary tracking-widest uppercase">Часть II – Методика: дисциплины, упражнения и тренировка</p>

 <section id="system-preverovania-vykonnosti-sportovca" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">4. Fitness Challenge – спортивная дисциплина</h2>
<h3 id="system-preverovania-vykonnosti-sportovca-01" class="font-headline-sm text-headline-sm uppercase">4.1 Характеристика спортивной дисциплины</h3>
 <p><strong>Fitness Challenge</strong> это спортивная дисциплина, направленная на проверку комплексной физической подготовленности. Она сочетает <strong>силу, силовую выносливость, скорость и динамику, а также кондиционную выносливость</strong>. Соревновательный формат состоит из двух отдельных дисциплин – <strong>Fitness Challenge Gold</strong> и <strong>SpeedFIT</strong>. У каждой свои правила, способ оценки, и акцент на другой комбинации двигательных способностей.</p>
 <p><strong>Fitness Challenge Gold</strong> это <strong>силово-выносливостная дисциплина</strong>, в которой решает число засчитанных повторений на шести станциях в заданный лимит времени.
 <strong>SpeedFIT</strong> это <strong>скоростная дисциплина</strong>, в которой цель — как можно быстрее пройти три станции с заданным числом технически правильных повторений.</p>
 <p>Обе дисциплины дополняют друг друга и вместе дают комплексный способ проверки физической готовности спортсмена. Более подробные характеристики отдельных дисциплин — в следующих подразделах.</p>
 <p>У Fitness Challenge есть уровни Gold, Silver и Bronze. Программа объяснена на дисциплине Gold, но её можно использовать и для Silver и Bronze: дисциплину выбираешь на экране «Персональный план». Упражнения и веса на этих уровнях отличаются, точные условия — в официальных правилах IFBB (приложение B).</p>

 
<h3 id="system-preverovania-vykonnosti-sportovca-02" class="font-headline-sm text-headline-sm uppercase">4.2 Fitness Challenge Gold – силовая выносливостная дисциплина</h3>
 <p><strong>Fitness Challenge Gold</strong> это <strong>силово-выносливостная дисциплина</strong>, которая состоит из шести станций. На каждой станции выполняется другое силовое или комплексное упражнение, и цель — набрать как можно больше засчитанных повторений в <strong>двухминутном лимите времени</strong>.</p>
 <p>Отдельные станции проходят в <strong>строго заданном порядке</strong>. Во время активной фазы ты можешь в любой момент прервать упражнение и после отдыха продолжить до истечения лимита времени. Между станциями следует <strong>двухминутная фаза отдыха</strong>, которая служит для восстановления и перехода к следующему упражнению.</p>
 <p>Gold делает главный акцент на <strong>силовую выносливость</strong>, при этом важную роль играют и сама сила, и кондиционная готовность. Во время теста ты должен снова и снова справляться с силовыми движениями, держать технику и работать даже на фоне нарастающей усталости.</p>
 <p>У каждого упражнения свои технические требования и критерии засчитанного повторения. Их соблюдение необходимо, чтобы результат засчитали. Техническое исполнение следует правилам IFBB и может отличаться в зависимости от упражнения.</p>

 
<h3 id="system-preverovania-vykonnosti-sportovca-03" class="font-headline-sm text-headline-sm uppercase">4.3 SpeedFIT – скоростная дисциплина</h3>
 <p><strong>SpeedFIT</strong> это <strong>скоростная дисциплина</strong>, в которой решает время, нужное чтобы пройти три станции. Соревнование состоит из упражнений <strong>Devil Press, Pull-Ups и Lunges</strong>. На каждой станции нужно выполнить <strong>десять технически правильных повторений</strong>.</p>
 <p>Цель — пройти все три станции за как можно меньшее время. В отличие от Fitness Challenge Gold, где за лимит времени считают число засчитанных повторений, в SpeedFIT решает
 <strong>скорость прохождения всего комплекса</strong>.</p>
 <p>Эта дисциплина делает главный акцент на <strong>скорость и динамику движения</strong>. Важна способность выполнять отдельные упражнения живо, плавно и эффективно, при этом должна сохраняться нужная техника. Важную роль играют и сила, и способность выдержать интенсивную нагрузку за короткий отрезок времени.</p>

 
<h3 id="system-preverovania-vykonnosti-sportovca-06" class="font-headline-sm text-headline-sm uppercase">4.4 Соревновательная система, порядок станций и лимиты времени</h3>

<span id="system-preverovania-vykonnosti-sportovca-04"></span>

<span id="system-preverovania-vykonnosti-sportovca-05"></span>

<span id="system-preverovania-vykonnosti-sportovca-07"></span>

<span id="system-preverovania-vykonnosti-sportovca-08"></span>


 <p>Fitness Challenge связывает разные двигательные способности в одно спортивное выступление. Gold и SpeedFIT при этом проверяют физическую готовность по-разному. Gold делает акцент прежде всего на
 <strong>силовую выносливость</strong>, тогда как SpeedFIT проверяет в основном <strong>скорость и динамику движения</strong>.</p>
 <p>В индивидуальной категории Fitness Challenge Gold решает <strong>общее число засчитанных повторений</strong> набранных на всех шести станциях. <span>При равном числе повторений решает число повторений в решающем упражнении данного уровня: в Gold Burpees &amp; Devil Press, в Silver Kettlebell Snatches, в Bronze Kettlebell Swings.</span></p>
 <p>Следующая таблица сравнивает, какой акцент в отдельных дисциплинах делается на
 <strong>четыре главных столпа физической подготовленности</strong>.</p>

 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Дисциплина</th>
 <th>Сила</th>
 <th>Силовая выносливость</th>
 <th>Скорость и динамика</th>
 <th>Кондиционная выносливость</th>
 <th>Длительность нагрузки</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td><strong>Fitness Challenge Gold</strong></td>
 <td>Высокая</td>
 <td>Очень высокая</td>
 <td>Средняя</td>
 <td>Высокая</td>
 <td>Примерно 22 минуты</td>
 </tr>
 <tr>
 <td><strong>Fitness Challenge SpeedFIT</strong></td>
 <td>Высокая</td>
 <td>Средняя</td>
 <td>Очень высокая</td>
 <td>От низкой до средней</td>
 <td>Примерно 1 – 2 минуты</td>
 </tr>
 </tbody>
 </table>
 </div>

 <p>Примечание: Оценка выражает ориентировочный акцент отдельных дисциплин на четыре главных столпа физической подготовленности. Длительность нагрузки — примерная продолжительность самого соревновательного выступления. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-ifbb-fc">источник</button><span class="source-pop" id="source-ifbb-fc" hidden><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer">Официальные правила Gold 2026.</a><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf" target="_blank" rel="noopener noreferrer">Официальные правила SpeedFIT 2026.</a><a href="https://ifbb.com/rules-ifbb-fitness-challenge" target="_blank" rel="noopener noreferrer">IFBB, Rules IFBB Fitness Challenge, май 2024, действуют с 30 июня 2024.</a></span></span></p>

 

 <p>Шесть эталонных упражнений Fitness Challenge Gold задействуют разные мышечные группы и двигательные способности. У каждого свои технические требования и условия засчитанного повторения.</p>
 <p>Подробное описание упражнений, их правильное выполнение и задействованные мышечные группы — в технике упражнений.</p>

 

 <p>В соревновательном режиме Fitness Challenge Gold начинают с первой станции и идут в строго заданном порядке до шестой. Все участники проходят станции по временному сигналу.</p>
 <p><span>Соревновательный порядок указан ниже.</span> В тренировочной подготовке порядок может отличаться в зависимости от текущего акцента тренировки.</p>

 
<p>На соревновании Fitness Challenge Gold порядок шести станций строго задан. Отдельные упражнения проходят в таком порядке:</p>
 <ol class="list-none pl-0 font-body-lg text-body-lg space-y-space-sm">
 <li><strong>1.</strong> Подтягивания (Pull-Ups)</li>
 <li><strong>2.</strong> Присед с тягой (Kettlebell Squat &amp; Pull)</li>
 <li><strong>3.</strong> Отжимания на брусьях (Dips)</li>
 <li><strong>4.</strong> Выпады (Walking Lunges)</li>
 <li><strong>5.</strong> Подъёмы ног к перекладине (Toes to Bar)</li>
 <li><strong>6.</strong> Бёрпи с гантелями (Devil Press)</li>
 </ol>

 <p>Каждая станция в соревновательном формате Fitness Challenge Gold состоит из двух временных отрезков:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Активная фаза – 2 минуты:</strong> цель — выполнить как можно больше засчитанных повторений. Упражнение ты можешь во время интервала прервать и потом продолжить.</li>
 <li><strong>Фаза отдыха – 2 минуты:</strong> служит для отдыха, перехода на следующую станцию и подготовки к следующему упражнению.</li>
 </ul>
 <p>При шести станциях весь тест длится примерно <strong>22 минуты</strong>. Он включает 12 минут активной работы и 10 минут отдыха между станциями. После последнего упражнения следующая фаза отдыха уже не засчитывается.</p>

 

 <p>Симуляцию делают в каждом цикле. Постепенное удлинение времени — часть подготовки.</p>

 
<h3 id="system-preverovania-vykonnosti-sportovca-09" class="font-headline-sm text-headline-sm uppercase">4.5 Соревновательные правила и формат дисциплин</h3>

<p>Соревновательные правила определяют, что в Gold и SpeedFIT считается засчитанным результатом: станции, лимиты времени, строгий порядок и способ оценки. Времена и порядок станций выше. Технические условия повторения — у упражнений и в приложении B. Если текст этой программы и официальный документ расходятся, действует официальный документ.</p>
<p>Соревновательный порядок шести упражнений Gold фиксирован, и все проходят станции по временному сигналу. В тренировочной подготовке порядок, число упражнений и длина работы с отдыхом могут отличаться. Этот порядок, включая правило, что при четырёх или пяти упражнениях на второй позиции всегда Walking Lunges или Kettlebell Squat &amp; Pull, есть в правилах симуляции.</p>
 </section>

 <section id="referencne-cviky" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="section-title-row">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">5. Эталонные упражнения и техника их выполнения</h2>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Видеокаталог</span>
 </div>

 <p>Шесть эталонных упражнений Fitness Challenge задействуют мышечные группы всего тела. У каждого упражнения есть основные двигательные мышцы, которые обеспечивают движение, и вспомогательные и стабилизирующие мышцы, которые участвуют в контроле и правильном выполнении.</p>

 <p>Распределение нагрузки может меняться в зависимости от техники, амплитуды, темпа и пропорций тела. Поэтому следующий обзор приводит основные и значимые вспомогательные мышечные группы, а не их неизменный порядок по степени активации. Это сводка, а не отдельный теоретический разбор.</p>

 <h3 id="referencne-cviky-07" class="font-headline-sm text-headline-sm uppercase">5.1 Обзор эталонных упражнений и их двигательных требований</h3>

 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Название упражнения</th>
 <th>Основные мышечные группы</th>
 <th>Вспомогательные и стабилизирующие мышцы</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td><strong>Подтягивания (Pull-Ups)</strong></td>
 <td>Широчайшая мышца спины, бицепс, мышцы предплечья.</td>
 <td>Трапециевидная мышца, ромбовидные мышцы, задняя часть дельтовидной мышцы, мышцы вращательной манжеты и мышцы живота.</td>
 </tr>
 <tr>
 <td><strong>Присед с тягой (Kettlebell Squat &amp; Pull)</strong></td>
 <td>Четырёхглавая мышца бедра, ягодичные мышцы, широчайшая мышца спины и мышцы верхней части спины.</td>
 <td>Задние мышцы бедра, бицепс, дельтовидные мышцы, предплечья и мышцы кора.</td>
 </tr>
 <tr>
 <td><strong>Отжимания на брусьях (Dips)</strong></td>
 <td>Трицепс, большая грудная мышца и передняя часть дельтовидной мышцы.</td>
 <td>Передняя зубчатая мышца, трапециевидная мышца, мышцы вращательной манжеты и мышцы кора.</td>
 </tr>
 <tr>
 <td><strong>Выпады (Walking Lunges)</strong></td>
 <td>Четырёхглавая мышца бедра, большая и средняя ягодичные мышцы.</td>
 <td>Задние мышцы бедра, приводящие мышцы бедра, икроножные мышцы и мышцы кора.</td>
 </tr>
 <tr>
 <td><strong>Подъёмы ног к перекладине (Toes to Bar)</strong></td>
 <td>Прямая мышца живота, косые мышцы живота и сгибатели тазобедренного сустава.</td>
 <td>Широчайшая мышца спины, мышцы плечевого пояса, предплечья и мышцы хвата.</td>
 </tr>
 <tr>
 <td><strong>Бёрпи с гантелями (Devil Press)</strong></td>
 <td>Ягодичные мышцы, задние и передние мышцы бедра, мышцы плеч и спины.</td>
 <td>Грудные мышцы, трицепс, трапециевидная мышца, мышцы живота, предплечья и мышцы хвата.</td>
 </tr>
 </tbody>
 </table>
 </div>

 <p><strong>Сводная оценка</strong></p>
 <p>Отдельные контрольные упражнения дополняют друг друга и дают сочетание тяговых, жимовых, приседающих, выпадовых и общих движений. Pull-Ups и Dips нагружают в основном верх тела, Walking Lunges развивают ноги, а Toes to Bar проверяет прежде всего силу и контроль середины тела. Kettlebell Squat &amp; Pull и Devil Press соединяют несколько мышечных групп в одно комплексное движение.</p>

 <p>Благодаря этой комбинации в тренировку включаются мышцы всего тела. В итоге получается более разносторонняя двигательная база, в которой развивается сила отдельных мышечных групп и их совместная работа.</p>

 <h3 id="referencne-cviky-08" class="font-headline-sm text-headline-sm uppercase">5.2 Техника упражнений</h3>

 <p>В этой части отдельные эталонные упражнения подробно разобраны с точки зрения правильной техники выполнения. Каждое описание содержит исходное положение, ход движения и условия правильного завершения повторения. К отдельным упражнениям относится и последовательность кадров одного повторения.</p>

 <div class="section-title-row">
 <h3 id="referencne-cviky-01" class="font-headline-sm text-headline-sm uppercase">5.2.1 Подтягивания (Pull-Ups)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>ВИДЕО</span>
 </div>
 <p><strong>Старт:</strong> вис прямым хватом на ширине плеч, локти полностью выпрямлены. На старте остановись на 1 секунду.<br><strong>Выполнение:</strong> подтягивание, пока подбородок не пройдёт над перекладиной.<br><strong>Конец:</strong> возврат в старт с полностью выпрямленными локтями.<br><strong>Незасчитанное повторение:</strong> рывок или раскачка.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Последовательность одного повторения Pull-Ups">
 <li><img src="/img/exercises/gold-pullup-1.png" alt="Pull-Ups, фаза 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-pullup-2.png" alt="Pull-Ups, фаза 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-pullup-3.png" alt="Pull-Ups, фаза 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Три кадра из видеопримера в приложении (ход одного повторения слева направо).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-02" class="font-headline-sm text-headline-sm uppercase">5.2.2 Присед с тягой (Kettlebell Squat &amp; Pull)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>ВИДЕО</span>
 </div>
 <p><strong>Вес:</strong> гиря 32 кг мужчины, 24 кг женщины.<br><strong>Старт:</strong> стойка, стопы на ширине плеч или чуть шире, гиря обеими руками перед телом.<br><strong>Выполнение:</strong> гиря идёт вниз, пока её дно не коснётся пола, потом тяга к середине или верхней части груди.<br><strong>Конец:</strong> гиря возвращается в старт.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Последовательность одного повторения Kettlebell Squat and Pull">
 <li><img src="/img/exercises/gold-squat-pull-1.png" alt="Kettlebell Squat &amp; Pull, фаза 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-squat-pull-2.png" alt="Kettlebell Squat &amp; Pull, фаза 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-squat-pull-3.png" alt="Kettlebell Squat &amp; Pull, фаза 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Три кадра из видеопримера в приложении (ход одного повторения слева направо).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-03" class="font-headline-sm text-headline-sm uppercase">5.2.3 Отжимания на брусьях (Dips)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>ВИДЕО</span>
 </div>
 <p><strong>Старт:</strong> вверху на брусьях, локти полностью выпрямлены.<br><strong>Выполнение:</strong> вниз до положения локтей в 90°.<br><strong>Конец:</strong> возврат в старт, вверху остановись хотя бы на 1 секунду. Ноги перед опорой рук.<br><strong>Незасчитанное повторение:</strong> мах.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Последовательность одного повторения Dips">
 <li><img src="/img/exercises/gold-dips-1.png" alt="Dips, фаза 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-dips-2.png" alt="Dips, фаза 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-dips-3.png" alt="Dips, фаза 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Три кадра из видеопримера в приложении (ход одного повторения слева направо).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-04" class="font-headline-sm text-headline-sm uppercase">5.2.4 Выпады (Walking Lunges)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>ВИДЕО</span>
 </div>
 <p><strong>Вес:</strong> штанга 50 kg мужчины, 30 kg женщины.<br><strong>Старт:</strong> стопы вместе, штанга на плечах. Судьи могут помочь поднять штангу.<br><strong>Выполнение:</strong> ходьба в выпадах со сгибом 90° в обоих коленях. Колено задней ноги при каждом повторении касается пола, иначе повторение не засчитывается.<br><strong>Конец:</strong> повторение готово, когда колени, бёдра и корпус снова полностью выпрямлены.<br>Штанга остаётся на плечах все 2 минуты, иначе упражнение заканчивается.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Последовательность одного повторения Walking Lunges">
 <li><img src="/img/exercises/gold-lunge-1.png" alt="Walking Lunges, фаза 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-lunge-2.png" alt="Walking Lunges, фаза 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-lunge-3.png" alt="Walking Lunges, фаза 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Три кадра из видеопримера в приложении (ход одного повторения слева направо).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-05" class="font-headline-sm text-headline-sm uppercase">5.2.5 Подъёмы ног к перекладине (Toes to Bar)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>ВИДЕО</span>
 </div>
 <p><strong>Старт:</strong> вис на перекладине в любом удобном хвате. Разрешён лёгкий мах.<br><strong>Выполнение:</strong> ноги идут вверх, пока оба носка одновременно не коснутся перекладины.<br><strong>Конец:</strong> пятки или колени при возврате явно проходят за вертикальную линию перекладины, потом начинается следующее повторение.<br><strong>Незасчитанное повторение:</strong> носки минуют перекладину или касаются её по отдельности; пятки или колени при возврате не проходят за перекладину. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-ttb-2026">источник</button><a class="source-pop" id="source-ttb-2026" href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer" hidden>IFBB – Официальные технические правила Fitness Challenge Gold 2026, Toes to Bar.</a></span></p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Последовательность одного повторения Toes to Bar">
 <li><img src="/img/exercises/gold-toes-to-bar-1.png" alt="Toes to Bar, фаза 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-toes-to-bar-2.png" alt="Toes to Bar, фаза 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-toes-to-bar-3.png" alt="Toes to Bar, фаза 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Три кадра из видеопримера в приложении (ход одного повторения слева направо).</figcaption>
 </figure>

 <div class="section-title-row">
 <h3 id="referencne-cviky-06" class="font-headline-sm text-headline-sm uppercase">5.2.6 Devil Press с гантелями (Devil Press)</h3>
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>ВИДЕО</span>
 </div>
 <p><strong>Вес:</strong> гантели 15 kg мужчины, 10 kg женщины.<br><strong>Старт:</strong> стойка, гантели на полу вплотную рядом со стопами.<br><strong>Выполнение:</strong> Devil Press с опорой на гантели вниз до 90°, грудь может коснуться пола. Возврат в стойку, потом тяга и жим, пока руки не выпрямлены над головой. Гантели между повторениями возвращаются на пол.<br><strong>Незасчитанное повторение:</strong> рывок гантелей или несоблюдение указаний.</p>
 <figure class="plan-exercise-figure">
 <ol class="plan-exercise-sequence" aria-label="Последовательность одного повторения Devil Press">
 <li><img src="/img/exercises/gold-devil-press-1.png" alt="Devil Press, фаза 1" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-devil-press-2.png" alt="Devil Press, фаза 2" width="360" height="640" loading="lazy" decoding="async"></li>
 <li><img src="/img/exercises/gold-devil-press-3.png" alt="Devil Press, фаза 3" width="360" height="640" loading="lazy" decoding="async"></li>
 </ol>
 <figcaption>Три кадра из видеопримера в приложении (ход одного повторения слева направо).</figcaption>
 </figure>

 <h3 id="referencne-cviky-09" class="font-headline-sm text-headline-sm uppercase">5.3 Соревновательные технические стандарты IFBB</h3>
 <p>Техническое выполнение отдельных упражнений и критерии действительного повторения исходят из официальных правил IFBB Fitness Challenge. Эти правила задают требования к начальному и конечному положению, амплитуде движения, ходу повторения и условиям, при которых повторение засчитывается или признаётся недействительным.</p>

 <p>При отработке и выполнении отдельных упражнений нужно соблюдать технические требования для каждого движения. Подробные официальные правила и технические стандарты найдёшь в документах IFBB:</p>

 <p>
 <span class="source">
 <button type="button" class="source-label" aria-expanded="false" aria-controls="source-fc-technique">официальные источники IFBB</button>
 <span class="source-pop" id="source-fc-technique" hidden>
 <a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer">Официальные технические правила Fitness Challenge Gold 2026.</a>
 <a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf" target="_blank" rel="noopener noreferrer">Официальные технические правила SpeedFIT 2026.</a>
 <a href="https://ifbb.com/rules-ifbb-fitness-challenge" target="_blank" rel="noopener noreferrer">IFBB – Rules IFBB Fitness Challenge.</a>
 </span>
 </span>
 </p>

 <p>Технические правила между упражнениями не обобщаются. На подтягиваниях и отжиманиях на брусьях требуется строго контролируемое выполнение без маха и киппинга. На остальных упражнениях действуют отдельные технические требования, например на Toes to Bar разрешён лёгкий мах или киппинг.</p>
<span id="system-preverovania-vykonnosti-sportovca-10"></span>
<h3 id="referencne-cviky-10" class="font-headline-sm text-headline-sm uppercase">5.4 Порядок упражнений в тренировочной подготовке</h3>
 <p>Порядок упражнений в тренировочной подготовке не обязан совпадать с официальным соревновательным порядком Fitness Challenge Gold. Его смена преследует три главные цели:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Улучшение результата в заключительных упражнениях:</strong> Перенося упражнения с конца на начало тренировки, мы создаём место, чтобы проработать их качественнее, без сильного влияния предыдущей усталости.</li>
 <li><strong>Распределение нагрузки на ноги:</strong> Присед с тягой и Выпады тяжёлые для ног и расхода кислорода. При 3–5 упражнениях поэтому всегда ставим только одно из них. При 4 и 5 упражнениях это второе упражнение по порядку, и они чередуются (см. 3.8.1). При шести упражнениях оба идут в соревновательном порядке.</li>
 <li><strong>Сохранение соревновательной готовности:</strong> Смена тренировочного порядка не значит смену соревновательного порядка. Цель — развивать отдельные упражнения в более качественных условиях и потом справиться с ними и в официальном соревновательном порядке.</li>
 </ul>
 
 </section>

 <section id="zaklady-pripravy" class="scroll-mt-24 flex flex-col gap-space-md">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">6. Основы спортивной тренировки и управление нагрузкой</h2>
 <p>Тренировочная программа PROFESIONÁL построена на развитии четырёх столпов физической формы: силы, силовой выносливости, скорости и динамики и кондиционной выносливости. Их развитие требует регулярной тренировки, посильной нагрузки и достаточного места на восстановление.</p>
 <p>Эта глава объясняет базовые принципы, по которым тренировка собрана и ведётся. Конкретные методы, упражнения и дозировка отдельных столпов — в методике столпов. Распределение тренировок в подготовке — в плане.</p>

<h3 id="zaklady-pripravy-01" class="font-headline-sm text-headline-sm uppercase">6.1 Базовые принципы спортивной тренировки</h3>
 <p>Тренировка имеет смысл, когда у каждой её части ясная цель. Не каждая тренировка должна сразу улучшить результат в конкретном упражнении. Одни занятия развивают форму, другие помогают держать регулярность, справиться с общей нагрузкой или поддержать восстановление.</p>
 <p>При сборке тренировки действуют несколько базовых принципов:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Специфичность:</strong> Ты тренируешь прежде всего те движения и способности, которые нужны тебе в спортивном результате. Поэтому подготовка к Fitness Challenge должна содержать в основном сами соревновательные упражнения и похожие двигательные задачи.</li>
 <li><strong>Постепенное повышение нагрузки:</strong> Чтобы форма могла расти, тренировка должна постепенно давать посильный вызов. Сложность можно менять, например, нагрузкой, числом повторений, объёмом работы или длиной отдыха.</li>
 <li><strong>Индивидуализация:</strong> Одна и та же тренировка не обязана быть одинаково тяжёлой для всех. Дозировка поэтому исходит из текущей формы и способностей спортсмена.</li>
 <li><strong>Регулярность и восстановление:</strong> Результаты строятся надолго. Регулярную тренировку нужно уравновешивать отдыхом, чтобы следующие занятия проходили без лишнего накопления усталости.</li>
 </ul>
 <p>Эти принципы дополняют друг друга. Цель — не пройти как можно больше тренировок, а создать такую нагрузку, которую ты можешь качественно выдерживать и постепенно на ней строить.</p>
 
<h3 id="zaklady-pripravy-02" class="font-headline-sm text-headline-sm uppercase">6.2 Адаптация организма к тренировке</h3>
 <p>Тренировка — это стимул, на который организм отвечает. Если посильная нагрузка регулярно повторяется и у спортсмена хватает времени на восстановление, его способность справляться с данной двигательной задачей может постепенно расти.</p>
 <p>Само прохождение тяжёлой тренировки ещё не значит, что форма автоматически выросла. Решает то, как организм справляется с повторной нагрузкой на более длинном отрезке.</p>
 <p>Поэтому важно следить не только за результатами отдельных тренировок, но и за их развитием. Если при сопоставимых условиях растут число повторений, выдержанная нагрузка или качество выполнения, это может быть знаком положительного развития формы.</p>
 <p>Если же усталость долго копится и результат ухудшается, нужно пересмотреть общую тренировочную нагрузку и место на восстановление.</p>
 <p>В программе PROFESIONÁL поэтому тренировочные результаты записываются и оцениваются в связи с дальнейшей подготовкой. Отдельный слабый или сильный результат сам по себе ещё не значит долгосрочную смену формы.</p>
 
<h3 id="zaklady-pripravy-04" class="font-headline-sm text-headline-sm uppercase">6.3 Тренировочная нагрузка и её управление</h3>
 <p>Тренировочная нагрузка показывает, сколько работы спортсмен сделает на тренировке и насколько эта работа для него тяжёлая. При оценке нужно различать запланированную нагрузку и то, что спортсмен реально выдержал.</p>
 <p>На практике смотрят в основном эти параметры:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Интенсивность</strong> показывает сложность выполняемой работы. В силовой тренировке её можно выразить используемым весом, в интервалах — например скоростью или усилием.</li>
 <li><strong>Объём</strong> это общее количество выполненной работы. Его можно выразить числом подходов, повторений, временем работы или числом пройденных отрезков.</li>
 <li><strong>Частота</strong> задаёт, как часто повторяется тренировка или конкретный вид нагрузки.</li>
 <li><strong>Отдых</strong> это время на восстановление между подходами, интервалами или тренировочными занятиями.</li>
 <li><strong>Плотность тренировки</strong> показывает соотношение времени работы и отдыха. При том же объёме более короткий отдых может сделать тренировку тяжелее.</li>
 </ul>
 <p>Эти параметры связаны. Если ты увеличишь объём работы и одновременно сократишь отдых, тренировка станет тяжелее, даже если используемый вес останется тем же.</p>
 <p>При оценке тренировки поэтому мало смотреть только на одну цифру. Важно смотреть на всю выполненную работу и на то, как спортсмен её выдержал.</p>
 
<span id="zaklady-pripravy-08"></span>
 <p>Интенсивность, объём, частота и отдых задают, какую нагрузку ты будешь выдерживать в подготовке. Их настройка должна соответствовать цели конкретной тренировки и твоей текущей форме.</p>
 <p>При развитии силы решающими могут быть используемый вес и качество отдельных повторений. При силовой выносливости большую роль играют и число повторений, и способность держать их в повторных подходах. В кондиционной тренировке меняются в основном длина рабочих отрезков, их интенсивность и время на отдых.</p>
 <p>Поэтому не стоит оценивать сложность тренировки только по тому, сколько килограммов ты поднимаешь или сколько повторений делаешь. Одно и то же число повторений может быть разной нагрузкой в зависимости от темпа, техники, пауз и общего контекста тренировки.</p>
 <p>Конкретная настройка этих параметров для отдельных столпов — в методике столпов. Их распределение в тренировочной неделе — часть плана.</p>
<span id="zaklady-pripravy-03"></span>
 
<h3 id="silova-priprava-05" class="font-headline-sm text-headline-sm uppercase">6.4 RIR и RPE – управление интенсивностью</h3>
 <p>На тренировке не всегда можно вести интенсивность только по весу или числу повторений. Важно и то, насколько тяжёлым было выполнение подхода и сколько запаса у спортсмена осталось.</p>
 <p>Для этого используют два обозначения: RIR и RPE.</p>
 <p><strong>RIR (Repetitions in Reserve)</strong> показывает число следующих технически правильных повторений, которые ты ещё смог бы сделать после конца подхода.</p>
 <p>Примеры:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>RIR 2:</strong> После конца подхода ты справился бы ещё примерно с двумя повторениями.</li>
 <li><strong>RIR 1:</strong> У тебя осталось бы ещё одно повторение.</li>
 <li><strong>RIR 0:</strong> Следующее технически правильное повторение ты уже не сделаешь.</li>
 </ul>
 <p><strong>RPE (Rate of Perceived Exertion)</strong> показывает субъективно ощущаемую сложность выполненной работы. Его используют для оценки сложности подхода, тренировочного блока или всего занятия. При каждой оценке должно быть ясно, что именно ты сейчас оцениваешь.</p>
 <p>RPE даётся по шкале 1–10. 10 — максимальное усилие. Ориентир: RPE 10 = RIR 0, RPE 9 = RIR 1, RPE 8 = RIR 2 и RPE 5 = RIR 5. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-zourdos-rpe">источник</button><a class="source-pop" id="source-zourdos-rpe" href="https://pubmed.ncbi.nlm.nih.gov/26049792/" target="_blank" rel="noopener noreferrer" hidden>Zourdos et al. (2016). Novel Resistance Training–Specific Rating of Perceived Exertion Scale Measuring Repetitions in Reserve. J Strength Cond Res, 30(1), 267–275.</a></span></p>
 <p>RIR и RPE помогают лучше подстроить тренировку под текущую форму. Одна и та же предписанная нагрузка ведь не обязана каждый день быть одинаково тяжёлой.</p>
 <p>В программе PROFESIONÁL эти показатели используют по характеру конкретной тренировки. Их практическое применение в отдельных методах — в методике столпов.</p>
 
<h3 id="zaklady-pripravy-05" class="font-headline-sm text-headline-sm uppercase">6.5 Энергетические требования Fitness Challenge – краткий обзор</h3>
 <p>Gold — это повторная интенсивная нагрузка: шесть двухминутных отрезков работы и пять двухминутных отдыхов, вместе примерно 22 минуты. SpeedFIT — короткий интенсивный результат длиной примерно 1–2 минуты. Долю отдельных энергетических систем здесь не разбираем.</p>
<span id="zaklady-pripravy-06"></span>
<span id="zaklady-pripravy-07"></span>

 </section>

 <section id="styri-piliere" class="scroll-mt-24 flex flex-col gap-space-md">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">7. Четыре главных столпа тренировочной программы</h2>
<h3 id="silova-priprava" class="font-headline-sm text-headline-sm uppercase">7.1 Сила – методика и тренировочное применение</h3>

<p>RIR и RPE как способ управления интенсивностью — в основах тренировки. Связь максимальной силы и силовой выносливости не повторяется в каждом столпе.</p>
<h3 id="silova-priprava-01" class="font-headline-sm text-headline-sm uppercase">7.1.1 Основы силовой тренировки</h3>
 <p>Сила — это способность развить как можно большее усилие против сопротивления. В Fitness Challenge она нужна тебе в каждом упражнении, не только в тех с нагрузкой. Более сильный спортсмен делает то же повторение с меньшей долей своего максимума, поэтому усталость у него копится медленнее. Сила поэтому поддерживает и силовую выносливость.</p>
 <p>Силовая тренировка в программе короткая и тяжёлая. Мало повторений, длинный отдых и точная техника. Цель — не вымотаться, а качественно поднять как можно больше. Первые улучшения идут в основном в нервной системе: лучшее включение мышечных волокон и координация. Поэтому сила растёт и без большого прироста мышц.</p>
 
<h3 id="silova-priprava-02" class="font-headline-sm text-headline-sm uppercase">7.1.2 Максимальная и относительная сила</h3>
 <p>Стартовый вес в приложении — 80 % оценочного максимума (1RM) в каждом упражнении. Оценку 1RM считают из входного силового теста. На подтягиваниях и отжиманиях на брусьях 80 % считают от общего веса (тело + нагрузка), и в план идёт только дополнительный вес. Результат округляют до ближайшего разрешённого диска: подтягивания и отжимания на брусьях шагом 1,25 kg, становая тяга и присед шагом 2,5 kg. Когда сырое значение падает ровно между двумя дисками, берут меньший.</p>
 
<h3 id="silova-priprava-03" class="font-headline-sm text-headline-sm uppercase">7.1.3 Методы силовой тренировки</h3>
 <p>Программа использует один базовый метод: один и тот же вес во всех подходах. У тебя 3 упражнения, 3–5 подходов, 3–5 повторений и отдых 3 минуты. Это просто, хорошо отслеживается, и ты быстро видишь, растёшь ли ты.</p>
 <p>Когда вес держать и когда добавлять:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Если ты выдержишь все подходы и все повторения технически чисто и у тебя остаётся запас (RIR 2 и больше), на следующей неделе добавь шаг.</li>
 <li>Если в каком-то подходе ты не дойдёшь до 3 повторений или сломается техника, на следующей неделе останься на том же весе.</li>
 <li>Если это случится два раза подряд, снизь вес на один шаг.</li>
 </ul>
 <p>Подтягивания и отжимания на брусьях с нагрузкой делаешь как на соревновании: без маха, с полной амплитудой. На становой тяге или приседе держи нейтральную спину.</p>
 <p>80 % — это старт. Первые недели легче, чтобы ты отработал технику. Вес растёт, пока ты не выйдешь в зону 3–5RM (примерно 87–93 % 1RM).</p>

<h3 id="silova-priprava-04" class="font-headline-sm text-headline-sm uppercase">7.1.4 Тренировочные параметры и дозировка</h3>
 <p>Три упражнения, 3–5 подходов, 3–5 повторений, отдых 3 минуты. Стартовый вес — 80 % оценочного 1RM. Подтягивания и отжимания на брусьях округляют до 1,25 kg, становую тягу до 2,5 kg. Оценочные максимумы и массу тела ты вводишь на экране «Персональный план».</p>
 
<h3 id="silova-priprava-06" class="font-headline-sm text-headline-sm uppercase">7.1.5 Выбор и цель дополнительных силовых упражнений</h3>
 <p>В силовой тренировке три упражнения: подтягивания с нагрузкой, отжимания на брусьях с нагрузкой и становая тяга. Вместо становой тяги может идти присед, по направленности программы. Оба идут шагом 2,5 kg. Дополнительные упражнения (приложение C) ты используешь только в силовой фазе при подготовке на 4 и больше месяцев.</p>

<h3 id="silova-priprava-07" class="font-headline-sm text-headline-sm uppercase">7.1.6 Прогрессия и развитие силы</h3>
 <p>Пример, как вес растёт за 8 недель, при массе тела 80 kg и оценочном 1RM 40 kg (подтягивания, дополнительный), 80 kg (отжимания на брусьях, дополнительный) и 180 kg (становая тяга). Подтягивание начинается на 16,25 kg и шагом 1,25 kg в неделю заканчивается на 25 kg. Отжимание на брусьях начинается на 47,5 kg и шагом 2,5 kg в неделю заканчивается на 65 kg. Становая тяга начинается на 145 kg и шагом 2,5 kg в неделю заканчивается на 162,5 kg. Шаг — 1,25–2,5 kg. Шаг 1,25 kg только на подтягиваниях и отжиманиях на брусьях. Становая тяга и присед идут шагом 2,5 kg. Вес ты добавляешь только тогда, когда выдержишь все подходы технически чисто (см. 7.1.3).</p>
 
<h3 id="silova-vytrvalost" class="font-headline-sm text-headline-sm uppercase">7.2 Силовая выносливость – методика и тренировочное применение</h3>

<span id="silova-vytrvalost-02"></span>

<p>EMOM — конкретный метод силовой выносливости. Его дозировка и модуль в приложении ниже в этом столпе. Кондиционные интервалы на велосипеде и гребле относятся к кондиционной выносливости, не сюда.</p>
 <p>Силовая выносливость — это способность повторять силовую работу и при растущей усталости. В Gold это самый важный столп: на каждой станции у тебя 2 минуты, и решает число действительных повторений. Её развивают в двух видах: как объём в коротких блоках (EMOM) и как симуляцию всего соревновательного режима.</p>
 
<h3 id="silova-vytrvalost-01" class="font-headline-sm text-headline-sm uppercase">7.2.1 Основы силовой выносливости</h3>
 <p>Силовая выносливость зависит от силы, от способности терпеть усталость и от эффективности движения. Чем лучше техника, тем меньше энергии ты тратишь на одно повторение. Поэтому всегда работают с тем же выполнением, которое засчитал бы судья.</p>
 <p>Важно отличить максимум и рабочее значение. Тест покажет, сколько ты можешь за минуту. В тренировку идёт только доля (делишь на 3 или 4), чтобы ты мог держать качество снова и снова.</p>
 
<h3 id="silova-vytrvalost-03" class="font-headline-sm text-headline-sm uppercase">7.2.2 Методы развития силовой выносливости</h3>
 <p>Программа использует два метода:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>EMOM</strong>. В начале каждой минуты ты делаешь фиксированное число повторений, а остаток минуты отдыхаешь. Развивает объём и удержание техники при усталости.</li>
 <li><strong>Симуляция Gold</strong>. Постепенно 3–6 упражнений и время работы и отдыха от 1:00 / 1:00 до 2:00 / 2:00. Развивает переход между упражнениями, работу со временем и pacing.</li>
 </ul>
 <p>Оба метода дополняют друг друга: EMOM строит объём, симуляция учит показать результат в соревновательном формате.</p>
 
<h3 id="silova-vytrvalost-04" class="font-headline-sm text-headline-sm uppercase">7.2.3 Интервальная и повторная нагрузка</h3>
 <p>Повторная силовая работа по минутам — это EMOM. Кондиционные интервалы на велосипеде и гребле относятся к кондиционной выносливости.</p>
 
<h3 id="silova-vytrvalost-05" class="font-headline-sm text-headline-sm uppercase">7.2.4 EMOM – методика</h3>
 <article id="emom" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="flex flex-wrap items-center gap-space-sm">
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>EMOM</span>
 </div>
 <p>Вторая тренировка в цикле. EMOM значит, что в начале каждой минуты ты делаешь фиксированное число повторений, а остаток минуты отдыхаешь. Каждое из шести упражнений идёт в отдельном блоке: в начале подготовки 5 минут, в конце до 10. Порядок: подтягивания, Devil Press с гантелями, отжимания на брусьях, подъёмы ног к перекладине, присед с тягой к груди, выпады. Нагрузка та же, что на соревновании. После EMOM идут 30 минут интервалов.</p>
 </article>

<h3 id="silova-vytrvalost-06" class="font-headline-sm text-headline-sm uppercase">7.2.5 Прогрессия силовой выносливости</h3>
 <p>В EMOM растут две вещи: длина блока на упражнение (с 5 до 10 минут) и число повторений в минуте. На подтягиваниях на следующей тренировке число удержи или добавь 1. Второй путь роста — симуляция, в которой прибавляются упражнения и время.</p>

<h3 id="dynamika-vybuchnost" class="font-headline-sm text-headline-sm uppercase">7.3 Скорость и динамика – методика и тренировочное применение</h3>

<p>Взрывная сила, плиометрия и динамическое выполнение эталонных движений относятся к этому столпу. Это не отдельный главный столп.</p>
 <p>Скорость и динамика — это способность выполнить движение живо и с большой силой за короткое время. В SpeedFIT решает время прохождения трёх станций. В Gold это помогает на упражнениях с динамическим элементом, в основном на Devil Press и Toes to Bar. Взрывная сила и плиометрия относятся сюда.</p>
 
<h3 id="dynamika-vybuchnost-01" class="font-headline-sm text-headline-sm uppercase">7.3.1 Основы динамики и взрывной силы</h3>
 <p>Взрывная сила — это способность развить большую силу за короткое время. Она зависит от силы, но и от скорости включения мышц. Поэтому её развивают только когда ты свежий, с малым числом повторений и полным усилием. В плане два таких места: короткая активация в начале дня 1 и SpeedFIT сразу после силовой тренировки. После силы ты ещё свежий, поэтому это единственное место, где делают SpeedFIT. На утомляющих тренировках (Gold, EMOM) SpeedFIT не делают.</p>
 <p>Правило: чем выше скорость, тем короче подход и длиннее отдых. Если ты замедлишься, подход заканчивается.</p>

<h3 id="dynamika-vybuchnost-02" class="font-headline-sm text-headline-sm uppercase">7.3.2 Методы развития взрывной силы</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Динамическое намерение:</strong> даже при более лёгкой нагрузке ты стараешься выполнить движение как можно быстрее (но с техникой).</li>
 <li><strong>Плиометрия:</strong> прыжки и отскоки, которые используют быстрое растяжение и сокращение мышцы (7.3.3).</li>
 <li><strong>Броски и махи:</strong> бросок мяча, kettlebell swing, где нагрузку разгоняют.</li>
 <li><strong>Быстрое повторение с паузой:</strong> несколько повторений, потом длинный отдых, чтобы ты мог сделать каждое на полной скорости.</li>
 </ul>
 
<h3 id="dynamika-vybuchnost-03" class="font-headline-sm text-headline-sm uppercase">7.3.3 Плиометрическая тренировка</h3>
 <p>Плиометрия — это прыжки и отскоки: присед с выпрыгиванием, прыжок на тумбу, прыжок в длину с места, бросок медбола, kettlebell swing. В план её не ставят отдельным днём, чтобы не сломать шестидневный цикл. Её делают как короткую активацию в начале дня 1, перед силой, когда ты ещё не нагружен.</p>
 <p>Дозировка: 2–3 подхода по 3–5 повторений, отдых 1–2 минуты между подходами. Ты прыгаешь только в хорошей технике и мягко приземляешься. Если у тебя болят суставы или ты очень устал, пропусти это.</p>
 
<h3 id="dynamika-vybuchnost-04" class="font-headline-sm text-headline-sm uppercase">7.3.4 Скоростная и ускоряющая подготовка</h3>
 <p>Ускорение — это разгон и способность быстро набирать скорость. Его тренируют короткими стартами на велосипеде, гребном тренажёре или бегом, примерно 5–10 секунд на максимум и с полным восстановлением. Спринт после силы (15 минут) в дне 1 — кондиционный интервал и относится к кондиционной выносливости. Сюда относятся только короткие старты в активации, если ты их поставишь.</p>
 
<h3 id="dynamika-vybuchnost-05" class="font-headline-sm text-headline-sm uppercase">7.3.5 Динамическое выполнение эталонных движений</h3>
 <p>Соревновательные правила ограничивают, где движение может быть динамическим:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Pull-Ups и Dips:</strong> строго, без маха и киппинга. Динамика — только быстрый и контролируемый подъём вверх. Вниз движение идёт контролируемо.</li>
 <li><strong>Devil Press:</strong> быстрое разгибание бёдер при выносе гантелей. Рывок не засчитывается, поэтому взрывная сила должна идти из ног и корпуса, не из маха.</li>
 <li><strong>Kettlebell Squat &amp; Pull:</strong> быстрый возврат из приседа, тяга плавная.</li>
 <li><strong>Toes to Bar:</strong> разрешён лёгкий мах или киппинг, так что здесь можно использовать ритм тела.</li>
 <li><strong>Walking Lunges:</strong> ровная каденция. Штанга остаётся все 2 минуты на плечах, поэтому здесь решает стабильный ритм, не взрывная сила.</li>
 </ul>
 
<h3 id="dynamika-vybuchnost-06" class="font-headline-sm text-headline-sm uppercase">7.3.6 Прогрессия скорости и динамики</h3>
 <p>Число в таблице — это число повторений на каждой из трёх станций (Devil Press, подтягивания, выпады) в данной попытке. Одно и то же число идёт на всех трёх. Между попытками отдых 3–5 минут. В начале подготовки числа в попытках 1 / 2 / 3 равны 6 / 5 / 4. В конце подготовки они 10 / 8 / 5. Числа на промежуточные недели покажет твой персональный план.</p>
 
<h3 id="kondicna-priprava" class="font-headline-sm text-headline-sm uppercase">7.4 Кондиционная выносливость – методика и тренировочное применение</h3>

<p>Краткий каркас энергетических требований — в основах тренировки. Сюда относится практическое управление кондиционной работой.</p>
<h3 id="kondicna-priprava-01" class="font-headline-sm text-headline-sm uppercase">7.4.1 Основы кондиционной подготовки</h3>
 <p>Кондиционная работа идёт на велосипеде или гребном тренажёре. Есть три вида: спринты после силы, темп после EMOM и лёгкое кардио. У первых двух есть прогресс, у лёгкого кардио нет.</p>

<h3 id="kondicna-priprava-02" class="font-headline-sm text-headline-sm uppercase">7.4.2 Аэробная тренировка</h3>
 <article id="kardio" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <p>Активное движение — лёгкий блок около 30 минут (разминка, мобильность, активация, растяжка). Лёгкое кардио — 30–60 минут во второй сердечной зоне, до активного движения или после него. В приложении это тип Light cardio, и прогресс у него не отслеживают. Вторая зона — ориентир: темп, при котором ты дышишь спокойно и можешь говорить целыми фразами (примерно 60–70 % максимального пульса).</p>
 </article>

<h3 id="kondicna-priprava-03" class="font-headline-sm text-headline-sm uppercase">7.4.3 Анаэробная ёмкость и энергетические системы</h3>
 <p>Дозировка максимального спринта и работы на 70–80 процентов — в интервальной тренировке. Физиологическую долю энергетических систем здесь не разбираем.</p>
 
<h3 id="kondicna-priprava-04" class="font-headline-sm text-headline-sm uppercase">7.4.4 Интервальная тренировка</h3>
 <p>Спринты ты идёшь в дне 1 после силы и SpeedFIT, когда у тебя ещё хватает сил на качественный спринт. Они длятся 15 минут: спринт около 10 секунд на максимум, а остаток окна ты отдыхаешь. Окно сокращается с 3:00 до 2:00, спринт остаётся тем же. Считают только целые окна. В дни с тяжёлой становой тягой лучше велосипед, чем гребной тренажёр. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Спринтовые интервалы</span></p>
 <p>После EMOM идут 30 минут среднетяжёлых интервалов: 15–30 секунд на 70–80 % твоего максимального усилия (ориентир RPE 7–8), не спринт до отказа. Сначала ты удлиняешь работу, потом сокращаешь окно. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Темп 70–80 %</span></p>

<h3 id="kondicna-priprava-05" class="font-headline-sm text-headline-sm uppercase">7.4.5 Управление кондиционной нагрузкой</h3>
 <p>После силы сокращается отдых. После EMOM сначала удлиняют работу, потом сокращают окно. У лёгкого кардио прогресса нет. Цифры на каждую неделю покажет твой персональный план.</p>
 
<h3 id="kondicna-priprava-06" class="font-headline-sm text-headline-sm uppercase">7.4.6 Отдых между повторными отрезками работы</h3>
 <p>Отдых между отрезками — остаток окна: на спринте почти всё окно, на темпе окно минус работа. С прогрессом окно сокращается, а с ним и отдых. Лёгкое кардио отдыхом не управляют.</p>

<h3 id="styri-piliere-05" class="font-headline-sm text-headline-sm uppercase">7.5 Взаимная связка четырёх столпов</h3>
<p>Четыре столпа в цикле дополняют друг друга. День 1 развивает силу, скорость и динамику (SpeedFIT) и анаэробную ёмкость (спринты). День 2 развивает силовую и кондиционную выносливость (EMOM и темп). День 3 — восстановление и аэробная база. День 4 соединит все четыре столпа в симуляции.</p>
 <details class="plan-fold">
 <summary><span class="plan-fold-tag">Эталонная таблица</span>Обзор типов работы</summary>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Работа</th>
 <th>Чем развивается</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Сила</td>
 <td>Три упражнения, 3–5 подходов, 3–5 повторений, нагрузка 80 % оценочного 1RM. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Силовая тренировка</span></td>
 </tr>
 <tr>
 <td>Симуляция</td>
 <td>Число упражнений растёт с 3 до 6. Время работы и отдыха идёт от 1:00 / 1:00 до 2:00 / 2:00. Повторения ты запишешь сам. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Gold</span></td>
 </tr>
 <tr>
 <td>EMOM</td>
 <td>Упражнения прибавляются как в симуляции. В начале 5 минут на упражнение, в конце до 10. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>EMOM</span></td>
 </tr>
 <tr>
 <td>Спринт после силы</td>
 <td>15 минут. Спринт около 10 секунд на максимум, отдых до конца окна. Окно сокращается с 3:00 до 2:00. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Спринтовые интервалы</span></td>
 </tr>
 <tr>
 <td>Темп после EMOM</td>
 <td>30 минут. 15–30 секунд на 70–80 % максимума, не спринт до отказа. Сначала удлиняют работу, потом сокращают окно. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Темп 70–80 %</span></td>
 </tr>
 <tr>
 <td>Активное движение и лёгкое кардио</td>
 <td>Разминка, мобилизация, активация и растяжка, около 30 минут, и 30–60 минут во второй сердечной зоне. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Лёгкое кардио</span></td>
 </tr>
 </tbody>
 </table>
 </div>
 </details>
<h3 id="styri-piliere-06" class="font-headline-sm text-headline-sm uppercase">7.6 Тренировочные модули приложения</h3>

<p>Четыре столпа — это физические способности. Тренировочные модули СИЛА, EMOM, SpeedFIT и Cardio — практические формы в приложении. Неверно, что один модуль принадлежит ровно одному столпу. Дозировка EMOM — в 7.2.4, SpeedFIT — в 7.3.6 и 7.6.3, кондиционные интервалы и лёгкое кардио — в 7.4. Веса для силового модуля приложение считает из заданных максимумов.</p>
<h3 id="silova-priprava-08" class="font-headline-sm text-headline-sm uppercase">7.6.1 СИЛА</h3>
 <article id="sila" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="flex flex-wrap items-center gap-space-sm">
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>Силовая тренировка</span>
 </div>
 </article>
 
<h3 id="silova-vytrvalost-07" class="font-headline-sm text-headline-sm uppercase">7.6.2 EMOM</h3>
 <p>Модуль EMOM ты запускаешь жёлтой меткой. Приложение ведёт тебя минута за минутой: в начале минуты показывает упражнение и число повторений, остаток минуты ты отдыхаешь, а после блока записываешь результат.</p>

<h3 id="dynamika-vybuchnost-07" class="font-headline-sm text-headline-sm uppercase">7.6.3 SpeedFIT</h3>
 <article id="speedfit" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <div class="flex flex-wrap items-center gap-space-sm">
 <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>SpeedFIT</span>
 </div>
 <p>Три попытки, между ними отдых 3–5 минут. На каждой станции (Devil Press, подтягивания, выпады) числа в попытках 1 / 2 / 3 в начале подготовки 6 / 5 / 4. В конце подготовки они 10 / 8 / 5. Числа на промежуточные недели покажет твой персональный план.</p>
 </article>
 
<h3 id="kondicna-priprava-07" class="font-headline-sm text-headline-sm uppercase">7.6.4 Cardio</h3>
 <p>У модуля Cardio три типа: спринтовые интервалы (после силы), среднетяжёлые интервалы (после EMOM) и Light cardio. У первых двух есть прогресс и график, у Light cardio нет.</p>

</section>

 <section id="podporna-priprava" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">8. Структура тренировочного занятия</h2>
 <p>Эта глава говорит об одном тренировочном занятии: как его подготовить и как закрыть. Расписание недели — в плане. Восстановление между днями — в конце документа. Мобильность, стабильность и компенсационные упражнения не гарантия, что травмы не будет.</p>
 <span id="mobilita-prevencia"></span>

<span id="rozcvička-priprava"></span>

<h3 id="rozcvička-priprava-01" class="font-headline-sm text-headline-sm uppercase">8.1 Цель и принципы разминки</h3>
 <p>Разминка подготовит тело и голову к работе. Поднимет температуру мышц, улучшит подвижность суставов, включит мышцы, которые тебе понадобятся, и отработает движение при низкой нагрузке. Принципы:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>постепенно от лёгкого к более тяжёлому,</li>
 <li>от общего к специфическому,</li>
 <li>никогда не до усталости,</li>
 <li>содержание по дню: перед силой другая, чем перед EMOM.</li>
 </ul>
 <p>Разминка не гарантия, что ты не травмируешься. Она только снижает лишний риск.</p>
 
<h3 id="rozcvička-priprava-02" class="font-headline-sm text-headline-sm uppercase">8.2 Общая и специфическая разминка</h3>
 <article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
 <p>Лёгкий блок активного движения — это разминка, мобилизация, активация и растяжка, около 30 минут.</p>
 </article>

<h3 id="rozcvička-priprava-03" class="font-headline-sm text-headline-sm uppercase">8.2.1 Специфическая разминка</h3>
 <p>Специфическая разминка использует движения сегодняшней тренировки при низкой нагрузке и волнами:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Пустые или лёгкие повторения упражнения (напр. подтягивание без нагрузки, присед только со штангой).</li>
 <li>Постепенное повышение веса перед рабочими подходами (напр. 40 %, 60 %, 80 % рабочего веса, 2–3 повторения).</li>
 <li>Проверка технического критерия (амплитуда, остановка в старте).</li>
 </ul>
 <p>Перед EMOM и симуляцией хватит 2–3 минут лёгкой работы на каждом упражнении, которое будет в порядке.</p>
 
<h3 id="rozcvička-priprava-04" class="font-headline-sm text-headline-sm uppercase">8.3 Подготовка к Fitness Challenge</h3>
 <p>Перед симуляцией и тестом:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>все снаряды готовы и имеют правильный вес (kettlebell 32/24 kg, штанга на выпады 50/30 kg, гантели 15/10 kg, диск 10 kg на Toes to Bar),</li>
 <li>порядок станций тот же, что в плане,</li>
 <li>разминка длится достаточно долго для разогрева, но не нагружает; самые последние лёгкие повторения близко к старту,</li>
 <li>еду и питьё ты пробуешь на тренировке, не впервые в день соревнования,</li>
 <li>минимум за день до теста ты не делаешь тяжёлую тренировку.</li>
 </ul>
 
<h3 id="mobilita-prevencia-01" class="font-headline-sm text-headline-sm uppercase">8.4 Мобильность, гибкость и стабильность</h3>
 <p>Мобильность — это амплитуда движения в суставе, которую ты можешь активно использовать. Гибкость — пассивная длина мышцы. Стабильность — способность держать положение под нагрузкой. Для Fitness Challenge тебе нужны в основном:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>плечи (вис, жим над головой),</li>
 <li>грудной отдел позвоночника (Toes to Bar, Devil Press),</li>
 <li>бёдра и голеностопы (присед, выпады),</li>
 <li>запястья и хват.</li>
 </ul>
 <p>Короткой мобильности перед тренировкой и более длинной в дни 3 и 6 (активное движение) хватит. Stretching — не цель сам по себе.</p>
 
<h3 id="mobilita-prevencia-05" class="font-headline-sm text-headline-sm uppercase">8.4.1 Мобильность и стабильность на эталонных упражнениях</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Упражнение</th>
 <th>Что должно работать</th>
 <th>Что подготовить</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Pull-Ups</td>
 <td>полный вис, движение лопатки</td>
 <td>плечи, хват, широчайшая мышца спины</td>
 </tr>
 <tr>
 <td>Присед и тяга</td>
 <td>глубокий присед, ровная спина</td>
 <td>голеностопы, бёдра, спина</td>
 </tr>
 <tr>
 <td>Dips</td>
 <td>плечи в разгибании</td>
 <td>передняя сторона плеча, лопатки</td>
 </tr>
 <tr>
 <td>Выпады</td>
 <td>глубокий выпад, стабильность колена</td>
 <td>сгибатели бедра, голеностоп, ягодичные мышцы</td>
 </tr>
 <tr>
 <td>Носки к перекладине</td>
 <td>вис, сгибание бедра, контроль корпуса</td>
 <td>грудной отдел позвоночника, мышцы живота, хват</td>
 </tr>
 <tr>
 <td>Бёрпи и жим с гантелями</td>
 <td>жим над головой, тазобедренный шарнир</td>
 <td>плечи, запястья, бёдра</td>
 </tr>
 </tbody>
 </table>
 </div>
 
<h3 id="mobilita-prevencia-02" class="font-headline-sm text-headline-sm uppercase">8.4.2 Стабильность и координация</h3>
 <p>Стабильность корпуса значит держать тело жёстким, пока двигаются конечности. Координация — это правильный тайминг движений. Тренируешь их так: на тяжёлых упражнениях плотно дышишь и напрягаешь корпус (брюшной корсет), а на Devil Press и Toes to Bar отрабатываешь ритм с низкой нагрузкой. Односторонние упражнения (выпад, шаги на ступеньку) ещё улучшают стабильность колена и бедра.</p>
 
<h3 id="mobilita-prevencia-04" class="font-headline-sm text-headline-sm uppercase">8.5 Активация, координация и компенсаторные упражнения</h3>
 <p>Активационные и компенсаторные упражнения бери как дополнение к разминке, особенно при слабом звене (плечи, бёдра, голеностопы). Хватит 5–10 минут лёгкой нагрузки без усталости. Каталог дополнительных упражнений — в приложении C.</p>

<h3 id="rozcvička-priprava-05" class="font-headline-sm text-headline-sm uppercase">8.6 Заключительная часть тренировки</h3>
 <p>Заминка длится 5–10 минут:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>лёгкая ходьба или медленный темп, пока дыхание не успокоится,</li>
 <li>пара спокойных вдохов и выдохов,</li>
 <li>лёгкая мобильность нагруженных зон,</li>
 <li>запись результата и ощущение от тренировки (RPE),</li>
 <li>питьё и еда по приложению D.</li>
 </ul>
 
 
<h3 id="mobilita-prevencia-03" class="font-headline-sm text-headline-sm uppercase">8.7 Правила безопасности и ограничения компенсаторных упражнений</h3>

<p>Эта часть не говорит, что программа гарантирует предотвращение травм. Компенсаторные упражнения и техника эталонных упражнений снижают лишний риск только в том объёме, в котором они описаны. Медицинское предупреждение — во введении.</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>Никогда не жертвуй техникой ради числа повторений.</li>
 <li>При острой боли, головокружении, тошноте или онемении закончи тренировку (см. 1.5).</li>
 <li>Повышай нагрузку маленькими шагами по плану.</li>
 <li>На тяжёлых упражнениях (становая тяга, присед, выпады со штангой) имей страховку или стойку.</li>
 <li>При болезни с температурой не тестируйся и не тренируйся интенсивно.</li>
 <li>Постепенно привыкай к турнику и брусьям, чтобы не повредить ладони.</li>
 <li>Компенсаторные упражнения — дополнение, они не заменяют медицинский осмотр.</li>
 </ul>
 
 </section>

 <section id="progres-vyhodnotenie" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">9. Восстановление и отслеживание прогресса</h2>
<span id="regeneracia-unava"></span>
<p>Восстановление и отслеживание прогресса в одной главе, потому что оба относятся к тому, что идёт после тренировки. Как менять план — в главе 3. Здесь смотришь, нужна ли правка и по каким результатам.</p>
<h3 id="regeneracia-unava-01" class="font-headline-sm text-headline-sm uppercase">9.1 Основы восстановления</h3>
 <p>Тренировка — это стимул. Тело становится лучше, когда есть время восстановиться. Восстановление идёт между подходами, между тренировками и между фазами. Самое важное — сон, еда, вода, адекватная нагрузка и низкий стресс. Средства восстановления (массаж, лёгкое кардио) помогают, но сон не заменят.</p>
 
<h3 id="regeneracia-unava-02" class="font-headline-sm text-headline-sm uppercase">9.2 Сон и отдых</h3>
 <p>Большинству взрослых нужно хотя бы 7 часов сна. Помогают регулярное время, тёмная и прохладная комната, меньше экранов перед сном и кофеин скорее днём. Если ты хронически мало спишь, падают и результат, и восстановление, и это нельзя заменить тренировкой. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-watson-sleep">источник</button><a class="source-pop" id="source-watson-sleep" href="https://doi.org/10.5665/sleep.4716" target="_blank" rel="noopener noreferrer" hidden>Watson et al. (2015). Recommended Amount of Sleep for a Healthy Adult: A Joint Consensus Statement of the American Academy of Sleep Medicine and Sleep Research Society. SLEEP, 38(6), 843–844.</a></span></p>
 
<h3 id="regeneracia-unava-03" class="font-headline-sm text-headline-sm uppercase">9.3 Мониторинг усталости</h3>
 <p>Следи:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>субъективное ощущение (сон, настроение, боль в мышцах, энергия),</li>
 <li>RPE тренировки (6.4),</li>
 <li><span class="ai-change">падение пульса после отрезка</span> (9.6),</li>
 <li>изменение результата на похожих тренировках.</li>
 </ul>
 <p>Тревожные признаки: результат падает две недели подряд, плохой сон, долгая усталость, раздражительность, боль, которая не проходит. Тогда снизь нагрузку и пересмотри восстановление.</p>
 
<h3 id="regeneracia-unava-04" class="font-headline-sm text-headline-sm uppercase">9.4 Методы восстановления</h3>
 <p>Основа — сон, еда и вода (9.1, 9.2, приложение D). В плане у тебя ещё лёгкое кардио во второй зоне, активное движение и массаж. Другие методы, например холодная вода или компрессионная одежда, не обязательны. Их эффект небольшой, а доказательства неоднозначные.</p>

<h3 id="regeneracia-unava-05" class="font-headline-sm text-headline-sm uppercase">9.5 Управление тренировочной и соревновательной усталостью</h3>

<span id="regeneracia-unava-06"></span>
 <p>Лёгкое кардио во второй зоне служит восстановлению и в график прогресса не идёт. В шестидневном цикле оно в день 3 и как необязательный день 6 (вместе с активным движением, или вместо него массаж). В последнем месяце массаж в день 3, и хватит каждого второго цикла.</p>

<h3 id="progres-vyhodnotenie-01" class="font-headline-sm text-headline-sm uppercase">9.6 Текущее отслеживание тренировок в приложении</h3>
 <p>Результат каждой тренировки записывается сразу после неё. Симуляция Gold (день 4) — это ещё и регулярный тест: делается в каждом цикле, то есть примерно раз в неделю, а в последнем месяце каждые четыре дня (см. 3.3). Входной тест — в начале документа, итоговый ниже. Отдельный тест сверху не нужен.</p>
 <p>Из законченной тренировки берут результат. Когда тот же тип повторяется, значения идут в график на вкладке Прогресс. <span class="ai-change">Каждый график сравнивает только то, что можно сравнить:</span></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg ai-change">
 <li><strong>Сила:</strong> оценка максимума (1RM) по весу и повторениям каждого подхода, по таблице в 2.2.1. Объём (вес умножить на сумму повторений) — ниже, на странице упражнения.</li>
 <li><strong>EMOM:</strong> сумма повторений каждого упражнения за весь блок.</li>
 <li><strong>Симуляция (Gold):</strong> повторения за минуту работы, потому что симуляция во время подготовки удлиняется. Все повторения и длительность тренировки — на её странице.</li>
 <li><strong>SpeedFIT:</strong> время лучшей попытки дня. Сравниваются только попытки с одинаковым числом повторений.</li>
 <li><strong>Кардио-интервалы:</strong> падение пульса после отрезка.</li>
 </ul>
 <p class="ai-change">В силе и EMOM на графике есть и план на эту неделю. В силе минимум — 3 повторения в каждом подходе с запланированным весом, отличный результат — 5. В EMOM отличный результат — план этой недели, а минимум — план двухнедельной давности.</p>
 <p class="ai-change">Восстановление показывает падение пульса: пик отрезка минус пульс через 60 секунд после его конца, в среднем за тренировку. Если пауза короче 60 секунд, падение не считается. Исключение — EMOM: там пульс берётся прямо перед началом следующей минуты.</p>
 <p>Лёгкое кардио во второй зоне в график прогресса не идёт.</p>
 
<h3 id="progres-vyhodnotenie-04" class="font-headline-sm text-headline-sm uppercase">9.7 Оценка тренировочной нагрузки и выполнения плана</h3>


 <p><span class="ai-change">Результат и пульс</span>, по которым читается нагрузка, есть в текущем отслеживании.</p>
 
<h3 id="progres-vyhodnotenie-02" class="font-headline-sm text-headline-sm uppercase">9.7.1 Выполнение тренировочного плана</h3>
 <p><strong>Посещаемость:</strong> если ты проходишь хотя бы 4 из 5 запланированных тренировок, план работает. Если меньше — упрости план или поменяй расписание.</p>
 <p>Решение на следующую неделю. <span class="ai-change">Результат в силе — оценка максимума, в EMOM — сумма повторений:</span></p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><span class="ai-change">результат растёт</span> и пульс после отрезков восстанавливается быстрее → продолжай по плану,</li>
 <li><span class="ai-change">результат стоит</span> на месте одну неделю → держи цифры,</li>
 <li><span class="ai-change">результат падает</span> две недели и усталость растёт → снизь нагрузку на один шаг.</li>
 </ul>
 <p class="ai-change">Этот совет для каждого упражнения приложение покажет на вкладке Прогресс. Пока ты выполняешь план недели, небольшое падение — не повод снижать нагрузку: больший вес с меньшим числом повторений немного снижает оценку максимума, даже когда всё идёт по плану. Усталость приложение не видит, её оцени сам.</p>

<h3 id="progres-vyhodnotenie-03" class="font-headline-sm text-headline-sm uppercase">9.8 Отслеживание работоспособности в эталонных упражнениях</h3>
 <p>Сколько повторений успеешь за данное время, запишешь сам. Эти числа идут в отслеживание прогресса. План их тебе не предписывает.</p>

<h3 id="zaverecne-testovanie-01" class="font-headline-sm text-headline-sm uppercase">9.9 Итоговое тестирование</h3>
 <p>Итоговый тест покажет, как ты вырос. Условия должны быть те же, что на входном тесте. Он состоит из трёх частей: симуляция Gold 2:00 / 2:00 (общее число повторений), SpeedFIT (время) и силовые тесты из входной диагностики (3–5RM и максимум за минуту). Если готовишься к соревнованию, итоговый тест — само соревнование, а силовые тесты делай не позже чем за 10–14 дней до него.</p>

<h3 id="zaverecne-testovanie-02" class="font-headline-sm text-headline-sm uppercase">9.9.1 Итоговое тестирование шести эталонных упражнений</h3>
 <p>Итоговый тест шести упражнений — симуляция Gold 2:00 / 2:00 в соревновательном порядке: подтягивания, присед и тяга, отжимания на брусьях, выпады, носки к перекладине, бёрпи и жим. Запиши повторения на каждой станции и общую сумму.</p>

<h3 id="zaverecne-testovanie-03" class="font-headline-sm text-headline-sm uppercase">9.10 Сравнение со входной диагностикой</h3>
 <p>Сравни итоговый тест со входным при тех же условиях. Сравниваешь:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>3–5RM и расчётный 1RM,</li>
 <li>ориентировочные числа и EMOM каждого упражнения,</li>
 <li>общее число повторений в Gold,</li>
 <li>время SpeedFIT.</li>
 </ul>
 <p>По каждому показателю посчитай разницу и процентное изменение. Один результат не говорит всё — смотри на тренд.</p>
 <p>Gold сравнивай в повторениях за минуту работы (первая симуляция 1:00 vs. итоговая 2:00). На более длинном отрезке усталость больше, поэтому бери результат ориентировочно.</p>
 
<h3 id="zaverecne-testovanie-04" class="font-headline-sm text-headline-sm uppercase">9.11 Оценка прогресса и дальнейшие рекомендации</h3>
 <p>В конце подготовки оцени, что получилось, что нет и что делать дальше. Не суди себя только по одному числу. Смотри на результат, технику и ощущение.</p>
 
<h3 id="zaverecne-testovanie-05" class="font-headline-sm text-headline-sm uppercase">9.11.1 Поиск оставшихся резервов</h3>
 <p>Сравни упражнения между собой. Упражнение, которое отстаёт от остальных, — ограничивающий фактор. Найдёшь его по самому низкому отношению результата к цели или по тому, где результат сильнее всего падает при усталости.</p>
 
<h3 id="progres-vyhodnotenie-05" class="font-headline-sm text-headline-sm uppercase">9.11.2 Прогресс отдельных двигательных способностей</h3>
 <div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Способность</th>
 <th>Что отслеживать</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Сила</td>
 <td><span class="ai-change">оценка 1RM и объём в силовой тренировке</span></td>
 </tr>
 <tr>
 <td>Силовая выносливость</td>
 <td>объём EMOM, повторения в Gold</td>
 </tr>
 <tr>
 <td>Скорость и динамика</td>
 <td>время SpeedFIT</td>
 </tr>
 <tr>
 <td>Кондиционная выносливость</td>
 <td><span class="ai-change">падение пульса после отрезка</span>, длительность работы</td>
 </tr>
 </tbody>
 </table>
 </div>
 
<h3 id="progres-vyhodnotenie-06" class="font-headline-sm text-headline-sm uppercase">9.11.3 Состав тела — необязательная оценка</h3>
 <p>Она необязательна и не цель программы. Если следишь за ней, делай это тем же способом и в тех же условиях (утром, натощак). Отдельное измерение только ориентир. Если отслеживание тебя напрягает или ты зацикливаешься на цифрах, остановись и посоветуйся со специалистом.</p>
 
<h3 id="zaverecne-testovanie-06" class="font-headline-sm text-headline-sm uppercase">9.11.4 Рекомендации на следующий тренировочный период</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>После соревнования:</strong> 1–2 недели лёгкого движения, потом новая силовая фаза.</li>
 <li><strong>Без соревнования:</strong> держи работоспособность и выбери следующую цель.</li>
 <li><strong>Если отстаёт одно упражнение:</strong> включи дополнительные упражнения из приложения C в следующей силовой фазе.</li>
 </ul>
 
<h3 id="progres-vyhodnotenie-07" class="font-headline-sm text-headline-sm uppercase">9.11.5 Когда результаты говорят о правке плана</h3>
 <p>Здесь по графикам, тестам и усталости решаешь, нужна ли правка плана. Сами правила, как план меняется, — в главе 3.</p>
 <p>План правь, когда:</p>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li>результат падает две недели или больше,</li>
 <li>усталость и плохой сон держатся,</li>
 <li>тест покажет, что входные числа были слишком высокими или низкими,</li>
 <li>техника под нагрузкой разваливается.</li>
 </ul>
 <p>Когда держать или снижать цифры — в 3.6.3. Новые результаты тестов введёшь в приложении на экране «Персональный план». Решение на каждую неделю — в 9.7.1.</p>
 
 </section>

 <section id="priloha-testy" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Приложение A – Протоколы тестирования и оценочные таблицы</h2>
<p>Сюда относятся протоколы тестирования и оценочные таблицы. Короткий порядок входа — в начале документа. <span>Протоколы A.1–A.5 ниже. Границы категорий по полу и возрасту добавятся, когда их зададут.</span></p>
<h3 id="vstupna-diagnostika-04" class="font-headline-sm text-headline-sm uppercase">A.1 Эталонные значения и параметры работоспособности</h3>
 <p>Эталонные значения — входные данные: масса тела, 3–5RM, оценка 1RM, ориентировочные числа EMOM, время SpeedFIT и число повторений в Gold. В таблицу их записывают на входе и в конце. Границ категорий по полу и возрасту в этом приложении пока нет.</p>
 
<h3 id="vstupna-diagnostika-05" class="font-headline-sm text-headline-sm uppercase">A.2 Оценка силы и относительной силы</h3>
 <p>Относительная сила = поднятый вес ÷ масса тела. На подтягиваниях и отжиманиях на брусьях считается целиком (тело + отягощение) ÷ масса тела. Протокол — в 2.2.1. Границы категорий по полу и возрасту добавятся, когда их зададут.</p>
 
<h3 id="vstupna-diagnostika-06" class="font-headline-sm text-headline-sm uppercase">A.3 Оценка силовой выносливости</h3>
 <p>Протокол: таблица в 2.2.2 (макс. за минуту, расчёт ÷ 3 или ÷ 4, проверочный 5-минутный EMOM). Оценка: сравни рассчитанный ориентир с проверенным значением и с предыдущим тестом.</p>
 
<h3 id="vstupna-diagnostika-07" class="font-headline-sm text-headline-sm uppercase">A.4 Оценка скорости и динамики</h3>
 <p>Тест SpeedFIT: 3 станции (Devil Press, Pull-Ups, Lunges), 10 повторений, время. По желанию прыжок в длину с места или прыжок вверх. Одинаковые условия при каждом измерении.</p>
 
<h3 id="vstupna-diagnostika-08" class="font-headline-sm text-headline-sm uppercase">A.5 Оценка кондиционной выносливости</h3>
 <p>Можешь взять симуляцию Gold 2:00 / 2:00 (общее число повторений) и <span class="ai-change">падение пульса после отрезка</span> в кардио-интервалах. По желанию тест спринта 10 с на максимум.</p>
 
 </section>

 <section id="priloha-ifbb" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Приложение B – Официальные технические правила IFBB</h2>
<h3 id="priloha-ifbb-01" class="font-headline-sm text-headline-sm uppercase">B.1 Официальные документы IFBB</h3>

<p>Соревновательные правила и технические стандарты — в официальных документах IFBB. У упражнений они собраны вместе, и между упражнениями их не обобщают. Здесь ссылки на те же документы.</p>

 <p>Соревновательные правила и технические требования Fitness Challenge опираются на официальные нормы IFBB. У каждого упражнения заданы технические условия и критерии засчитанного повторения, которые нужно соблюдать во время тестирования. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-fc-28">источник</button><span class="source-pop" id="source-fc-28" hidden><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer">Официальные правила Gold 2026.</a><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf" target="_blank" rel="noopener noreferrer">Официальные правила SpeedFIT 2026.</a></span></span></p>
 <p>Подробное техническое выполнение отдельных упражнений и критерии засчитанного повторения — у техники упражнений. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">play_arrow</span>видео каталога</span></p>
 
<ul>
<li><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer">Официальные технические правила Fitness Challenge Gold 2026.</a></li>
<li><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf" target="_blank" rel="noopener noreferrer">Официальные технические правила SpeedFIT 2026.</a></li>
<li><a href="https://ifbb.com/rules-ifbb-fitness-challenge" target="_blank" rel="noopener noreferrer">IFBB – Rules IFBB Fitness Challenge.</a></li>
</ul>
 </section>

 <section id="priloha-cviky" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Приложение C – Каталог дополнительных упражнений</h2>
<h3 id="priloha-cviky-01" class="font-headline-sm text-headline-sm uppercase">C.1 Каталог дополнительных упражнений</h3>

<p>Их используют в силовой фазе (4 месяца и больше). Замена становой тяги приседом остаётся в 7.1.5.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Упражнение</th>
 <th>Поддерживает</th>
 <th>Примечание</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Тяга гантели в наклоне, тяга к груди</td>
 <td>Pull-Ups</td>
 <td>тяговая сила</td>
 </tr>
 <tr>
 <td>Негативные подтягивания</td>
 <td>Pull-Ups</td>
 <td>медленный спуск</td>
 </tr>
 <tr>
 <td>Жим гантелей, отжимания</td>
 <td>Dips</td>
 <td>жимовая сила</td>
 </tr>
 <tr>
 <td>Разгибания на трицепс</td>
 <td>Dips</td>
 <td>трицепс</td>
 </tr>
 <tr>
 <td>Фронтальный присед, гоблет-присед</td>
 <td>Squat &amp; Pull, Lunges</td>
 <td>нижние конечности</td>
 </tr>
 <tr>
 <td>Румынская тяга, хип-траст</td>
 <td>Devil Press, выпады</td>
 <td>задняя цепь</td>
 </tr>
 <tr>
 <td>Болгарский присед, шаги на ступеньку</td>
 <td>Lunges</td>
 <td>односторонняя сила</td>
 </tr>
 <tr>
 <td>Подъём коленей в висе, dead bug</td>
 <td>Toes to Bar</td>
 <td>середина тела</td>
 </tr>
 <tr>
 <td>Планка, жим Паллофа</td>
 <td>все</td>
 <td>стабильность корпуса</td>
 </tr>
 <tr>
 <td>Вис на турнике, фермерская прогулка</td>
 <td>Pull-Ups, Toes to Bar</td>
 <td>хват</td>
 </tr>
 <tr>
 <td>Мах гирей, мах гантелью</td>
 <td>Devil Press</td>
 <td>тазобедренный шарнир</td>
 </tr>
 </tbody>
 </table>
</div>
 </section>

 <section id="priloha-vyziva" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Приложение D – Питание и поддержка спортивного результата</h2>
 <p>Питание и добавки — дополнительный материал. Они не обязательная часть основной тренировочной методики.</p>
<span id="sportova-vyziva"></span>

 <h3 id="sportova-vyziva-01" class="font-headline-sm text-headline-sm uppercase">D.1 Основы спортивного питания</h3>
 <p>Питание поддерживает тренировку и восстановление. Основа — регулярная разнообразная еда из качественных продуктов и достаточно жидкости. Это не замена тренировке или сну. При проблемах со здоровьем посоветуйся с врачом или специалистом по питанию. Дозы сюда не добавляют, пока их не зададут.</p>
 
<h3 id="sportova-vyziva-02" class="font-headline-sm text-headline-sm uppercase">D.2 Белки, углеводы и жиры</h3>
 <ul class="flex flex-col gap-space-sm list-disc pl-space-lg font-body-lg text-body-lg">
 <li><strong>Белки</strong> помогают восстановлению и росту мышц (мясо, рыба, яйца, молочные продукты, бобовые).</li>
 <li><strong>Углеводы</strong> главное топливо при интенсивной работе (рис, картофель, фрукты, выпечка, макароны).</li>
 <li><strong>Жиры</strong> важны для гормонов и витаминов (оливковое масло, орехи, рыба).</li>
 </ul>
 
<h3 id="sportova-vyziva-03" class="font-headline-sm text-headline-sm uppercase">D.3 Гидратация</h3>
 <p>Пей регулярно в течение дня, не только на тренировке. Для ориентира поможет цвет мочи. На более длинной или жаркой тренировке добавь минералы. Не перепивай.</p>
 
<h3 id="sportova-vyziva-04" class="font-headline-sm text-headline-sm uppercase">D.4 Питание до и после тренировки</h3>

<span id="sportova-vyziva-05"></span>
 <p><strong>До:</strong> За 2–4 часа обычная еда с углеводами, белками и меньшим количеством жира и клетчатки. Прямо перед тренировкой небольшой лёгкий перекус.</p>
 <p><strong>После:</strong> еда с белками и углеводами в следующие часы.</p>
 <p><strong>Соревнование:</strong> всё сначала проверь на тренировке.</p>
 
<h3 id="sportova-vyziva-06" class="font-headline-sm text-headline-sm uppercase">D.5 Добавки</h3>
 <p>Добавки необязательны. Лучше всего изучены: креатин моногидрат, кофеин, протеин как удобный источник белка, витамин D при доказанном дефиците. У добавок проверяй состав и сертификацию. Если соревнуешься в дисциплине с антидопинговыми правилами, проверь список запрещённых веществ. Дозы сюда не добавляют, пока их не зададут. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-supplements">источник</button><span class="source-pop" id="source-supplements" hidden><a href="https://doi.org/10.1186/s12970-017-0173-z" target="_blank" rel="noopener noreferrer">Kreider et al. (2017). ISSN position stand: safety and efficacy of creatine supplementation. J Int Soc Sports Nutr.</a><a href="https://doi.org/10.1186/s12970-020-00383-4" target="_blank" rel="noopener noreferrer">Guest et al. (2021). ISSN position stand: caffeine and exercise performance. J Int Soc Sports Nutr.</a><a href="https://doi.org/10.1136/bjsports-2018-099027" target="_blank" rel="noopener noreferrer">Maughan et al. (2018). IOC consensus statement: dietary supplements and the high-performance athlete. Br J Sports Med, 52(7), 439–455.</a></span></span></p>
 
<h3 id="sportova-vyziva-07" class="font-headline-sm text-headline-sm uppercase">D.6 Состав тела и изменение массы тела</h3>

<span id="sportova-vyziva-08"></span>
 <p>Меняй вес медленно и вне непосредственной подготовки к соревнованию. Результат важнее цифры на весах. Избегай крайних диет и резкого похудения, особенно перед соревнованием.</p>
 
<p><span>Обзор нутриентов и добавок без доз — в D.7.</span> Дозы сюда не добавляют, пока их не зададут.</p>
 
<h3 id="priloha-vyziva-01" class="font-headline-sm text-headline-sm uppercase">D.7 Расширенные таблицы и добавки</h3>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Нутриент</th>
 <th>Роль</th>
 <th>Источники</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Белки</td>
 <td>восстановление и рост мышц</td>
 <td>мясо, рыба, яйца, бобовые</td>
 </tr>
 <tr>
 <td>Углеводы</td>
 <td>топливо</td>
 <td>рис, фрукты, выпечка</td>
 </tr>
 <tr>
 <td>Жиры</td>
 <td>гормоны, витамины</td>
 <td>масла, орехи, рыба</td>
 </tr>
 </tbody>
 </table>
</div>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Добавка</th>
 <th>Цель</th>
 <th>Доказательства</th>
 <th>Примечание</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Креатин</td>
 <td>сила, короткий результат</td>
 <td>сильные</td>
 <td>пей достаточно воды</td>
 </tr>
 <tr>
 <td>Кофеин</td>
 <td>внимание, результат</td>
 <td>хорошие</td>
 <td>влияние на сон</td>
 </tr>
 <tr>
 <td>Протеин</td>
 <td>восполнение белка</td>
 <td>хорошие</td>
 <td>не обязательно</td>
 </tr>
 <tr>
 <td>Витамин D</td>
 <td>при дефиците</td>
 <td>по тесту</td>
 <td>по врачу</td>
 </tr>
 </tbody>
 </table>
</div>

</section>

 <section id="priloha-slovnik" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Приложение E – Специальный словарь</h2>
<h3 id="priloha-slovnik-01" class="font-headline-sm text-headline-sm uppercase">E.1 Специальный словарь</h3>

<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Термин</th>
 <th>Значение</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>1RM / 3–5RM</td>
 <td>самый большой вес на 1 повторение / на 3–5 повторений</td>
 </tr>
 <tr>
 <td>RIR</td>
 <td>число повторений в запасе</td>
 </tr>
 <tr>
 <td>RPE</td>
 <td>воспринимаемая нагрузка по шкале 1–10, 10 — максимум (см. 6.4)</td>
 </tr>
 <tr>
 <td>EMOM</td>
 <td>каждую минуту, в её начале фиксированное число повторений</td>
 </tr>
 <tr>
 <td>Gold / SpeedFIT</td>
 <td>силовая выносливость / скоростная дисциплина Fitness Challenge</td>
 </tr>
 <tr>
 <td>Gold / Silver / Bronze</td>
 <td>уровни Fitness Challenge. Программа объяснена на Gold, и её можно использовать и для Silver и Bronze</td>
 </tr>
 <tr>
 <td>Симуляция</td>
 <td>соревновательный круг из 3–6 упражнений с временем работы и отдыха 1:00 / 1:00 до 2:00 / 2:00</td>
 </tr>
 <tr>
 <td>Окно</td>
 <td>весь временной отрезок одного интервала (работа + отдых)</td>
 </tr>
 <tr>
 <td>Объём / интенсивность / плотность / частота</td>
 <td>см. 6.3</td>
 </tr>
 <tr>
 <td>Kipping</td>
 <td>мах телом в помощь движению (разрешён только на Toes to Bar)</td>
 </tr>
 <tr>
 <td>Разгрузочная неделя</td>
 <td>неделя со сниженной нагрузкой</td>
 </tr>
 <tr>
 <td>Вторая пульсовая зона</td>
 <td>лёгкая аэробная работа, ориентир 60–70 % максимального пульса, можешь говорить целыми фразами</td>
 </tr>
 </tbody>
 </table>
</div>
 </section>

 <section id="priloha-zaznamy" class="scroll-mt-24 flex flex-col gap-space-md">
 <h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Приложение F – Тренировочные записи и вспомогательные таблицы</h2>
<h3 id="priloha-zaznamy-01" class="font-headline-sm text-headline-sm uppercase">F.1 Сравнение акцента видов спорта и дисциплин</h3>

<span id="uvod-filozofia-05"></span>

<p>Таблица была во введении. Во введении остаётся только то, что характеризует программу. Gold и SpeedFIT как дисциплины — в методике.</p>
<p>Разные требования к физической готовности видны и на известных соревновательных форматах.
 <strong>HYROX</strong> делает большой акцент на кондиционную выносливость и умение снова и снова выдерживать бег и физически тяжёлые станции. Его формат — восемь километров бега, которые чередуются с восемью функциональными дисциплинами. <strong>CrossFit</strong> сочетает широкий спектр способностей — от максимальной силы и гимнастических элементов до скорости, динамики и выносливости. В <strong>пауэрлифтинге</strong> решающей является прежде всего максимальная сила в приседе, жиме лёжа и становой тяге. <strong>Тяжёлая атлетика</strong> состоит из рывка и толчка, где кроме силы работают ещё скорость, взрывность, координация и техническая точность.
 </p>
<p>Цель комплексной тренировки — не выйти на один уровень всех способностей независимо от спорта или соревнования, а развивать их так, чтобы они отвечали конкретным требованиям к результату. Именно сочетание дисциплин Gold и SpeedFIT позволяет проверить более широкий спектр физических способностей и показать, как ты умеешь использовать силу, выносливость, скорость и динамику в разных двигательных ситуациях. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-uvod-15">источник</button><span class="source-pop" id="source-uvod-15" hidden><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer">IFBB – Fitness Challenge Rules 2026. Правила Gold, технические стандарты шести упражнений и индивидуальный SpeedFIT.</a><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-SP-2026-baja.pdf" target="_blank" rel="noopener noreferrer">IFBB – SpeedFIT Fitness Challenge Rules 2026. Три станции и соревновательный формат.</a><a href="https://hyrox.com/wp-content/uploads/2025/06/25_26-Singles-Rulebook_en_R1.pdf" target="_blank" rel="noopener noreferrer">HYROX – Singles Rulebook, Season 2025/26. Восемь километров бега и восемь станций.</a><a href="https://www.crossfit.com/essentials/what-is-fitness-lecture-10-physical-skills" target="_blank" rel="noopener noreferrer">CrossFit – What Is Fitness? Part 1: 10 Physical Skills.</a><a href="https://www.powerlifting.sport/rules/codes/info/technical-rules" target="_blank" rel="noopener noreferrer">IPF – Technical Rule Book 2026. Присед, жим лёжа и становая тяга.</a><a href="https://iwf.sport/weightlifting_/the-two-lifts/" target="_blank" rel="noopener noreferrer">IWF – The Two Lifts. Рывок и толчок.</a></span></span></p>
<p><strong>Сравнительная таблица</strong></p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Спорт / дисциплина</th>
 <th>Сила</th>
 <th>Силовая выносливость</th>
 <th>Скорость и динамика</th>
 <th>Кондиционная выносливость</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>HYROX</td>
 <td>Средняя</td>
 <td>Высокая</td>
 <td>Средняя</td>
 <td>Очень высокая</td>
 </tr>
 <tr>
 <td>CrossFit</td>
 <td>Высокая</td>
 <td>Высокая</td>
 <td>Высокая</td>
 <td>Высокая</td>
 </tr>
 <tr>
 <td>Пауэрлифтинг</td>
 <td>Очень высокая</td>
 <td>Низкая</td>
 <td>Ниже</td>
 <td>Низкая</td>
 </tr>
 <tr>
 <td>Тяжёлая атлетика</td>
 <td>Высокая</td>
 <td>Низкая</td>
 <td>Очень высокая</td>
 <td>Низкая</td>
 </tr>
 <tr>
 <td>Fitness Challenge Gold</td>
 <td>Высокая</td>
 <td>Очень высокая</td>
 <td>Средняя</td>
 <td>Высокая</td>
 </tr>
 <tr>
 <td>Fitness Challenge SpeedFIT</td>
 <td>Высокая</td>
 <td>Средняя</td>
 <td>Очень высокая</td>
 <td>От низкой до средней</td>
 </tr>
 </tbody>
 </table>
 </div>
<p>Ориентировочная экспертная оценка требований отдельных дисциплин, не результаты прямого лабораторного измерения.
 </p>
<p>Официальные правила описывают дисциплины, их упражнения, лимиты времени и способ оценки. Деление на высокий, средний и более низкий акцент — моё экспертное сравнение по характеру нагрузки, не официальная классификация отдельных организаций. <span class="source"><button type="button" class="source-label" aria-expanded="false" aria-controls="source-uvod-15-tabulka">источник</button><span class="source-pop" id="source-uvod-15-tabulka" hidden><a href="https://hyrox.com/wp-content/uploads/2025/06/25_26-Singles-Rulebook_en_R1.pdf" target="_blank" rel="noopener noreferrer">HYROX – Singles Rulebook 2025/26.</a><a href="https://www.crossfit.com/essentials/what-is-fitness-lecture-10-physical-skills" target="_blank" rel="noopener noreferrer">CrossFit – 10 Physical Skills.</a><a href="https://www.powerlifting.sport/rules/codes/info/technical-rules" target="_blank" rel="noopener noreferrer">IPF – Technical Rules 2026.</a><a href="https://iwf.sport/weightlifting_/the-two-lifts/" target="_blank" rel="noopener noreferrer">IWF – The Two Lifts.</a><a href="https://ifbbfitnesschallenge.com/wp-content/uploads/2026/03/TECHNICAL-REGULATION-IN-2026-REDUCIDO.pdf" target="_blank" rel="noopener noreferrer">IFBB – Fitness Challenge Rules 2026.</a></span></span></p>
<h3 id="priloha-zaznamy-02" class="font-headline-sm text-headline-sm uppercase">F.2 Тренировочные записи</h3>

<p>Текущую запись тренировки, объём и графики делает приложение. Это приложение к программе их не повторяет. Вспомогательная таблица сюда относится только тогда, когда дополняет то, что приложение не запишет.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
 <table class="plan-table">
 <thead>
 <tr>
 <th>Показатель</th>
 <th>Значение</th>
 </tr>
 </thead>
 <tbody>
 <tr>
 <td>Дата, масса тела</td>
 <td></td>
 </tr>
 <tr>
 <td>3–5RM: подтягивания / отжимания на брусьях / становая тяга или присед (вес и число повторений)</td>
 <td></td>
 </tr>
 <tr>
 <td>Максимум за минуту: присед и тяга / выпады / носки к перекладине / бёрпи и жим</td>
 <td></td>
 </tr>
 <tr>
 <td>Максимум в подходе: подтягивания / отжимания на брусьях</td>
 <td></td>
 </tr>
 <tr>
 <td>Проверочный EMOM (5 мин): рассчитанное и проверенное число на каждом упражнении</td>
 <td></td>
 </tr>
 <tr>
 <td>SpeedFIT: время</td>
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
 if (text.indexOf("Ещё будет дополнено") === 0) return false;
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
-- The previous texts are in 0048_program_and_plan_wording.sql.
SELECT 1;
