# Swarm Agents Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add `superpowers:swarm-development`, a skill that runs an approved plan with several implementer agents at once, each in its own git worktree, with per-task review and ordered merges.

**Architecture:** Markdown skill plus references, reusing subagent-driven-development (SDD) prompts, ledger and final review. Two small bash helpers carry the deterministic parts: `swarm-waves` (group plan tasks into parallel-safe waves) and `swarm-worktree` (one worktree and branch per task). The coordinator is an LLM following the skill; it must not compute waves by hand.

**Tech Stack:** bash (and awk), git worktrees, Markdown. Tests are standalone bash scripts under `tests/swarm/`.

**Spec:** `docs/superpowers/specs/2026-12-25-swarm-agents-design.md`

## Global Constraints

- Skill-only approach: no runtime program, no `agents/` folder, no new dependencies.
- Default concurrency cap 3 agents; hard maximum 6; only the user raises it above 3.
- Swarm is chosen only for plans with at least 4 tasks and at least 2 parallel-safe tasks; otherwise SDD.
- Tasks lacking a `Files:` list or a `Depends on:` line run alone, one wave each, after all earlier tasks.
- Merges happen one at a time, in plan order; conflicts go back to that task's implementer, never auto-resolved.
- Every `SKILL.md` stays under 20000 bytes (`tests/skill-size`); no `test-*.md` or `CREATION-LOG.md` under `skills/`.
- Helper scripts are plain bash run as `bash <absolute path>`, like the SDD scripts. The spec mentions a Windows wrapper; SDD's scripts have none, so this plan follows SDD (author's ruling).
- Agents never install dependencies. Each worktree links the main checkout's `node_modules` (symlink on Linux/macOS, directory junction on Windows via `cmd //c mklink /J`); only `node_modules` by default, other directories only via `--link DIR`. Implementer briefs forbid `npm`/`pnpm`/`yarn`/`bun install` and adding packages; a missing package is reported to the coordinator, who installs it once in the main checkout.
- Each swarm agent has its own separate spec and plan: `.superpowers/swarm/<plan-slug>/agents/task-N/spec.md` (coordinator-written slice of the master spec: goal, binding exact values and constraints, interfaces shared with neighbouring tasks, out of scope) and `plan.md` (that task's text, produced with SDD's `task-brief`). Agents read only those two files, never the master spec or plan. They live outside the worktree and are never committed.
- Removing a worktree removes its links first (`rm` of the symlink, `cmd //c rmdir` of the junction) and only then the worktree, so the shared directory and its contents are never deleted.
- Any skill text that tells the agent to run a swarm helper by a `scripts/...` path must say "by its absolute path" within three lines.

## Review Focus

- Plan with a dependency cycle or a dependency on a task that does not exist: `swarm-waves` exits non-zero with a message naming the task, prints no waves.
- The same file written two ways (`./src/a.py`, `src/a.py:12-30`) counts as one file when checking overlap.
- `--cap 0` and `--cap 7` are rejected; the default is 3.
- Re-dispatching a crashed task: `swarm-worktree add` refuses an existing directory or branch without touching it; `remove` of something absent succeeds quietly.
- A plan saved with Windows (CRLF) line endings parses identically.
- An agent spec slice that omits a binding exact value from the master spec, or an agent that is pointed at the master plan instead of its own `plan.md`, defeats the separation: `agent-briefs.md` says to copy values verbatim and the implementer brief names only the two agent files.
- Removing a worktree whose `node_modules` is a link leaves the main checkout's `node_modules` and its files intact; a repo with no `node_modules` adds a worktree without error and without creating a dangling link.

---

## Task Dependency Summary

Tasks 1 and 2 are independent. Task 3 needs both. Task 4 needs Task 3.

### Task 1: Wave planner script

**Depends on:** none

**Files:**
- Create: `skills/swarm-development/scripts/swarm-waves`
- Test: `tests/swarm/test-swarm-waves.sh`

**Interfaces:**
- Produces: `bash swarm-waves PLAN_FILE [--cap N]`. Reads `### Task N:` blocks. In each block, `**Files:**` bullets of the form `- Create|Modify|Test: \`path\`` and one line `**Depends on:** none` or `**Depends on:** 1, 3`. Stdout, exactly:

  ```
  mode: swarm|sdd
  wave 1: 1 2
  wave 2: 3
  ```

  A task that ran alone because it lacks `Files:` or `Depends on:` is printed with a trailing `*` (`wave 2: 5*`), and a final line `* = missing Files or Depends on; ran alone` appears only if any exist. Exit 1 with a message on stderr for a cycle, an unknown dependency, an invalid cap, or an unreadable plan.

Wave rule: a task is eligible once all its dependencies sit in earlier waves (a task lacking fields depends on every earlier task). Scan unplaced tasks in plan order; add one to the current wave if it shares no normalized file with the wave, the wave has fewer than `cap` tasks, and neither it nor a wave member is a lacking-fields task. Normalize paths by stripping a leading `./` and a trailing `:N-M`. `mode` is `swarm` iff the plan has at least 4 tasks and some wave holds at least 2.

- [ ] **Step 1: Write the failing test.** `tests/swarm/test-swarm-waves.sh`, same shell style as `tests/claude-code/test-sdd-workspace.sh` (`pass`/`fail` helpers, temp dir, `FAILURES` count). A `make_plan` helper writes inline fixtures. Cases, each asserting the exact stdout:
  - `independent_then_chain`: T1 (`a.txt`) and T2 (`b.txt`) depend on none, T3 depends on `1, 2`, T4 depends on `3` → `mode: swarm`, `wave 1: 1 2`, `wave 2: 3`, `wave 3: 4`.
  - `shared_file_serializes`: four tasks all Modify `src/a.py`, none depend on anything → `mode: sdd`, four one-task waves.
  - `under_four_tasks_is_sdd`: three independent tasks → `mode: sdd`, `wave 1: 1 2 3`.
  - `missing_fields_run_alone`: T1 and T2 complete; T3 has no `Depends on:` line; T4 complete and `none` → T3 prints as `3*` alone and after 1 and 2; the footnote line is present.
  - `cap_limits_wave`: five independent tasks → default cap gives `wave 1: 1 2 3`, `wave 2: 4 5`; `--cap 2` gives `1 2`, `3 4`, `5`.
  - `path_normalization` (Review Focus): T1 `Modify: \`./src/a.py\``, T2 `Modify: \`src/a.py:12-30\`` → different waves.
  - `crlf_plan` (Review Focus): the `independent_then_chain` plan converted with `sed 's/$/\r/'` gives identical stdout.
  - `errors` (Review Focus): a cycle (1 depends on 2, 2 on 1), a dependency on task 9, `--cap 0`, `--cap 7`, and a missing file each exit 1, with stderr containing `cycle`, `unknown task 9`, `cap`, `cap`, `cannot read` respectively, and empty stdout.

- [ ] **Step 2: Run it to see it fail**

Run: `bash tests/swarm/test-swarm-waves.sh`
Expected: FAIL, script not found.

- [ ] **Step 3: Implement `swarm-waves`.** Start with `#!/usr/bin/env bash`, `set -euo pipefail`, and a header comment in the style of `sdd-workspace` (what it does, why it exists: the coordinator must not hand-compute waves). Strip `\r` on read. Parse with awk into one record per task, then place waves in bash or awk; keep the whole script readable in one file.

- [ ] **Step 4: Run the test, and the shell lint, to see them pass**

Run: `bash tests/swarm/test-swarm-waves.sh && bash tests/shell-lint/test-lint-shell.sh`
Expected: all cases `[PASS]`, exit 0.

- [ ] **Step 5: Commit**

```bash
git add skills/swarm-development/scripts/swarm-waves tests/swarm/test-swarm-waves.sh
git commit -m "feat: add swarm-waves planner script"
```

### Task 2: Worktree helper script

**Depends on:** none

**Files:**
- Create: `skills/swarm-development/scripts/swarm-worktree`
- Test: `tests/swarm/test-swarm-worktree.sh`

**Interfaces:**
- Produces:
  - `bash swarm-worktree add PLAN_SLUG TASK_N BASE_REF [--link DIR]...` creates the worktree `<repo-root>/.superpowers/swarm/<PLAN_SLUG>/task-<TASK_N>` on a new branch `swarm/<PLAN_SLUG>/task-<TASK_N>` cut from `BASE_REF`, links `<repo-root>/node_modules` (when it exists) and each `--link DIR` that exists into the worktree at the same relative path, adds each link name to the worktree's own exclude file (`git rev-parse --git-path info/exclude`) so `git status` stays clean, and prints the worktree's absolute path (same normalization as `sdd-workspace`, `cygpath -m` on Windows). A source that does not exist is skipped silently.
  - `bash swarm-worktree remove PLAN_SLUG TASK_N` removes the links first, then the worktree, then deletes its branch; exits 0 if any of them is already gone.
  - Both act on the git repository of the current directory (`git rev-parse --show-toplevel`), and create `.superpowers/swarm/.gitignore` containing `*` so nothing shows in `git status`.
  - `add` exits 1 with `already exists` on stderr when the directory or branch exists, touching neither.

- [ ] **Step 1: Write the failing test.** `tests/swarm/test-swarm-worktree.sh`, same helpers as Task 1's test. Fixture: a temp git repo with one commit on `main`, local identity set. Cases:
  - `add_creates_worktree_and_branch`: stdout path exists and is a directory; `git -C <path> branch --show-current` equals `swarm/p/task-1`; `git status --porcelain` in the main repo is empty.
  - `add_refuses_existing` (Review Focus): a second `add` for the same task exits 1, stderr contains `already exists`, and a file created inside the first worktree is still there.
  - `add_refuses_existing_branch`: delete only the directory with `git worktree remove`, keep the branch; `add` exits 1 with `already exists`.
  - `remove_cleans_up`: after `remove`, the directory is gone and `git branch --list 'swarm/p/task-1'` is empty.
  - `remove_absent_is_quiet` (Review Focus): `remove` on a task never added exits 0 with empty stderr.
  - `two_tasks_are_isolated`: `add` tasks 1 and 2; a commit in task 1's worktree does not appear in task 2's.
  - `outside_repo_fails`: run from a directory that is not a git repo → exit 1.
  - `links_shared_node_modules`: the fixture repo has `node_modules/pkg/index.js` (git-ignored, with sentinel text `shared`); after `add`, `<worktree>/node_modules/pkg/index.js` reads `shared`, a file written into the main `node_modules` shows up in the worktree, and `git status --porcelain` inside the worktree is empty. On Linux/macOS also assert `[ -L <worktree>/node_modules ]`.
  - `remove_keeps_shared_node_modules` (Review Focus): after `remove`, `node_modules/pkg/index.js` in the main repo still reads `shared`.
  - `no_node_modules_is_fine` (Review Focus): in a repo without `node_modules`, `add` exits 0 and `<worktree>/node_modules` does not exist.
  - `extra_link_dir`: `add ... --link vendor` with `vendor/x.txt` in the main repo makes `<worktree>/vendor/x.txt` readable.

- [ ] **Step 2: Run it to see it fail**

Run: `bash tests/swarm/test-swarm-worktree.sh`
Expected: FAIL, script not found.

- [ ] **Step 3: Implement `swarm-worktree`** with `add` and `remove` subcommands per the Interfaces. Header comment explains why worktrees live under the git-ignored `.superpowers/` directory (agents may write there, `.git/` is protected; see `sdd-workspace`) and why dependencies are linked, not installed (instant start, no duplicate disk use, one tree of packages for all agents). Use `git worktree add -b`, `git worktree remove --force`, `git branch -D`. Link with `ln -s` normally; when `cygpath` exists (Git Bash on Windows) use `cmd //c mklink /J "<win link>" "<win target>"`. In `remove`, unlink first with `rm` for a symlink and `cmd //c rmdir "<win link>"` for a junction; `git worktree remove --force` must never see a link to the shared directory.

- [ ] **Step 4: Run the test and shell lint**

Run: `bash tests/swarm/test-swarm-worktree.sh && bash tests/shell-lint/test-lint-shell.sh`
Expected: all `[PASS]`, exit 0.

- [ ] **Step 5: Commit**

```bash
git add skills/swarm-development/scripts/swarm-worktree tests/swarm/test-swarm-worktree.sh
git commit -m "feat: add swarm-worktree helper script"
```

### Task 3: Swarm skill and references

**Depends on:** 1, 2

**Files:**
- Create: `skills/swarm-development/SKILL.md`
- Create: `skills/swarm-development/references/waves.md`
- Create: `skills/swarm-development/references/merging.md`
- Create: `skills/swarm-development/references/concurrency.md`
- Create: `skills/swarm-development/references/dependencies.md`
- Create: `skills/swarm-development/references/agent-briefs.md`
- Test: `tests/swarm/test-swarm-skill.sh`

**Interfaces:**
- Consumes: `swarm-waves PLAN_FILE [--cap N]` and `swarm-worktree add|remove` from Tasks 1 and 2; SDD's `sdd-workspace`, `implementer-prompt.md`, `task-reviewer-prompt.md`, `references/fix-loop.md`, `references/final-review.md`.
- Produces: skill `superpowers:swarm-development` (referenced by Task 4).

- [ ] **Step 1: Write the failing test.** `tests/swarm/test-swarm-skill.sh` asserts:
  - `SKILL.md` frontmatter has `name: swarm-development` and a `description:` starting `Use when`.
  - `SKILL.md` is under 20000 bytes.
  - Every `references/*.md` file linked from `SKILL.md` exists, and the four files above all exist.
  - `dependencies.md` contains `Do not run`, `install`, `node_modules`, and `coordinator`; `SKILL.md` links it and contains `separate worktree`.
  - `agent-briefs.md` exists, contains `spec.md`, `plan.md`, `task-brief`, `never read the master`, `verbatim`, and `agents/task-`; `SKILL.md` links it and contains `separate spec and plan`.
  - `SKILL.md` contains: `4 tasks`, `swarm-waves`, `swarm-worktree`, `sdd-workspace`, `finishing-a-development-branch`, `fall back to superpowers:subagent-driven-development`, and the phrase `by its absolute path`.
  - `concurrency.md` contains `3` as the default, `6` as the maximum, and the words `cost`.
  - `merging.md` contains `plan order` and `never` next to `resolve`.
  - No file under `skills/swarm-development/` is named `test-*.md`.

- [ ] **Step 2: Run it to see it fail**

Run: `bash tests/swarm/test-swarm-skill.sh`
Expected: FAIL, `SKILL.md` missing.

- [ ] **Step 3: Write `SKILL.md`.** Frontmatter: `name: swarm-development`; `description: Use when executing an implementation plan of 4 or more tasks where at least two can run at the same time without touching the same files`. Sections, in order: Overview and core principle (parallel implementers in isolated worktrees, same review bar as SDD); When to Use (run `swarm-waves`; its `mode:` line decides; tell the user mode, wave count and agent count first; user may override); Setup (workspace and ledger via SDD's `sdd-workspace`, worktree isolation via `superpowers:using-git-worktrees`, record the wave table in the ledger; each agent gets its own separate worktree from `swarm-worktree add` and its own separate spec and plan per `references/agent-briefs.md`, and the dependencies rule from `references/dependencies.md` goes into every implementer brief); The Process (the seven spec steps: setup, waves, run a wave, review each task as it finishes, merge, next wave, final review then `superpowers:finishing-a-development-branch`, remove agent worktrees); Failure handling (silent agent: list children at each bounded wait, re-dispatch once, then park; harness cannot run subagents concurrently: fall back to superpowers:subagent-driven-development; failed task: dependents skipped and reported); Red Flags (two agents in one tree, skipping a task review to save time, resolving a merge conflict yourself, computing waves by hand, exceeding the cap). Each script mention says "run it by its absolute path". Link the three references at the step that needs each.

- [ ] **Step 4: Write the five references.**
  - `agent-briefs.md`: before dispatching each agent the coordinator writes that agent's separate spec and plan under `.superpowers/swarm/<plan-slug>/agents/task-N/`. `plan.md` is the task's text from the master plan, produced by running SDD's `task-brief` by its absolute path. `spec.md` is the coordinator's slice of the master spec: the task's goal, the exact values and constraints that bind it copied verbatim, the interfaces it shares with neighbouring tasks, and what is out of scope. Slices copy, never reinterpret; where the spec is silent the slice says so rather than inventing. The implementer's brief points at those two files only, and the agent never reads the master spec or master plan. Files are outside the worktree, never committed, and deleted with the worktree at cleanup. A task whose reviewer needs the same two files gets the same paths.
  - `dependencies.md`: every agent works in its own separate worktree and the worktree's `node_modules` is a link to the main checkout's; the line that goes in every implementer brief ("Do not run npm, pnpm, yarn or bun install, and do not add packages; `node_modules` here is shared. If the task needs a package that is not installed, stop and report which one."); the coordinator's response to such a report (install once in the main checkout, between agents or in a first wave, then tell the agent to retry); `--link DIR` for other directories such as `.venv`; never delete a linked directory by hand.
  - `waves.md`: the plan fields `swarm-waves` reads, its output format, how to put the wave table in the ledger, and that its output, not your own reading of the plan, is authoritative.
  - `merging.md`: merge one passed task at a time in plan order into the integration branch; on conflict, send the conflict and the integration branch back to that task's implementer, then re-review; a task still failing after SDD's fix-loop cap is parked and its dependents skipped and reported.
  - `concurrency.md`: default cap 3, hard maximum 6, only the user raises it above 3; dispatch implementers in the background; bounded waits as in SDD's "Waiting on dispatched subagents"; the cost note shown to the user before starting (agents × reviews, in plain words).

- [ ] **Step 5: Run the tests**

Run: `bash tests/swarm/test-swarm-skill.sh && bash tests/skill-size/test-skill-size.sh && bash tests/skill-layout/test-no-dev-files-in-skills.sh && bash tests/sdd-helper-paths/test-sdd-helper-paths.sh`
Expected: all PASS.

- [ ] **Step 6: Commit**

```bash
git add skills/swarm-development tests/swarm/test-swarm-skill.sh
git commit -m "feat: add swarm-development skill"
```

### Task 4: Plan format, routing and harness mapping

**Depends on:** 3

**Files:**
- Modify: `skills/writing-plans/SKILL.md` (Task Structure block near line 97, Execution Handoff near lines 188-204)
- Modify: `skills/subagent-driven-development/SKILL.md` (the "When to Use" section)
- Modify: `skills/using-superpowers/references/claude-code-tools.md`
- Modify: `skills/using-superpowers/references/antigravity-tools.md`
- Test: `tests/swarm/test-swarm-integration-points.sh`

**Interfaces:**
- Consumes: skill name `superpowers:swarm-development` and the `**Depends on:**` line format from Task 1.

- [ ] **Step 1: Write the failing test.** `tests/swarm/test-swarm-integration-points.sh` asserts with `grep -q`:
  - `writing-plans/SKILL.md` contains `**Depends on:**` inside the Task Structure example and the string `superpowers:swarm-development` in the handoff.
  - `subagent-driven-development/SKILL.md` contains `superpowers:swarm-development`.
  - `claude-code-tools.md` and `antigravity-tools.md` each contain `background` and `swarm`.

- [ ] **Step 2: Run it to see it fail**

Run: `bash tests/swarm/test-swarm-integration-points.sh`
Expected: FAIL on the first assertion.

- [ ] **Step 3: Edit `writing-plans`.** In the Task Structure example add a `**Depends on:** [task numbers, or none]` line directly above `**Files:**`, with one sentence under it: swarm uses it with Files to build waves. In Execution Handoff add a third option, **Swarm** (several agents at once in separate worktrees, per-task review; best when the plan has 4+ tasks and several independent ones), and a matching "If Swarm chosen" line: `REQUIRED SUB-SKILL: Use superpowers:swarm-development`.

- [ ] **Step 4: Edit SDD.** One line in "When to Use": when the plan has 4 or more tasks and two or more can run together, prefer superpowers:swarm-development (run its `swarm-waves` to check).

- [ ] **Step 5: Edit the two harness files.** Claude Code: a section "Background subagents for swarm-development" saying dispatch each implementer with the `Agent` tool in the background, keep working while they run, and wait in bounded stretches per SDD. Antigravity: add table rows for "dispatch a background subagent" and "wait for subagents" using `invoke_subagent`. If `agy` is installed (`agy --help`), confirm the call shape against it; if it is not installed, write in the row that background dispatch is unverified and swarm-development falls back to SDD on Antigravity until confirmed.

- [ ] **Step 6: Run all checks**

Run: `for t in tests/swarm/test-*.sh tests/skill-size/test-skill-size.sh tests/skill-layout/test-no-dev-files-in-skills.sh tests/sdd-helper-paths/test-sdd-helper-paths.sh tests/antigravity/test-antigravity-tools.sh; do bash "$t" || echo "FAILED: $t"; done`
Expected: no `FAILED:` lines.

- [ ] **Step 7: Commit**

```bash
git add skills/writing-plans/SKILL.md skills/subagent-driven-development/SKILL.md skills/using-superpowers/references tests/swarm/test-swarm-integration-points.sh
git commit -m "feat: wire swarm-development into plans, SDD and harness notes"
```

## Self-Review

- **Spec coverage:** swarm skill, waves/merging/concurrency references (Task 3); worktree script (Task 2); wave scheduling and the swarm-or-SDD rule (Task 1, used by Task 3); plan format, SDD routing, harness mapping (Task 4); failure handling, fallback to SDD and the cost note (Task 3). Spec's final review, ledger and Windows support are covered by reuse of SDD and the Global Constraints ruling.
- **Types:** the `swarm-waves` output format and `swarm-worktree` argument order are defined once in Tasks 1 and 2 and only consumed afterwards.
- **Open items for the builder:** the Antigravity background-dispatch call shape is verified in Task 4 or marked unverified.
- **Not done here:** AGENTS.md says skill changes need an evaluation run on the eval harness; that is out of scope for this plan and worth doing before merging.
