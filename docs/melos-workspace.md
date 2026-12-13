# Melos workspace

Dart **pub workspace** + [Melos](https://melos.invertase.dev/) manages this monorepo.

## Packages

| Package | Path | Role |
| --- | --- | --- |
| `fitness_challenge` | `.` | Main iOS/Android app |
| `fch_design` | `packages/fch_design` | Theme tokens, fonts, `AppTheme` |
| `fch_plan_reader` | `packages/fch_plan_reader` | Training plan JSON model + reader UI |
| `admin_plan_preview` | `apps/admin_plan_preview` | Flutter web shell for admin plan preview |

The app imports `fch_plan_reader` and `fch_design`. Legacy paths under `lib/app/theme/` and `lib/features/account/.../training_plan*.dart` re-export the packages so older imports keep working.

## Commands

From the repo root after `dart pub get`:

```bash
dart run melos bootstrap    # flutter pub get in all workspace packages
dart run melos run analyze
dart run melos run test
dart run melos run admin_preview:build   # → backend/internal/admin/static/plan_preview
```

## After changing the reader

1. Edit code in `packages/fch_plan_reader` or `packages/fch_design`.
2. Run app tests / `melos run analyze`.
3. For admin console: `melos run admin_preview:build` and deploy the backend (embed includes the web build).