-- +goose Up
UPDATE products SET
  plan_slug = 'plan-profesional',
  plan_html = '<!DOCTYPE html>
<html class="dark" lang="sk">
<head>
<link rel="icon" href="/favicon.ico?v=2">
<link rel="apple-touch-icon" href="/apple-touch-icon.png?v=2">
<meta charset="utf-8">
<title>Plán pre profesionálov</title>
<meta content="width=device-width, initial-scale=1.0" name="viewport">
<link href="https://fonts.googleapis.com" rel="preconnect">
<link crossorigin="" href="https://fonts.gstatic.com" rel="preconnect">
<link href="https://fonts.googleapis.com/css2?family=Oswald:wght@500;600;700&amp;family=Plus+Jakarta+Sans:wght@400;500;600;700&amp;display=swap" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" rel="stylesheet">
<link rel="stylesheet" href="/styles.css?v=14">
<style>
.plan-wrap{overflow-x:auto}
.plan-table{width:100%;border-collapse:collapse;min-width:640px}
.plan-table th,.plan-table td{text-align:left;vertical-align:top;padding:.85rem .9rem;border-bottom:1px solid rgba(83,68,52,.45)}
.plan-table th{font-family:Oswald,sans-serif;font-size:13px;line-height:16px;letter-spacing:.12em;text-transform:uppercase;color:#ffc174;font-weight:600}
.plan-table td{font-size:14px;line-height:22px}
.fill{border:1px dashed rgba(245,158,11,.55);border-radius:.25rem;padding:.85rem 1rem;color:#d8c3ad}
.app-chip{display:inline-flex;align-items:center;gap:.35rem;font-family:Oswald,sans-serif;font-size:12px;line-height:16px;letter-spacing:.08em;text-transform:uppercase;color:#0a0e17;background:#f59e0b;border-radius:999px;padding:.28rem .7rem;font-weight:600}
.app-chip .material-symbols-outlined{font-size:16px}
.bars{display:inline-flex;gap:3px;margin-right:.4rem;vertical-align:middle}
.bars i{width:16px;height:8px;background:#31353f;display:block}
.bars[data-n="1"] i:nth-child(-n+1),.bars[data-n="2"] i:nth-child(-n+2),.bars[data-n="3"] i:nth-child(-n+3),.bars[data-n="4"] i:nth-child(-n+4){background:#f59e0b}
.toc a{color:#ffc174}
.toc a:hover{color:#dfe2f0}
</style>
</head>
<body class="bg-surface font-body-md text-on-surface antialiased">
<header class="w-full bg-surface-container-lowest border-b border-outline-variant/30">
<div class="w-full max-w-7xl mx-auto px-space-lg lg:px-margin h-20 flex items-center justify-between gap-space-md">
<a class="flex items-center gap-space-md" href="/">
<img alt="" class="h-12 w-auto object-contain" src="/logo-v1.png">
<span class="font-headline-sm text-headline-sm uppercase tracking-wider text-on-surface">Tréningové plány</span>
</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest text-primary" href="/#plany">Späť na plány</a>
</div>
</header>
<main class="w-full bg-surface">
<div class="w-full max-w-7xl mx-auto px-space-lg lg:px-margin py-space-xl flex flex-col gap-space-xl">

<header class="flex flex-col gap-space-md max-w-4xl">
<p class="font-label-caps text-label-caps text-primary tracking-widest uppercase">Professional</p>
<h1 class="font-headline-lg text-headline-lg-mobile md:text-headline-lg uppercase text-on-surface">Plán pre profesionálov</h1>
<p class="font-body-lg text-body-lg text-on-surface-variant">Výkonnostné cvičenie. Cieľ je posúvať atléta v sile, rýchlosti, dynamike a vytrvalosti. Vypracované, zdravé a silné telo je vedľajší produkt tohto tréningu.</p>
<nav class="toc flex flex-wrap gap-x-space-lg gap-y-space-sm" aria-label="Obsah plánu">
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#ucel">Účel</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#piliere">Piliere</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#cviky">Cviky</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#rozvoj">Rozvoj</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#subezne">Súbežne</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#dlzka">Dĺžka prípravy</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#treningy">Tréningy</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#regeneracia">Regenerácia</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#vyziva">Doplnky</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#vybavenie">Vybavenie</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest" href="#protokoly">Protokoly</a>
</nav>
</header>

<section id="ucel" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Na čo tento plán je</h2>
<p class="font-body-lg text-body-lg text-on-surface-variant">Primárny účel sú dve veci.</p>
<div class="grid grid-cols-1 md:grid-cols-2 gap-space-md">
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">01</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Elitná úroveň</h3>
<p>Posunúť výkonnostné limity z bežného cvičenia na úroveň športovca. Posúva sa sila aj objem, a spolu s nimi rýchlosť, dynamika a vytrvalosť. Jedna vlastnosť bez ostatných na súťaži nestačí.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">02</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Príprava na súťaž</h3>
<p>Príprava na silovo-vytrvalostnú, dynamickú a kondičnú disciplínu so šiestimi cvikmi. Pri každom cviku idú 2 minúty na maximum. Medzi cvikmi sú 2 minúty oddychu. Plná šestica trvá 22 minút: šesťkrát práca a päť prestávok medzi nimi.</p>
</article>
</div>
</section>

<section id="piliere" class="scroll-mt-24 flex flex-col gap-space-lg">
<div class="max-w-4xl flex flex-col gap-space-sm">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Šesť pilierov</h2>
<p class="font-body-lg text-body-lg text-on-surface-variant">Každý pilier má vlastnú prácu. Keď jeden chýba, výkon spadne na konkrétnom mieste, aj keď ostatných päť drží.</p>
</div>
<div class="grid grid-cols-1 md:grid-cols-2 gap-space-md">
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Sila</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Prečo ju treba</h3>
<p>Jedno čisté opakovanie súťažného cviku musí mať rezervu. Dve minúty na maximum idú dlhšie a ťažšie ako prvé opakovanie. Sila je rezerva, z ktorej séria čerpá.</p>
<h3 class="font-headline-sm text-headline-sm uppercase">Keď chýba</h3>
<p>Technika sa rozpadne skôr, ako dôjde dych. Opakovanie, ktoré v prvých sekundách ide, v druhej minúte už nejde, lebo sval naň nemá silu. Váha, ktorú telo neunesie, sa nedá opakovať.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Dynamika</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Prečo ju treba</h3>
<p>Súťaž je práca na maximum v čase. Opakovanie nestačí urobiť. Treba ho urobiť rýchlo a hneď znova, kým bežia dve minúty.</p>
<h3 class="font-headline-sm text-headline-sm uppercase">Keď chýba</h3>
<p>Opakovania sú pomalé. Prestávky vnútri minúty sa naťahujú a tempo klesá, hoci sila na jedno opakovanie ešte je. Za dve minúty príde málo opakovaní.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Svalová vytrvalosť</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Prečo ju treba</h3>
<p>Dve minúty na maximum sú dlhá séria pod únavou. Sval musí opakovať aj vtedy, keď už nie je svieži.</p>
<h3 class="font-headline-sm text-headline-sm uppercase">Keď chýba</h3>
<p>Prvé opakovania sú silné a potom počet spadne. Sila na jedno opakovanie je, séria sa však nedá udržať až do konca úseku.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Kondícia</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Prečo ju treba</h3>
<p>Medzi cvikmi sú dve minúty. V nich sa má tep vrátiť natoľko, aby ďalšie stanovište začínalo ako práca, nie ako dlh. Šesť stanovišť po sebe rozhoduje dych rovnako ako sval.</p>
<h3 class="font-headline-sm text-headline-sm uppercase">Keď chýba</h3>
<p>Oddych nestačí. Tep ostáva vysoko a ďalší cvik začína zadýchaný. Výkon klesá od stanovišťa k stanovišťu, aj keď svaly by ešte vedeli.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Aktivácia a mobilizácia</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Prečo ju treba</h3>
<p>Ľahké tréningy na každý deň. Aktivácia a mobilita držia každodennú potrebu a zdravie vedľa ťažkej sily. Kĺb, ktorý sa hýbe v rozsahu, ktorý tréning potrebuje, sa dá zaťažiť.</p>
<h3 class="font-headline-sm text-headline-sm uppercase">Keď chýba</h3>
<p>Rozsah, ktorý cvik potrebuje, chýba. Záťaž nejde do dráhy, v ktorej sa súťaží, a technika sa láme na kĺbe, ktorý sa tam nedostane.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Regenerácia</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Prečo ju treba</h3>
<p>Tréning je len časť týždňa. Strava, overené doplnky, masáž, sauna a otužovanie idú do jedného rytmu: čo patrí po ťažkom dni, čo do ľahkého a čo nechať na oddych. Cieľ je, aby sa dalo cvičiť zas.</p>
<h3 class="font-headline-sm text-headline-sm uppercase">Keď chýba</h3>
<p>Ďalší tréning nepríde v tej kvalite. Únava sa prenáša do ďalšieho dňa a výkon klesá, hoci plán na papieri sedí.</p>
</article>
</div>
</section>

<section id="cviky" class="scroll-mt-24 flex flex-col gap-space-lg">
<div class="max-w-4xl flex flex-col gap-space-md">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Šesť cvikov v každej úrovni</h2>
<p>Gold, Silver a Bronze majú po šesť cvikov. Poradie je súťažné. Pri každom cviku sú dve známky, lebo sila jedného opakovania a spotreba kyslíka pri minúte práce nie sú to isté.</p>
<p>Zhyb nadhmatom je silovo veľmi náročný a kyslík pri ňom ide nízko. Drep a príťah kettlebellu je silovo stredne náročný a kyslík pri minúte práce ide vysoko. Preto má každý cvik obe známky. Stupnica je nízka, stredná, vysoká a veľmi vysoká.</p>
<p>Zisťovanie náročnosti je podložené testami atlétov. Náročnosť sa merala prístrojmi. V tabuľkách sú zatiaľ zapísané len tieto dve dvojice. Ostatné polia doplním z tých istých testov.</p>
</div>

<div class="flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase text-primary">Gold</h3>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Cvik</th><th>Zapojené partie</th><th>Sila jedného opakovania</th><th>Kyslík za 1 minútu</th></tr>
</thead>
<tbody>
<tr>
<td><strong>Zhyby nadhmatom</strong><br>Štart s vystretými lakťami, nadhmat, bez švihu. Brada prejde nad hrazdu a návrat do vystretia.</td>
<td>Široký chrbát, romboidy, biceps, predlaktie, zadné ramená.</td>
<td><span class="bars" data-n="4" aria-hidden="true"><i></i><i></i><i></i><i></i></span>Veľmi vysoká</td>
<td><span class="bars" data-n="1" aria-hidden="true"><i></i><i></i><i></i><i></i></span>Nízka</td>
</tr>
<tr>
<td><strong>Drep a príťah</strong><br>Drep a príťah kettlebellu k hrudi, potom návrat do štartu.</td>
<td>Kvadricepsy, sedacie svaly, zadné stehná, široký chrbát, biceps, stred tela.</td>
<td><span class="bars" data-n="2" aria-hidden="true"><i></i><i></i><i></i><i></i></span>Stredná</td>
<td><span class="bars" data-n="3" aria-hidden="true"><i></i><i></i><i></i><i></i></span>Vysoká</td>
</tr>
<tr>
<td><strong>Dipy</strong><br>Na bradlách z úplného vystretia lakťov dole do 90° s nohami vpredu. Sekundová výdrž a návrat do vystretia.</td>
<td>Hrudník, triceps, predné ramená.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Výpady v chôdzi</strong><br>S činkou na pleciach krok do výpadu, kým koleno nie je asi v 90°.</td>
<td>Kvadricepsy, sedacie svaly, zadné stehná, stred tela.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Špičky na hrazdu</strong><br>Z visu s vystretými rukami zdvih nôh, kým sa špičky nedotknú hrazdy, a návrat do vystretia.</td>
<td>Brucho, ohýbače bedra, predlaktie, široký chrbát.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Angličák a tlak</strong><br>Angličák s jednoručkami a vytlačenie nad hlavu do stoja.</td>
<td>Hrudník, ramená, triceps, stred tela, nohy. Celé telo v jednom opakovaní.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
</tbody>
</table>
</div>
</div>

<div class="flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase text-primary">Silver</h3>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Cvik</th><th>Zapojené partie</th><th>Sila jedného opakovania</th><th>Kyslík za 1 minútu</th></tr>
</thead>
<tbody>
<tr>
<td><strong>Príťahy v ľahu</strong><br>Telo visí. Dole sú ruky vystreté, hore sa hrudník dotkne tyče.</td>
<td>Široký chrbát, romboidy, biceps, zadné ramená, stred tela.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Drepy s hex osou</strong><br>Drep s hex osou, na ktorej sú z každej strany dve 20 kg kotúče.</td>
<td>Kvadricepsy, sedacie svaly, zadné stehná, chrbát, úchop.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Dipy na lavičke</strong><br>Ruky na lavičke, lakte vystreté. Dole, kým lakte nie sú v 90°, a vytlačenie späť.</td>
<td>Triceps, hrudník, predné ramená.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Výpady</strong><br>Jednoručky sa nekladú na zem. Výpad s kolenom v 90°.</td>
<td>Kvadricepsy, sedacie svaly, zadné stehná, úchop.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Sed-ľah so záťažou</strong><br>10 kg kotúč na hrudi. Sed-ľah, kým trup nie je zvislo.</td>
<td>Brucho, ohýbače bedra.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Trh kettlebellom</strong><br>Jeden kettlebell zo zeme až do úplného vystretia nad hlavu.</td>
<td>Bedrá, sedacie svaly, ramená, chrbát, stred tela, úchop.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
</tbody>
</table>
</div>
</div>

<div class="flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase text-primary">Bronze</h3>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Cvik</th><th>Zapojené partie</th><th>Sila jedného opakovania</th><th>Kyslík za 1 minútu</th></tr>
</thead>
<tbody>
<tr>
<td><strong>Zhyby podhmatom</strong><br>Podhmat. Prítah, kým sa hrudník nedotkne hrazdy. Päty ostávajú na zemi, bez švihu.</td>
<td>Široký chrbát, biceps, predlaktie. Päty na zemi časť váhy zložia.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Drep s kettlebellom</strong><br>Drep, kým sa kettlebell nedotkne zeme, a návrat do stoja.</td>
<td>Kvadricepsy, sedacie svaly, zadné stehná, chrbát.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Kliky</strong><br>Dole s lakťami od tela, kým nie sú v 90°. Telo ostáva v priamke.</td>
<td>Hrudník, triceps, predné ramená, stred tela.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Výpady vzad</strong><br>Jednoručka pri hrudi. Krok vzad, kým sa zadné koleno nedotkne zeme v 90°.</td>
<td>Kvadricepsy, sedacie svaly, zadné stehná, stred tela.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Sed-ľah</strong><br>Kolená a bedrá v 90°. Sed-ľah a dotyk chodidiel oboma rukami.</td>
<td>Brucho, ohýbače bedra.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
<tr>
<td><strong>Švih kettlebellom</strong><br>Švih kettlebellu spomedzi nôh až do úplného zdvihu nad hlavu.</td>
<td>Bedrá, sedacie svaly, ramená, chrbát, úchop.</td>
<td class="fill">Doplním</td>
<td class="fill">Doplním</td>
</tr>
</tbody>
</table>
</div>
</div>
</section>

<section id="rozvoj" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Ako sa jednotlivé piliere rozvíjajú</h2>
<p>Každý pilier má vlastný typ tréningu. V komplexnej príprave idú všetkých šesť v jednom týždni. V čisto silovej fáze sa zámerne stavia len sila. Aktivácia a regenerácia ostávajú.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Pilier</th><th>Čím sa rozvíja</th></tr>
</thead>
<tbody>
<tr>
<td>Sila</td>
<td>Silový tréning. Ťažké série, váha sa pridáva po týždňoch, okolo 70–80 % maxima. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Silový tréning</span></td>
</tr>
<tr>
<td>Dynamika</td>
<td>Simulácia súťaže, v ktorej rastie dĺžka práce aj oddychu, a Speed Fit raz za týždeň. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Gold</span></td>
</tr>
<tr>
<td>Svalová vytrvalosť</td>
<td>EMOM. Opakovania v každej minúte, posledná séria vyššie alebo na maximum. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>EMOM</span></td>
</tr>
<tr>
<td>Kondícia</td>
<td>Tri kardio práce. Šprint hneď po sile, tempo po EMOM, ľahká druhá zóna v dni regenerácie. <span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Kardio intervaly</span></td>
</tr>
<tr>
<td>Aktivácia a mobilizácia</td>
<td>Ľahký tréning na každý deň. Rozcvička, aktivácia a mobilita v rozsahu, ktorý tréning potrebuje. Vedľa ťažkej sily.</td>
</tr>
<tr>
<td>Regenerácia</td>
<td>Strava, overené doplnky, masáž, sauna a otužovanie. Po ťažkom dni inak ako v ľahkom. Cieľ je, aby sa dalo cvičiť zas.</td>
</tr>
</tbody>
</table>
</div>
</section>

<section id="subezne" class="scroll-mt-24 flex flex-col gap-space-lg max-w-4xl">
<div class="flex flex-col gap-space-md">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Ako trénovať všetko naraz</h2>
<p>Čisto silová príprava má miesto do troch mesiacov pred súťažou. Potom sa k sile postupne pridáva vytrvalosť, dynamika a kondícia. Na konci prípravy sa sila už len udržiava. Dôraz je na vytrvalosti, kondícii a dynamike.</p>
<p>Sú dva spôsoby, ako sa k súťaži dopracovať.</p>
</div>
<div class="grid grid-cols-1 md:grid-cols-2 gap-space-md">
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Spôsob 01</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Najprv sila, potom komplex</h3>
<p>Čistá sila sa buduje dva až tri mesiace pred tým, ako začne komplexný plán. Doplnkové cviky sú v tejto fáze v poriadku. Potom prechod na týždeň, v ktorom idú sila, EMOM, simulácia aj kondícia spolu.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Spôsob 02</span>
<h3 class="font-headline-sm text-headline-sm uppercase">Komplex od začiatku</h3>
<p>Sila, vytrvalosť, dynamika a kondícia idú v jednom týždni od prvého tréningu. Hodí sa, keď do súťaže ostáva kratšie okno a na samostatnú silovú fázu už nie je čas.</p>
</article>
</div>

<div class="flex flex-col gap-space-md">
<h3 class="font-headline-sm text-headline-sm uppercase">Súťažné cviky a doplnkové cviky</h3>
<p>Cviky tejto disciplíny sú samy osebe komplexné. Pokrývajú celé telo a partie, ktoré súťaž pýta. Izolovaný biceps, zvlášť trénovaný hrudník alebo iná obľúbená partia nie sú v súťažnom cviku nahradené. Sú v ňom už zahrnuté.</p>
<p>Obľúbenú partiu môžeš docvičiť. Patrí to až za dokončený tréning, ako druhá práca. V čisto silovej príprave, kým do súťaže ostáva viac ako dva až tri mesiace, môže ísť aj izolovaný cvik, napríklad biceps.</p>
<p>Keď ostanú dva až tri mesiace, práca ostáva na súťažných cvikoch. Biceps v nich už dostáva záťaž, ktorou má byť v súťaži výkonný. Ďalší typ záťaže, ďalší objem alebo riziko preťaženia a zranenia v tomto okne adaptáciu rozchádzajú. Telo sa potom prispôsobuje inej práci, než je tá, v ktorej sa súťaží.</p>
</div>

<div class="flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Týždeň komplexného plánu</h3>
<p>Tento rytmus platí od chvíle, keď príprava prejde na komplex. Váha v sile a krok simulácie sa menia raz za týždeň.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead><tr><th>Deň</th><th>Tréning</th></tr></thead>
<tbody>
<tr><td>1</td><td>Sila, potom Speed Fit, potom 15 minút šprintových intervalov.</td></tr>
<tr><td>2</td><td>EMOM, potom 30 minút tempových intervalov.</td></tr>
<tr><td>3</td><td>Rozcvička a ľahké kardio 30–60 minút v druhej zóne.</td></tr>
<tr><td>4</td><td>Simulácia súťaže.</td></tr>
<tr><td>5</td><td>Voľno.</td></tr>
<tr><td>6</td><td>Voliteľné: rozcvička a ľahké kardio, alebo regenerácia.</td></tr>
</tbody>
</table>
</div>
<p>Posledný mesiac pred súťažou sa voľno a voliteľný šiesty deň z cyklu vynechajú. Simulácia príde častejšie. Sila v tomto mesiaci drží čísla týždňa, aj keď silový deň príde v tom istom týždni dvakrát.</p>
</div>
</section>

<section id="dlzka" class="scroll-mt-24 flex flex-col gap-space-md">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Dĺžka prípravy</h2>
<p class="max-w-4xl">Vyber riadok podľa toho, koľko času do súťaže ostáva, a začni trénovať v tej fáze. Kto je už v kratšom okne, čisto silovú fázu z dlhšieho riadku nezačína.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead><tr><th>Do súťaže</th><th>Čo sa v tejto príprave robí</th></tr></thead>
<tbody>
<tr>
<td>4 a viac mesiacov</td>
<td>Môže začať čisto silová fáza. Doplnkové cviky sú v nej v poriadku. Asi 2–3 mesiace pred súťažou príde prechod na komplexný týždeň a práca ostane na súťažných cvikoch. Sila sa postupne prestane dvíhať a začne sa udržiavať. Dôraz prejde na vytrvalosť, dynamiku a kondíciu. Simulácia ide po malých krokoch, po 5 sekundách.</td>
</tr>
<tr>
<td>2–4 mesiace</td>
<td>Okno špecializácie. Komplexný týždeň od začiatku tejto fázy: sila, EMOM, simulácia, intervaly a Speed Fit. Doplnkové izolované cviky už nie. Ku koncu sa sila len drží. Simulácia stíha päťsekundové stupne.</td>
</tr>
<tr>
<td>2 a menej mesiacov</td>
<td>Na samostatnú silovú fázu už nie je čas. Od prvého týždňa komplexný týždeň. Sila sa udržiava, dôraz je na vytrvalosti, dynamike a kondícii. Len súťažné cviky. Simulácia skáče po 15 sekundách, lebo krátke okno nestihne každý päťsekundový stupeň.</td>
</tr>
</tbody>
</table>
</div>
</section>

<section id="pred" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Pred tréningom</h2>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">1. Pás na tep</h3>
<p>Keď trénuješ s appkou, zober si športový pás Polar, Garmin alebo iný pás s tepom. Nasadíš ho po rozcvičke, nie pred ňou.</p>
<p><span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Nastavenia → Pridať zariadenie</span></p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">2. Rozcvička</h3>
<p>Pred každým tréningom ide kvalitná komplexná rozcvička. Video doplním sem. Tá istá rozcvička bude aj v appke.</p>
<p class="fill">Video rozcvičky doplním.</p>
</article>
</section>

<section id="treningy" class="scroll-mt-24 flex flex-col gap-space-xl">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Tréningy</h2>

<article id="sila" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
<div class="flex flex-wrap items-center gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Sila</h3>
<span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Silový tréning</span>
</div>
<p>Tri cviky, 3–5 sérií, 3–5 opakovaní, záťaž okolo 70–80 % maxima. Zhyby so záťažou, dipy so záťažou a mŕtvy ťah. Namiesto mŕtveho ťahu môže ísť drep. Oddych medzi sériami je taký dlhý, ako potrebuje ďalšia ťažká séria. Keď sú horné počty čisté, ďalší týždeň pridá váhu. Keď sa darí len spodok rozsahu, váha sa opakuje.</p>
<p>Hneď po sile, kým je atlét kondične ešte svieži, idú 15-minútové šprinty. V komplexnom týždni pred ne ešte patrí Speed Fit.</p>
<div class="fill">Dlhší výklad silového tréningu doplním sem.</div>
</article>

<article id="emom" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
<div class="flex flex-wrap items-center gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">EMOM</h3>
<span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>EMOM</span>
</div>
<p>Druhý tréning v komplexnom týždni. Väčšinou všetkých šesť cvikov zvolenej úrovne. V každej minúte ide daný počet opakovaní. Posledná séria má vyšší počet, prípadne ide na maximum. Presné počty doplním. Za EMOM idú tempové intervaly.</p>
<div class="fill">Dlhší výklad EMOM doplním sem.</div>
</article>

<article id="kardio" class="scroll-mt-24 flex flex-col gap-space-md">
<div class="flex flex-wrap items-center gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Kardio</h3>
<span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Kardio intervaly</span>
</div>
<p class="max-w-4xl">Sú tri typy. Líšia sa tým, kedy v týždni idú a koľko síl ešte ostáva.</p>
<div class="grid grid-cols-1 md:grid-cols-3 gap-space-md">
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Šprint</span>
<p>Ide hneď po sile. Atlét je kondične oddýchnutý a na krátke maximum mu ostáva sviežosť. Šprint je asi 10 sekúnd na doraz. Progres je kratší oddych, teda kratšie okno, nie dlhší šprint. V 15 minútach sa počítajú celé okná.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Tempo</span>
<p>Ide za EMOM. Tieto intervaly sú výkonnostne miernejšie ako šprint na doraz. Práca je 15–30 sekúnd na 80–90 % maxima. Najprv sa predĺži práca, potom sa skráti okno.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<span class="font-label-caps text-label-caps text-primary uppercase tracking-widest">Ľahké kardio</span>
<p>Patrí do dňa regenerácie, hneď po rozcvičke. 30–60 minút v druhej srdcovej zóne. Nemá cieľový progres. Slúži na obnovu.</p>
<p><span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Ľahké kardio</span></p>
</article>
</div>
</article>

<article id="speed-fit" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
<div class="flex flex-wrap items-center gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Sprint, Speed Fit</h3>
<span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Speed Fit</span>
</div>
<p>Raz za týždeň. Dáva sa za silový tréning. Po ňom ešte idú 15-minútové šprintové intervaly. Trať sú tri stanovištia po 10 opakovaní a výsledok je čas.</p>
</article>
</section>

<section id="regeneracia" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Regenerácia po tréningoch</h2>
<p>Do regenerácie patria masáž, sauna, červené svetlo, strečing a foam roller. Ako často a v ktorý deň ktorý prostriedok patrí, doplním.</p>
<div class="fill">Rozpis regenerácie doplním sem: ako často, aký typ, v ktorý deň.</div>
</section>

<section id="vyziva" class="scroll-mt-24 flex flex-col gap-space-md">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Doplnky výživy</h2>
<p class="max-w-4xl">Bez veľkého rozboru. Dávka podľa telesnej hmotnosti, kedy sa berie a v ktorej fáze prípravy doplním do tabuľky.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Doplnok</th><th>Dávka podľa hmotnosti</th><th>Kedy</th><th>Fáza prípravy</th></tr>
</thead>
<tbody>
<tr><td>Kreatín</td><td class="fill">Doplním</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>Proteín</td><td class="fill">Doplním</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>Elektrolyty</td><td class="fill">Doplním</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>Beta-alanín</td><td class="fill">Doplním</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>Nákopávače, kofeín a taurín</td><td class="fill">Doplním</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>Glutamín</td><td class="fill">Doplním</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>Zinok</td><td class="fill">Doplním</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>Magnézium</td><td class="fill">Doplním</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>Omega-3 olej</td><td class="fill">Doplním</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
</tbody>
</table>
</div>
</section>

<section id="vybavenie" class="scroll-mt-24 flex flex-col gap-space-lg">
<div class="max-w-4xl flex flex-col gap-space-sm">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Vybavenie pri cvičení</h2>
</div>
<div class="grid grid-cols-1 md:grid-cols-2 gap-space-md">
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Ľahká obuv s nízkou podrážkou</h3>
<p>Výpady nemajú ísť zbytočne o centimeter nižšie. Špičky na hrazdu nemajú niesť podrážku ako pridanú záťaž. Nejde sa tu behať, kde hrubá podrážka znamená vyšší komfort.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Magnézium na ruky</h3>
<p>Na úchop, nie ako tabletka z tabuľky vyššie. S magnéziom na dlaniach a bez neho je veľký rozdiel v úchope a v sile úchopu.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Mozolníky</h3>
<p>Hlavne na zhyby a špičky na hrazdu. Chránia pred mozolmi a pred ich strhnutím. Strhnutá koža sa hojí dlho a rozhodí tréningový plán.</p>
</article>
<article class="bg-surface-container-low rounded-lg p-space-lg flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Bandáže na kolená</h3>
<p>Pri výpadoch počas tréningov celé obdobie hrubé volejbalové bandáže s hrubou mäkkou penou. Na súťaži sú zakázané. Tam sú povolené len tenké bandáže.</p>
</article>
</div>
<div class="max-w-4xl flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Oblečenie</h3>
<p>Ľahké a priliehavé. Muži: šortky a tričko alebo tielko. Ženy: legíny a tielko alebo tričko. Hrubé tepláky s ťažkou obuvou sú zlý príklad.</p>
</div>
</section>

<section id="protokoly" class="scroll-mt-24 flex flex-col gap-space-xl">
<div class="max-w-4xl flex flex-col gap-space-md">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">Príklady protokolov</h2>
<p>Pri každom type sú prvé dva týždne a ôsmy týždeň. Je to okno dvoch mesiacov, teda kratšia a strmšia cesta. Dlhšia príprava ide tými istými rebríčkami, len menším krokom a s dlhším pobytom na každom stupni.</p>
<p>Štartovacia váha v sile je 70 % maxima, zaokrúhlená na kotúč. Zhyby a dipy na 1,25 kg, mŕtvy ťah a drep na 2,5 kg. Keď hodnota padne presne medzi dva kotúče, berie sa nižší. Tabuľka nižšie ukazuje krok 2,5 kg na príklade 20 / 50 / 140 kg. Nie je to váha, ktorou má začať každý.</p>
</div>

<article class="flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Sila, ako pribúda váha</h3>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Týždeň</th><th>Zhyb</th><th>Dip</th><th>Mŕtvy ťah alebo drep</th></tr>
</thead>
<tbody>
<tr><td>1</td><td>20 kg</td><td>50 kg</td><td>140 kg</td></tr>
<tr><td>2</td><td>22,5 kg</td><td>52,5 kg</td><td>142,5 kg</td></tr>
<tr><td>8</td><td>37,5 kg</td><td>67,5 kg</td><td>157,5 kg</td></tr>
</tbody>
</table>
</div>
<p class="max-w-4xl font-body-md text-body-md text-on-surface-variant">Série ostávajú 5×4–5 na zhybe a 5×3–5 na dipe aj na mŕtvom ťahu. Pri dlhšej príprave je krok zhybu 1,25 kg.</p>
</article>

<article class="flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Dynamika, Gold</h3>
<p class="max-w-4xl">Práca a oddych sú vždy rovnako dlhé. Nový cvik a dlhší úsek v tomto krátkom okne neprídu v tom istom týždni, okrem skoku, ktorý si krátke okno vynúti. Druhý nožný cvik príde až so šiestimi cvikmi. Do tej chvíle je v zostave len jeden z dvojice drep a príťah, alebo výpady v chôdzi.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Týždeň</th><th>Cviky</th><th>Práca / oddych</th><th>Trvanie</th><th>Nohy</th></tr>
</thead>
<tbody>
<tr><td>1</td><td>3</td><td>1:00 / 1:00</td><td>5:00</td><td>jeden</td></tr>
<tr><td>2</td><td>3</td><td>1:15 / 1:15</td><td>6:15</td><td>jeden</td></tr>
<tr><td>8</td><td>6</td><td>2:00 / 2:00</td><td>22:00</td><td>oba</td></tr>
</tbody>
</table>
</div>
<p class="max-w-4xl"><span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Gold</span></p>
</article>

<article class="flex flex-col gap-space-sm">
<h3 class="font-headline-sm text-headline-sm uppercase">Svalová vytrvalosť, EMOM</h3>
<p class="max-w-4xl">Opakovania v minúte týždeň po týždni rastú. Posledná séria je vyššia ako ostatné, prípadne ide na maximum. Presné počty doplním, preto v tabuľke zatiaľ nie sú.</p>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Týždeň</th><th>Opakovania v minúte</th><th>Posledná séria</th></tr>
</thead>
<tbody>
<tr><td>1</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>2</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
<tr><td>8</td><td class="fill">Doplním</td><td class="fill">Doplním</td></tr>
</tbody>
</table>
</div>
<p class="max-w-4xl"><span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>EMOM</span></p>
</article>

<article class="flex flex-col gap-space-md">
<h3 class="font-headline-sm text-headline-sm uppercase">Intervaly, šprint a tempo</h3>
<p class="max-w-4xl">Pri šprinte sa skracuje okno a počet šprintov v 15 minútach rastie. Šprint ostáva 10 sekúnd. Pri tempe sa najprv predĺži práca a potom skráti okno. S pásom appka kreslí tep a na karte Progres je vidieť, ako sa kondícia v týchto tréningoch posúva.</p>
<p><span class="app-chip"><span class="material-symbols-outlined" aria-hidden="true">phone_iphone</span>Progres</span></p>
<h4 class="font-label-caps text-label-caps uppercase tracking-widest text-primary">Šprint po sile, 15 minút</h4>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Týždeň</th><th>Okno</th><th>Šprint</th><th>Oddych</th><th>Šprintov</th></tr>
</thead>
<tbody>
<tr><td>1</td><td>3:00</td><td>10 s na maximum</td><td>2:50</td><td>5</td></tr>
<tr><td>2</td><td>3:00</td><td>10 s na maximum</td><td>2:50</td><td>5</td></tr>
<tr><td>8</td><td>2:00</td><td>10 s na maximum</td><td>1:50</td><td>7</td></tr>
</tbody>
</table>
</div>
<h4 class="font-label-caps text-label-caps uppercase tracking-widest text-primary">Tempo po EMOM, 30 minút</h4>
<div class="plan-wrap bg-surface-container-low rounded-lg">
<table class="plan-table">
<thead>
<tr><th>Týždeň</th><th>Práca 80–90 %</th><th>Každé</th><th>Oddych</th><th>Úsekov</th></tr>
</thead>
<tbody>
<tr><td>1</td><td>15 s</td><td>3:00</td><td>2:45</td><td>10</td></tr>
<tr><td>2</td><td>20 s</td><td>3:00</td><td>2:40</td><td>10</td></tr>
<tr><td>8</td><td>30 s</td><td>2:00</td><td>1:30</td><td>15</td></tr>
</tbody>
</table>
</div>
</article>
</section>

</div>
</main>
<footer class="w-full border-t border-outline-variant/30 bg-surface-container-lowest">
<div class="w-full max-w-7xl mx-auto px-space-lg lg:px-margin py-space-xl flex flex-col gap-space-lg">
<div class="flex flex-col gap-space-lg md:flex-row md:items-center md:justify-between">
<div class="flex items-center gap-space-md max-w-md">
<img alt="" class="h-12 w-auto object-contain" src="/logo-v1.png">
<div class="flex flex-col gap-space-xs">
<p class="font-body-md text-body-md text-on-surface">Tréningové plány s mobilnou appkou.</p>
<p class="font-body-md text-body-md text-on-surface-variant">Zdravší, rýchlejší, silnejší.</p>
</div>
</div>
<nav class="flex flex-wrap items-center gap-x-space-lg gap-y-space-sm">
<a class="font-label-caps text-label-caps uppercase tracking-widest text-primary" href="/plan-profesional.html">Plán pre profesionálov</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest text-on-surface-variant hover:text-on-surface transition-colors" href="/#plany">Plány</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest text-on-surface-variant hover:text-on-surface transition-colors" href="/metodika.html">Metodika</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest text-on-surface-variant hover:text-on-surface transition-colors" href="/terms.html">Obchodné podmienky</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest text-on-surface-variant hover:text-on-surface transition-colors" href="/privacy.html">Ochrana údajov</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest text-on-surface-variant hover:text-on-surface transition-colors" href="/withdrawal.html">Odstúpenie od zmluvy</a>
<a class="font-label-caps text-label-caps uppercase tracking-widest text-on-surface-variant hover:text-on-surface transition-colors" href="/contact.html">Kontakt</a>
</nav>
</div>
<p class="font-body-md text-body-md text-on-surface-variant">Petrik IT Solutions s. r. o. · IČO 55 247 865 · Ladislava Dérera 2750/4, 831 01 Bratislava</p>
</div>
</footer>
</body>
</html>
'
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';

-- +goose Down
UPDATE products SET plan_slug = NULL, plan_html = NULL
WHERE id = '01a2f3c0-7c11-7a11-9c01-000000000049';
