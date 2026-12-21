# Monorepo (Melos + tooling)

Dart **pub workspace** at the repo root plus [Melos](https://melos.invertase.dev/) for scripts across Flutter packages.

## Packages

| Package | Path | Role |
| --- | --- | --- |
| `fitness_challenge` | `apps/mobile` | Main iOS/Android app |
| `fch_design` | `packages/flutter/fch_design` | Theme tokens, fonts, `AppTheme` |
| `fch_plan_reader` | `packages/flutter/fch_plan_reader` | Training plan JSON model + reader UI |
| `training_preview` | `apps/training_preview` | Flutter web shell for admin embed |

The mobile app imports `fch_plan_reader` and `fch_design`. Legacy paths under `apps/mobile/lib/app/theme/` and plan re-exports keep older imports working.

## Commands

From the repo root after `fvm use 3.44.6 --force` and `make bootstrap`:

```bash
fvm dart run melos bootstrap
fvm dart run melos run analyze
fvm dart run melos run test
fvm dart run melos run training_preview:build
```

Or use the root `Makefile` (`make analyze`, `make test`, `make training-preview`).

## After changing the plan reader

1. Edit code in `packages/flutter/fch_plan_reader` or `packages/flutter/fch_design`.
2. Run `make test` / `make analyze`.
3. For admin console: `make training-preview` and deploy the backend (embed includes the web build).

## Non-Dart apps

| App | Location | Deploy |
| --- | --- | --- |
| Go API + admin | `apps/backend` | `make deploy-backend` |
| Marketing | `apps/marketing` | `make deploy-marketing` |

Go module path remains `fitness_challenge/backend` (imports unchanged).