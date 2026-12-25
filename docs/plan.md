# Celkový plán

Jeden plán stavby. Produkt je v poznámkach `01` až `06`. Tréningový systém a tabuľky prípravy sa nemenia: [03-treningovy-system.md](03-treningovy-system.md) a [07-priklady-planov.md](07-priklady-planov.md). Tento súbor ich obsah neopakuje.

Nahrádza starý development plán, mobilný plán a anglický web plán. Kde sa tie tri bili s poznámkami alebo medzi sebou, platí text nižšie.

## Čo platí

- Prístup k tréningovému programu sa kupuje na webe alebo v appke. Program sa číta v appke a po nákupe na webe aj cez osobný odkaz v prehliadači, PDF príde neskôr. Plán na mieru vzniká len v appke. Pravidlá sú v [05-web-a-treningove-plany.md](05-web-a-treningove-plany.md) a [postup-predaj-treningovych-planov.md](postup-predaj-treningovych-planov.md).
- Premium v appke má tri ceny: mesačne 7.99, ročne 39.00 a lifetime 99.00. Premium je bez reklám, s celou tréningovou históriou, s grafmi a štatistikami zlepšovania výkonu a so všetkými typmi tréningov. Zatiaľ je to len text na obrazovke. Nič sa tým nezamyká.
- Appka sa viaže na telefón. Čo prežije preinštalovanie, je v [04-aplikacia.md](04-aplikacia.md). Prihlásenie e-mailom a cez Google, Apple, Facebook alebo TikTok nie je rozhodnutie.
- Tep ide z hrudného pásu cez štandardný Bluetooth Heart Rate Service a na hodinkách zo senzora hodiniek. Cloudové API Polar a Garmin v pláne nie sú. Správanie je v `04`, implementácia pásu v [app/3_bluetooth_hearh_rate_belt.md](app/3_bluetooth_hearh_rate_belt.md).
- Beží Flutter appka, Go API v `backend/` a statická stránka. Návrh Next.js, Supabase, Vercel, Cloudflare Stream, Firebase, Drift a rozdelenie repozitára na `apps/web` a `apps/mobile` nie je záväzok.

## Systém

- Appka je Flutter. Navigácia je GoRouter, stav je Riverpod. Obal je v `lib/app`, spoločná infraštruktúra v `lib/core`, produktové časti v `lib/features`. Každá časť má vrstvy data, domain a presentation. Obrazovka nevolá sieť ani databázu priamo. Pravidlá kódu sú v [app/flutter_senior_developer_code_standards.md](app/flutter_senior_developer_code_standards.md).
- API je Go. Databáza je Postgres. Zmena schémy ide migráciou. Tajomstvá ostávajú na serveri.
- Konzola v tom istom API spravuje zariadenia, tréningy, účty zariadení, verzie appky a katalóg produktov na predaj. Obsah tréningového plánu pre appku sa spravuje v admine; zákazník ho číta v appke alebo cez osobný odkaz z e-mailu. Verejná je len ukážka.
- Verejná stránka je statický súbor `web/index.html`. Je to predstavenie, nie obchod. Text, farby a to, čo na nej nemá byť, sú v [web/obsah-stranky.md](web/obsah-stranky.md).

`vorkaut.com` a `www.vorkaut.com` smerujú na `72.61.158.103`. Overené 28. novembra 2026. Nameservery ostávajú na Websupporte. Pošta ostáva tam: `MX` na `mailin1.vorkaut.com` a `mailin2.vorkaut.com`. `NS`, `MX`, `TXT` a záznamy pošty sa pri webe neriašia. Ten istý VPS servíruje aj RadarCut, Vorkaut má vlastný vhost a vlastný certifikát. Súbory stránky sú v `/var/www/vorkaut`.

Neskorší názov typu `app.vorkaut.com` potrebuje vlastný A záznam na tento VPS.

## Obchod

Postup stavby je v [08-accounts-and-payments.md](08-accounts-and-payments.md). Na webe cez GoPay sa predávajú jednorazové plány a upgrady — odomknú obsah v appke a premium bez dátumu konca. V appke cez Apple a Google idú plány, upgrady a predplatné. Appka GoPay neotvára. Ceny programov na webe sa nastavujú v konzole.

Kým sa obchod dopĺňa, nič z neho sa nedopĺňa vymyslenou cenou, FAQ ani číslom, ktoré nie je v `03` alebo `07`.

- Účet existuje preto, aby sa dalo zaplatiť, dostať potvrdenie, prihlásiť sa v appke, odomknúť plán a premium a ten istý účet používať na viacerých telefónoch. Každý telefón má vlastné prihlásenie. Premium a zakúpené plány patria účtu, takže ich dostane každý prihlásený telefón. Samotné overenie e-mailu premium neudelí. História tréningu, nastavenia a onboarding ostávajú na telefóne, ktorý ich uložil.
- Záznam platby a oprávnenie na obsah v appke sú dve veci. Vrátenie platby oprávnenie zruší. Opakované hlásenie o tej istej platbe druhé oprávnenie nevytvorí.
- Obsah plánu v appke sa môže po predaji aktualizovať na serveri. Kupujúci vždy vidí aktuálnu verziu po overení oprávnenia. Obrázky len s právom ich použiť.
- Právne texty sú hotové pred prvou skutočnou platbou. Kupujúci má kam napísať. Databáza v produkcii má zálohu.
- Majiteľ vie program založiť, upraviť, archivovať, publikovať a oceniť bez zmeny kódu. Verzie ostávajú. Cviky sa dajú použiť vo viacerých programoch. Prístup sa dá udeliť a vziať, so záznamom kto a prečo.

## Appka, čo nie je dopísané

Paywall ukazuje tri ceny a štyri vety o premium. Otvára sa v dev režime cez Nastavenia, kategória Pages. Ako sa premium odomkne, je v [08-accounts-and-payments.md](08-accounts-and-payments.md).

Menu malo v starej vete vedieť zmeniť tréningový plán, otvoriť upgrade na pro verziu, odhlásiť a ukázať verziu appky. Upgrade aj odhlásenie visia na paywalle a účte, ktoré nie sú rozhodnuté. Samostatná špecifikácia menu nie je.

## Zo starých plánov, čo sa neprebralo

Toto nie sú úlohy. Je to záznam, aby sa tie nápady nevrátili ako keby už boli schválené.

- Referencie na webe.
- Hárok progresu ako súčasť statického plánu. Zápis patrí appke.
- Ďalšie plány pre beh, všeobecnú silu a všeobecnú kondíciu mimo Fitness Challenge.
- Knižnica videí cvičení a automatický prechod na ďalšie video.
- Pripomienky tréningu, oznámenia o obnove predplatného, o zlyhaní platby a o novom programe.
- Rozdelenie práce medzi konkrétne AI modely.
