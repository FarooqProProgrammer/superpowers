# Spec Gate Hook Implementation Plan

**Goal:** block code edits until a current spec and a plan with open tasks exist.
**Spec:** docs/superpowers/specs/2026-12-26-spec-gate-hook-design.md
**Constraints:** bash and git only; exit 2 with a reason to block; reuse `hooks/guard-lib`.

- [x] Write `tests/hooks/test-spec-gate.sh` and watch it fail
- [x] Write `hooks/guard-spec`, register it in `hooks/hooks.json`, tests pass, lint clean
- [x] Update README, commit, push
