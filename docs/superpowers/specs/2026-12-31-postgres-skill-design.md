# Postgres database skill

**Why:** the fork has NestJS, Express and React guides but none for database work.

**Goal:** agents load Postgres guidance before database work, and only then.

**Non-goals:** other databases, changes to other skills' behavior, a PR upstream.

## Approaches

1. Vendor Supabase's `supabase-postgres-best-practices` (MIT). Maintained and detailed; not our wording. **Picked.**
2. Write our own. Fits the house style; needs much more testing and upkeep.
3. Document an external install only. No files to keep; not available by default.

## Design

Vendor the skill unchanged into `skills/` and `.agents/skills/` with its license,
record it in `skills-lock.json`, and list it in the README. Its own description
limits it to Postgres work. Done when "add an orders table" loads it.
