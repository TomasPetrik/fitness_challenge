# Export obrazoviek

Widget test vykreslí existujúce obrazovky aplikácie s lokálnymi dátami a uloží PNG. Nesiahá na backend, nemení účty a nezapisuje tréningy na server.

Balík `golden_screenshot` nie je v projekte. PNG vzniká priamo z Flutter testov cez `RepaintBoundary` a `OffsetLayer.toImage`, takže export ide do priečinka s časovou pečiatkou a nie do porovnávacích golden súborov.

Widget test sám nenačíta ikonový font a text bez rodiny kreslí fontom Ahem (štvorec za každý znak). Export pred kreslením načíta Oswald, Plus Jakarta Sans, ten istý textový font aj ako `monospace`, a `MaterialIcons-Regular.otf` z Flutter SDK. Osy grafov kreslené na plátno používajú Plus Jakarta Sans, lebo Ahem sa pre text bez rodiny nedá nahradiť.

## Spustenie

Z koreňa repozitára:

```bash
./scripts/export_golden.sh all
./scripts/export_golden.sh samsung_a14
./scripts/export_golden.sh iphone_14_pro
./scripts/export_golden.sh iphone_18_pro_max
./scripts/export_golden.sh low_end
./scripts/export_golden.sh high_end
./scripts/export_golden.sh high_end --full-height
```

Voliteľný prepínač `--full-height` (poradie s device nezáleží) pridá k obrazovkám so zvislým scrollom ešte súbor `states/<id>_full.png`. Viewport sa dočasne zväčší na celú výšku obsahu, takže v jednom PNG je celý zoznam bez posúvania. Bežný `screens/<id>.png` a prípadný `states/<id>_scrolled.png` ostávajú ako doteraz.

Každé spustenie vytvorí nový priečinok. Staršie exporty sa nemažú.

Počas behu test vypisuje postup, napríklad `low_end 13/77 dashboard`. Flutter widget test inak drží súborové operácie, kým nie sú v `tester.runAsync`, a bez flushu sa výpis v pipe neukáže. Preto prvé verzie vyzerali, že visia.

`all` použije jednu časovú pečiatku a rozlíši zariadenia názvom priečinka.

## Kam sa to ukladá

```text
golden_exports/YYYY-MM-DD_HH-mm-ss_DEVICE/
  screens/     hlavné obrazovky
  states/      ďalší stav alebo posun scrollu
  manifest.json
  summary.txt
```

Názvy súborov sú rovnaké na každom zariadení, takže `screens/dashboard.png` ide porovnať medzi priečinkami.

Téma exportu je tmavá, jazyk slovenčina, prostredie `APP_ENV=prod`. V app bare preto nie je tlačidlo HTTP a v nastaveniach nie sú vývojové položky. Dáta sú na všetkých zariadeniach rovnaké.

Domov, progres, štandardy alebo program, história a nastavenia sú v snímke aj so spodným tab barom a app barom stránky. Obrazovky otvorené nad shellom, napríklad tréning, detail histórie alebo účet, tab bar nemajú.

Prémiový účet vlastní plán **PROFESSIONAL** a má odomknutú históriu aj progres. Účet bez Premium nevlastní žiadny plán: tab je Cviky, história a progres sú zamknuté. Tie snímky majú v názve `_free`.

Katalóg na paywalle je snímka z `GET /api/v1/products`: tri plány (Začiatočník €29, Pokročilý €39, Professional €49) a dve predplatné. Export API nevolá. Welcome pozadie je video `assets/welcome/intro.mp4`; kým sa video nespustí, je na pozadí snímka `intro_still.jpg` z toho istého videa.

Po reštarte s nedokončeným tréningom appka tréning uloží a ukáže bottom sheet. Tá snímka je `states/sheet_interrupted_training.png` a nesie rovnaký label ako karta v histórii, v tomto prípade `SPRINT · INTERVALS`.

## Zariadenia

| Príkaz | Viewport | Panel | Pomer |
| --- | --- | --- | --- |
| `samsung_a14` | 432 × 963.2 | 1080 × 2408 | 2.5 |
| `iphone_14_pro` | 393 × 852 | 1179 × 2556 | 3 |
| `iphone_18_pro_max` | 440 × 956 | 1320 × 2868 | 3 |
| `low_end` | 320 × 568 | 480 × 852 | 1.5 |
| `high_end` | 480 × 1040 | 1440 × 3120 | 3 |

Samsung Galaxy A14: 1080 × 2408 pri asi 400 ppi, čiže logický viewport je 1080/2.5 × 2408/2.5. Status bar 24 dp a navigačný pruh 48 dp sú bežné Android okraje. Samsung ich ako safe area nepublikuje.

iPhone 14 Pro: 393 × 852 pt pri @3x. Safe area 59/34 je inset Dynamic Island zo simulátora. Apple ho nepublikuje.

iPhone 18 Pro Max: Apple uvádza panel 2868 × 1320 px pri 460 ppi (tech specs, 2026). Logická plocha je 440 × 956 pri @3x, rovnaká ako pri 16 a 17 Pro Max. Safe area 62/34 je inset veľkého Dynamic Island, nie číslo od Apple.

`low_end` a `high_end` nie sú konkrétne telefóny. Slúžia na zalamovanie textu a na veľkú plochu.

## Testovacie dáta

Osem typov z `TrainingKind`: Gold, Silver, Bronze, EMOM, Speed Fit, Cardio intervals, Strength, Light cardio. Pre každý je osem lokálnych tréningov (64). Dátumy sú v októbri a novembri 2026, takže od polovice decembra 2026 sa v histórii ukazujú absolútne dátumy, nie názvy dní.

Model `SavedTraining` nemá poznámku ani hodnotenie tréningu. Tie polia export nedopĺňa.

Účet v screenshotoch je `mara.novak@example.com`. Nie je to živý účet a nič sa na server neposiela.

## Pridať obrazovku

Do `apps/mobile/test/golden/golden_screen_registry.dart` pridaj `GoldenShot` s reálnym widgetom z aplikácie. `id` je názov súboru. `location` je cesta, ktorú má app bar. `group: GoldenGroup.states` patrí do `states/`. `scroll: true` uloží aj spodok zoznamu. `prepare` môže vyplniť formulár alebo otvoriť dialóg.

Závislosti, ktoré by siahli na disk alebo sieť, patria do override v `golden_test_app.dart`, nie do produkčného kódu.

## Pridať typ tréningu

Keď v `TrainingKind` pribudne hodnota, `GoldenTestData` ju zoberie v cykle a vytvorí osem záznamov. Doplň vetvu v `_session`, ak nový typ potrebuje vlastné opakovania, váhu alebo kardio režim. Potom spusti:

```bash
cd apps/mobile && fvm flutter test test/golden/golden_training_data_test.dart
```

## Pridať zariadenie

Do `GoldenDeviceConfig.all` v `golden_device_config.dart` pridaj profil: logické body, fyzické pixely, `devicePixelRatio` (fyzické delené logickým), safe area a výšku klávesnice. Do `scripts/export_golden.sh` pridaj rovnaké `id` do zoznamu povolených argumentov.

## Upraviť dáta

Texty a čísla sú v `apps/mobile/test/golden/golden_test_data.dart`. Zostaň pri športovo súdržných hodnotách: ukončený tréning má tepy a trvanie, sila má váhu aj opakovania, súhrn vychádza z tých istých záznamov.

## Keď export spadne

`summary.txt` a `manifest.json` v priečinku behu uvedú id obrazovky a prvý riadok chyby. Jedna chyba nezastaví ostatné obrazovky. Test na konci skončí chybou, ak niektorý snímok chýba alebo PNG nemá očakávané pixely, aby sa tichý výpadok nestratil.

Časté príčiny:

- nová obrazovka číta súbor alebo sieť v `build` a nemá override,
- tlačidlo v `prepare` zmenilo typ widgetu,
- safe area alebo pomer pixelov nesedí na `exportWidth` × `exportHeight`.
