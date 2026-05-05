---
name: db-migrations
description: Use when creating, reviewing, or editing database migrations, Liquibase changes, SQL seed data, migration metadata, or audit fields that need epoch timestamps or author usernames.
---

# DB Migrations

Use this before writing or reviewing DB migration SQL, Liquibase changesets, seed data, or audit rows.

## Migration Metadata

When a migration needs current epoch time or a username, fetch both from the local environment instead of guessing:

```bash
"${CODEX_HOME:-$HOME/.codex}/skills/db-migrations/scripts/migration_metadata.sh"
```

Output:

```text
epoch=...
username=...
```

The helper gets `epoch` from `date +%s`. It gets `username` from `git config user.email` when available, taking the email local part and removing a trailing `+gh`; if email is unavailable, it normalizes `git config user.name`.

## Gotchas

- Never insert into `organization` for org `0`, directly or indirectly.
- Before adding any org `0` seed or fixture data, check triggers and cascading inserts so it cannot create a matching `organization` row for org `0`.
