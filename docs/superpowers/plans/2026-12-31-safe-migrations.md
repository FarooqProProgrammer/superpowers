# Safe Migrations Skill Implementation Plan

**Goal:** add `postgres-safe-migrations`.
**Spec:** ../specs/2026-12-31-safe-migrations-design.md
**Constraints:** under 20000 bytes; description starts "Use when"; no new dependencies.

### Task 1: Baseline, write, verify
- [ ] Run three live-table scenarios, 5 reps each, without the skill; read every answer
- [ ] Write the skill against the failures seen
- [ ] Verify each SQL pattern on a real Postgres
- [ ] Re-run the scenarios with the skill
- [ ] README row, layout and size tests, commit, push
