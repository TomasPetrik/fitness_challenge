# Android: produkčný AAB pre Google Play

## Upload kľúč (raz, zálohovať navždy)

Odporúčané umiestnenie mimo repozitára:

```bash
mkdir -p ~/.android-signing/fch
keytool -genkey -v \
  -keystore ~/.android-signing/fch/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

Ulož **súbor `.jks`** a **heslá** (store + key) do password managera a offline zálohy.

Google Play používa **Play App Signing**: tento kľúč je **upload key**; pri prvom release v konzole zapni App Signing.

## `android/key.properties`

Na macOS (heslo cez dialóg, nie do terminálu):

```bash
./android/setup-key-properties.sh
```

Alternatíva: skopíruj `android/key.properties.example` → `android/key.properties` a doplň cestu a heslá. Súbor je v `.gitignore`.

## Build AAB

```bash
./build-production.sh
```

Prvýkrát bez `key.properties` na macOS:

```bash
./build-production.sh --setup-signing
```

Ručne:

```bash
fvm flutter pub get
fvm flutter build appbundle --release --dart-define=APP_ENV=prod
```

Výstup: `build/app/outputs/bundle/release/app-release.aab`

Pred uploadom na Play musí existovať `key.properties` — inak je AAB podpísaný debug kľúčom (Play to nechce).

Overenie (voliteľné):

```bash
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab
```

## Verzie

V `pubspec.yaml`: `version: 1.0.0+1` — číslo za `+` je `versionCode` (každý upload musí byť vyšší).