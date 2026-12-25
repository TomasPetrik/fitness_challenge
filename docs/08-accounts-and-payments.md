# Účty, platby a premium

Poradie stavby zákazníckych účtov, predaja tréningových plánov a brány funkcií v appke. Každá fáza je jeden krok na posúdenie. Ďalšia fáza začne až po skontrolovaní a prijatí tej aktuálnej.

**Produkt:** tréningový plán sa nepredáva ako PDF. Obsah je výhradne v aplikácii. [05-web-a-treningove-plany.md](05-web-a-treningove-plany.md), [postup-predaj-treningovych-planov.md](postup-predaj-treningovych-planov.md).

Obhliadka je hotová. Beží Go API v `backend/`, MySQL 8.0 databáza `fch`, statická stránka vo `web/` a Flutter appka. Synchronizácia zariadenia, tréningy a prihlásenie do konzoly ostávajú tak, ako sú.

## Dva kanály predaja

Platba na webe neprechádza cez Apple ani Google. Predplatné sa na webe nepredáva.

**Web (GoPay).** Kupujúci zaplatí raz za plán alebo upgrade. Dostane e-mail s potvrdením, odkazom na nastavenie hesla a inštrukciou nainštalovať appku. E-mail má aj osobný odkaz na čítanie programu v prehliadači. Po prihlásení rovnakým e-mailom sa odomkne tréningový plán v appke a premium bez dátumu konca. Žiadna príloha, PDF príde neskôr.

**Appka (Apple / Google).** Plány, upgrady a predplatné. Nákup v obchode zapíše oprávnenie na serveri. Predplatné dá premium a knižnicu tréningov bez rozpisu plánu. Jednorazový plán v appke odomkne rozpis v appke rovnako ako nákup z webu.

Telefón bez plánu alebo premium ostáva voľný: tréning je dostupný, história, analytika a progres nie. Kupujúci z webu, ktorý ten e-mail v appke ešte neoveril, ostáva pri voľných funkciách až do prihlásenia.

Časť fáz 4–11 bola nasadená s doručením PDF a odkazom na stiahnutie. To je medzistav — cieľová podoba je program v appke a cez osobný odkaz v prehliadači, Plán na mieru len v appke (checklist v [postup-predaj-treningovych-planov.md](postup-predaj-treningovych-planov.md)).

## Rozhodnutia

- Appka sa otvorí bez účtu. Prihlásenie e-mailom a kódom pripojí nákupy z webu. Premium sa tým samo neudelí.
- Ten istý účet funguje na viacerých telefónoch. Každý telefón má vlastnú reláciu. Premium a zakúpené programy patria účtu, takže ich dostane každý prihlásený telefón. História tréningu, nastavenia a onboarding ostávajú na telefóne, ktorý ich uložil.
- Voľný telefón môže trénovať. História, analytika a progres čakajú na premium. Vo voľnej verzii sa tréningy ukladajú a synchronizujú, používateľ ich len nevidí. Ďalšie voľné limity sa pomenujú neskôr a pridajú sa do jednej politiky, nie roztrúsene po obrazovkách.
- Tréningy, nastavenia a onboarding sa naďalej synchronizujú tokenom zariadenia na každom telefóne. Neskorší nákup vie ukázať históriu, ktorá sa už zaznamenala. Samotná obrazovka histórie ostáva zatvorená, kým nie je premium.
- GoPay beží na webe pre jednorazový tréningový plán. Server sa GoPay opýta na stav platby skôr, než pridelí plán a premium. Každý zaplatený plán dá premium bez dátumu konca. Aplikácie pre iOS a Android nikoho na GoPay neposielajú.
- Kým kupujúci z webu v appke neoverí ten istý e-mail, telefón ostáva pri voľných funkciách.
- Názov produktu, opis, cena a väzba na plán v appke sa upravujú v konzole. Pokladňa číta cenu z MySQL.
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

Nákup ktoréhokoľvek tréningového plánu dá ten plán a premium bez dátumu konca. Ďalšie premium vznikne z aktívneho predplatného, z lifetime premium alebo z ručného udelenia správcom.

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
- [x] Potvrdené, že Apache na `fitness.petrixon.com` preposiela `/api/`, `/admin` a `/healthz` na produkčné API.
- [x] Potvrdené, že nie je pokladňa, katalóg produktov, odosielanie e-mailov, GoPay klient ani zákaznícke prihlásenie.
- [x] Zapísané rozpory so staršími poznámkami o obchode v `docs/plan.md` a vyriešené v rozhodnutiach vyššie.

Používateľský scenár nie je. Appka sa v tejto fáze nemení.

Ručne: nič.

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

Ručne, v konzole na `https://fitness.petrixon.com/admin`:

- Globálny režim je na `/admin/access`.
- Jedno zariadenie sa prepíše na jeho detaile, jeden účet na detaile účtu.
- Prázdna voľba na zariadení alebo účte znamená „ako globálne“.
- Po uložení stačí appku vrátiť do popredia. Nový build netreba, kým je v telefóne už verzia, ktorá korunku a vypnutú históriu pozná.

## Fáza 2 — Databáza

Jedna nová goose migrácia, `0012`. Existujúce tabuľky ostávajú, ako sú. Žiadne ukážkové ceny a žiadna zmena synchronizácie zariadenia.

- [x] Pridať `users` s jedinečným normalizovaným e-mailom, časom overenia, stavom, posledným prihlásením a hashom hesla.
- [x] Pridať `customers` s jedinečným normalizovaným e-mailom a nulovateľným jedinečným `user_id`.
- [x] Pridať `user_profiles` pre meno a obrázok zákazníka. `device_profiles` ostáva profil športovca na telefóne.
- [x] Pridať `otp_challenges` s hashom kódu, účelom, počtom pokusov, expiráciou a časom spotrebovania.
- [x] Pridať `user_sessions` s SHA-256 hashom obnovovacieho tokenu, rodinou tokenu, poľami zariadenia, expiráciou a zrušením.
- [x] Pridať `password_resets` pre jednorazovú obnovu hesla.
- [x] Pridať `products` pre programy na predaj na webe: cena v najmenších jednotkách, mena, príznak aktivity a príznak `includes_premium`. (Schéma ešte obsahuje pole pre PDF — odstráni sa pri úprave na plán len v appke.) Produkty z obchodov nie sú riadky v tomto katalógu.
- [x] Pridať `orders` so zákazníkom, produktom, sumou, menou, referenciou poskytovateľa a stavom platby.
- [x] Pridať `entitlements` pre `purchased_program`, `premium` a `subscription`, zo zdrojov `gopay`, `apple`, `google` alebo `admin`. Každá zaplatená objednávka z GoPay zapíše plán aj premium bez dátumu konca. Predaj cez Apple alebo Google zapisuje `premium` alebo `subscription`.
- [x] Pridať `payment_events` s jedinečným identifikátorom udalosti poskytovateľa.
- [x] Pridať `audit_logs`.
- [x] Použiť `CHAR(36)` UUID v7, `DATETIME(6)`, InnoDB a tú istú znakovú sadu ako `0001_init.sql`.
- [x] Spustiť `migrate up` na spoločnej databáze a overiť goose verziu `0012`.

Scenáre:

- [ ] Otvoriť appku, odcvičiť tréning a nájsť ho v histórii. Nastavenia a onboarding ostanú na telefóne. Nové tabuľky sú prázdne a nič v appke sa nemení.

Ručne: migrácia `0012` je na spoločnej databáze `fch` spustená. Ďalší príkaz ani údaj v prostredí táto fáza nepýta.

## Fáza 3 — Účet e-mailom a heslom

Len backend. Appka sa správa tak ako dnes. Registrácia a prihlásenie fungujú vo voľnom aj v premium režime. Všetky e-maily odchádzajú z `verification@fitness.petrixon.com`, meno odosielateľa je PETRIK FITNESS CHALLENGE.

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

Ručne, kým má e-mail naozaj odísť. Dnes je `EMAIL_PROVIDER=log`, takže správa ostane v logu API. Kód a heslo sa do logu nezapisujú.

Na [Resend](https://resend.com/) overiť doménu **`fitness.petrixon.com`** a odosielateľa `verification@fitness.petrixon.com`. Do `/etc/fch-api/prod.env` dopísať:

- `EMAIL_PROVIDER=resend`
- `EMAIL_API_KEY` z Resend
- `EMAIL_FROM_ADDRESS=verification@fitness.petrixon.com` a `EMAIL_FROM_NAME=PETRIK FITNESS CHALLENGE`
- `EMAIL_REPLY_TO` len vtedy, keď má odpoveď chodiť na inú schránku

DNS na Websupporte: DKIM/SPF (a voliteľne DMARC) **pre subdoménu `fitness.petrixon.com`**. A záznam fitness na VPS nechaj. Kontakt zákazníkov môže ostať na `support@vorkaut.com`, kým ho nepresunieš.

`JWT_ACCESS_SECRET` je na serveri doplnený a do gitu nepatrí. Odkaz na nové heslo mieri na `https://fitness.petrixon.com/reset-password?token=...`. Stránka, ktorá heslo nastaví, príde vo fáze 7. Po úprave súboru reštartovať `fch-api-prod`.

## Fáza 4 — Produkty v konzole

Majiteľ nastaví katalóg bez zmeny kódu. Verejná stránka zatiaľ nepredáva.

- [x] Stránky v konzole na vytvorenie produktu, úpravu názvu a opisu, nastavenie ceny v EUR, zverejnenie a skrytie.
- [x] (Medzistav) Nahrať PDF plánu do úložiska mimo `/var/www/vorkaut`. **Cieľ:** spravovať rozpis plánu a texty v admine, API vracia JSON do appky.
- [x] `GET /api/v1/products` vráti aktívne produkty a cenu z databázy.
- [x] Záznam v audite pri každej zmene ceny a zverejnenia.

Scenáre:

- [ ] Správca založí program, nastaví cenu, skryje ho a znova ho zverejní. Skrytý program verejný zoznam neukáže.
- [ ] Zmena ceny je v audite aj s tým, kto ju urobil.
- [ ] Celý program nie je verejný, bez oprávnenia sa ukáže len obsah a prvá kapitola.

Ručne, v konzole na `https://fitness.petrixon.com/admin/products`:

- Založiť produkt plánu, cenu v EUR a opis. Zaplatený plán odomkne rozpis v appke a premium bez dátumu konca.
- Program zverejniť. Skrytý sa v `GET /api/v1/products` neobjaví a kúpiť sa nedá.
- (Do úpravy produktu) PDF v `/var/lib/fch-api/programs` nahradí správa obsahu plánu pre appku.
- Ceny na marketingovej stránke katalóg nie sú. Pokladňa berie cenu z tohto formulára.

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

Ručne, na `https://fitness.petrixon.com/admin/entitlements`: podľa e-mailu udeliť alebo vziať program alebo premium. Záznam dostane zdroj `admin`. Platba z toho nevznikne a GoPay sa tu nenastavuje.

## Fáza 6 — GoPay

Len platby na webe. Najprv skúšobné prostredie.

- [x] Serverový klient aktuálneho GoPay REST API. Prihlasovacie údaje ostávajú v prostredí servera.
- [x] `POST /api/v1/payments/gopay/create` načíta cenu produktu z MySQL, nájde alebo vytvorí zákazníka, otvorí čakajúcu objednávku a vráti presmerovanie na GoPay.
- [x] `POST /api/v1/payments/gopay/webhook` načíta platbu z GoPay, skontroluje objednávku, sumu a menu a uloží riadok do `payment_events`.
- [x] Pri `PAID` označí objednávku ako zaplatenú a zákazníkovi udelí plán aj premium bez dátumu konca. Každý zaplatený plán premium obsahuje.
- [x] Pri `CANCELED`, `TIMEOUTED`, `REFUNDED` a `PARTIALLY_REFUNDED` aktualizuje objednávku a vezme prístup, keď platba už neplatí.
- [x] Opakované hlásenia nechajú jednu objednávku a jeden pár oprávnení.
- [x] Poslať potvrdenie nákupu. Správa nesie názov programu, referenciu objednávky a ďalší krok (appka, heslo). **Cieľ:** bez odkazu na stiahnutie súboru, pozri [postup-predaj-treningovych-planov.md](postup-predaj-treningovych-planov.md) kap. 3.
- [x] Návratová adresa v prehliadači zmení len stránku. Premium neudelí.

Scenáre, najprv v skúšobnom GoPay:

- [x] Zaplatený plán dá ten plán aj premium bez dátumu konca.
- [x] Prepínač `includes_premium` sa v konzole nenastavuje. Každý plán sa ukladá s premium.
- [ ] Zrušená a vypršaná platba oprávnenie nevytvorí.
- [ ] Vrátená platba prístup vezme.
- [ ] Návrat prehliadača na stránku úspechu sám nič neodomkne.
- [ ] Hlásenie s inou sumou alebo menou oprávnenie nevytvorí.
- [ ] Druhé hlásenie tej istej platby druhú objednávku nevytvorí.
- [ ] Kupujúci dostane e-mail s názvom programu a inštrukciou prihlásenia v appke (bez PDF).

Ručne, kým má vzniknúť skutočná platba. Bez údajov obchodníka `POST /api/v1/payments/gopay/create` vracia 503 a prístup neudeľuje.

Na [GoPay](https://www.gopay.com/) založiť obchodnícky účet. Do `/etc/fch-api/prod.env` dopísať:

- `GOPAY_GOID`, `GOPAY_CLIENT_ID`, `GOPAY_CLIENT_SECRET`
- `GOPAY_GATEWAY_URL=https://gw.sandbox.gopay.com/api`, kým beží skúška
- pri ostrej platbe tú istú adresu vymeniť za `https://gate.gopay.cz/api` a použiť produkčné údaje, nie skúšobné

V GoPay nastaviť adresu hlásení na `https://fitness.petrixon.com/api/v1/payments/gopay/webhook` a zapnúť spôsoby platby vrátane karty. Návrat prehliadača smeruje na `https://fitness.petrixon.com`. Stránky úspechu a neúspechu stavia fáza 7. Hlásenie program pridelí aj bez nich.

Po úprave súboru reštartovať `fch-api-prod`. Skúšku zaplatiť kartou zo skúšobnej dokumentácie GoPay, na zverejnenom programe z fázy 4. Potvrzovací e-mail odíde až keď je doplnený Resend z fázy 3.

## Fáza 7 — Pokladňa na webe

Statická stránka platbu začne. O úspechu platby nerozhoduje.

- [x] Krok pokladne na `fitness.petrixon.com`: vybrať aktívny program, zadať e-mail a pokračovať na GoPay.
- [x] Stránka ukáže cenu, ktorú vráti `GET /api/v1/products`.
- [x] Stránky úspechu a neúspechu vysvetlia ďalší krok: nainštalovať appku, nastaviť heslo a prihlásiť sa rovnakým e-mailom.
- [x] Právne stránky ostávajú prepojené pred prvou ostrou platbou. Texty sú na `/terms.html`, `/privacy.html` a `/withdrawal.html`. Predávajúci je Petrik IT Solutions s. r. o.

Scenáre:

- [ ] Človek vyberie zverejnený program, napíše e-mail a dostane sa na GoPay. Cena je tá z konzoly.
- [ ] Skrytý program sa kúpiť nedá.
- [ ] Stránka po návrate z GoPay povie nainštalovať appku a prihlásiť sa rovnakým e-mailom. Sama nič neodomkne.
- [ ] Neúspešná platba tiež nič neodomkne.

Ručne, pred prvou ostrou platbou:

- Doplniť text pokladne a stránok po návrate z GoPay: appka a prihlásenie rovnakým e-mailom.
- Pokladňa odkáže na obchodné podmienky, ochranu údajov a odstúpenie od zmluvy. Pred platbou bude súhlas s okamžitým sprístupnením digitálneho plánu v aplikácii pred koncom lehoty na odstúpenie, vo znení z týchto podmienok. Predávajúci na stránkach je Petrik IT Solutions s. r. o.
- Skúšobnú platbu z fázy 6 nechať prejsť skôr, než sa `GOPAY_GATEWAY_URL` prepne na `https://gate.gopay.cz/api`.
- Stránka ide von cez `./web/deploy.sh`. Cenu píše konzola, nie HTML.

## Fáza 8 — Dio a Retrofit

V existujúcej appke nahradiť `package:http`. Správanie registrácie zariadenia, synchronizácie tréningov, nastavení a plánov ostáva rovnaké.

- [x] Pridať `dio`, `retrofit` a `json_annotation`. Na generovanie kódu pridať `retrofit_generator`, `json_serializable` a `build_runner`.
- [x] Jeden Dio klient v `lib/core/network`, s interceptorom tokenu zariadenia, ktorý používa dnešné API.
- [x] Presunúť dnešné volania `FitnessApi` na rozhranie Retrofit a vygenerovaného klienta.
- [x] Token zariadenia držať vo Flutter Secure Storage.
- [x] Spustiť existujúce Flutter testy a opraviť miesta, kde sa klient skladá.

Scenáre:

- [x] Nová inštalácia aj preinštalovanie na tom istom telefóne načíta nastavenia, onboarding a tréningy. Prihlásenie sa nepýta.
- [x] Tréning odcvičený offline sa po pripojení odošle ako doteraz.

Ručne: nič. Kľúče, DNS ani konzola sa nemenia.

## Fáza 9 — Voliteľné prihlásenie v appke

Vstupom ostáva nástenka. Registrácia a prihlásenie e-mailom a heslom sú dostupné vo voľnom aj v premium režime. Obnova hesla príde z `verification@fitness.petrixon.com`.

- [x] Obrazovky registrácie, prihlásenia a zabudnutého hesla.
- [x] V nastaveniach otvoriť „I already purchased a training program“.
- [x] Obrazovka e-mailu, potom obrazovka šesťciferného kódu s vložením zo schránky, odpočtom pred opätovným odoslaním a chybovými stavmi z API.
- [x] Uložiť prístupový aj obnovovací token do Flutter Secure Storage.
- [x] Retrofit klient prihlásenia pre cesty `/api/v1/auth`.
- [x] Interceptor obnovenia, ktorý pustí naraz len jedno obnovenie a potom zopakuje pôvodnú požiadavku.
- [x] Neúspešné obnovenie zmaže reláciu používateľa a token zariadenia nechá na mieste, takže telefón sa vráti do voľnej appky.
- [x] Po prihlásení načítať používateľa a oprávnenia.
- [x] Ten istý e-mail na ďalšom telefóne otvorí druhú reláciu a načíta to isté premium a tie isté programy. Odhlásenie na jednom telefóne nechá druhý prihlásený.
- [x] Odhlásenie zruší reláciu na serveri pre tento telefón.

Scenáre:

- [ ] Prvý štart bez účtu nechá človeka vojsť ako hosťa. Prihlásenie sa nevynúti.
- [ ] Registrácia, prihlásenie a zabudnuté heslo sa dajú prejsť vo Free aj v Premium režime.
- [ ] Druhé spustenie appky s platnou reláciou kód znova nepýta.
- [ ] Z paywallu „UNLOCK MY PURCHASE“: e-mail z webu, vloženie kódu, odpočet pred novým kódom, zlý kód a vypršaný kód.
- [ ] Správny kód otvorí nástenku a ukáže programy toho e-mailu. Premium je zapnuté len vtedy, keď ho nákup obsahuje.
- [ ] Ten istý účet na druhom telefóne dostane tie isté programy. Odhlásenie na jednom nechá druhý prihlásený.
- [ ] Keď obnova relácie zlyhá, telefón ostane ako hosť a tréningy na zariadení ostanú.

Ručne: nová premenná prostredia nie je. Kód a obnova hesla odídu len vtedy, keď je v `/etc/fch-api/prod.env` Resend z fázy 3. Stránka `https://fitness.petrixon.com/reset-password` musí stáť z fázy 7, lebo odkaz v e-maile mieri tam.

## Fáza 10 — Brána premium

> **Paywall UI:** Pôvodný cieľ tejto fázy (tri ceny vrátane lifetime, štyri benefitové body vrátane reklám) nahradzuje [app/paywall-refactor.md](app/paywall-refactor.md). Tu ostáva politika funkcií, gate histórie/progresu a scenáre správania appky; checklist paywall obrazovky rieš v tom dokumente.

Jedna politika rozhoduje, čo smie voľný telefón otvoriť. Prvá zatvorená sada je história, analytika a progres. Progres je karta Progres v spodnej lište.

- [x] Pridať jednu politiku funkcií čítanú z `GET /api/v1/me/entitlements`. Odhlásený telefón používa voľnú politiku.
- [x] Za túto politiku zatvoriť kartu histórie a detail histórie, s krátkym vysvetlením a cestou na overenie nákupu.
- [x] Za tú istú politiku zatvoriť analytiku a zobrazenia progresu.
- [x] Nechať dostupné tréning, štandardy, časovač, tep, onboarding a nastavenia.
- [x] Obnoviť oprávnenia po prihlásení, pri návrate appky do popredia a z obrazovky účtu.
- [x] Paywall ukáže mesačne 7,99 €, ročne 39 € a lifetime 99 € ako úvodné ceny. Skutočné ceny neskôr prídu z App Store a Google Play. Dá sa zavrieť. Neotvorí GoPay. Človeku, ktorý už má potrebné oprávnenie, sa neukáže znova.
- [x] V politike nechať pomenovaný zoznam pre neskoršie rozhodnutia o voľných funkciách.

Scenáre:

- [ ] Hosť klepne na históriu, otvorí sa paywall a dá sa zavrieť. História ostane zatvorená. Tréning sa uloží.
- [ ] Po onboardingu sa paywall dá zavrieť a appka pokračuje.
- [ ] Prihlásený bez oprávnenia pri histórii uvidí ten istý paywall.
- [ ] Účet, ktorý má len program bez premium, históriu neotvorí.
- [ ] Účet s premium paywall znova neuvidí a história sa otvorí.
- [ ] Korunka v profile otvorí paywall. GoPay sa v appke neotvorí.

Ručne: v App Store ani v Obchode Play sa zatiaľ nič nezakladá. Sumy 7,99 €, 39 € a 99 € sú text na paywalle. Produkty v obchodoch a ich identifikátory sú v časti „Neskôr“.

## Fáza 11 — Plány v účte

Prihlásený kupujúci vidí, čo predaj pridelil, a otvorí plán v appke.

- [x] Moje programy, z odpovede oprávnení.
- [x] (Medzistav) Detail programu a stiahnutie PDF z API. **Cieľ:** čítač plánu v appke (JSON zo servera), aktivácia plánu, bez stiahnutia.
- [x] Obrazovka účtu: e-mail, stav premium, programy a odhlásenie.
- [x] Aktívne relácie, zrušenie jednej relácie a odhlásenie všade.
- [x] Vrátenie platby alebo odobratie oprávnenia skryje plán pri najbližšom obnovení oprávnení.

Scenáre:

- [ ] Prihlásený kupujúci vidí len svoje plány a otvorí ich v appke.
- [ ] Cudzí plán v zozname nie je a API obsah nevráti.
- [ ] Po vrátení platby plán pri ďalšom obnovení zmizne.
- [ ] Účet ukáže e-mail, stav premium, relácie, odhlásenie jedného telefónu a odhlásenie všade.

Ručne: produkt vo fáze 4 musí mať obsah plánu pripravený pre appku. Nový kľúč táto fáza nepýta.

## Fáza 12 — Správa v konzole a kontroly pred vydaním

Konzola po spustení obchod prevádzkuje. Produkčné tajomstvá ostávajú ručné. Dnešný stav ukazuje zariadenia, tréningy, verzie appky a prepínač Free / Premium. Nižšie je to, čo má správca vidieť navyše, keď kontroluje, či systém drží pokope.

Na úvodnej stránke, v jednom pohľade:

- [x] Nové účty, neoverené e-maily a posledné prihlásenia.
- [x] Zákazníci, ktorí zaplatili na webe a ešte nemajú pripojený účet v appke.
- [x] Objednávky podľa stavu: čaká, zaplatené, zrušené, vypršané, vrátené.
- [x] Aktívne, skončené a odobraté oprávnenia, oddelene program a premium.
- [x] Zlyhané alebo nezpracované hlásenia z GoPay.
- [x] Počet zariadení vo Free, v Premium a v režime „ako globálne“.
- [ ] E-maily, ktoré sa nepodarilo odoslať. V zozname nie je kód ani heslo. Poštový ovládač zlyhanie neukladá, preto ich konzola nevie ukázať.

Na detaile človeka:

- [x] E-mail, či je overený, posledné prihlásenie a prepojený zákazník z webu.
- [x] Jeho zariadenia a režim prístupu. Telefón sa ukáže, keď prihlásenie uložilo id zariadenia.
- [x] Objednávky so sumou z databázy, menou, stavom a referenciou GoPay.
- [x] Oprávnenia: typ, zdroj (`gopay`, `apple`, `google`, `admin`), platnosť a či ide o program alebo premium.
- [x] Aktívne relácie a tlačidlo na zrušenie jednej alebo všetkých.
- [x] Záznam, kto oprávnenie udelil alebo vzal a prečo.

Na kontrole platieb:

- [x] Objednávka, pri ktorej suma alebo mena z GoPay nesedí s databázou, je označená a premium z nej nevzniklo.
- [x] Opakované hlásenie tej istej platby je vidno raz, so stavom spracované.
- [x] Vrátená platba ukáže, ktoré oprávnenie sa zobralo.

Na kontrole bezpečnosti:

- [x] Počty vyčerpaných pokusov o kód a zrušených rodín obnovovacích tokenov. Samotné kódy a tokeny sa nezobrazujú. Počet zlých hesiel sa neukladá.
- [x] Zablokované účty.
- [x] Kto zmenil cenu programu, príznak `includes_premium` alebo režim Free / Premium. Zmena režimu sa zapisuje od tohto nasadenia.

- [x] Zobrazenia v konzole pre zákazníkov, objednávky, stav platby, používateľov, relácie, oprávnenia a zlyhané platobné udalosti.
- [x] Správca vie zrušiť reláciu zákazníka.
- [ ] Automatické testy cesty zaplatenej objednávky: webhook, zákazník, OTP, prepojenie, oprávnenia, premium. Rozhodnutie o sume, vrátení a duplicitnom hlásení je pokryté. Celá cesta cez MySQL sa nespúšťa, lebo test nesmie siahať na databázu `fch`.
- [x] Testy na nesprávnu sumu, duplicitný webhook, vrátenie platby a druhého používateľa, ktorý sa snaží program prečítať.
- [x] Napísať zoznam pre majiteľa: hodnoty obchodníka GoPay, doména Resend a DNS na Websupporte a súbor prostredia na serveri.
- [x] Nasadiť API. Migrácia v tejto fáze nie je, `migrate up` sa nespúšťa. Statická pokladňa sa nemení.

Scenáre:

- [ ] Správca nájde zákazníka, ktorý zaplatil a ešte nemá účet v appke.
- [ ] Správca nájde zlyhané hlásenie z GoPay a vidí, že z neho oprávnenie nevzniklo.
- [ ] Správca zruší reláciu a ten telefón sa vráti medzi hostí.
- [ ] V konzole nie je vidno overovací kód, heslo ani obnovovací token.
- [ ] Zmena ceny a zmena Free / Premium je v audite aj s menom správcu.

Ručne, pred vydaním skontrolovať, že sú doplnené kroky z fáz 3, 4, 6 a 7: Resend, aspoň jeden zverejnený program s obsahom plánu v appke, produkčné GoPay (`GOPAY_GATEWAY_URL=https://gate.gopay.cz/api`) a právne stránky. Všetko patrí do `/etc/fch-api/prod.env` na serveri. Po zmene reštartovať `fch-api-prod`.

Súbor na serveri sa do gitu nekopíruje. Vzor mien premenných je v `backend/deploy/env.prod.example`.

## Neskôr — odomknutie v appke

Nie je súčasť fáz 2–12. Stavia sa, keď paywall už vie zobraziť ponuku a server overí potvrdenie z obchodu. RevenueCat sa nepoužíva. Server sám overí nákup u Apple a u Google a zapíše oprávnenie.

Pred prvým skutočným nákupom v appke sa v oboch obchodoch založia tri produkty. Ceny na paywalle sú len úvodné, kým ich obchody nevrátia.

- Mesačne 7,99 €: automaticky obnovované predplatné.
- Ročne 39 €: automaticky obnovované predplatné.
- Lifetime 99 €: jednorazový nenakupovateľný produkt, nie predplatné.

V App Store Connect pri aplikácii `com.petrixon.fch` a v Google Play Console pri tej istej aplikácii. Identifikátory produktov sa potom zapíšu do prostredia servera. Nákupy plánov na webe cez GoPay tieto produkty nepotrebujú (okrem rovnakého entitlementu na serveri).

Ručne, až keď sa táto časť začne stavať. GoPay a Resend sa tu nemenia.

V App Store Connect, aplikácia `com.petrixon.fch`:

- Dohoda Paid Applications, bankový účet a daň.
- Skupina predplatných a dve automaticky obnovované predplatné: mesačne 7,99 € a ročne 39 €.
- Jednorazový nenakupovateľný produkt lifetime za 99 €.
- Kľúč App Store Server API (Issuer ID, Key ID a súbor `.p8`) uložiť na server, do `/etc/fch-api/prod.env`.
- Sandbox tester pre skúšobný nákup.

V Google Play Console, tá istá aplikácia:

- Platobný profil a povolené nákupy v appke.
- Dve predplatné, mesačné a ročné, a jeden jednorazový produkt lifetime.
- Účet služby pre Play Developer API. JSON kľúč ostane na serveri, v tom istom súbore prostredia.
- Licenční testeri pre skúšobný nákup.

Identifikátor z každého obchodu sa zapíše do prostredia servera v tej fáze, ktorá overenie potvrdenia pridá. Mena premenných vznikne s tým kódom. Paywall potom ukáže cenu, ktorú vráti obchod.

- [x] Predplatné Apple a jednorazové odomknutie Apple, overené serverom z potvrdenia obchodu. Kód je na API; živý nákup čaká na credentials a SKU v App Store Connect.
- [x] Predplatné Google Play a jednorazové odomknutie Google Play, overené rovnako.
- [x] Každý overený nákup plánu v obchode zapíše oprávnenie na plán (a premium, ak produkt obsahuje). Predplatné zapíše `subscription` / premium bez plánu. Žiadny súbor na stiahnutie.
- [x] Skončené predplatné premium vezme. Jednorazové odomknutie v obchode ostáva, kým ho správca neodoberie. Apple refund a revoke zatvoria oprávnenie cez notifikáciu V2.
- [x] Obrazovka premium spustí nákup v obchode. GoPay stále neotvorí. iOS klient posiela StoreKit JWS na `/api/v1/purchases/apple/verify`.
- [x] Obnovenie nákupov ide cez Apple a Google, oddelene od e-mailového kódu. Server potvrdenie overí a zapíše oprávnenie. Apple restore ide cez `/api/v1/purchases/apple/sync`.
- [ ] Tomu, kto už má platné premium, sa ten istý odomyk nekúpi znova.

Scenáre:

- [ ] Predplatné odomkne premium bez rozpisu plánu. Jednorazový plán v obchode odomkne plán v appke rovnako ako GoPay.
- [ ] Skončené predplatné premium vezme. Jednorazové odomknutie ostane.
- [ ] Obnovenie nákupov nežiada e-mailový kód.
- [ ] Účet, ktorý premium už má, paywall na ten istý nákup znova neponúkne.

### Todo: otvorené riziká Apple IAP

Kód overenia, notifikácií V2 a iOS klienta je v repozitári. Migrácia `0039_apple_iap.sql` je na `fch`. Živý predaj ešte nie je uzavretý. SKU v katalógu: `com.petrixon.fch.premium.monthly`, `com.petrixon.fch.premium.yearly`, `com.petrixon.fch.program1.lifetime`, `com.petrixon.fch.program2.lifetime`, `com.petrixon.fch.program3.lifetime`. Mapovanie programov: `program1` = ZAČIATOČNÍK, `program2` = POKROČILÝ, `program3` = PROFESSIONAL. Finálne ID v App Store Connect treba zosúladiť s `products.apple_product_id`.

- [ ] Do `/etc/fch-api/dev.env` a `prod.env` doplniť `APPLE_ISSUER_ID`, `APPLE_KEY_ID` a súbor `/etc/fch-api/apple-iap.p8`. Bez toho Apple verify aj webhook vracajú `503 apple verify not configured`.
- [ ] V App Store Connect založiť 2 auto-renewable subscriptions a 3 non-consumable programy s ID z katalógu. Paid Apps, banka, dane.
- [ ] Nastaviť App Store Server Notifications V2 na `https://fitness.petrixon.com/api/v1/webhooks/apple` pre Production aj Sandbox.
- [ ] Vydať nový iOS build. StoreKit 2 musí posielať JWS v `serverVerificationData`, nie starý receipt.
- [ ] Sandbox E2E: nákup mesačného a ročného predplatného, nákup každého lifetime programu, restore na druhom zariadení, refund, revoke, obnova a expirácia. Úspešný HTTP request sám o sebe nie je dôkaz nákupu.
- [ ] Po ostrom štarte vypnúť `APPLE_ACCEPT_SANDBOX` na prode. Kým je `true`, produkčné API prijme aj sandbox transakcie.
- [ ] Overiť, že paywall na iOS ukáže cenu z App Store a že už vlastnený produkt sa znova neponúkne.
