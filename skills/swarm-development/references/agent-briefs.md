# Agent Briefs: a separate spec and plan per agent

Part of superpowers:swarm-development. Do this for each task before dispatching its implementer.

Each agent gets its own two files under the plan workspace, outside the worktree:

`.superpowers/swarm/<plan-slug>/agents/task-N/spec.md`
`.superpowers/swarm/<plan-slug>/agents/task-N/plan.md`

They are never committed and are deleted with the worktree at cleanup. Create the directory first (`mkdir -p`).

## plan.md

The task's text from the master plan, produced by SDD's `task-brief`. Run
`bash scripts/task-brief PLAN_FILE N .superpowers/swarm/<plan-slug>/agents/task-N/plan.md`
by its absolute path (the third argument is the output file; run it from the integration worktree). Do not edit it by hand.

## spec.md

Your slice of the master spec, written by you, containing:

1. **Goal:** what this task delivers, in a few lines.
2. **Binding exact values and constraints:** every name, number, string, path, format and rule from the spec that this task must honor, copied verbatim. Copy, never paraphrase or reinterpret. Where the spec is silent on something the task needs, write "the spec is silent on this" rather than inventing an answer.
3. **Shared interfaces:** what neighbouring tasks produce or consume that this task touches (function signatures, file formats, branch or wave position).
4. **Out of scope:** what this task must not do, especially files that belong to other tasks.

An agent spec slice that omits a binding exact value defeats the separation. Re-read the master spec for the task's keywords before dispatching.

## The implementer's brief

Point the implementer at those two files only, and say: "Read spec.md, then plan.md. They are your whole requirements; use their values verbatim. You never read the master spec or master plan; if something seems missing, ask." Replace SDD's `[BRIEF_FILE]` line with this. Add the dependency rule from [dependencies.md](dependencies.md). The agent works in its own worktree path from `swarm-worktree add`.

## Reviewers and fixes

The task reviewer gets the same two files as its requirements, plus the review package. A fix round reuses the same paths. Agents never read the master spec or plan, and neither does the reviewer, for that task.
