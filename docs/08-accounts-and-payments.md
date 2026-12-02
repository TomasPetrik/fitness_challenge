# Účty, platby a premium

Poradie stavby zákazníckych účtov, predaja PDF na webe a brány funkcií v appke. Každá fáza je jeden krok na posúdenie. Ďalšia fáza začne až po skontrolovaní a prijatí tej aktuálnej.

Obhliadka je hotová. Beží Go API v `backend/`, MySQL 8.0 databáza `fch`, statická stránka vo `web/` a Flutter appka. Synchronizácia zariadenia, tréningy a prihlásenie do konzoly ostávajú tak, ako sú.

## Dva produkty

Sú to rôzne predaje. Platba v appke neobsahuje PDF. Platba na webe neprechádza cez Apple ani Google.

**Tréningový program na webe.** Kupujúci zaplatí raz cez GoPay a dostane to PDF a prístup k tomu programu. Premium z toho vznikne len vtedy, keď daný balík premium výslovne obsahuje. Nevznikne z nej predplatné v App Store ani v Obchode Play.

**Odomknutie v appke.** Pre toho, kto PDF nikdy nekúpil. Buď zaplatí v appke, alebo ostane pri voľných funkciách. Predaj v appke je predplatné alebo jednorazová platba cez Apple a Google. Odomkne len premium. Neobsahuje tréningový program a nedodá PDF.

Telefón bez oboch nákupov ostáva voľný: tréning je dostupný, história, analytika a progres nie. Kupujúci z webu, ktorý ten e-mail v appke ešte neoveril, ostáva pri voľných funkciách až do overenia. Kupujúci v appke zakúpený program nevidí, kým si ho nekúpi aj na webe.

Platby v obchodoch sú neskoršia fáza. Táto stavba rozdelenie zapíše a premium udeľuje len z GoPay. V appke sa nič neúčtuje.

## Rozhodnutia

- Appka sa otvorí bez účtu. Prihlásenie e-mailom a kódom pripojí nákupy z webu. Premium sa tým samo neudelí.
- Ten istý účet funguje na viacerých telefónoch. Každý telefón má vlastnú reláciu. Premium a zakúpené programy patria účtu, takže ich dostane každý prihlásený telefón. História tréningu, nastavenia a onboarding ostávajú na telefóne, ktorý ich uložil.
- Voľný telefón môže trénovať. História, analytika a progres čakajú na premium. Vo voľnej verzii sa tréningy ukladajú a synchronizujú, používateľ ich len nevidí. Ďalšie voľné limity sa pomenujú neskôr a pridajú sa do jednej politiky, nie roztrúsene po obrazovkách.
- Tréningy, nastavenia a onboarding sa naďalej synchronizujú tokenom zariadenia na každom telefóne. Neskorší nákup vie ukázať históriu, ktorá sa už zaznamenala. Samotná obrazovka histórie ostáva zatvorená, kým nie je premium.
- GoPay beží na webe pre jednorazový tréningový plán. Server sa GoPay opýta na stav platby skôr, než pridelí program. Premium pridá len vtedy, keď ho balík obsahuje. Aplikácie pre iOS a Android nikoho na GoPay neposielajú.
- Kým kupujúci z webu v appke neoverí ten istý e-mail, telefón ostáva pri voľných funkciách.
- Názov produktu, opis, PDF a cena sa upravujú v existujúcej konzole. Pokladňa číta cenu z MySQL.
- Dev aj prod držia jednu spoločnú databázu `fch`.
- Identita prihlásenia je nový riadok v `users`. Stojí vedľa existujúcej tabuľky zariadení `accounts`. Operátori konzoly ostávajú v `admins`.
- Zákaznícke API cesty sú pod `/api/v1/`.
- Žiadosť o overovací kód vráti tú istú odpoveď bez ohľadu na to, či ten e-mail niečo kúpil.
- HTTP vrstva vo Flutteri prejde na Dio a Retrofit. Tá výmena je vlastná fáza, pred obrazovkami prihlásenia, aby sa prihlásenie písalo raz.

## Cesta používateľa

Host môže appku otvoriť bez účtu. Pri štarte sa ticho overí, či už existuje platná relácia. Ak áno, načítajú sa oprávnenia. Ak nie, človek pokračuje ako host. Uvítacia obrazovka prihlásenie nevynucuje.

Paywall je existujúca obrazovka Premium. Úvodné ceny sú mesačne 7,99 €, ročne 39 € a lifetime 99 €. Neskôr ich dodá App Store alebo Google Play. Paywall sa dá zavrieť. Neukáže sa znova tomu, kto už má potrebné oprávnenie.

Otvorí sa:

- po onboardingu ako voliteľná ponuka,
- keď host siahne na premium funkciu,
- keď prihlásený človek bez oprávnenia siahne na premium funkciu,
- z časti Premium v profile.

Na paywalle je blok „Already purchased?“. Text: „Already have a Vorkaut training plan? Unlock your purchases using your email address.“ Tlačidlo „UNLOCK MY PURCHASE“ otvorí e-mail, pošle šesťciferný kód cez `POST /api/v1/auth/request-code`, overí ho cez `POST /api/v1/auth/verify-code`, vytvorí alebo nájde účet, prepojí nákupy z webu a načíta oprávnenia. Ten istý program sa nekupuje znova.

Program a premium sú dve oprávnenia. Nákup programu dá ten program. Plné premium vznikne len z balíka, ktorý premium obsahuje, z aktívneho predplatného, z lifetime premium alebo z ručného udelenia správcom.

„Restore Purchases“ obnoví nákupy z App Store a Google Play. Nie je to ten istý krok ako e-mailový kód. Server potvrdenie z obchodu overí a zapíše oprávnenie.

Profil obsahuje prihlásenie, e-mail, zakúpené programy, stav premium, správu predplatného, obnovenie nákupov, odhlásenie a aktívne relácie. Platná relácia sa pri ďalšom štarte znova nepýta kód.

Zdroje nákupu ostávajú `gopay`, `apple`, `google` a `admin`. Server je jediný zdroj pravdy. Appka nikoho neposiela na GoPay.

```mermaid
flowchart TD
  start[Prvý štart] --> session{Platná relácia?}
  session -->|áno| load[Načítať oprávnenia]
  load --> dash[Nástenka]
  session -->|nie| guest[Host]
  guest --> onboard[Onboarding]
  onboard --> offer[Voliteľný paywall]
  offer -->|zatvoriť| dash
  dash --> gate{Premium funkcia}
  gate -->|má oprávnenie| open[Otvoriť funkciu]
  gate -->|nemá| paywall[Paywall]
  profile[Profil] --> paywall
  paywall -->|zatvoriť| dash
  paywall --> unlock[Unlock my purchase]
  unlock --> email[E-mail z webu]
  email --> otp[Šesťciferný kód]
  otp --> linked[Prepojiť nákupy]
  linked --> dash
  paywall --> store[Nákup v obchode]
  store --> dash
  paywall --> restore[Restore purchases]
  restore --> dash
  profile --> account[Účet, programy, relácie]
```

## Fáza 1 — Obhliadka

Hotovo. Schéma ani správanie appky sa nemenili.

- [x] Prečítané Go API, goose migrácie, konzola, Flutter klient a statická stránka.
- [x] Prečítaná živá schéma MySQL 8.0.46. Použitá migrácia je `0009`. Tabuľky sú `accounts`, `devices`, `trainings`, `device_profiles`, `device_settings`, `device_training_plans`, `admins`, `admin_sessions`, `app_update_policies`.
- [x] Potvrdené, že `accounts` je prázdna a registrácia ju nepoužíva. Telefón je dnešná identita, cez hash tokenu zariadenia.
- [x] Potvrdené, že Apache na `vorkaut.com` preposiela `/api/`, `/admin` a `/healthz` na produkčné API.
- [x] Potvrdené, že nie je pokladňa, katalóg produktov, odosielanie e-mailov, GoPay klient ani zákaznícke prihlásenie.
- [x] Zapísané rozpory so staršími poznámkami o obchode v `docs/plan.md` a vyriešené v rozhodnutiach vyššie.

Používateľský scenár nie je. Appka sa v tejto fáze nemení.

## Prepínač prístupu

Nie je to ešte nákup. Rozhoduje, či appka beží ako voľná, alebo ako verzia s paywallom. Platí globálne a dá sa prepísať na jednom zariadení alebo na jednom účte. Zariadenie má prednosť pred účtom, účet pred globálnym režimom. Prázdna voľba na zariadení alebo účte znamená „ako globálne“.

- [x] Tabuľka `access_preview` a migrácia `0010`.
- [x] Migrácia `0011` pridá `access_mode` na `devices` a `accounts`.
- [x] `GET /api/v1/app/config` vráti vyriešený `access.mode` pre token zariadenia.
- [x] Konzola: globálne na `/admin/access`, na detaile zariadenia a na detaile účtu.
- [x] Free: história je otvorená a paywall sa nezobrazí.
- [x] Premium: ikona histórie v spodnej lište je vypnutá a vpravo hore je žltá korunka, ktorá otvorí paywall. Tréningy sa ukladajú a synchronizujú ďalej.
- [ ] Ďalšie zatvorené obrazovky pribudnú, keď budú pomenované.

Scenáre:

- [x] Globálne Free: história sa otvorí, korunka vpravo hore nie je.
- [x] Globálne Premium: ikona histórie je sivá a klepnutie ju neotvorí, korunka otvorí paywall. Nový tréning sa aj tak uloží.
- [x] Zariadenie nastavené na Free ostane otvorené, aj keď je globálne Premium.
- [x] Zariadenie „ako globálne“ a účet Premium: telefón prepojený s tým účtom dostane Premium. Telefón bez účtu ostane pri globálnom režime.
- [x] Po zmene v konzole appka nový režim načíta pri návrate do popredia.

## Fáza 2 — Databáza

Jedna nová goose migrácia, `0012`. Existujúce tabuľky ostávajú, ako sú. Žiadne ukážkové ceny a žiadna zmena synchronizácie zariadenia.

- [x] Pridať `users` s jedinečným normalizovaným e-mailom, časom overenia, stavom, posledným prihlásením a hashom hesla.
- [x] Pridať `customers` s jedinečným normalizovaným e-mailom a nulovateľným jedinečným `user_id`.
- [x] Pridať `user_profiles` pre meno a obrázok zákazníka. `device_profiles` ostáva profil športovca na telefóne.
- [x] Pridať `otp_challenges` s hashom kódu, účelom, počtom pokusov, expiráciou a časom spotrebovania.
- [x] Pridať `user_sessions` s SHA-256 hashom obnovovacieho tokenu, rodinou tokenu, poľami zariadenia, expiráciou a zrušením.
- [x] Pridať `password_resets` pre jednorazovú obnovu hesla.
- [x] Pridať `products` len pre PDF programy na webe: cena v najmenších jednotkách, mena, umiestnenie PDF, príznak aktivity a príznak `includes_premium`. Produkty z obchodov nie sú riadky v tomto katalógu.
- [x] Pridať `orders` so zákazníkom, produktom, sumou, menou, referenciou poskytovateľa a stavom platby.
- [x] Pridať `entitlements` pre `purchased_program`, `premium` a `subscription`, zo zdrojov `gopay`, `apple`, `google` alebo `admin`. Premium z GoPay vznikne len pri produkte s `includes_premium`. Predaj cez Apple alebo Google zapisuje `premium` alebo `subscription`.
- [x] Pridať `payment_events` s jedinečným identifikátorom udalosti poskytovateľa.
- [x] Pridať `audit_logs`.
- [x] Použiť `CHAR(36)` UUID v7, `DATETIME(6)`, InnoDB a tú istú znakovú sadu ako `0001_init.sql`.
- [x] Spustiť `migrate up` na spoločnej databáze a overiť goose verziu `0012`.

Scenáre:

- [ ] Otvoriť appku, odcvičiť tréning a nájsť ho v histórii. Nastavenia a onboarding ostanú na telefóne. Nové tabuľky sú prázdne a nič v appke sa nemení.

## Fáza 3 — Účet e-mailom a heslom

Len backend. Appka sa správa tak ako dnes. Registrácia a prihlásenie fungujú vo voľnom aj v premium režime. Všetky e-maily odchádzajú z `verification@vorkaut.com`, meno odosielateľa je Vorkaut.

- [x] Pridať rozhranie odosielateľa e-mailov. Vývojový ovládač správu zaznamená a kód ani heslo do logov nezapíše. Resend je prvý skutočný ovládač, vybraný cez `EMAIL_PROVIDER`.
- [x] Registrácia a prihlásenie e-mailom a heslom. Heslo sa ukladá len ako Argon2id hash. Používateľ si práva správcu nepridelí.
- [x] Zabudnuté heslo: jednorazový odkaz, platnosť 30 minút, jedno použitie. Po nastavení nového hesla sa staré relácie zrušia.
- [x] Pridať OTP e-mail pre overenie nákupného e-mailu: predmet „Your Vorkaut verification code“, HTML aj čistý text, platnosť päť minút.
- [x] `POST /api/v1/auth/request-code` normalizuje e-mail, v MySQL obmedzí počet podľa e-mailu a IP, uloží Argon2id hash kryptografického šesťciferného kódu a vráti jednu všeobecnú odpoveď.
- [x] `POST /api/v1/auth/verify-code` v transakcii kód spotrebuje, v prípade potreby vytvorí používateľa, prepojí zodpovedajúceho zákazníka, keď existuje, a odmietne zákazníka už prepojeného s iným používateľom.
- [x] Vydá 15-minútový JWT prístupový token a 30-dňový obnovovací token. Uloží sa len hash obnovovacieho tokenu.
- [x] `POST /api/v1/auth/refresh` obnovovací token vymení a pri opätovnom použití starého tokenu zruší celú rodinu.
- [x] `POST /api/v1/auth/logout` a `POST /api/v1/auth/logout-all`.
- [x] `GET /api/v1/auth/me`, `GET /api/v1/auth/sessions` a `DELETE /api/v1/auth/sessions/{id}`.
- [x] Nové premenné prostredia zapísať do `backend/deploy/env.dev.example` a `env.prod.example`. Skutočné tajomstvá ostanú na serveri.
- [x] Prípady hesla, kódu, JWT a obnovenia tokenu sú pokryté testami, ktoré nepoužívajú databázu `fch`.

Scenáre, zatiaľ cez API, kým nie sú obrazovky:

- [ ] Registrácia s krátkym heslom neprejde. Správne heslo účet vytvorí a neudelí práva správcu.
- [ ] Prihlásenie pred overením e-mailu token nedá a pošle kód. Zlé heslo aj neznámy e-mail dostanú tú istú odpoveď.
- [ ] Zabudnuté heslo: odkaz platí raz. Druhé použitie zlyhá a staré relácie sú preč.
- [ ] Žiadosť o kód vráti tú istú odpoveď, či e-mail niečo kúpil, alebo nie.
- [ ] Zlý kód, použitý kód, vypršaný kód a priveľa pokusov účet neotvoria.
- [ ] Správny kód pripojí nákupy toho e-mailu. E-mail už prepojený s iným účtom sa odmietne.
- [ ] Obnova tokenu vydá nový pár. Starý obnovovací token použitý znova zruší celú rodinu relácií.
- [ ] Odhlásenie na jednom telefóne nechá druhý prihlásený. Odhlásenie všade zruší oba.

## Fáza 4 — Produkty v konzole

Majiteľ nastaví katalóg bez zmeny kódu. Verejná stránka zatiaľ nepredáva.

- [x] Stránky v konzole na vytvorenie produktu, úpravu názvu a opisu, nastavenie ceny v EUR, zverejnenie a skrytie.
- [x] Nahrať PDF plánu do úložiska mimo `/var/www/vorkaut`. Verejná stránka tú cestu neprečíta.
- [x] `GET /api/v1/products` vráti aktívne produkty a cenu z databázy.
- [x] Záznam v audite pri každej zmene ceny a zverejnenia.

Scenáre:

- [ ] Správca založí program, nastaví cenu, skryje ho a znova ho zverejní. Skrytý program verejný zoznam neukáže.
- [ ] Zmena ceny je v audite aj s tým, kto ju urobil.
- [ ] Adresa PDF na webe súbor nevráti. Súbor leží mimo verejného priečinka.

## Fáza 5 — Oprávnenia

O prístupe rozhoduje server. Appka neukladá pravdivostnú hodnotu premium ako zdroj pravdy.

- [x] Služba oprávnení: udeliť, vziať, expirovať a čítať aktívne riadky používateľa.
- [x] `GET /api/v1/me/entitlements` vráti premium, `premium_valid_until` a zakúpené programy. Premium môže byť pravda aj pri prázdnom zozname programov.
- [x] Vrátený alebo zrušený riadok neudeľuje nič. Druhá platba tej istej objednávky nepridá druhý riadok.
- [x] Správca vie oprávnenie udeliť a vziať, so záznamom v audite.
- [x] Používateľ číta len svoje programy.

Scenáre:

- [ ] Účet s programom a bez premium vidí program a premium má vypnuté.
- [ ] Skončené, odobraté alebo vrátené oprávnenie prístup nedá.
- [ ] Druhá platba tej istej objednávky druhé oprávnenie nevytvorí.
- [ ] Jeden účet neprečíta program iného účtu.
- [ ] Správca oprávnenie udelí a potom ho vezme. Oba kroky sú v audite.

## Fáza 6 — GoPay

Len platby na webe. Najprv skúšobné prostredie.

- [ ] Serverový klient aktuálneho GoPay REST API. Prihlasovacie údaje ostávajú v prostredí servera.
- [ ] `POST /api/v1/payments/gopay/create` načíta cenu produktu z MySQL, nájde alebo vytvorí zákazníka, otvorí čakajúcu objednávku a vráti presmerovanie na GoPay.
- [ ] `POST /api/v1/payments/gopay/webhook` načíta platbu z GoPay, skontroluje objednávku, sumu a menu a uloží riadok do `payment_events`.
- [ ] Pri `PAID` označí objednávku ako zaplatenú a zákazníkovi udelí `purchased_program`. `premium` pridá len vtedy, keď produkt má príznak, že premium obsahuje. Samotný tréningový plán doživotné premium nevytvorí.
- [ ] Pri `CANCELED`, `TIMEOUTED`, `REFUNDED` a `PARTIALLY_REFUNDED` aktualizuje objednávku a vezme prístup, keď platba už neplatí.
- [ ] Opakované hlásenia nechajú jednu objednávku a jeden pár oprávnení.
- [ ] Poslať potvrdenie nákupu. Správa nesie názov programu, referenciu objednávky a bezpečný odkaz na stiahnutie.
- [ ] Návratová adresa v prehliadači zmení len stránku. Premium neudelí.

Scenáre, najprv v skúšobnom GoPay:

- [ ] Zaplatený program bez `includes_premium` dá len ten program.
- [ ] Zaplatený balík s `includes_premium` dá program aj premium.
- [ ] Zrušená a vypršaná platba oprávnenie nevytvorí.
- [ ] Vrátená platba prístup vezme.
- [ ] Návrat prehliadača na stránku úspechu sám nič neodomkne.
- [ ] Hlásenie s inou sumou alebo menou oprávnenie nevytvorí.
- [ ] Druhé hlásenie tej istej platby druhú objednávku nevytvorí.
- [ ] Kupujúci dostane e-mail s názvom programu a odkazom na stiahnutie.

## Fáza 7 — Pokladňa na webe

Statická stránka platbu začne. O úspechu platby nerozhoduje.

- [ ] Krok pokladne na `vorkaut.com`: vybrať aktívny program, zadať e-mail a pokračovať na GoPay.
- [ ] Stránka ukáže cenu, ktorú vráti `GET /api/v1/products`.
- [ ] Stránky úspechu a neúspechu vysvetlia ďalší krok: stiahnuť appku a overiť ten istý e-mail.
- [ ] Právne stránky ostávajú prepojené pred prvou ostrou platbou.

Scenáre:

- [ ] Človek vyberie zverejnený program, napíše e-mail a dostane sa na GoPay. Cena je tá z konzoly.
- [ ] Skrytý program sa kúpiť nedá.
- [ ] Stránka po návrate z GoPay povie stiahnuť appku a overiť ten istý e-mail. Sama nič neodomkne.
- [ ] Neúspešná platba tiež nič neodomkne.

## Fáza 8 — Dio a Retrofit

V existujúcej appke nahradiť `package:http`. Správanie registrácie zariadenia, synchronizácie tréningov, nastavení a plánov ostáva rovnaké.

- [ ] Pridať `dio`, `retrofit` a `json_annotation`. Na generovanie kódu pridať `retrofit_generator`, `json_serializable` a `build_runner`.
- [ ] Jeden Dio klient v `lib/core/network`, s interceptorom tokenu zariadenia, ktorý používa dnešné API.
- [ ] Presunúť dnešné volania `FitnessApi` na rozhranie Retrofit a vygenerovaného klienta.
- [ ] Token zariadenia držať vo Flutter Secure Storage.
- [ ] Spustiť existujúce Flutter testy a opraviť miesta, kde sa klient skladá.

Scenáre:

- [ ] Nová inštalácia aj preinštalovanie na tom istom telefóne načíta nastavenia, onboarding a tréningy. Prihlásenie sa nepýta.
- [ ] Tréning odcvičený offline sa po pripojení odošle ako doteraz.

## Fáza 9 — Voliteľné prihlásenie v appke

Vstupom ostáva nástenka. Registrácia a prihlásenie e-mailom a heslom sú dostupné vo voľnom aj v premium režime. Obnova hesla príde z `verification@vorkaut.com`.

- [ ] Obrazovky registrácie, prihlásenia a zabudnutého hesla.
- [ ] V nastaveniach otvoriť „I already purchased a training program“.
- [ ] Obrazovka e-mailu, potom obrazovka šesťciferného kódu s vložením zo schránky, odpočtom pred opätovným odoslaním a chybovými stavmi z API.
- [ ] Uložiť prístupový aj obnovovací token do Flutter Secure Storage.
- [ ] Retrofit klient prihlásenia pre cesty `/api/v1/auth`.
- [ ] Interceptor obnovenia, ktorý pustí naraz len jedno obnovenie a potom zopakuje pôvodnú požiadavku.
- [ ] Neúspešné obnovenie zmaže reláciu používateľa a token zariadenia nechá na mieste, takže telefón sa vráti do voľnej appky.
- [ ] Po prihlásení načítať používateľa a oprávnenia.
- [ ] Ten istý e-mail na ďalšom telefóne otvorí druhú reláciu a načíta to isté premium a tie isté programy. Odhlásenie na jednom telefóne nechá druhý prihlásený.
- [ ] Odhlásenie zruší reláciu na serveri pre tento telefón.

Scenáre:

- [ ] Prvý štart bez účtu nechá človeka vojsť ako hosťa. Prihlásenie sa nevynúti.
- [ ] Registrácia, prihlásenie a zabudnuté heslo sa dajú prejsť vo Free aj v Premium režime.
- [ ] Druhé spustenie appky s platnou reláciou kód znova nepýta.
- [ ] Z paywallu „UNLOCK MY PURCHASE“: e-mail z webu, vloženie kódu, odpočet pred novým kódom, zlý kód a vypršaný kód.
- [ ] Správny kód otvorí nástenku a ukáže programy toho e-mailu. Premium je zapnuté len vtedy, keď ho nákup obsahuje.
- [ ] Ten istý účet na druhom telefóne dostane tie isté programy. Odhlásenie na jednom nechá druhý prihlásený.
- [ ] Keď obnova relácie zlyhá, telefón ostane ako hosť a tréningy na zariadení ostanú.

## Fáza 10 — Brána premium

Jedna politika rozhoduje, čo smie voľný telefón otvoriť. Prvá zatvorená sada je história, analytika a progres.

- [ ] Pridať jednu politiku funkcií čítanú z `GET /api/v1/me/entitlements`. Odhlásený telefón používa voľnú politiku.
- [ ] Za túto politiku zatvoriť kartu histórie a detail histórie, s krátkym vysvetlením a cestou na overenie nákupu.
- [ ] Za tú istú politiku zatvoriť analytiku a zobrazenia progresu.
- [ ] Nechať dostupné tréning, štandardy, časovač, tep, onboarding a nastavenia.
- [ ] Obnoviť oprávnenia po prihlásení, pri návrate appky do popredia a z obrazovky účtu.
- [ ] Paywall ukáže mesačne 7,99 €, ročne 39 € a lifetime 99 € ako úvodné ceny. Skutočné ceny neskôr prídu z App Store a Google Play. Dá sa zavrieť. Neotvorí GoPay. Človeku, ktorý už má potrebné oprávnenie, sa neukáže znova.
- [ ] V politike nechať pomenovaný zoznam pre neskoršie rozhodnutia o voľných funkciách.

Scenáre:

- [ ] Hosť klepne na históriu, otvorí sa paywall a dá sa zavrieť. História ostane zatvorená. Tréning sa uloží.
- [ ] Po onboardingu sa paywall dá zavrieť a appka pokračuje.
- [ ] Prihlásený bez oprávnenia pri histórii uvidí ten istý paywall.
- [ ] Účet, ktorý má len program bez premium, históriu neotvorí.
- [ ] Účet s premium paywall znova neuvidí a história sa otvorí.
- [ ] Korunka v profile otvorí paywall. GoPay sa v appke neotvorí.

## Fáza 11 — Programy, PDF a účet

Prihlásený kupujúci vidí, čo predaj na webe pridelil.

- [ ] Moje programy, z odpovede oprávnení.
- [ ] Detail programu a stiahnutie PDF, ktoré API pošle len pri aktívnom oprávnení.
- [ ] Obrazovka účtu: e-mail, stav premium, programy a odhlásenie.
- [ ] Aktívne relácie, zrušenie jednej relácie a odhlásenie všade.
- [ ] Vrátenie platby alebo odobratie oprávnenia skryje PDF pri najbližšom obnovení oprávnení.

Scenáre:

- [ ] Prihlásený kupujúci vidí len svoje programy a stiahne PDF.
- [ ] Cudzí program v zozname nie je a jeho odkaz súbor nevráti.
- [ ] Po vrátení platby PDF pri ďalšom obnovení zmizne.
- [ ] Účet ukáže e-mail, stav premium, relácie, odhlásenie jedného telefónu a odhlásenie všade.

## Fáza 12 — Správa v konzole a kontroly pred vydaním

Konzola po spustení obchod prevádzkuje. Produkčné tajomstvá ostávajú ručné. Dnešný stav ukazuje zariadenia, tréningy, verzie appky a prepínač Free / Premium. Nižšie je to, čo má správca vidieť navyše, keď kontroluje, či systém drží pokope.

Na úvodnej stránke, v jednom pohľade:

- [ ] Nové účty, neoverené e-maily a posledné prihlásenia.
- [ ] Zákazníci, ktorí zaplatili na webe a ešte nemajú pripojený účet v appke.
- [ ] Objednávky podľa stavu: čaká, zaplatené, zrušené, vypršané, vrátené.
- [ ] Aktívne, skončené a odobraté oprávnenia, oddelene program a premium.
- [ ] Zlyhané alebo nezpracované hlásenia z GoPay.
- [ ] Počet zariadení vo Free, v Premium a v režime „ako globálne“.
- [ ] E-maily, ktoré sa nepodarilo odoslať. V zozname nie je kód ani heslo.

Na detaile človeka:

- [ ] E-mail, či je overený, posledné prihlásenie a prepojený zákazník z webu.
- [ ] Jeho zariadenia a režim prístupu.
- [ ] Objednávky so sumou z databázy, menou, stavom a referenciou GoPay.
- [ ] Oprávnenia: typ, zdroj (`gopay`, `apple`, `google`, `admin`), platnosť a či ide o program alebo premium.
- [ ] Aktívne relácie a tlačidlo na zrušenie jednej alebo všetkých.
- [ ] Záznam, kto oprávnenie udelil alebo vzal a prečo.

Na kontrole platieb:

- [ ] Objednávka, pri ktorej suma alebo mena z GoPay nesedí s databázou, je označená a premium z nej nevzniklo.
- [ ] Opakované hlásenie tej istej platby je vidno raz, so stavom spracované.
- [ ] Vrátená platba ukáže, ktoré oprávnenie sa zobralo.

Na kontrole bezpečnosti:

- [ ] Počty zlých prihlásení, vyčerpaných pokusov o kód a zrušených rodín obnovovacích tokenov. Samotné kódy a tokeny sa nezobrazujú.
- [ ] Zablokované účty.
- [ ] Kto zmenil cenu programu, príznak `includes_premium` alebo režim Free / Premium.

- [ ] Zobrazenia v konzole pre zákazníkov, objednávky, stav platby, používateľov, relácie, oprávnenia a zlyhané platobné udalosti.
- [ ] Správca vie zrušiť reláciu zákazníka.
- [ ] Automatické testy cesty zaplatenej objednávky: webhook, zákazník, OTP, prepojenie, oprávnenia, premium.
- [ ] Testy na nesprávnu sumu, duplicitný webhook, vrátenie platby a druhého používateľa, ktorý sa snaží program prečítať.
- [ ] Napísať zoznam pre majiteľa: hodnoty obchodníka GoPay, doména Resend a DNS na Websupporte a súbor prostredia na serveri.
- [ ] Nasadiť API a spustiť `migrate up` až keď je migrácia tej fázy pripravená. Statická pokladňa ide von cez `./web/deploy.sh`.

Scenáre:

- [ ] Správca nájde zákazníka, ktorý zaplatil a ešte nemá účet v appke.
- [ ] Správca nájde zlyhané hlásenie z GoPay a vidí, že z neho oprávnenie nevzniklo.
- [ ] Správca zruší reláciu a ten telefón sa vráti medzi hostí.
- [ ] V konzole nie je vidno overovací kód, heslo ani obnovovací token.
- [ ] Zmena ceny a zmena Free / Premium je v audite aj s menom správcu.

## Ručné nastavenie, keď ho daná fáza potrebuje

Tieto hodnoty sa tu nevymýšľajú. Každá sa skopíruje do `/etc/fch-api/prod.env` na serveri.

GoPay, kým fáza 6 má vziať skutočnú platbu:

- Obchodnícky účet na [GoPay](https://www.gopay.com/). Skúšobná brána `https://gw.sandbox.gopay.com/api`, produkčná brána `https://gate.gopay.cz/api`.
- Skopírovať GoID, Client ID a Client Secret do `GOPAY_GOID`, `GOPAY_CLIENT_ID` a `GOPAY_CLIENT_SECRET`.
- Adresu hlásení nastaviť na `https://vorkaut.com/api/v1/payments/gopay/webhook`.
- Na tom obchodníkovi zapnúť spôsoby platby vrátane karty. Apple Pay a Google Pay sa objavia, až keď ich obchodník má.

E-mail, kým fáza 3 má poslať overovací kód alebo obnovu hesla. Všetko ide z `verification@vorkaut.com`:

- Účet Resend, doména `vorkaut.com`, odosielateľ `verification@vorkaut.com`.
- SPF, DKIM a DMARC na Websupporte. Existujúce MX nechať na `mailin1.vorkaut.com` a `mailin2.vorkaut.com`.
- API kľúč skopírovať do `EMAIL_API_KEY`.

## Neskôr — odomknutie v appke

Nie je súčasť fáz 2–12. Stavia sa, keď paywall už vie zobraziť ponuku a server overí potvrdenie z obchodu. RevenueCat sa nepoužíva. Server sám overí nákup u Apple a u Google a zapíše oprávnenie.

Pred prvým skutočným nákupom v appke sa v oboch obchodoch založia tri produkty. Ceny na paywalle sú len úvodné, kým ich obchody nevrátia.

- Mesačne 7,99 €: automaticky obnovované predplatné.
- Ročne 39 €: automaticky obnovované predplatné.
- Lifetime 99 €: jednorazový nenakupovateľný produkt, nie predplatné.

V App Store Connect pri aplikácii `com.petrixon.fch` a v Google Play Console pri tej istej aplikácii. Identifikátory produktov sa potom zapíšu do prostredia servera. Samotné nákupy PDF na webe cez GoPay tieto produkty nepotrebujú.

- [ ] Predplatné Apple a jednorazové odomknutie Apple, overené serverom z potvrdenia obchodu.
- [ ] Predplatné Google Play a jednorazové odomknutie Google Play, overené rovnako.
- [ ] Každý overený nákup v obchode zapíše `premium` alebo `subscription` so zdrojom `apple` alebo `google`. Nezapíše `purchased_program` a nepripojí PDF.
- [ ] Skončené predplatné premium vezme. Jednorazové odomknutie v obchode ostáva, kým ho správca neodoberie.
- [ ] Obrazovka premium spustí nákup v obchode. GoPay stále neotvorí.
- [ ] Obnovenie nákupov ide cez Apple a Google, oddelene od e-mailového kódu. Server potvrdenie overí a zapíše oprávnenie.
- [ ] Tomu, kto už má platné premium, sa ten istý odomyk nekúpi znova.

Scenáre:

- [ ] Predplatné alebo jednorazový nákup v obchode odomkne premium a PDF nepridá.
- [ ] Skončené predplatné premium vezme. Jednorazové odomknutie ostane.
- [ ] Obnovenie nákupov nežiada e-mailový kód.
- [ ] Účet, ktorý premium už má, paywall na ten istý nákup znova neponúkne.
