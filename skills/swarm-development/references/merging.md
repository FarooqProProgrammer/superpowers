# Merging

Part of superpowers:swarm-development. Each task works on branch `swarm/<plan-slug>/task-N`.

## Order

When every task in a wave has passed review or been parked, merge the passed ones into the integration branch one at a time, in plan order, never in finish order. Run the plan's tests on the integration branch after each merge when they are cheap.

## Conflicts

You never resolve a conflict yourself, and never auto-resolve (no `-X ours/theirs`). Abort the merge, then send the conflicting task's implementer: the conflict output, the integration branch name and HEAD, and the instruction to merge or rebase the integration branch into its task branch in its own worktree, fix the conflict, rerun its tests, and report. Then re-review the result (a scoped re-review, per SDD's fix loop) and retry the merge. If another task's merge landed first, that is normal: the later task rebases.

## Parked tasks

A task that still fails after SDD's fix-loop cap is parked with a ledger ruling (`references/fix-loop.md`). Do not merge it. Every task that depends on it is skipped and reported at the end; independent tasks continue.

## After the merge

Record the merged HEAD in the ledger as the next wave's BASE, then remove the wave's worktrees with `swarm-worktree remove` (by its absolute path).
