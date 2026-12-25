# Paywall a Moje plány — plán refaktora

Implementačný plán pre paywall a obrazovku „Moje plány“ podľa [postup-predaj-treningovych-planov.md](../postup-predaj-treningovych-planov.md) (§4.5–4.7, §12, §15). Produkty sa **spravujú v admin konzole**; web (GoPay) a appka čítajú ten istý katalóg. V appke sa ceny **zobrazujú z Apple / Google**, keď je produkt namapovaný; dovtedy mock alebo cena z konzoly. Živý nákup v appke (IAP) je [fáza D](#fáza-d--iap-a-overenie-na-serveri).

**Stav:** fázy **0, A, C** hotové; **B** (katalóg z API) hotové okrem `StorePriceSource`; **D** a **E** čakajú. Ďalšie kroky: [poradie po fáze C](#ďalšie-kroky-po-fáze-c--platné-poradie).

## Rozhodnutia (konflikty vyriešené)

| Téma | Platí |
| --- | --- |
| Autorita špecifikácie | **postup**; paywall UI vo [08](../08-accounts-and-payments.md) fáze 10 nahradzuje tento dokument |
| Lifetime 99 € | **Nie** — len **mesačné a ročné** predplatné |
| Odomknutie webového nákupu | Blok na paywalli + ten istý OTP flow ako `/settings/unlock` |
| Rozsah milestone | Paywall + Moje plány + **rozšírenie konzoly produktov** |
| Zdroj pravdy produktov | **Admin konzola** (`products` + nové polia) — plány, upgrady, predplatné |
| Web (GoPay) | Cena a obsah z konzoly (`price_minor` na webe / checkout) |
| App — copy a štruktúra | Ten istý katalóg cez API (`GET /api/v1/products` alebo rozšírená verzia) |
| App — ceny | Po mapovaní IAP: **App Store / Google Play**; pred IAP: mock predplatné **7,99 € / 39,99 €** a plány z konzoly |
| Mapovanie obchodov | Konzola načíta katalóg z Apple / Google a **priradí** ID k riadkom v konzole |

---

## Katalóg produktov (konzola)

Jeden zoznam pre web aj appku. Správca v konzole zakladá a upravuje produkty; neskôr ku každému (kde to dáva zmysel) priradí produkt v App Store Connect a Google Play Console.

### Typy produktov

| `product_kind` | Web GoPay | App IAP | Poznámka |
| --- | --- | --- | --- |
| `plan` | áno | áno (non-consumable) | Začiatočník, Pokročilý, Profesionál |
| `upgrade` | áno | áno | Zobraziť len pri splnenej podmienke (postup §2.2) |
| `subscription` | nie | áno (auto-renew) | Mesačné / ročné predplatné bez rozpisu plánu |

### Polia (návrh schémy — migrácia + admin formulár)

Existujúce: `name`, `description`, body karty, `price_minor`, `currency`, `plan_slug`, `includes_premium`, `is_active`, `sort_order`.

Nové (minimálne):

- `product_kind` — `plan` \| `upgrade` \| `subscription`
- `apple_product_id` — nullable (SKU / subscription ID v App Store)
- `google_product_id` — nullable (SKU v Play)
- `subscription_period` — nullable: `month` \| `year` (len pri `subscription`)
- `upgrade_requires_product_id` — nullable FK na `products.id` (len pri `upgrade`)
- Voliteľne cache zo store: `store_title`, `store_description`, `store_price_hint`, `store_synced_at` (konzola po „načítaj z obchodu“)

**Mock predplatné v konzole:** dva riadky `subscription` s `price_minor` 799 a 3999 (EUR) a `subscription_period` month / year — zobrazia sa na paywalli, kým app nečíta živé ceny zo store.

### Konzola — integrácia obchodov

- [ ] Credentials App Store Server API + Google Play Developer API (už plánované v [08](../08-accounts-and-payments.md) „Neskôr“) dostupné serveru.
- [ ] Admin akcia **Načítať produkty z App Store** / **z Google Play** — zoznam SKU, názov, typ (subscription vs one-time), kde API dá cenu/obdobie.
- [ ] UI **mapovania**: vybrať riadok z obchodu → priradiť k existujúcu položku v `products` (alebo vytvoriť koncept a doplniť texty).
- [ ] Editácia produktu: polia `apple_product_id`, `google_product_id`, náhľad poslednej sync z obchodu.
- [ ] Predplatné v konzole rovnaká tabuľka ako plány; filter podľa `product_kind`.
- [ ] Audit zmien (už `audit_logs`) pri cene, kind a store ID.

### API pre appku a web

| Spotrebitel | Čo potrebuje |
| --- | --- |
| Web checkout | Aktívne `plan` / `upgrade`, `price_minor` z DB |
| `GET /api/v1/products` | Aktívne položky pre paywall: metadata z DB; **nie** nutne webovú cenu pre app (viď nižšie) |
| App paywall | Zoznam z API + ceny: ak má produkt oba store ID → klient načíta localized price zo store; ak nie → „Nedostupné“ a nákup je vypnutý (bez fallbacku na `price_minor`) |

Rozšírenie JSON (návrh):

- `product_kind`, `subscription_period`, `upgrade_requires_product_id`
- `apple_product_id`, `google_product_id` — poslať do appky kvôli nákupu (nie tajomstvo)
- `price_minor`, `price` — fallback a web; pri produkcii s mapovaním app preferuje store

---

## Referenčná špecifikácia (postup)

### Paywall §4.6

- Plány a upgrady z konzoly; ceny v appke zo store po mapovaní.
- Predplatné mesačné / ročné (z konzoly, ceny 7,99 / 39,99 mock → store).
- Obnoviť nákupy, VOP, súkromie, texty auto-obnovenia.
- Bez reklám; bez odkazov na webový checkout.

### Moje plány §4.7

- Katalóg z konzoly; vlastnené → Aktivovať; ostatné → paywall.

### Existujúci kód

| Súbor | Poznámka |
| --- | --- |
| `lib/features/premium/presentation/pages/paywall_page.dart` | Dnes len 3 premium karty + lifetime |
| `backend/internal/catalog` | Verejný list bez `product_kind` / store ID |
| `backend/internal/admin/products.go` | CRUD produktov pre web |

---

## Fáza 0 — Konzola a schéma produktov

Pred paywall UI v appke alebo paralelne.

- [x] Goose migrácia: `product_kind`, store ID, `subscription_period`, `upgrade_requires_product_id` (`0033_product_kind_store.sql`).
- [x] Admin: formulár produktu rozšírený o kind a store mapovanie (načítanie SKU z obchodov — neskôr).
- [x] Seed **dve predplatné** (7,99 € / 39,99 €) v migrácii; plány ostávajú existujúce riadky `plan`.
- [x] `catalog.Service.Active` vracia `product_kind`, store IDs, `upgrade_requires_product_id`.
- [x] Web checkout a GoPay odmietajú `subscription`; web katalóg filtruje predplatné.

**Hotovo keď:** jeden katalóg v DB obslúži web GoPay aj JSON pre appku; predplatné sú riadky v `products`.

---

## Fáza A — Paywall: štruktúra, compliance, unlock

Bez živého IAP; ceny predplatného z API (7,99 / 39,99) alebo l10n fallback zhodný s konzolou.

### A.1 Layout

- [x] Sekcie: Plány | Upgrady | Predplatné | Web unlock | legal footer.
- [x] Odstrániť lifetime a benefit o reklamách.
- [x] CTA nákup: placeholder do fázy D.

### A.2 Legal a predplatné

- [x] Footer VOP + privacy (`fitness.petrixon.com`).
- [x] Predplatné: dve položky z API (`product_kind=subscription`), ceny **7,99 €** a **39,99 €** z `price_minor`.
- [x] Texty auto-obnovenia (l10n).

### A.3–A.5

- [x] Unlock blok + `/settings/unlock`.
- [x] Restore purchases (hint + snackbar do fázy D).
- [x] Testy paywall.

---

## Fáza B — App: katalóg z API a ceny

- [x] `CatalogApi` + `catalogProductsProvider` → `GET /api/v1/products`.
- [x] Filtrovanie: plány, upgrady podľa `upgrade_requires` + entitlements.
- [x] Predplatné z API (nie l10n).
- [ ] Pripraviť rozhranie `StorePriceSource` — zatiaľ no-op; fáza D napojí Play / App Store.

---

## Fáza C — Moje plány

- [x] Plný katalóg `plan` z API + entitlements (`/settings/plans`, `MyPlansPage`).
- [x] Aktivovať / paywall CTA (postup §4.7); aktívny plán lokálne (`ActiveProgramStore`).

---

## Fáza D — IAP a overenie na serveri

- [x] `in_app_purchase` (Android) — nákup podľa `google_product_id` z API; paywall Continue + Restore.
- [x] `POST /api/v1/purchases/google/verify` — Play Subscriptions v2 / Products + zápis `entitlements` (`source=google`).
- [ ] **Prod:** `GOOGLE_PLAY_SERVICE_ACCOUNT_FILE` na serveri + oprávnenie API k `com.petrixon.fch` (bez toho verify vráti 503).
- [x] Paywall zobrazuje **localized price zo store** (`storePricesProvider`); bez ceny je položka nedostupná.
- [x] Apple IAP v kóde: iOS `in_app_purchase`, `POST /api/v1/purchases/apple/verify` a `/sync`, JWS + App Store Server API. Živý beh čaká na credentials a SKU — pozri todo v [08](../08-accounts-and-payments.md#todo-otvorené-riziká-apple-iap).
- [x] App Store Server Notifications V2: `POST /api/v1/webhooks/apple`. Google RTDN ešte nie.
- [ ] Notifikácie Google Play (RTDN).
- [ ] Prihlásenie s menom pred nákupom (postup §4.3) — dnes stačí prihlásený účet.

---

## Fáza E — Dokumentácia

- [ ] [08](../08-accounts-and-payments.md), [plan.md](../plan.md), [postup](../postup-predaj-treningovych-planov.md) §15 — konzola ako zdroj produktov a mapovanie store.

---

## Poradie práce

1. **0** — schéma + konzola + predplatné v DB (7,99 / 39,99). ✅  
2. **A** + **B** — paywall + API klient. ✅ (B: `StorePriceSource` ešte nie)  
3. **C** — Moje plány. ✅  
4. **D** — store ceny v appke + IAP + overenie na serveri. ← **teraz**  
5. **E** — docs.

Detailný checklist po fáze C je nižšie — **držíme sa toho poradia** pri ďalšej práci.

---

## Ďalšie kroky (po fáze C) — platné poradie

Toto je dohodnutá postupnosť po dokončení Moje plány. Ne preskakovať bez dôvodu.

1. **Sandbox SKU v Apple / Google Play**  
   - [x] **Google Play:** 5 SKU Active (`premium_monthly`, `premium_yearly`, `plan_beginner`, `plan_advanced`, `plan_pro`) pri `com.petrixon.fch`; internal draft `1.0.0-iap-setup` (`versionCode` 2, `BILLING`). Pred sandbox testom **publish** draft len do Internal testing + testeri.  
   - [ ] **App Store Connect:** 5 Apple SKU podľa tabuľky nižšie. Paid Apps, banka, dane, sandbox tester, Bundle ID `com.petrixon.fch`. Credentials a E2E sú v todo [08](../08-accounts-and-payments.md#todo-otvorené-riziká-apple-iap).  
   - [x] **DB / API:** migrácia `0034_store_product_ids.sql` zapísala Google SKU. Migrácia `0039_apple_iap.sql` zapísala aktuálne `apple_product_id`.  
   - [ ] **Upgrady:** v API zatiaľ nie sú riadky `product_kind=upgrade`; v obchodoch nezakladané. Šablóna SKU: [nižšie](#upgrady-budúce-sku).  
   - **Žiadny lifetime 99 €.**  
   - Sandbox / licenční testeri (Google Internal Testers Group; Apple po migrácii).

2. **Fáza D — IAP v appke** (prebieha)  
   - [x] Android: `in_app_purchase` + verify na serveri.  
   - [ ] Na serveri nastaviť Play service account JSON (`GOOGLE_PLAY_SERVICE_ACCOUNT_FILE`).  
   - [ ] Internal testing build publikovaný + tester účet.  
   - E2E test: **PREMIUM MESAČNE** / `premium_monthly` → verify → refresh entitlements.  
   - [x] Apple IAP v appke a na serveri (kód). Ďalej: `StorePriceSource`, meno pred nákupom, živý Apple sandbox.

3. **Backend + credentials**  
   - Overenie nákupov na serveri (Apple App Store Server API, Google Play Developer API).  
   - Zápis do `entitlements` (bez RevenueCat).  
   - Kľúče v `/etc/fch-api/prod.env` (`.p8`, Play service account JSON).

4. **Upgrady v konzole**  
   - Ak v DB chýbajú tri riadky `upgrade` (`upg_beg_adv`, `upg_beg_pro`, `upg_adv_pro`), doplniť v admin + rovnaké SKU v obchodoch. Paywall ich už filtruje.

5. **Aktívny plán → rozvrh**  
   - Dnes: `ActiveProgramStore` je lokálny stub.  
   - Neskôr: sync s `user_plan_progress` / server active plan, keď bude API špec.

6. **Doplnky (mimo kritickej cesty D)**  
   - [ ] `./web/deploy.sh` ak ešte nebežal po vyfiltrovaní predplatného na webe.  
   - [ ] Fáza **E** — zosúladiť [08](../08-accounts-and-payments.md) (bez lifetime v IAP), [postup](../postup-predaj-treningovych-planov.md) §15.  
   - [ ] Admin „načítať SKU z obchodov“ — až po ručnom mapovaní stačí; automatizácia môže počkať.

---

## Mapovanie store SKU ↔ admin katalóg

Platné po Play Console (2026-03), migrácii `0034` a Apple SKU z migrácie `0039`. Overiť: `GET https://fitness.petrixon.com/api/v1/products`.

| Produkt (konzola) | `products.id` | `google_product_id` | `apple_product_id` |
| --- | --- | --- | --- |
| PREMIUM MESAČNE | `01a2f3c0-7c11-7a11-9c01-0000000000b1` | `premium_monthly` | `com.petrixon.fch.premium.monthly` |
| PREMIUM ROČNE | `01a2f3c0-7c11-7a11-9c01-0000000000b2` | `premium_yearly` | `com.petrixon.fch.premium.yearly` |
| ZAČIATOČNÍK | `01a23b76-bb8e-7160-896f-170f6c3958df` | `plan_beginner` | `com.petrixon.fch.program1.lifetime` |
| POKROČILÝ | `01a2390c-d897-7ccb-9f3b-081c23f74ac7` | `plan_advanced` | `com.petrixon.fch.program2.lifetime` |
| PROFESSIONAL | `01a2f3c0-7c11-7a11-9c01-000000000049` | `plan_pro` | `com.petrixon.fch.program3.lifetime` |

### Upgrady (budúce SKU)

Keď v admin konzole pribudnú tri riadky `upgrade`, v oboch obchodoch jednorazové / Non-Consumable:

| Upgrade | `google_product_id` | `apple_product_id` |
| --- | --- | --- |
| Začiatočník → Pokročilý | `upg_beg_adv` | `com.petrixon.fch.upg.beg_adv` |
| Začiatočník → Profesionál | `upg_beg_pro` | `com.petrixon.fch.upg.beg_pro` |
| Pokročilý → Profesionál | `upg_adv_pro` | `com.petrixon.fch.upg.adv_pro` |

---

## Súvisiace API (ciele)

| Metóda | Cesta | Účel |
| --- | --- | --- |
| GET | `/api/v1/products` | Katalóg pre paywall (všetky kind) |
| GET | `/api/v1/me/entitlements` | Vlastnené programy, premium |
| POST | `/api/v1/auth/request-code` | Unlock web |
| POST | `/api/v1/auth/verify-code` | Unlock web |
| POST | `/api/v1/purchases/google/verify` | Overenie Google Play nákupu |
| POST | `/api/v1/purchases/apple/verify` | Overenie Apple nákupu |
| POST | `/api/v1/purchases/apple/sync` | Restore / sync Apple nákupov |
| POST | `/api/v1/webhooks/apple` | App Store Server Notifications V2 |
| TBD | `/admin/.../store-products` | Načítanie a mapovanie SKU (fáza 0 / D) |