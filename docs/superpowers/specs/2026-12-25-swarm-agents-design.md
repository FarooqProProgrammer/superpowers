# Swarm Agents — Design

Status: awaiting approval. Written without a question round because the user
said "just skip the questions and go"; every call below is the author's, not
something the user agreed to.

## Intent

Add a swarm mode to this fork of superpowers, in the spirit of Antigravity's
multi-agent runs: one coordinator takes an approved plan, splits it into
pieces that can run at the same time, runs several implementer agents in
parallel, and merges their work into one branch.

Why: `subagent-driven-development` (SDD) runs plan tasks strictly one after
another. For a plan with many independent tasks, that wastes wall-clock time.
`dispatching-parallel-agents` runs agents in parallel, but only for
investigating unrelated problems; it has no isolation of edits, no merge, and
no review loop.

## Goals

- A new skill, `superpowers:swarm-development`, that executes a plan with
  multiple implementer agents running concurrently.
- Same quality bar as SDD: every task gets its own spec-compliance and quality
  review, and the whole branch gets a final review.
- Safe concurrency: no two live agents ever edit the same working tree.
- Every swarm agent gets its own separate spec and its own separate plan.
  Before dispatch the coordinator writes, per task, an agent spec (the slice
  of the approved spec that task needs: its goal, the exact values and
  constraints that bind it, the interfaces it shares with neighbouring tasks,
  and what is out of scope) and an agent plan (that task's full text from the
  master plan). The agent reads only those two files, never the master spec
  or master plan, and works from them alone. The master spec and plan stay
  the authority; the slices copy from them, never reinterpret them.
- Every agent works in its own separate worktree and never installs
  dependencies (no `npm install` per worktree): each worktree gets a link to
  the main checkout's `node_modules`, so a swarm starts instantly and uses no
  extra disk.
- Works on Claude Code and Antigravity (`agy`) through the existing
  tool-mapping reference files; degrades to SDD where a harness cannot run
  subagents concurrently.
- Fits the "always spec, then plan" rule: swarm starts only from an approved
  spec and a written plan.

## Non-goals

- No new runtime, daemon, or long-running orchestrator program. This is
  markdown skills, prompt templates and small shell scripts, like the rest of
  the repo.
- No agent-to-agent chat. Agents talk only to the coordinator, through files.
- No cross-machine or cloud swarm.
- No change to how SDD or `executing-plans` behave.

## Anti-goals (a failure even if it technically works)

- Two agents silently overwriting each other's work.
- A swarm that is faster but skips the per-task reviews.
- The coordinator's context filling up with agent output (hand artifacts over
  as files, as SDD already requires).
- Spawning so many agents that the user's rate limits or cost surprise them.
- Cleaning up a worktree and deleting the shared `node_modules` along with it.
- An agent installing packages into the shared `node_modules` while other
  agents are running their tests against it.

## Constraints

- The plan is the unit of work. Swarm reads the plan produced by
  `superpowers:writing-plans`; it never runs without one.
- Each plan task already lists its **Files**. Swarm uses those lists, plus an
  explicit `Depends on:` line per task, to decide what can run together.
  Tasks that lack either are treated as sequential. (writing-plans must be
  extended to emit `Depends on:`; see Parts.)
- Isolation uses `superpowers:using-git-worktrees`: one worktree and one branch
  per running agent, never the coordinator's tree.
- Dependencies are shared, not reinstalled: the worktree script links the main
  checkout's `node_modules` into each worktree (a symlink on Linux/macOS, a
  directory junction on Windows, which needs no admin rights). Agents are told
  never to run `npm`/`pnpm`/`yarn`/`bun install` or add packages. A task that
  needs a package that is not installed stops and reports it; the coordinator
  installs it once, in the main checkout, between agents or in a first wave,
  then the agent retries. Removing a worktree removes the link first so the
  shared directory is never deleted.
- Concurrency cap: default 3 agents at once, hard maximum 6, settable by the
  user. Only the user can raise it above the default.
- Windows is a supported platform; scripts follow the repo's existing
  `bash`-plus-`.cmd` convention.

## Approaches considered

**A. Skill-only swarm that extends SDD (chosen).** A new skill plus prompt
templates and scripts that reuse SDD's ledger, implementer and reviewer
prompts, and final review. Waves of parallel agents, each in its own worktree.
- Trade-offs: portable across every harness the repo supports; small; reuses
  tested machinery. Parallelism depends on the harness's subagent tool, and
  the coordinator is an LLM following instructions, not a scheduler program.

**B. Real `agents/*.md` definitions plus hooks.** Ship named agent files
(coordinator, implementer, reviewer) and hooks that enforce the rules
(for example block edits outside an agent's worktree).
- Trade-offs: stronger enforcement, but Claude Code only, and the repo
  deliberately has no `agents/` folder. Worth revisiting later as an add-on.

**C. External orchestrator program.** A Node or Python script that launches
headless CLI agents, tracks them and merges.
- Trade-offs: true swarm control and retries, but a new runtime, a large
  surface for bugs, harness-specific, and against the repo's "no new
  dependencies" stance.

Chosen: A. It delivers the swarm behavior without a runtime, and B can be
layered on later.

## Design

### Flow

1. **Setup.** Same as SDD: verify the isolated workspace, create or resume the
   ledger (`<workspace>/progress.md`), read the plan and spec, run the
   pre-flight conflict scan.
2. **Build waves.** Read each task's `Files:` and `Depends on:`. A task is
   ready when all its dependencies are merged. Group ready tasks into a wave
   if no two share a file. Tasks that share a file or lack the fields go in
   later waves, or run alone. The wave table goes in the ledger.
3. **Run a wave.** For each task in the wave, up to the cap: write that
   agent's separate spec and plan, create a worktree and branch off the
   current integration branch, then dispatch an
   implementer (SDD's `implementer-prompt.md`) in that worktree, in the
   background. Wait in bounded stretches, as SDD already specifies.
4. **Review each task as it finishes.** Dispatch SDD's task reviewer on that
   agent's branch. Run the SDD fix loop on failures. Reviews can overlap with
   other agents still working.
5. **Merge.** When a task passes review, merge its branch into the
   integration branch, one at a time, in plan order. A merge conflict is not
   resolved by guessing: send it back to that task's implementer with the
   conflict and the integration branch, then re-review. A task that still
   fails after the SDD fix-loop cap is parked in the ledger and its dependents
   are skipped and reported.
6. **Next wave** until no tasks remain.
7. **Final review and finish.** Run the whole-integration-branch review from
   SDD's `references/final-review.md`, then
   `superpowers:finishing-a-development-branch`. Remove agent worktrees.

### Parts to build

| Part | Path | What it is |
|------|------|-----------|
| Swarm skill | `skills/swarm-development/SKILL.md` | The flow above, red flags, when to use swarm vs SDD |
| Wave planning reference | `skills/swarm-development/references/waves.md` | How to read `Files:`/`Depends on:` and build waves; the ledger table format |
| Merge reference | `skills/swarm-development/references/merging.md` | Merge order, conflict handling, parking failed tasks |
| Concurrency reference | `skills/swarm-development/references/concurrency.md` | Cap, background dispatch, bounded waiting, cost note shown to the user before starting |
| Worktree script | `skills/swarm-development/scripts/swarm-worktree` | Create and remove one worktree and branch per task, linking the shared `node_modules` (and any `--link DIR` the caller names) into it (bash) |
| Agent briefs reference | `skills/swarm-development/references/agent-briefs.md` | How the coordinator writes each agent's separate spec and plan: where they live (`.superpowers/swarm/<plan-slug>/agents/task-N/spec.md` and `plan.md`, outside the worktree and git-ignored), what the spec slice must contain, how the plan slice is produced (SDD's `task-brief` script), the rule that agents read nothing else, and how the files are cleaned up |
| Dependencies reference | `skills/swarm-development/references/dependencies.md` | The no-install rule, the line every implementer brief carries, and what the coordinator does when a task needs a new package |
| Harness mapping | `skills/using-superpowers/references/claude-code-tools.md`, `antigravity-tools.md` | Add "dispatch a background subagent" and "wait for subagents" rows |
| Plan format | `skills/writing-plans/SKILL.md` | Each task also states `Depends on:` (task numbers or "none"); plan handoff offers swarm as a third execution choice |
| Routing | `skills/subagent-driven-development/SKILL.md` | One line in "When to Use" pointing to swarm when many tasks are independent |

### Decision rule: swarm or SDD

Use swarm when the plan has at least 4 tasks and at least 2 can run together
by the wave rule. Otherwise use SDD. The coordinator states the choice and the
estimated number of agents and waves to the user before starting, and the user
can override it.

### Failure handling

- Agent crashes or goes silent: coordinator lists its children at each
  bounded wait, re-dispatches once, then parks the task.
- Harness cannot run subagents concurrently: say so and fall back to SDD.
- Ledger is the recovery map after compaction, as in SDD; the wave table and
  each agent's worktree path and branch are recorded in it.

## Left to the builder

- Exact wording of the skill, references and prompt additions.
- Script details and the Windows wrapper.
- Whether swarm needs its own implementer prompt, or SDD's is reused as is
  (author's lean: reuse, with one added paragraph about the worktree).
- Tests: a scripted scenario that checks wave grouping and worktree script
  behavior, following the repo's existing test style in `tests/`.

## Calls the author made (check these)

1. Skill-only approach (A), no runtime and no `agents/` folder.
2. Default concurrency cap of 3, hard maximum 6.
3. Swarm only for plans with 4+ tasks and 2+ parallel-safe tasks.
4. Tasks without `Files:` or `Depends on:` run sequentially.
5. Merges happen one at a time in plan order; conflicts go back to the
   implementer, never auto-resolved by the coordinator.
6. Antigravity gets background dispatch through `invoke_subagent`; the exact
   call shape is for the builder to verify against `agy`.
7. Only `node_modules` is linked by default; other directories (such as
   `.venv`) are linked only when the coordinator passes `--link`.
8. A missing package is installed by the coordinator in the main checkout,
   never by an agent in its worktree.
9. "Separate spec and plan per agent" means the coordinator writes them as
   slices of the approved master spec and plan; agents do not run their own
   brainstorming or planning, which would drift from the approved design.
10. Per-agent specs and plans live outside the worktree (git-ignored) so they
    are never committed or merged into the integration branch.
