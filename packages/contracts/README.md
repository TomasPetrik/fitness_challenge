# Contracts

Shared data contracts between apps.

| Artifact | Purpose |
| --- | --- |
| `training-plan-view.schema.json` | JSON Schema for `catalog.PlanView` / `TrainingPlanDocument` (API, admin preview, mobile reader) |

Go source of truth for building the payload: `apps/backend/internal/catalog/planview.go`.  
Dart parser: `packages/flutter/fch_plan_reader/lib/src/training_plan.dart`.