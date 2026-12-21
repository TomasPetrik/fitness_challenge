# PETRIK FITNESS CHALLENGE (monorepo)

Polyglot monorepo for the mobile app, marketing site, API, admin console, and shared packages.

## Layout

```text
apps/
  marketing/          Static HTML + Tailwind (fitness.petrixon.com)
  backend/            Go REST API + HTML admin (/api/, /admin/)
  mobile/             Flutter iOS/Android app (feature-first lib/features/)
  training_preview/   Flutter Web embed for admin plan preview
packages/
  flutter/            fch_design, fch_plan_reader
  contracts/          JSON Schema (training plan view)
infrastructure/       Apache snippets, VPS deploy scripts
tooling/              Mobile release build, training preview build, ARB tooling
docs/                 Product and operations documentation
```

Live site: [https://fitness.petrixon.com](https://fitness.petrixon.com)

## Flutter / Dart (FVM + Melos)

Flutter is pinned with FVM. From the repository root:

```bash
fvm use 3.44.6 --force
make bootstrap      # or: fvm dart pub get && fvm dart run melos bootstrap
make analyze
make test
make training-preview   # embed web build into apps/backend/.../plan_preview
```

Cursor reads the same SDK from `.vscode/settings.json` (`dart.flutterSdkPath`).

Open `apps/mobile` in the IDE or use `.vscode/launch.json` (cwd `apps/mobile`).

## Go API

```bash
make go-test
make deploy-backend          # dev VPS
make deploy-backend-promote # promote dev binary to prod
```

Env templates: `infrastructure/deploy/backend/env.*.example`

## Marketing

```bash
make deploy-marketing
```

## Contracts

Training program JSON exchanged by the API and Flutter readers: `packages/contracts/training-plan-view.schema.json`.

See also [docs/melos-workspace.md](docs/melos-workspace.md).