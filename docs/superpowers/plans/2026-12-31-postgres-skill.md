# Postgres Skill Implementation Plan

**Goal:** add `supabase-postgres-best-practices`.
**Spec:** ../specs/2026-12-31-postgres-skill-design.md
**Constraints:** upstream content unchanged; MIT notice kept; no new dependencies.

### Task 1: Vendor and verify
- [x] Baseline: run "add an orders table" without the skill; it is not loaded
- [x] Install with `npx skills add supabase/agent-skills` and copy to `skills/`
- [x] Add the license file and the README row
- [x] Run skill-layout and skill-size tests
- [ ] Re-run the prompt; the skill loads. A non-database prompt does not load it
- [ ] Commit and push
