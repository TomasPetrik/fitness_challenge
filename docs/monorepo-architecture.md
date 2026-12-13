# Monorepo architecture

Polyglot layout for PETRIK FITNESS CHALLENGE. Organizational change only: feature-first structure under `apps/mobile/lib/features/` is unchanged.

## Apps

| Directory | Stack | Notes |
| --- | --- | --- |
| `apps/mobile` | Flutter | iOS/Android; `lib/features/*` preserved |
| `apps/training_preview` | Flutter Web | iframe embed; uses `fch_plan_reader` |
| `apps/backend` | Go + HTML templates | Module `fitness_challenge/backend` |
| `apps/marketing` | HTML + Tailwind | Static deploy to Apache docroot |

## Shared contracts

`packages/contracts/training-plan-view.schema.json` describes the JSON from `catalog.BuildPlanView` (Go) and `TrainingPlanDocument.fromJson` (Dart).

## Tooling

| Entry | Role |
| --- | --- |
| `Makefile` | bootstrap, test, deploy shortcuts |
| `melos.yaml` + root `pubspec.yaml` | Dart workspace |
| `tooling/build-production.sh` | Mobile release builds |
| `tooling/build_training_preview.sh` | Admin embed web build |
| `infrastructure/deploy/*` | VPS deploy scripts |

## Migration notes (paths)

| Before | After |
| --- | --- |
| `lib/`, `android/`, `ios/` | `apps/mobile/` |
| `web/` | `apps/marketing/` |
| `backend/` | `apps/backend/` |
| `packages/fch_*` | `packages/flutter/fch_*` |
| `apps/admin_plan_preview` | `apps/training_preview` |
| `./web/deploy.sh` | `./infrastructure/deploy/marketing.sh` |
| `./backend/deploy/deploy.sh` | `./infrastructure/deploy/backend/deploy.sh` |

Historical docs may still mention old paths; prefer this file and the root `README.md`.