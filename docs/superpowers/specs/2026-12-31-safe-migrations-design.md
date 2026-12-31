# postgres-safe-migrations skill

**Why:** the vendored Supabase skill barely covers changing a table that already holds data under live traffic.

**Goal:** agents write migrations that do not block traffic or break the running version of the app.

**Non-goals:** schema design (covered by the vendored skill), a particular migration tool, a PR upstream.

## Approaches

1. A separate custom skill. Vendored files stay unchanged and updatable. **Picked.**
2. Edit the vendored skill. One skill, but updates would overwrite our text.
3. A rule in `using-superpowers`. Loads in every session, database or not.

## Design

`skills/postgres-safe-migrations/SKILL.md`, a short reference. Its content answers
failures seen in baseline runs without it, not a list written from memory.
