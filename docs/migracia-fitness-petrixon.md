# Migrácia platformy: `fitness.petrixon.com` + značka PETRIK FITNESS CHALLENGE

Aktualizovaný plán (vychádza z pôvodného dokumentu o presune z `vorkaut.com`). Zachováva **fázy 0–9**, ich poradie a technickú logiku; dopĺňa **strategickú identitu**, **rebranding**, **SEO**, **právo**, **izoláciu Petrixon VPN** a **budúcu produktovú architektúru**.

**Pravidlo vykonávania:** žiadne produkčné zmeny bez schválenia tohto plánu po fázach. Každá fáza má východné kritériá.

---

## Stav migrácie (evidencia)

**Posledná aktualizácia:** 2026-12-11  
**Produkčný web:** `https://fitness.petrixon.com`  
**Prod API build (posledný deploy backendu):** `20261211T131120Z` (overiť `journalctl` / release tag na VPS po ďalšom deployi)

### Súhrn

| Oblasť | Stav |
|--------|------|
| DNS + Apache + TLS (fitness) | Hotové, otestované |
| Deploy web → `/var/www/fitness-petrixon` | Hotové |
| Zmrazenie `vorkaut.com` (tarball) | Hotové |
| Backend `PUBLIC_BASE_URL`, legacy return hosty | Hotové |
| GoPay + nákup na fitness hoste | Hotové (manuálny test 2026-12-11) |
| E-mail Resend `verification@fitness.petrixon.com` | Hotové (doména Verified, prod env, test z admin + Gmail) |
| Regresia `vorkaut.com` + `petrixon.com/vpn/` | Hotové (manuálny test 2026-12-11) |
| Repozitár fáza 3 (URL, väčšina rebrandu) | Largely hotové v `main`/aktuálnej vetve |
| Landing `index.html` plný PFC vizuál/copy | **Ešte nie** (obsah môže pripomínať starý Vorkaut) |
| SEO / GSC (fáza 7) | Zámerne odložené |
| App Store / Play release (fáza 8) | **Ešte nie** |
| Git tag `vorkaut-freeze-…` | **Ešte nie** |
| TM search (0-N5) | **Ešte nie** |
| Kontakt `support@vorkaut.com` na webe | Zatiaľ ponechaný (Reply-To na support OK) |

### Čo ostáva pred verejným launchom / marketingom

1. **Fáza 8** — build appky, metadata **PETRIK FITNESS CHALLENGE**, TestFlight / Play, deep links otestovať na zariadení.  
2. **Landing** — rebrand hlavnej stránky na fitness (podľa dizajnu / copy PFC), ak má byť iný ako zmrazený Vorkaut.  
3. **Fáza 7** — GSC property fitness, sitemap v GSC, analytika (keď budeš chcieť SEO).  
4. **Voliteľné** — git tag zmrazenia Vorkaut; TM prehľad; premenovanie produktov v admin/GoPay (6-N1); `support@fitness.petrixon.com` alebo alias.  
5. **Fáza 10** — finálny gate checklist pred kampanou.

### Manuálne testy potvrdené (2026-12-11)

- [x] Plány na webe načítané z API  
- [x] `terms`, `privacy`, `withdrawal`, `checkout` na fitness hoste  
- [x] `/healthz` → `{"env":"prod","status":"ok"}`  
- [x] `/admin`  
- [x] `vorkaut.com` regresia  
- [x] `petrixon.com/vpn/`  
- [x] Platba + potvrzovací e-mail na fitness doméne (do úpravy produktu ešte s PDF — cieľ len appka, pozri [05-web-a-treningove-plany.md](05-web-a-treningove-plany.md))  
- [x] Transakčný mail From: `PETRIK FITNESS CHALLENGE <verification@fitness.petrixon.com>` (Signed-by `fitness.petrixon.com`)  
- [ ] OTP / reset hesla v **appke** po budúcom store builde  
- [ ] App Links / universal links na fyzickom zariadení  

### Poznámky k infra / e-mailu

- Zmrazenie: `/root/vorkaut-www-freeze-20261211.tar.gz` na VPS `72.61.158.103`.  
- Resend **Enable receiving** (MX na `fitness`) — **vypnuté** (iba odosielanie).  
- DNS Resend na zóne `petrixon.com`: hosty `rsend.fitness`, `send.fitness`, `resend._domainkey.fitness` — **nie** CNAME na samotný `fitness` (ten má zostať **A** na VPS).  
- Pri obmedzenom Resend API kľúči chyba: `403 … not authorized to send from fitness.petrixon.com` — rieši sa pridaním domény do oprávnení kľúča.  
- `prod.env`: `EMAIL_REPLY_TO=support@vorkaut.com`.

---

## Zhrnutie zmien oproti pôvodnému plánu

| Oblasť | Pôvodný plán | Aktualizácia |
|--------|----------------|--------------|
| Cieľ | Presun hostname + URL | Presun hostname **a** kompletný zákaznícky rebrand na **PETRIK FITNESS CHALLENGE** |
| Značka | Vorkaut v právnych textoch, e-mail `EMAIL_FROM_NAME=Vorkaut` mohol ostať | **Vorkaut** sa v UI zákazníka **nahrádza**; v právnych textoch ostáva **Petrik IT Solutions s.r.o.** ako prevádzkovateľ |
| Petrixon | Nebolo definované | **Technologická** značka; **nemení sa** VPN na `petrixon.com/vpn/` |
| App názov | Doména + odkazy | Oficiálny názov: **PETRIK FITNESS CHALLENGE** (App Store / Play / UI) |
| Bundle ID | `com.petrixon.fch` bez zmeny | **Bez zmeny** (kontinuita používateľov, IAP, App Links) |
| E-mail doména | `@vorkaut.com` mohla ostať | **Rozhodnuté a nasadené:** odosielanie `verification@fitness.petrixon.com` (Resend); kontakt zákazníkov zatiaľ `support@vorkaut.com` |
| SEO | 301 z vorkaut.com | **Žiadne presmerovanie** z `vorkaut.com`; SEO len pre `fitness.petrixon.com` (sitemap, GSC, canonical) |
| vorkaut.com | Presun / nahradenie | **Zmrazený web** — obsah, vzhľad a správanie ostávajú; **žiadny** deploy nového rebrandu na túto doménu |
| Právo | Disclaimer IFBB | + revízia všetkých povinných dokumentov + **úloha TM search** (EUIPO, ÚPV SR, …) |
| VPN | Nebolo | Explicitná **izolácia** subdomény `fitness` od `petrixon.com` / `/vpn/` |

**Rozpor s pôvodným plánom — oprava:** Pôvodne sa písalo, že značka Vorkaut v `terms.html` „nemusí sa zhodovať s hostname“. Nová stratégia: **produktová značka v zákazníckom rozhraní je vždy PETRIK FITNESS CHALLENGE**; **Petrixon** sa v marketingu fitness produktu **nezobrazuje**; **Petrik IT Solutions s.r.o.** len v povinných právnych údajoch.

---

## Architektúra značiek a domén

### Tri identity (nesmie sa miešať v UI)

| Identita | Účel | Kde sa smie objaviť |
|----------|------|---------------------|
| **PETRIK FITNESS CHALLENGE** | Produktová / marketingová značka | Web fitness, appka, obchody, sociálne siete, programy, e-maily *viditeľné zákazníkovi*, slogany |
| **PETRIXON** | Technologická značka spoločnosti | Firemný web, VPN, interné systémy — **nie** v hlavičke fitness produktu |
| **Petrik IT Solutions s.r.o.** | Právna osoba | Obchodné podmienky, GDPR, fakturácia, imprint |

**Slogany (marketing):** primárny **TRAIN. CHALLENGE. PERFORM.** — alternatíva **BUILD YOUR STRONGER SELF.**

**Krátky názov (UI s limitom znakov):** **PETRIK FITNESS** — len kde nestačí plný názov (nie „Petrixon Fitness“, nie „Vorkaut“).

### Domény a izolácia

```
petrixon.com                    → existujúci firemný / VPN web (BEZ ZÁSAHU)
petrixon.com/vpn/               → Petrixon VPN (BEZ ZÁSAHU — DNS, DB, config)
fitness.petrixon.com            → PETRIK FITNESS CHALLENGE (web + /api/ + /admin) — aktívny vývoj
vorkaut.com                     → ZMRAZENÝ legacy web Vorkaut (BEZ ZMIEN po zmrazení)
```

### Zásada: `vorkaut.com` zostáva nezmenený

Toto je **záväzné** strategické rozhodnutie (doplnenie plánu):

1. **Funkčne aj vizuálne** — po zmrazení sa na `https://vorkaut.com` (a `www.vorkaut.com`, ak existuje) **nesmie** zmeniť to, čo vidí návštevník: texty, layout, farby, obrázky, odkazy v rámci stránky, správanie formulárov tak, ako bolo v momente zmrazenia.
2. **Žiadne 301** z `vorkaut.com` na `fitness.petrixon.com` — obe adresy môžu existovať súčasne; fitness je nový produktový kanál, Vorkaut je archivovaná prezentácia.
3. **Žiadny deploy** priebežného `web/` z repozitára na `/var/www/vorkaut` po dátume zmrazenia (fáza 4-N0). Ďalší vývoj a rebrand idú **iba** na `fitness.petrixon.com`.
4. **Apache vhost** pre `vorkaut.com` sa pri migrácii fitness **needituje** (okrem nevyhnutného udržania TLS/certbot obnovy). Žiadne zdieľané `Redirect`, žiadna zmena `DocumentRoot`, ak nie je explicitne schválená výnimka (napr. bezpečnostná oprava).
5. **Voliteľná väzba** medzi stránkami — na zmrazenom Vorkaute môžeš *neskôr manuálne* pridať jeden odkaz „Nový produkt: PETRIK FITNESS CHALLENGE“, ale to **nie je** súčasť automatickej migrácie a porušuje zmrazenie, ak to mení existujúci obsah bez tvojho súhlasu. Predvolene: **nezasahovať**.

**Oddeľovanie na serveri (odporúčané, nie zdieľaný root):**

| Host | DocumentRoot (návrh) | Deploy z repozitára |
|------|----------------------|---------------------|
| `vorkaut.com` | `/var/www/vorkaut` | **Nikdy** po zmrazení |
| `fitness.petrixon.com` | `/var/www/fitness-petrixon` | `./web/deploy.sh` (upravený cieľ) |

**Zmrazenie zaznamenať:**

- [ ] Git tag na commite posledného deployu na Vorkaut (napr. `vorkaut-freeze-2026-12-11`).
- [x] Záloha servera: `tar` z `/var/www/vorkaut` pred prvým deployom na fitness (`/root/vorkaut-www-freeze-20261211.tar.gz`, 2026-12-11).
- [ ] Checksum / screenshot hlavnej stránky pre audit (voliteľné).

**API na oboch hostoch:** Dnes môže `vorkaut.com` proxyovať `/api/` na to isté Go API. Zmrazený Vorkaut vhost to môže **ponechať**, aby staré záložky a checkout na vorkaut naďalej fungovali. Nové obchodné toky a `PUBLIC_BASE_URL` smerujú na `fitness.petrixon.com`. Ak po prepnutí `PUBLIC_BASE_URL` prestane checkout na vorkaut.com vracať platbu (validácia `return_url`), rozhodnutie vo fáze **0-N7**: buď akceptovať, že Vorkaut je len statický archív, alebo rozšíriť backend o povolený druhý return host pre legacy (bez zmeny HTML na vorkaut).

**Technické zásady izolácie VPN:**

- Nový vhost **iba** pre `fitness.petrixon.com` na VPS `72.61.158.103` — **nekopírovať** zmeny do vhostu `petrixon.com`, ak VPN beží inde alebo na inom DocumentRoot.
- Pred fázou 2 overiť, kde hostuje `https://petrixon.com/vpn/` (iný server vs ten istý VPS). Ak ten istý VPS: Apache `ServerName` / `Alias` musia zostať oddelené; žiadne globálne `Redirect` na úrovni `petrixon.com`, ktoré by zachytili `/vpn/`.
- Cookies: fitness API cookies len pre host `fitness.petrixon.com` (žiadne zdieľanie session s `petrixon.com` root, pokiaľ nie je zámer).
- CORS: dnes API pravdepodobne bez striktného Origin — pri rebrande skontrolovať, či front volá len z kanonickej domény.
- CSP: voliteľné v ďalšej fáze; pri štarte aspoň HTTPS + HSTS na subdoméne.

**Budúca vlastná doména (bez prepisovania appky):**

- Všetky odkazy cez `PUBLIC_BASE_URL` + `AppConfig.sharedApiBaseUrl` (jeden konfiguračný koreň).
- Neskôr zmena domény = DNS + env + store metadata + 301 — **nie** nový bundle ID.

### Budúca produktová architektúra (nie okamžitá implementácia)

Plánované línie pod hlavičkou PETRIK FITNESS CHALLENGE:

- PETRIK TRAINING PROGRAMS  
- PETRIK CHALLENGES  
- PETRIK PERFORMANCE  
- PETRIK METHOD  

Technické dôsledky už teraz: katalóg `products` v DB, entitlement, training kinds — **nemení sa schéma kvôli rebrandu**; názvy v admin konzole a v plánoch v appke podľa novej značky. Kód nechať pripravený na viac programov (už existuje).

---

## Harmonogram a kritická cesta

| Poradie | Fáza | Blokujúce? | Odhad |
|---------|------|------------|-------|
| 1 | 0 — rozhodnutia + TM prehľad (paralelne) | Áno | 0,5–1 deň |
| 2 | 0b — inventár Vorkaut / brand (paralelne) | Áno pre fázu 3 | 0,5 dňa |
| 3 | 1 — DNS `fitness` | Áno pre 2 | hodiny |
| 4 | 2 — Apache/TLS + VPN smoke test | Áno pre 4+ | 0,5–1 deň |
| 5 | 3 — repo: URL + rebrand UI + právne texty | Áno pre 4 | 2–4 dni |
| 6 | 4 — deploy | Áno pre 5 | 0,5 dňa |
| 7 | 5 — `PUBLIC_BASE_URL` | Áno pre platby | minúty + test |
| 8 | 6 — GoPay | Áno pre launch | 0,5 dňa |
| 9 | 7 — SEO GSC (fitness) + overenie zmrazenia vorkaut | Pred verejným launch | 0,5 dňa |
| 10 | 8 — store + app build | Pred marketingom | 1–3 dni |
| 11 | 9 — úklid | Nie | priebežne |
| — | 10 — predspustenie (checklist) | Gate pred launch | 1 deň testov |

**Kritická cesta:** 0 → 0-N0 zmrazenie vorkaut → 1 → 2 → 3 → 4 (iba fitness deploy) → 5 → 6 → test platby → 7 → 8.

---

## Rozsah migrácie (technický — zachovaný z pôvodného plánu)

| Čo sa mení | Kam / na čo |
|------------|-------------|
| Verejný web (`web/`) | `https://fitness.petrixon.com` |
| API (`/api/…`) | ten istý host |
| Admin (`/admin`) | ten istý host |
| `PUBLIC_BASE_URL` | `https://fitness.petrixon.com` |
| Zákaznícke texty Vorkaut / „Fitness Challenge“ ako app name | **PETRIK FITNESS CHALLENGE** (kontextovo) |
| Deep links | `fitness.petrixon.com` (+ prechodne `vorkaut.com`) |
| GoPay webhook / return | nový host |

| Čo sa **nemení** bez explicitného rozhodnutia | Dôvod |
|-----------------------------------------------|--------|
| `com.petrixon.fch` | Kontinuita appky, predplatné, história |
| `fitness_challenge` Dart package / Go module path | Interné identifikátory |
| Postgres dáta, `user_id`, objednávky, entitlement | Zachovanie účtov a platieb |
| Petrixon VPN URL, konfigurácia, DB | Izolácia produktov |
| **`vorkaut.com` — súbory v `/var/www/vorkaut`** | Zmrazený web; žiadny rebrand, žiadny deploy z fázy 4+ |
| **`vorkaut.com` — Apache vhost** | Nemeníť okrem TLS obnovy |
| Názvy IFBB disciplín v UI (napr. Gold/Silver/Bronze okruh) | Súťažná terminológia + disclaimer (nie „oficiálna IFBB appka“) |

### Rozdiel: zákaznícky názov vs interný identifikátor

| Typ | Príklad | Rebrand |
|-----|---------|---------|
| Zákaznícky | „Vorkaut“, welcome „Fitness Challenge“ | → PETRIK FITNESS CHALLENGE |
| Disciplína | „Fitness Challenge Gold“ v `training_kind.dart` | Môže ostať alebo „PFC Gold“ — **rozhodnutie fáza 0** (odporúčanie: ponechať „Fitness Challenge Gold“ ako názov disciplíny, nie značky appky) |
| Admin header „Fitness Challenge Admin“ | | → „PETRIK FITNESS CHALLENGE Admin“ alebo skrátene |
| DB `products.name` | Hodnoty z konzole | Ručne / migrácia SQL len display names |
| `EMAIL_FROM_ADDRESS` | `verification@fitness.petrixon.com` | Resend: overiť doménu `fitness.petrixon.com`; **FROM name** → PETRIK FITNESS CHALLENGE |

---

## Inventár starej značky (východisko pre fázu 3)

**Nepoužívať slepú globálnu náhradu.** Kontext: fitness produkt vs právna osoba vs disciplína IFBB vs interný kód.

### Vorkaut

**Na serveri `/var/www/vorkaut` (zmrazený web):** značka Vorkaut **ostáva** — replán ho **nenahrádza**.

**V repozitári `web/` a v produktoch PFC (fitness host + appka):** výskyty Vorkaut **nahradiť** PETRIK FITNESS CHALLENGE (fáza 3), bez deployu na vorkaut.com.

| Oblasť | Súbory / miesta |
|--------|------------------|
| Web | `web/terms.html`, `web/privacy.html`, `web/payment/success.html`, `web/reset-password/index.html`, `web/contact.html`, `web/withdrawal.html`, `web/checkout.html` (len URL, nie nutne značka) |
| Backend e-mail | `backend/internal/mail/messages.go`, `letter.go`, `admin/mail.go`, `admin/templates/mail.html` |
| Backend config | `EMAIL_FROM_NAME` default, `config.go` |
| Admin | `delivery_proof_print.html` (zmienka Vorkaut) |
| Docs | `docs/plan.md`, `docs/08-accounts-and-payments.md`, `docs/web/obsah-stranky.md`, `docs/06-znacka-a-otvorene-otazky.md` |
| Deploy | `web/deploy.sh` dnes mieri na `/var/www/vorkaut` — po zmrazení **iba** `/var/www/fitness-petrixon`; Vorkaut inventár = čo je na serveri, nie čo je v git `web/` |

E-mail **@vorkaut.com** nie je značka — je kanál; v GDPR uviesť prevádzkovateľa a kontakt.

### „Fitness Challenge“ ako názov appky (nahradiť PETRIK FITNESS CHALLENGE)

| Oblasť | Súbory |
|--------|--------|
| iOS | `ios/Runner/Info.plist` (`CFBundleDisplayName`, permission strings) |
| Android | `android/app/src/main/AndroidManifest.xml` (`android:label`) |
| Flutter | `lib/app/app.dart`, `lib/app/theme/glass_bar.dart` |
| l10n | `lib/l10n/app_*.arb` — `welcomeTitle`, `updateAvailableBody`, `updateRequiredBody`; `flutter gen-l10n` |
| | `lib/features/app_update/presentation/update_prompt.dart` |
| Admin web | `backend/internal/admin/templates/layout.html`, `login.html` |

### Čo **nemeníť** na Vorkaut / Petrixon Fitness

Oficiálne zakázané názvy appky: Petrik Fitness App, Petrixon Fitness, Vorkaut, Vorkaut Fitness.

---

## SEO migračný plán

### Dve nezávislé webové identity (bez 301 medzi nimi)

| Doména | SEO úloha |
|--------|-----------|
| `vorkaut.com` | **Nemení sa.** Existujúce indexy ostávajú; GSC property Vorkaut len monitorovať (bez hromadných presmerovaní). |
| `fitness.petrixon.com` | Nová property v GSC, sitemap, canonical, OG pre **PETRIK FITNESS CHALLENGE**. |

**Úmysel:** Nestrácať hodnotu starého Vorkautu náhlym presmerovaním; nový produkt buduje SEO na subdoméne. Duplicitný obsah medzi doménami sa **nevyžaduje** — fitness má nový copy/rebrand (fáza 3), Vorkaut ostáva starý text.

**Úloha (0b-N3):** zoznam stránok pre sitemap **iba** fitness host.

*(Zrušené oproti skoršiemu návrhu plánu: mapa 301 z vorkaut.com — nepoužiť, pokiaľ platí zásada zmrazenia Vorkaut.)*

### Nové súbory (nová — fáza 3 / 4)

- [x] `web/robots.txt` — nasadené na fitness hoste (2026-12-11)  
- [x] `web/sitemap.xml` — nasadené na fitness hoste  
- [ ] `<link rel="canonical">` na stránkach (ak chýba) → `https://fitness.petrixon.com/...`  
- [ ] Open Graph + meta description s **PETRIK FITNESS CHALLENGE** (fáza 3)  
- [ ] Structured Data (Organization = Petrik IT Solutions s.r.o., `brand` = PETRIK FITNESS CHALLENGE) — voliteľné fáza 9  

### Analytika a marketing (nová — fáza 7–9, časť odložiteľná)

- [ ] Google Search Console — pridať property `fitness.petrixon.com`, odoslať sitemap  
- [ ] GA4 / existujúca analytika — nový stream alebo filter hosta  
- [ ] Konverzie: checkout, purchase success, verify email v appke  
- [ ] Meta Pixel / iné tagy — len ak už existujú; prepnúť doménu v nastaveniach  

---

## Právo, GDPR a ochranná známka

### Dokumenty (revízia vo fáze 3, platnosť pred prvou platbou na novej doméne)

| Dokument | Zmeny |
|----------|--------|
| `web/terms.html` | Prevídzkovateľ **Petrik IT Solutions s.r.o.**; kanonická URL `fitness.petrixon.com`; produkt **PETRIK FITNESS CHALLENGE**; disclaimer IFBB súťaže (nie organizátor) |
| `web/privacy.html` | Ktorý web a appka; kam smerujú údaje; kontakty |
| `web/withdrawal.html` | Identifikácia predávajúceho (už OK) |
| Cookies / consent | Ak na webe pribudne banner — fáza 9 |

### Úloha: preverenie ochrannej známky **(nová — fáza 0, blokujúca pred masovým marketingom, nie pred technickou migráciou)**

- [ ] TMview, EUIPO eSearch, ÚPV SR, WIPO Global Brand Database  
- [ ] Nice 41, 9, (42 ak SaaS positioning)  
- [ ] Podobné názvy: Petrik + Fitness, Fitness Challenge kombinácie  
- [ ] Výstup: krátky zápis rizika + odporúčanie registrovať / upraviť podtitul  

**Nepredpokladá sa voľnosť názvu len podľa App Store.**

---

## Predpoklady

- DNS admin pre `petrixon.com` + kontrola, že zmeny **nezasiahnu** záznamy VPN.  
- SSH na VPS `72.61.158.103` (web Vorkaut dnes; `fitness` môže byť tu).  
- GoPay, Resend, App Store Connect, Play Console.  
- Schválenie vizuálnych brand assets (logo PFC) — môže byť iterácia po technickej migrácii.

---

## Fáza 0 — Rozhodnutia a právny prehľad

**Pôvodné úlohy (zachované):**

- [x] Kanonická URL: `https://fitness.petrixon.com`  
- [x] Document root: **oddelené** — `/var/www/vorkaut` (zmrazené) a `/var/www/fitness-petrixon` (aktívny deploy). **Nepoužívať** jeden zdieľaný root (riziko prepísania Vorkaut).  
- [x] **(0-N0)** Tarball zmrazenia `vorkaut.com` (2026-12-11); zákaz deployu na `/var/www/vorkaut` v `web/deploy.sh`.  
- [ ] **(0-N0)** Git tag `vorkaut-freeze-…` na commite posledného deployu na Vorkaut.  
- [x] **Žiadne** 301 z `vorkaut.com` na fitness (pokiaľ platí táto zásada).  
- [ ] Disclaimer IFBB skontrolovať (v textoch na **fitness** hoste).  
- [x] **(0-N7)** Legacy: `LEGACY_RETURN_HOSTS=vorkaut.com,www.vorkaut.com` v prod + test checkout na fitness.  

**Nové úlohy (značka):**

- [x] **(0-N1)** Oficiálny názov appky: **PETRIK FITNESS CHALLENGE**; krátky **PETRIK FITNESS** v UI (implementované v repozitári).  
- [x] **(0-N2)** Slogany schválené v pláne (TRAIN. CHALLENGE. PERFORM. / BUILD YOUR STRONGER SELF.) — store copy ešte fáza 8.  
- [ ] **(0-N3)** Rozhodnúť disciplíny v UI: ponechať „Fitness Challenge Gold“ vs rebrand na „PFC Gold“.  
- [x] **(0-N4)** E-mail odosielanie: `verification@fitness.petrixon.com`, FROM name **PETRIK FITNESS CHALLENGE**; Reply-To `support@vorkaut.com`.  
- [ ] **(0-N5)** TM search (pozri sekciu Právo) — záznam do `docs/06-znacka-a-otvorene-otazky.md`.  
- [ ] **(0-N6)** Mapovanie: Petrixon sa **neobjavuje** v header/footer fitness webu.  

**Závislosti:** 0-N1 blokuje copy v fáze 3.  
**Riziká:** Predčasný marketing pred 0-N5.  
**Východ:** checklist fázy 0 podpísaný / odsúhlasený v issue alebo tomto doc.

---

## Fáza 0b — Inventár a brand assets (nová, paralelne s 0–1)

- [ ] **(0b-N1)** Prejsť inventár Vorkaut / app name (sekcia vyššie); doplniť chýbajúce (obsah plánov v appke, admin produkty v DB).  
- [ ] **(0b-N2)** Logo, favicon, apple-touch-icon, OG image — návrh alebo placeholder PFC.  
- [ ] **(0b-N3)** Zoznam stránok pre SEO mapu.  

**Východ:** tabuľka súborov + stav „zmeniť / ponechať / neskôr“.

---

## Fáza 1 — DNS

**Stav: hotové (2026-12-11)**

**Pôvodné úlohy (zachované):**

1. [x] **A** `fitness.petrixon.com` → `72.61.158.103`.  
2. [x] `dig +short fitness.petrixon.com A` → `72.61.158.103` (Websupport NS + verejné resolvery).

**Nové úlohy:**

- [x] **(1-N1)** VPN / root DNS bez zásahu; `petrixon.com/vpn/` OK po migrácii.  
- [ ] **(1-N2)** Dokumentovať aktuálny A/CNAME pre `petrixon.com` a VPN (kde beží) do `docs/plan.md`.  

**Poznámka:** Wildcard `*.petrixon.com` môže ukazovať na Websupport (`37.9.175.132`); explicitný **A** na `fitness` má prednosť. Pri problémoch s dostupnosťou overiť, že klient nedostáva wildcard IP.

**Riziká:** Zásah do root DNS petrixon.com → výpadok VPN.  
**Východ:** splnené — fitness na VPS; VPN funguje.

---

## Fáza 2 — Apache + TLS + izolácia VPN

**Stav: hotové (2026-12-11)** — vhost `fitness.petrixon.com`, Let’s Encrypt, proxy `/api/`, `/admin`, `/healthz`, logy `fitness-petrixon-*`, HTTP→HTTPS.

**Pôvodné úlohy (zachované):**

1. Nový vhost `ServerName fitness.petrixon.com` — **nový** `DocumentRoot` `/var/www/fitness-petrixon` (prázdny alebo kópia len ako jednorazový seed pred rebrandom deployom; pozri 4-N0).  
2. ProxyPass `/api/`, `/admin`, `/healthz` na tom istom API ako vorkaut vhost.  
3. `certbot --apache -d fitness.petrixon.com`  
4. Smoke testy curl na fitness host.  
5. [x] **(2-N6)** Konfigurácia `vorkaut.com` vhost sa pri migrácii nemenila (okrem globálnych TLS).  

**Nové úlohy:**

- [x] **(2-N1)** / **(2-N2)** `https://petrixon.com/vpn/` — OK po nasadení.  
- [x] **(2-N3)** Samostatný access/error log pre fitness vhost.  
- [ ] **(2-N4)** HSTS len pre `fitness.petrixon.com` (voliteľné).  
- [x] **(2-N5)** Fitness = statika + proxy; VPN bez zmeny.  

**Závislosti:** fáza 1 hotová.  
**Výstup:** splnené.

---

## Fáza 3 — Repozitár: URL + rebrand + právne texty

**Stav: väčšinou hotové v repozitári a na fitness hoste; výnimka: plný rebrand landingu (`index.html` hero/copy).**

Jedna vetva. **Pôvodné URL úlohy zachované** + **nový rebrand** — všetky zmeny copy/značky v `web/` sú určené pre deploy na **fitness.petrixon.com**, nie na zmrazený Vorkaut.

**(3-N0)** Repozitár môže po zmrazení obsahovať PFC texty v `web/`; server `/var/www/vorkaut` sa **neaktualizuje** z tohto stavu.

### 3.1 Doména a API (pôvodné)

| Súbor | Zmena |
|-------|--------|
| `lib/core/config/app_config.dart` | `sharedApiBaseUrl` → `https://fitness.petrixon.com` |
| `lib/features/device/presentation/pages/device_page.dart` | privacy / terms URL |
| `android/.../AndroidManifest.xml` | `host` fitness + **ponechať** vorkaut (deep link na zmrazený web / legacy reset) |
| `ios/Runner/Runner.entitlements` | applinks |
| `web/checkout.html` | `return_url` |
| `backend/deploy/env.*.example`, `config.go`, tests | `PUBLIC_BASE_URL` |
| `backend/internal/mail/messages.go`, `admin/mail.go`, tests | reset / preview URL |

### 3.2 Rebrand PETRIK FITNESS CHALLENGE **(nové)**

| Súbor | Zmena |
|-------|--------|
| `ios/Runner/Info.plist` | Display name + permission strings |
| `android/.../AndroidManifest.xml` | `android:label` |
| `lib/app/app.dart` | `title` |
| `lib/app/theme/glass_bar.dart` | crest text / semantic label (PFC / skratka podľa 0-N1) |
| `lib/l10n/app_*.arb` | welcome, update strings; voliteľne tagline keys **(3-N3)** |
| `lib/features/app_update/update_prompt.dart` | zosúladiť s l10n |
| `backend/internal/admin/templates/layout.html`, `login.html` | admin branding |
| `web/*.html` | header/footer, meta title, OG — **Vorkaut → PFC** |
| `backend/internal/mail/*` | predmety/telo: produktová značka; footer „Petrik IT Solutions“ ak treba |
| `backend/internal/config/config.go` | default `EMAIL_FROM_NAME` → PETRIK FITNESS CHALLENGE **(3-N4)** |
| `backend/internal/admin/templates/delivery_proof_print.html` | text o dodaní v appke PFC |

**Nemeníť:** `com.petrixon.fch`, `training_kind.dart` disciplíny (ak 0-N3 = ponechať).

### 3.3 SEO v kóde **(nové)**

- [x] **(3-N5)** `web/robots.txt`, `web/sitemap.xml` (nasadené)  
- [ ] **(3-N6)** canonical + meta na hlavných stránkach (čiastočne; landing OG/title podľa potreby)  

### 3.4 Právne **(nové)**

- [x] **(3-N7)** `terms.html`, `privacy.html` — fitness URL, `verification@fitness.petrixon.com`; kontakt support@vorkaut.com  
- [ ] **(3-N8)** Dátum „platné od“ po formálnom schválení  

### 3.5 Dokumentácia (pôvodné + nové)

- `docs/plan.md`, `docs/08-accounts-and-payments.md`, `docs/06-znacka-a-otvorene-otazky.md`, `docs/web/obsah-stranky.md` — PFC, fitness.petrixon.com  
- `.cursor/rules/deploy-backend.mdc`  

**Testy:** `go test ./...`, `flutter test` — aktualizovať očakávané reťazce v `test/widget_test.dart`, onboarding, app_update, account_session.  

**Závislosti:** fáza 0-N1, 0b inventár.  
**Výstup:** PR schválený; **bez** zmeny prod env.  
**Riziká:** Príliš dlhý názov v glass_bar — riešiť 0-N1 skratkou v UI pruhu.

---

## Fáza 4 — Deploy kódu a statiky

**Stav: hotové (2026-12-11)**

**Pôvodné (upravené kvôli zmrazeniu vorkaut):**

1. `./backend/deploy/deploy.sh dev` + `promote.sh` (API spoločné pre oba hosty proxy).  
2. **(4-N0)** Pred prvým deployom webu na fitness: tarball zálohy `/var/www/vorkaut`; git tag zmrazenia.  
3. `./web/deploy.sh` — **zmeniť cieľ rsync** na `root@72.61.158.103:/var/www/fitness-petrixon/` (nie `/var/www/vorkaut/`).  
4. Over `.well-known` a checkout **iba** na `https://fitness.petrixon.com`.  
5. **(4-N3)** Po deployi: porovnať `vorkaut.com` s baseline (manuálne alebo curl hash vybraných stránok) — **musí byť nezmenený**.

**Nové:**

- [ ] **(4-N1)** Vizuálna kontrola **fitness** — plný PFC na landingu ešte otvorený; právne/checkout OK.  
- [x] **(4-N2)** `petrixon.com/vpn/` stále OK.  
- [x] **(4-N4)** `web/deploy.sh` — cieľ `/var/www/fitness-petrixon`, zákaz cesty s `vorkaut`.

**Výstup:** splnené — fitness deploy aktívny; vorkaut zmrazený.

---

## Fáza 5 — Prepnutie `PUBLIC_BASE_URL` a transakčný e-mail

**Stav: hotové (2026-12-11)**

**Pôvodné (zachované):**

```bash
PUBLIC_BASE_URL=https://fitness.petrixon.com
systemctl restart fch-api-prod
```

Testy mailov, return URL, webhook path.

**Nové:**

- [x] **(5-N1)** Test e-mailu — FROM **PETRIK FITNESS CHALLENGE** + `verification@fitness.petrixon.com`; nákup plánu OK.  
- [ ] **(5-N2)** Admin delivery proof text — skontrolovať print šablónu oproti PFC.  

### E-mail odosielateľ `verification@fitness.petrixon.com` (Resend) — hotové

1. [x] Doména **`fitness.petrixon.com`** v Resende — **Verified** (DKIM + sending CNAME).  
2. [x] DNS Websupport (`rsend.fitness`, `send.fitness`, `resend._domainkey.fitness`).  
3. [x] `prod.env`: `EMAIL_FROM_ADDRESS`, `EMAIL_REPLY_TO=support@vorkaut.com`, restart `fch-api-prod`.  
4. [x] Resend API kľúč s oprávnením pre `fitness.petrixon.com` (po 403 chybe opravené).  
5. [x] Test admin compose + Gmail hlavičky (Mailed-by / Signed-by OK).  
6. **Receiving** v Resende — zámerne **OFF** (bez MX na fitness).

---

## Fáza 6 — GoPay

**Stav: funkčne hotové (2026-12-11)** — webhook na fitness, testný nákup plánu + potvrzovací e-mail (medzistav ešte s PDF; cieľ bez PDF, pozri [postup-predaj-treningovych-planov.md](postup-predaj-treningovych-planov.md)).

**Pôvodné (zachované):** [x] webhook, [x] test platby, [x] entitlement, [x] mail po nákupe.

**Nové:**

- [ ] **(6-N1)** Popis položky v GoPay / `products.name` v DB — zákaznícky názov programu pod PFC, nie Vorkaut (skontrolovať v admin konzole).  

---

## Fáza 7 — SEO launch (fitness) + audit zmrazenia vorkaut

**Stav: nezačaté (zámerne odložené po technickej migrácii).**

**Zrušené:** hromadné 301 z `vorkaut.com`.

**Úlohy:**

- [ ] **(7-N1)** GSC: nová property `fitness.petrixon.com`, odoslať sitemap.  
- [ ] **(7-N2)** GSC: `vorkaut.com` — len monitoring (žiadne hromadné presmerovania).  
- [ ] **(7-N3)** Analytika / pixel — nový stream pre fitness host.  
- [ ] **(7-N4)** Regresný test vorkaut.com — hlavná stránka, terms, privacy, checkout HTML (vizuál + zdroj) = stav po zmrazení.  
- [ ] **(7-N5)** Potvrdiť, že `./web/deploy.sh` v CI/Makefile nenasmeruje omylom na vorkaut.

**Riziká:** Náhodný deploy na vorkaut (4-N4, 7-N5); duplicita brandu ak niekto ručne upraví vorkaut na serveri.

---

## Fáza 8 — Mobilná appka a obchody

**Stav: ďalší kritický krok — appka ešte nebola releasnutá na novú doménu / metadata.**

**Pôvodné (zachované):** build, TestFlight, deep links, privacy/support URL.

**Nové (store metadata):**

- [ ] **(8-N1)** Názov: **PETRIK FITNESS CHALLENGE** (App Store / Play).  
- [ ] **(8-N2)** Podtitul / krátky popis so sloganom.  
- [ ] **(8-N3)** Screenshoty bez Vorkaut / starého crestu.  
- [ ] **(8-N4)** Ikona appky PFC (ak pripravená v 0b).  
- [ ] **(8-N5)** **Nemeníť** bundle ID; nový listing len ak by si vedome stratil kontinuitu.  

**Odložiteľné:** push notifikácie (ešte nie v produkcii), splash finálny dizajn.

---

## Fáza 9 — Úklid a evidencia

**Pôvodné (zachované):** docs, runbook, odstránenie dual applinks po čase.

**Nové:**

- [ ] **(9-N1)** Architektúra produktových línií (METHOD, CHALLENGES, …) — backlog, nie kód hneď.  
- [ ] **(9-N2)** Posúdiť registráciu TM PETRIK FITNESS CHALLENGE po výsledku 0-N5.  
- [x] **(9-N3)** Transakčný e-mail na `verification@fitness.petrixon.com` (hotové). Voliteľne neskôr: `support@…` na fitness / petrixon.  

---

## Fáza 10 — Predspustenie (checklist gate)

Použiť pred verejným launchom a marketingom:

### Značka a UI

- [ ] PETRIK FITNESS CHALLENGE konzistentné na **fitness.petrixon.com** (header, footer, checkout, e-maily).  
- [ ] Appka: správny display name a welcome.  
- [ ] Na **PFC appke a fitness webe** žiadny zakázaný názov (Petrixon Fitness, Vorkaut ako produktová značka).  
- [ ] **`vorkaut.com`** stále zobrazuje **pôvodný Vorkaut** (zámerna výnimka — nie chyba).  
- [ ] Petrixon **nie** v marketingovom headeri fitness produktu.  
- [ ] Slogan kde má byť (store / hero — podľa dizajnu).  

### Technika a domény

- [x] `https://fitness.petrixon.com` — hlavné stránky (landing copy môže ešte čakať na PFC rebrand)  
- [x] HTTPS platný  
- [x] `https://petrixon.com/vpn/` **funguje ako pred migráciou**  
- [x] API, admin, healthz  
- [ ] Deep links / universal links (po store builde / fáza 8)  

### Účty a platby

- [ ] Prihlásenie, OTP, reset hesla **v produkčnej appke** (po release)  
- [x] GoPay + webhook + entitlement (web checkout otestované)  
- [ ] História tréningov na zariadení / účte zachovaná (overiť na zariadení)  
- [ ] Predplatné (keď zapnuté v store) — bez zmeny bundle ID  

### SEO a právne

- [x] **Bez** 301 z `vorkaut.com`; fitness má `robots.txt` / `sitemap.xml`  
- [x] Regres **vorkaut.com** = zmrazený stav (manuálne 2026-12-11)  
- [x] terms / privacy — Petrik IT Solutions s.r.o., fitness URL, verification@fitness…  
- [ ] IFBB disclaimer — formálna kontrola textov  

### Analytika

- [ ] Návštevy a konverzie na novom hoste zaznamenané  

---

## Rollback (zachované z pôvodného plánu)

| Problém | Rollback |
|---------|----------|
| Platby | GoPay webhook + `PUBLIC_BASE_URL` na `fitness.petrixon.com` |
| VPN rozbitá | Vrátiť DNS/Apache zmeny na petrixon.com; fitness vhost môže ostať |
| Rebrand na fitness | Revert deploy na `/var/www/fitness-petrixon`; env späť; **`/var/www/vorkaut` sa neobnovuje z git** (ostáva zmrazená záloha) |
| Omylom prepísaný vorkaut | Obnoviť z tarball zmrazenia (4-N0); opraviť deploy skript |

---

## Úlohy odložené (mimo prvej vlny launchu)

- Vlastná top-level doména (napr. petrikfitnesschallenge.com) — len DNS+301 neskôr.  
- PETRIK CHALLENGES / PERFORMANCE / METHOD ako samostatné sekcie produktu.  
- ~~E-mail `@petrixon.com` pre transakčnú poštu.~~ — nahradené `verification@fitness.petrixon.com` (hotové).  
- CSP hardening, PWA.  
- Cookie banner (ak zatiaľ necollectujete marketing cookies).  
- Obsah plánov v appke a certifikáty — visual rebrand (ak ešte nemajú PFC).  
- Sociálne profily a kampane.  

---

## Riziká (súhrn)

| Riziko | Mitigácia |
|--------|-----------|
| VPN výpadok pri DNS/Apache | 1-N1, 2-N1/N2, žiadne root redirecty |
| IFBB / „Fitness Challenge“ v názve | Disclaimer; produkt PFC ≠ oficiálna federácia; TM search 0-N5 |
| Strata používateľov appky pri zmene bundle ID | **Nemeníme** `com.petrixon.fch` |
| Náhodná zmena vorkaut.com | Oddelený DocumentRoot, 4-N0 záloha, 4-N3/7-N4 regres, zákaz deployu |
| Slabšie SEO na fitness subdoméne | GSC, sitemap, OG; Vorkaut SEO ostáva na vlastnej doméne |
| Rozpor značiek (Petrixon vo fitness UI) | 0-N6, review fázy 3 |
| Dlhý názov v UI | PETRIK FITNESS v úzkych miestach |

---

## Poradie spustenia implementácie (po schválení tohto dokumentu)

1. ~~**1 → 2 → 4 → 5 → 6**~~ — hotové (2026-12-11).  
2. **8** — store build + TestFlight / Play internal test.  
3. Doladiť **landing PFC** (4-N1 / fáza 3 index) podľa potreby pred marketingom.  
4. **7** — GSC / analytika, keď budeš chcieť SEO.  
5. **10** — gate → verejný launch.  

**Ďalší krok:** fáza **8** (build appky, metadata obchodov, otestovať deep links na `fitness.petrixon.com`).