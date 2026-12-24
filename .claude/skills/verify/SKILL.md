---
name: verify
description: Run earth-monitor with a real local database, then use the API and the map. Use after any change to the API, ingestion, database or web client, and before opening a PR.
---

# Verify earth-monitor

1. Start the database: `docker compose up -d db`. Without Docker, install `postgresql-16-postgis-3`, start PostgreSQL and set the `postgres` user's password to `postgres`.
2. `cd backend && uv run pytest -q`. Without the database more than half of the tests skip and the run still passes, so read the skipped count. With it, only a few skip.
3. `cd backend && uv run python -m app.db.migrate && uv run uvicorn app.main:app`, then `npm run dev` from the repo root, and use the map at http://localhost:5173.

Never run the `ingest` or `backfill` workflows to test a change. They write to the production database.
