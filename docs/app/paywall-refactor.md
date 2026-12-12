# Paywall a Moje plány — plán refaktora

Implementačný plán pre paywall a obrazovku „Moje plány“ podľa [postup-predaj-treningovych-planov.md](../postup-predaj-treningovych-planov.md) (§4.5–4.7, §12, §15). Produkty sa **spravujú v admin konzole**; web (GoPay) a appka čítajú ten istý katalóg. V appke sa ceny **zobrazujú z Apple / Google**, keď je produkt namapovaný; dovtedy mock alebo cena z konzoly. Živý nákup v appke (IAP) je [fáza D](#fáza-d--iap-a-overenie-na-serveri).

**Stav:** plán schválený, implementácia nezačatá.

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
| App paywall | Zoznam z API + ceny: ak má produkt oba store ID → klient načíta localized price zo store; ak nie → fallback `price_minor` z API (dev / mock) |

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

- [ ] `in_app_purchase` — nákup podľa `apple_product_id` / `google_product_id` z API.
- [ ] Paywall zobrazuje **localized price zo store** pre namapované produkty; plány bez mapovania: fallback konzola alebo skryté.
- [ ] Konzola: sync a mapovanie musí byť hotové pred produkčným IAP.
- [ ] Server verify + `entitlements` (`apple` / `google`); notifikácie obchodov.
- [ ] Obnoviť nákupy funkčné.
- [ ] Prihlásenie s menom pred nákupom (postup §4.3).

---

## Fáza E — Dokumentácia

- [ ] [08](../08-accounts-and-payments.md), [plan.md](../plan.md), [postup](../postup-predaj-treningovych-planov.md) §15 — konzola ako zdroj produktov a mapovanie store.

---

## Poradie práce

1. **0** — schéma + konzola + predplatné v DB (7,99 / 39,99).  
2. **A** + **B** — paywall + API klient.  
3. **C** — Moje plány.  
4. **D** — store ceny v appke + IAP + admin sync obchodov (ak nebolo v 0).  
5. **E** — docs.

---

## Súvisiace API (ciele)

| Metóda | Cesta | Účel |
| --- | --- | --- |
| GET | `/api/v1/products` | Katalóg pre paywall (všetky kind) |
| GET | `/api/v1/me/entitlements` | Vlastnené programy, premium |
| POST | `/api/v1/auth/request-code` | Unlock web |
| POST | `/api/v1/auth/verify-code` | Unlock web |
| TBD | `/admin/.../store-products` | Načítanie a mapovanie SKU (fáza 0 / D) |