---
name: task-breakdown
description: Use when splitting a feature or plan into tasks for several agents or people, deciding what can run in parallel, or ordering work by dependencies.
---

# Task Breakdown

Split by **file ownership**. Two tasks can run in parallel only if they write no file in common and neither needs the other's output.

This adds dependencies and owners to superpowers:writing-plans. It does not replace the spec or plan.

## Steps

1. Freeze shared contracts first (API shapes, function signatures, table columns). One agent, done before the rest.
2. Give each task an owner, the files it writes, what it needs, and how it is proven done.
3. Give shared files (route registration, package manifest, lockfile) to one integration task.
4. Group tasks into waves. Each wave starts when the one before is merged and tests pass.
5. Save the result in the plan file, not only in chat.

| Task | Agent | Writes | Needs | Done when |
|---|---|---|---|---|
| 0 Contract | api-architect | spec | - | builders can start without questions |
| 1 Table | developer | `migrations/` | 0 | migration test passes |
| 2 Screen | frontend-developer | `ui/` | 0 | component tests pass |
| 3 Wire up | developer | `routes`, manifest | 1, 2 | end-to-end test passes |

If most tasks touch the same files, do not parallelize. Run them in order.
