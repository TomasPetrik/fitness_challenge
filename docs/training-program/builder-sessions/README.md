# Builder sessions

Perzistentné stavy adaptívnej tvorby plánu (engine A–H).

- **Schéma:** [`../builder-session.schema.json`](../builder-session.schema.json)
- **Pomenovanie súboru:** `YYYY-MM-DD-<krátky-slug>.json`
- **Git:** pred commitom odstráň citlivé zdravotné údaje alebo použij lokálny súbor mimo repa.

## Šablóna

```json
{
  "schema_version": 1,
  "created_at": "2026-12-15T12:00:00Z",
  "updated_at": "2026-12-15T12:00:00Z",
  "phase": "analysis",
  "original_request": "",
  "request_profile": {},
  "question_log": [],
  "facts": [],
  "readiness": [],
  "open_questions": [],
  "generated_artifacts": [],
  "training_modules": {},
  "calendar_draft": null,
  "content_changelog_refs": [],
  "adhoc_directives": []
}
```

Pri pokračovaní v novom chate agent načíta najnovší session súbor alebo vytvorí nový.