# Waves

Part of superpowers:swarm-development. Run `bash scripts/swarm-waves PLAN_FILE [--cap N]` by its absolute path from the working tree you are executing in. Do not compute waves yourself.

## What it reads

For each `### Task N:` block: the `**Files:**` bullets (`- Create|Modify|Test: path`) and the `**Depends on:**` line (`none` or `1, 3`). A task missing either runs alone in its own wave, after all earlier tasks, and is marked `*`. Paths are compared after stripping a leading `./` and a trailing `:N-M`, so `./src/a.py` and `src/a.py:12-30` are the same file. CRLF plans parse identically.

## Output

```
mode: swarm
wave 1: 1 2
wave 2: 3
wave 3: 4
* = missing Files or Depends on; ran alone     (only when a task is starred)
```

`mode: swarm` means at least 4 tasks and some wave holds at least 2; otherwise `mode: sdd`. `--cap N` (1 to 6, default 3) bounds tasks per wave; see [concurrency.md](concurrency.md).

## Errors

A dependency cycle, or a dependency on a task that does not exist, makes it exit non-zero with a message naming the task and print no waves. Fix the plan (or ask for it to be fixed) and rerun; if you cannot, fall back to superpowers:subagent-driven-development.

## In the ledger

Copy the output verbatim under a `## Waves` heading, then track each task's state beside it, for example `wave 1: 1 (passed, merged) 2 (parked)`. After compaction the ledger table is how you resume.
