---
name: swarm-development
description: Use when executing an implementation plan of 4 or more tasks where at least two can run at the same time without touching the same files
---

# Swarm Development

Execute a plan with several implementer agents at once, each in its own git worktree, with the same per-task review and final review as `superpowers:subagent-driven-development` (SDD).

**Core principle:** Parallel implementers in isolated worktrees + a task review for every task + merges one at a time in plan order = SDD's quality bar at a fraction of the wall-clock time.

**Announce at start:** "I'm using the swarm-development skill: <mode>, <W> waves, up to <C> agents at once."

This skill builds on SDD and reuses its ledger, `implementer-prompt.md`, `task-reviewer-prompt.md`, `references/fix-loop.md` and `references/final-review.md`. Read SDD's SKILL.md first; this file only says what differs. Same rules apply: continuous execution, rulings not stalls, record everything in the ledger.

**Parallel implementers:** SDD says never to dispatch multiple implementation subagents in parallel. This skill overrides SDD's rule against parallel implementers, and only because each agent has its own worktree and branch, the wave has no file overlap, and merges are serialised.

## When to Use

Use it for a plan of at least 4 tasks where at least two can run side by side. Do not decide by eye. Run `bash scripts/swarm-waves PLAN_FILE` by its absolute path (it lives in this skill's `scripts/` folder), from the working tree you are executing in. Its first line decides:

- `mode: swarm` - continue here.
- `mode: sdd` - use superpowers:subagent-driven-development instead.

Tell your human partner the mode, wave count, agent cap and the cost note from [references/concurrency.md](references/concurrency.md) before dispatching. They may override: force SDD, or raise the cap (only they can go above 3, hard maximum 6).

Wave rules and output format: [references/waves.md](references/waves.md).

## Setup

1. Create the plan workspace and ledger exactly as SDD does: run `bash scripts/sdd-workspace PLAN_FILE` from `superpowers:subagent-driven-development` by its absolute path. The ledger's first line is `# SDD ledger — plan: <plan file path>`. Follow SDD's branch guard and pre-flight scan too.
2. Isolate the integration branch with `superpowers:using-git-worktrees` (or verify you are in one). This is the branch all task branches merge into.
3. Paste the `swarm-waves` output into the ledger as the wave table. It, not your reading of the plan, is authoritative.
4. Pick a PLAN_SLUG (the plan file's basename without extension). Each agent works in its own separate worktree, created by `bash scripts/swarm-worktree add PLAN_SLUG TASK_N BASE_REF` (run it by its absolute path); it prints the worktree path and links the main checkout's `node_modules` into it.
5. Each agent gets its own separate spec and plan, written before dispatch: [references/agent-briefs.md](references/agent-briefs.md). The agent never reads the master spec or plan.
6. Agents never install dependencies. Put the rule from [references/dependencies.md](references/dependencies.md) in every implementer brief.

## The Process

1. **Setup** as above. Record each wave's BASE (`git rev-parse HEAD` of the integration branch) in the ledger before creating that wave's worktrees.
2. **Waves.** Process the waves from `swarm-waves` in order. A wave is a set of tasks that are independent of each other and touch no common file.
3. **Run a wave.** For each task in the wave: create its worktree from the wave's BASE, write its agent spec and plan, dispatch the implementer in the background, using SDD's `implementer-prompt.md` with the worktree as its working directory and the two agent files as its only requirements. Never exceed the cap ([references/concurrency.md](references/concurrency.md)).
4. **Review each task as it finishes.** Do not wait for the whole wave. When an implementer reports DONE, generate the review package (SDD's `bash scripts/review-package`, by its absolute path, run in that task's worktree) and dispatch SDD's task reviewer. Run SDD's fix loop (`references/fix-loop.md`) for findings; the implementer works in its own worktree throughout. A task is passed only after review approves.
5. **Merge.** When every task in the wave has passed or been parked, merge the passed tasks one at a time, in plan order, into the integration branch. [references/merging.md](references/merging.md) covers conflicts: they go back to the task's implementer, never resolved by you.
6. **Next wave.** Remove the finished wave's worktrees with `bash scripts/swarm-worktree remove PLAN_SLUG TASK_N` (by its absolute path), record BASE as the merged HEAD, and start the next wave from step 3. Tasks whose dependencies failed are skipped and reported.
7. **Final review, then finish.** After the last wave, follow SDD's `references/final-review.md` against the integration branch, then use `superpowers:finishing-a-development-branch`. Remove any worktrees still present and the plan workspace when SDD says to.

## Failure Handling

| Situation | Response |
|---|---|
| An agent goes silent | At each bounded wait (see concurrency.md), list your child agents. If it is gone or idle with no report, first inspect its worktree and branch (`git log BASE..HEAD` for commits ahead of BASE, and `git status`). `remove` runs `git worktree remove --force` and deletes the branch, so never lose work: salvage it (commit it, or merge or cherry-pick what is usable) or record it in the ledger before removing. Then re-dispatch once: `swarm-worktree add` refuses an existing worktree, so `remove` it, then add again. A second silence parks the task. |
| Harness cannot run subagents concurrently | Stop swarming; fall back to superpowers:subagent-driven-development for the rest of the plan. Note it in the ledger. |
| Task parked or failed | Before its worktree is removed at wave end, inspect it the same way (commits ahead of BASE, `git status`) and record or salvage the work in the ledger. Skip every task that depends on it, directly or not; report them. Independent tasks continue. |
| Agent reports a missing package | Follow [references/dependencies.md](references/dependencies.md). Never let the agent install it. |
| Merge conflict | [references/merging.md](references/merging.md). |

## Red Flags

| Thought | Reality |
|---|---|
| "Two agents can share one checkout" | They will overwrite each other. One separate worktree per agent. |
| "This one is small, skip its review" | Every task gets the task review. Speed comes from parallelism, not skipped gates. |
| "I'll just resolve this merge conflict" | You never resolve it. Send it back to that task's implementer. |
| "I can see the waves from the plan" | Run `swarm-waves`. Hand-computed waves put two agents on one file. |
| "One more agent will be faster" | Cap is 3 unless the user raised it; 6 is the hard maximum. |
| "Let the agent point at the master plan" | It reads only its own spec.md and plan.md. |
| "Just run npm install in the worktree" | Agents never install. Report the missing package to the coordinator. |
| "Merge in whatever order they finish" | Plan order, one at a time. |

## Integration

- **superpowers:subagent-driven-development** - ledger, prompts, fix loop, final review; also the fallback.
- **superpowers:using-git-worktrees** - the integration worktree.
- **superpowers:finishing-a-development-branch** - after the final review.
