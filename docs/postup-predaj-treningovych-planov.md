# Fitness Challenge – predaj tréningových plánov

## Technické zadanie: web (GoPay), aplikácia (Apple / Google), plány, prístup a ochrana obsahu

Dokument je zadanie pre vývojára. Popisuje, ako predávať tréningové plány (Začiatočník, Pokročilý, Profesionál) a predplatné, ako ich sprístupniť v aplikácii a ako sťažiť ich zdieľanie.

---

## 1. Princíp riešenia

1. **Tréningový program sa po zaplatení číta v appke a cez osobný odkaz z e-mailu aj v prehliadači.** PDF príde neskôr. **Plán na mieru** vzniká **len v appke**.
2. Plán sa v appke zobrazuje **natívnym čítačom** (JSON zo servera po overení oprávnenia; HTML je zdroj v admine), bez možnosti stiahnutia.
3. Na **každej strane plánu** je v hlavičke a v pätičke **meno a priezvisko kupujúceho** (a e-mail).
4. Na Androide je pri prezeraní plánu **zakázaný screenshot**, na iOS sa obsah pri nahrávaní obrazovky **skryje**.
5. Plány a upgrady sa dajú kúpiť **na webe cez GoPay** alebo **priamo v appke cez Apple / Google**. **Predplatné sa dá kúpiť iba v appke.**
6. Všetky nákupy (web, Apple, Google, promokód) zapisujú do **jednej spoločnej tabuľky oprávnení**.
7. Appka **nezobrazuje reklamy** (zmienku o reklamách odstrániť z paywallu aj zo špecifikácie).

---

## 2. Produkty

### 2.1 Jednorazové tréningové plány

| Plán | Obsahuje |
|---|---|
| Začiatočník | plán Začiatočník |
| Pokročilý | plán Pokročilý **+ automaticky Začiatočník** |
| Profesionál | plán Profesionál **+ automaticky Pokročilý a Začiatočník** |

### 2.2 Upgrady (nižšia cena za prechod)

| Upgrade | Podmienka zobrazenia |
|---|---|
| Začiatočník → Pokročilý | používateľ vlastní Začiatočníka |
| Začiatočník → Profesionál | používateľ vlastní Začiatočníka |
| Pokročilý → Profesionál | používateľ vlastní Pokročilého |

Upgrade je samostatný produkt s nižšou cenou, ktorý sa zobrazí len používateľovi spĺňajúcemu podmienku.

### 2.3 Predplatné (mesačné / ročné) – bez tréningového plánu

Za nízku sumu dostane predplatiteľ:

- knižnicu tréningov s vlastnými parametrami,
- sledovanie výsledkov a rekordov,
- **bez rozpisu plánu** (žiadny „dnešný tréning“ z plánu).

Aplikácia teda podporuje **jednorazové plány** aj **mesačné a ročné predplatné**.

**Predplatné sa predáva iba v appke** (Apple In-App Purchase / Google Play Billing). Na webe sa nepredáva, GoPay preň netreba riešiť opakované platby.

---

## 3. Predaj na webe (GoPay)

Na webe sa predávajú **iba jednorazové plány a upgrady**. Predplatné nie (kap. 2.3).

```mermaid
sequenceDiagram
    participant Z as Zákazník
    participant W as Web (backend)
    participant G as GoPay
    participant E as E-mail služba
    participant A as Aplikácia

    Z->>W: Vyberie plán, zadá meno, priezvisko, e-mail
    W->>W: Vytvorí objednávku (stav CREATED)
    W->>G: Založí platbu (API) s notification_url a return_url
    G-->>W: gw_url platobnej brány
    W-->>Z: Presmerovanie na bránu GoPay
    Z->>G: Zaplatí
    G->>W: Notifikácia na notification_url (?id=ID_PLATBY)
    W->>G: Overí stav platby (GET payment/{id})
    G-->>W: state = PAID
    W->>W: Objednávka = PAID, vytvorí/aktivuje účet, zapíše oprávnenia
    W->>E: E-mail: odkaz na nastavenie hesla + odkazy na appku
    E-->>Z: E-mail
    Z->>A: Prihlási sa rovnakým e-mailom, plán je odomknutý
```

### Krok 1 – Objednávka

- Povinné polia: **meno, priezvisko, e-mail** (idú do hlavičky a pätičky plánu).
- Povinné súhlasy: VOP a licencia, začatie dodania digitálneho obsahu (kap. 12).
- Backend vytvorí záznam v `orders` so stavom `CREATED`.

### Krok 2 – Založenie platby

- `POST /api/payments/payment` s: sumou, menou (EUR), `order_number`, údajmi platiteľa, `callback.return_url`, `callback.notification_url`.
- GoPay vráti `id` platby a `gw_url`, backend uloží `id` k objednávke a presmeruje zákazníka.

### Krok 3 – Notifikácia a overenie

- Notifikácii samotnej sa neverí. Backend vždy zavolá `GET /api/payments/payment/{id}` a overí: `state == "PAID"`, sumu, menu a `order_number`.
- Spracovanie je **idempotentné** (notifikácia môže prísť viackrát, oprávnenie aj e-mail sa vytvoria iba raz).
- `return_url` stav iba zobrazí, o prístupe nerozhoduje.

### Krok 4 – Účet a oprávnenia

- Ak účet s e-mailom neexistuje, vytvorí sa (s menom a priezviskom, bez hesla).
- Do `entitlements` sa zapíše kúpený plán aj plány, ktoré obsahuje (kap. 2.1), so zdrojom `web`.

### Krok 5 – E-mail

- Transakčná e-mailová služba (napr. Resend, Postmark), doména s nastaveným SPF, DKIM a DMARC.
- Obsah: poďakovanie, názov plánu, **osobný odkaz na program v prehliadači** (ak má produkt text programu), **jednorazový odkaz na nastavenie hesla** (platný napr. 72 h), odkazy na App Store a Google Play, veta „Plán je licencovaný len pre teba a je označený tvojím menom.“
- **Žiadne prílohy.** PDF príde neskôr rovnakým odkazom.
- **Osobný odkaz** `/api/v1/orders/{id}/program` je podpísaný, bez dátumu konca. Platí, kým je objednávka zaplatená a oprávnenie aktívne, po vrátení platby sa zavrie. Na stránke je meno a e-mail kupujúceho, vyhľadávače ju neindexujú. Nákupy v appke odkaz nedostanú.

---

## 4. Nákupy v aplikácii (Apple / Google)

### 4.1 Platby

- iOS: **Apple In-App Purchase** (StoreKit). Android: **Google Play Billing**. GoPay sa v appke nepoužíva.
- Prihlásiť sa do **App Store Small Business Program** a do 15 % programu Google Play (poplatok 15 % namiesto 30 % do 1 mil. USD ročne).
- Odporúčaná knižnica na zjednodušenie: napr. RevenueCat (spája Apple aj Google nákupy a predplatné na jednom mieste), alebo vlastné riešenie.

### 4.2 Produkty v obchodoch

| Produkt | Typ v App Store / Google Play |
|---|---|
| Začiatočník, Pokročilý, Profesionál | jednorazový nákup (non-consumable / one-time product) |
| Upgrady (kap. 2.2) | jednorazový nákup, zobrazený len pri splnení podmienky |
| Predplatné mesačné, ročné | automaticky obnovované predplatné (auto-renewable subscription) |

### 4.3 Povinné prihlásenie pred nákupom

- Apple ani Google neposkytnú meno ani e-mail kupujúceho.
- Pred nákupom v appke je preto **povinné prihlásenie / registrácia**, pri ktorej používateľ zadá **aspoň meno a priezvisko** (a e-mail).
- Nákup sa vždy priradí k prihlásenému účtu.

### 4.4 Overenie nákupu na serveri

- Po nákupe appka pošle údaje o transakcii na backend.
- Backend nákup overí cez **App Store Server API** (Apple) alebo **Google Play Developer API** a až potom zapíše oprávnenie do `entitlements` so zdrojom `apple` / `google`.
- Backend prijíma **App Store Server Notifications** (Apple) a **Real-time developer notifications** (Google) – obnovenie, zrušenie a vypršanie predplatného, refundácie.

### 4.5 Obnovenie nákupov

- V appke (paywall aj nastavenia) musí byť tlačidlo **„Obnoviť nákupy“** – Apple ho vyžaduje pri jednorazových nákupoch.
- Po stlačení appka načíta nákupy z Apple / Google, pošle ich na backend na overenie a backend obnoví oprávnenia pre prihlásený účet.
- Ak je nákup už priradený k inému účtu, appka zobrazí správu a nákup nepresunie automaticky (ochrana proti zdieľaniu).

### 4.6 Paywall – obsah obrazovky

- Všetky plány (Začiatočník, Pokročilý, Profesionál) s popisom a cenou z obchodu.
- Upgrady, ak ich používateľ môže využiť.
- Sekcia **mesačné / ročné predplatné** bez plánu.
- Tlačidlo **Obnoviť nákupy**, odkazy na VOP a zásady ochrany osobných údajov.
- Pri predplatnom povinné informácie podľa Apple: cena, obdobie, automatické obnovenie a ako ho zrušiť.
- **Bez reklám a bez zmienky o reklamách.**
- **Bez ceny z webu a bez odkazov na nákup na webe.**

### 4.7 Aktivácia plánu v appke

- Obrazovka „Moje plány“ zobrazí všetky typy plánov: vlastnené (s tlačidlom **Aktivovať**) a nevlastnené (s odkazom na paywall).

---

## 5. Promokódy

- Používajú sa **oficiálne kódy obchodov**, nie vlastné kódy v appke (Apple pravidlo 3.1.1 zakazuje odomykať obsah vlastnými kódmi v iOS appke).
- **Apple:** Offer Codes v App Store Connect – pre jednorazové nákupy aj predplatné (pri predplatnom napr. bezplatné obdobie). Uplatnenie cez App Store alebo priamo v appke (`presentOfferCodeRedeemSheet` / StoreKit).
- **Google Play:** promo kódy v Play Console – jednorazový produkt zadarmo, pri predplatnom bezplatné obdobie. Počet kódov je limitovaný za štvrťrok.
- Uplatnený kód sa správa ako bežný nákup: backend ho overí a zapíše do `entitlements` (zdroj `apple` / `google`).
- Aktuálne limity a podmienky kódov overiť pri nastavovaní v App Store Connect a Play Console.

---

## 6. Spoločné oprávnenia

Všetky zdroje prístupu zapisujú do jednej tabuľky `entitlements`. Appka aj web sa pýtajú len na ňu.

| Zdroj | Kto zapisuje |
|---|---|
| `web` | backend po overení platby GoPay |
| `apple` | backend po overení cez App Store Server API / notifikácie |
| `google` | backend po overení cez Google Play Developer API / notifikácie |
| `manual` | administrátor (napr. darček, reklamácia) |

Pravidlá:

- Kúpa vyššieho plánu zapíše aj nižšie plány (kap. 2.1).
- Používateľ má prístup k plánu, ak má aspoň jedno aktívne oprávnenie z akéhokoľvek zdroja.
- Refundácia alebo vypršanie predplatného nastaví príslušné oprávnenie `active = false`, ostatné oprávnenia ostávajú.
- Predplatné má `expires_at`, jednorazové plány nie.
- Appka si pri spustení a po každom nákupe načíta oprávnenia zo servera (lokálne si ich len krátkodobo cachuje).

---

## 7. Knižnica tréningov a tréningové plány

### 7.1 Knižnica tréningov

- Všetky tréningy sú v appke **iba raz**: Strength, EMOM, Fitness Challenge (Gold, Silver, Bronze), Cardio (Sprint, Tempo, Light Z2), Speedfit.
- Každý tréning má **nastaviteľné parametre**: počet opakovaní, čas, kolá, pauzy (podľa typu tréningu).

### 7.2 Plán je rozpis, nie balík

- Plán = rozpis po týždňoch a dňoch, každý deň odkazuje na tréning z knižnice.
- Jeden tréning môže byť vo viacerých plánoch; oprava tréningu sa prejaví všade.

### 7.3 Úroveň cez parametre

- Ten istý tréning má pre každý plán iné hodnoty. Príklad: EMOM má v Začiatočníkovi 10 minút, v Profesionálovi 20 minút.
- Netreba robiť tri verzie toho istého tréningu.

### 7.4 Predvolené parametre podľa plánu a onboardingu

- Predvolené parametre tréningu = parametre plánu, upravené podľa odpovedí z onboardingu.
- Logika sa zapíše ako tabuľka: **plán × odpoveď z onboardingu → predvolené hodnoty pre každý typ tréningu**.
- Príklad formátu (hodnoty doplní Tomáš):

| Plán | Onboarding (napr. max. klikov) | EMOM – čas | EMOM – opakovania | Bronze – kolá |
|---|---|---|---|---|
| Začiatočník | do 10 | 10 min | … | … |
| Začiatočník | 10–20 | 12 min | … | … |
| Pokročilý | 20–40 | 15 min | … | … |
| Profesionál | nad 40 | 20 min | … | … |

- Predplatitelia bez plánu nastavujú parametre sami (predvyplnené podľa onboardingu).

### 7.5 Prepínanie plánov a progres

- Používateľ môže vlastniť viac plánov, naraz má **jeden aktívny**, ktorý určuje „dnešný tréning“.
- **Progres sa ukladá zvlášť pre každý plán** – po prepnutí späť pokračuje tam, kde skončil.
- **Výsledky tréningov** (opakovania, časy, rekordy) sa ukladajú **spoločne** – celkový progres naprieč plánmi.

### 7.6 Prístup k tréningom

- S plánom: rozpis plánu + tréningy z plánu.
- S predplatným: celá knižnica tréningov s vlastnými parametrami, sledovanie výsledkov a rekordy, bez rozpisu plánu.

---

## 8. Zobrazenie plánu a ochrana obsahu

- V appke sa program zobrazuje ako natívny Flutter reader (JSON zo servera po overení oprávnenia; zdrojom je HTML v admine). Po nákupe na webe sa dá čítať aj cez osobný odkaz (kap. 3, krok 5). Prehliadač nevie zabrániť uloženiu stránky, ochranou je meno kupujúceho na nej.
- **Verejná stránka programu** ukazuje len obsah a prvú kapitolu. Generuje ju `tools/marketing/build-plan-preview.mjs` pri nasadení webu.
- Webview nemá tlačidlá na zdieľanie, tlač ani kopírovanie textu.
- **Hlavička (sticky):** názov aktuálnej kapitoly plánu. **Pätička:** `Licencované pre Meno Priezvisko, email` (ak meno chýba, len e-mail; bez ID účtu).
- Voliteľne jemný polopriehľadný vodoznak s e-mailom cez obsah.
- **Android:** pri prezeraní plánu nastaviť `FLAG_SECURE` – zablokuje screenshoty aj nahrávanie obrazovky.
- **iOS:** blokovanie screenshotov iOS neumožňuje. Pri nahrávaní alebo zrkadlení obrazovky (`UIScreen.isCaptured`) sa obsah skryje. Screenshot sa dá zaznamenať (`userDidTakeScreenshotNotification`), napr. na štatistiku.
- Hlavnou ochranou je meno v hlavičke a pätičke – aj odfotený plán je dohľadateľný.
- Limit zariadení: napr. **max. 2 aktívne zariadenia** na účet (tabuľka `devices`); pri treťom ponúknuť odhlásenie najstaršieho.

---

## 9. Dátový model (návrh)

| Tabuľka | Hlavné stĺpce |
|---|---|
| `users` | id, email, meno, priezvisko, password_hash, created_at, deleted_at |
| `products` | id, kod (`beginner`, `advanced`, `pro`, `upg_beg_adv`, `upg_beg_pro`, `upg_adv_pro`, `sub_month`, `sub_year`), typ (`plan`, `upgrade`, `subscription`), cena_web (pri predplatnom prázdna – iba v appke), apple_product_id, google_product_id |
| `product_includes` | product_id, plan_id (ktoré plány produkt odomyká) |
| `orders` | id, user_id, product_id, suma, mena, stav (`CREATED`, `PAID`, `CANCELED`, `REFUNDED`), gopay_payment_id, created_at, paid_at |
| `store_transactions` | id, user_id, platform (`apple`, `google`), product_id, transaction_id / purchase_token, original_transaction_id, stav, expires_at |
| `entitlements` | id, user_id, plan_id alebo `subscription`, zdroj (`web`, `apple`, `google`, `manual`), reference_id (order / transakcia), active, granted_at, expires_at, revoked_at |
| `workouts` | id, typ (Strength, EMOM, FC Gold/Silver/Bronze, Cardio Sprint/Tempo/Z2, Speedfit), nazov, popis, video_url, default_params (JSON) |
| `plans` | id, kod (`beginner`, `advanced`, `pro`), nazov, pocet_tyzdnov |
| `plan_days` | id, plan_id, tyzden, den, workout_id, params (JSON – hodnoty pre danú úroveň) |
| `onboarding_rules` | id, plan_id, podmienka (JSON), workout_typ, params (JSON) |
| `user_plan_progress` | user_id, plan_id, aktualny_tyzden, aktualny_den, active (bool), updated_at |
| `workout_results` | id, user_id, workout_id, plan_id (nullable), datum, vysledky (JSON: opakovania, časy), je_rekord |
| `devices` | id, user_id, device_id, nazov, platform, last_seen_at, active |

---

## 10. Stavy platby a refundácie

- **GoPay CANCELED / TIMEOUTED** – objednávka zrušená, nič sa nepridelí.
- **GoPay REFUNDED** – oprávnenia z objednávky `active = false`.
- **Apple / Google refundácia** (z notifikácií) – oprávnenia z transakcie `active = false`.
- **Predplatné vypršalo / zrušené** – oprávnenie platí do `expires_at`, potom `active = false`.
- **Opakovaná notifikácia** – ignorovať, ak je už spracovaná.

---

## 11. Predaj cez Instagram

- Plány sa ručne nepredávajú ani neposielajú.
- V bio a v správach posielať **odkaz na plán na webe** (napr. `fitnesschallenge.sk/plany/zaciatocnik?utm_source=instagram`) alebo odkaz na stiahnutie appky.
- Zákazník prejde rovnakým automatickým procesom.

---

## 12. Pravidlá Apple / Google

- Nákup obsahu v appke **iba cez Apple In-App Purchase / Google Play Billing**.
- V appke **žiadne ceny z webu ani odkazy či výzvy na nákup na webe**. Obsah kúpený na webe sa v appke po prihlásení odomkne (Apple 3.1.3(b) Multiplatform Services – podmienka, že obsah je dostupný aj ako in-app nákup, je splnená).
- **Promokódy** iba cez Apple Offer Codes a Google Play promo kódy (kap. 5).
- **Obnoviť nákupy** – povinné tlačidlo (kap. 4.5).
- **Zmazanie účtu** priamo v appke (požiadavka Apple).
- Pri predplatnom zobraziť cenu, obdobie, automatické obnovenie a spôsob zrušenia; odkazy na VOP a zásady ochrany osobných údajov.
- Pre schvaľovateľov **testovací účet** s aktívnym plánom a predplatným + poznámka, že plány sa dajú kúpiť v appke aj na webe a obsah sa odomyká podľa účtu.
- Pravidlá sa často menia (aj vplyvom Digital Markets Act v EÚ) – pred odoslaním appky prečítať aktuálne **App Review Guidelines** a **Google Play Payments policy**.

---

## 13. Právna stránka (VOP a GDPR)

- Tréningový plán je **neprenosná licencia pre jednu osobu**, zakázané je kopírovanie, zdieľanie a ďalší predaj.
- Kúpou (na webe aj v appke) získava zákazník **prístup v mobilnej aplikácii pod svojím účtom**, pri nákupe na webe aj osobný odkaz na čítanie v prehliadači; prístup je viazaný na jeden účet a obmedzený počet zariadení.
- Kúpou vyššieho plánu získava aj nižšie plány.
- Predplatné: predáva sa iba v appke, obsah predplatného (bez rozpisu plánu), automatické obnovenie a zrušenie cez App Store / Google Play.
- Pri refundácii sa prístup zruší. Pri porušení licencie možnosť zrušiť prístup bez náhrady.
- **Odstúpenie pri digitálnom obsahu (web):** pred platbou výslovný súhlas so začatím dodania a potvrdenie, že tým zákazník stráca právo odstúpiť do 14 dní. Pri nákupoch v appke sa refundácie riadia pravidlami Apple / Google.
- **GDPR:** uviesť, že meno, priezvisko a e-mail sa zobrazujú v hlavičke a pätičke plánu na ochranu pred zdieľaním.
- Texty VOP nechať skontrolovať právnikom.

---

## 14. Testovanie pred spustením

1. **GoPay sandbox** (`gw.sandbox.gopay.com`) – úspešná, zrušená a refundovaná platba, opakovaná notifikácia.
2. **Apple sandbox + TestFlight** – nákup plánov, upgradov, predplatného, obnovenie nákupov, Offer Codes, refundácia.
3. **Google Play licenčné testovanie + interný test** – to isté pre Android, promo kódy.
4. Nákup na webe → prihlásenie v appke → plán odomknutý.
5. Nákup v appke na iOS → prihlásenie na Androide rovnakým účtom → plán odomknutý.
6. Kúpa Pokročilého odomkne aj Začiatočníka; Profesionál odomkne oba.
7. Prepínanie plánov – progres sa zachová pre každý plán.
8. Hlavička a pätička s menom na každej strane plánu.
9. Android: screenshot je zablokovaný. iOS: obsah sa pri nahrávaní obrazovky skryje.
10. Program sa v appke nedá stiahnuť, zdieľať ani skopírovať. Osobný odkaz z e-mailu sa otvorí s menom kupujúceho a po vrátení platby prestane fungovať.
11. Limit zariadení.
12. E-maily nepadajú do spamu (Gmail, Seznam, Outlook).
13. Až potom produkčné prostredie GoPay a odoslanie appky na schválenie.

---

## 15. Kontrolný zoznam pre vývojára

**Web a GoPay**

- [ ] Plány a upgrady v databáze (predplatné iba ako produkty v obchodoch)
- [ ] Objednávkový formulár (meno, priezvisko, e-mail, súhlasy)
- [ ] Napojenie GoPay API, idempotentné spracovanie notifikácie
- [ ] Vytvorenie účtu a zápis oprávnení
- [ ] Transakčný e-mail s nastavením hesla (SPF, DKIM, DMARC)

**Aplikácia – nákupy**

- [ ] Povinné prihlásenie s menom a priezviskom pred nákupom
- [ ] Apple In-App Purchase a Google Play Billing (plány, upgrady, predplatné)
- [ ] Overenie nákupov na serveri a notifikácie od Apple / Google
- [ ] Tlačidlo Obnoviť nákupy
- [ ] Apple Offer Codes a Google Play promo kódy
- [ ] Paywall a Moje plány — detailný plán v [app/paywall-refactor.md](app/paywall-refactor.md) (mock ceny z API, IAP neskôr)

**Oprávnenia**

- [ ] Spoločná tabuľka `entitlements` pre web, Apple, Google a manuálne pridelenie
- [ ] Vyšší plán odomyká nižšie plány
- [ ] Refundácie a vypršanie predplatného zamknú prístup

**Plány a tréningy**

- [ ] Jedna knižnica tréningov s parametrami
- [ ] Plány ako rozpisy po týždňoch a dňoch
- [ ] Tabuľka predvolených parametrov podľa plánu a onboardingu
- [ ] Prepínanie plánov, progres zvlášť pre každý plán, výsledky spoločne
- [ ] Prístup pre predplatiteľov bez rozpisu plánu

**Ochrana obsahu**

- [ ] Zobrazenie plánu v appke bez stiahnutia, zdieľania a kopírovania
- [ ] Meno a priezvisko (+ e-mail) v hlavičke a pätičke každej strany
- [ ] Android `FLAG_SECURE`, iOS skrytie obsahu pri nahrávaní obrazovky
- [ ] Limit zariadení

**Schválenie a legislatíva**

- [ ] Zmazanie účtu v appke
- [ ] Testovací účet pre Apple / Google review
- [ ] VOP, licencia a GDPR skontrolované právnikom
- [ ] Testy podľa kapitoly 14

---

## 16. Rozhodnutia

- Predplatné sa predáva iba v appke (rozhodnuté 10. 12. 2026).
- Program sa po nákupe na webe číta aj v prehliadači cez osobný odkaz, PDF neskôr. Plán na mieru je len v appke. Verejná je iba ukážka (rozhodnuté 25. 12. 2026).

## 17. Otvorené otázky

- Ceny plánov, upgradov a predplatného na webe a v appke.
- Hodnoty do tabuľky predvolených parametrov (kap. 7.4) a rozpisy plánov Začiatočník a Pokročilý.
