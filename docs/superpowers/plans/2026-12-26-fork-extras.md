# Fork Extras Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Add three skills, two agents, two guard hooks and one rules file to this fork.
**Architecture:** Plain plugin components inside this plugin; hooks are bash scripts run through `hooks/run-hook.cmd`.
**Tech Stack:** Markdown, bash, no new dependencies.
**Spec:** docs/superpowers/specs/2026-12-26-fork-extras-design.md

## Global Constraints
- Claude Code only; no third-party dependencies (no jq); existing skills unchanged.
- A guard blocks with exit 2 and a reason on stderr; anything else exits 0.

## Review Focus
- `git push --force-with-lease` is allowed.
- `rm -rf node_modules` / `build` is allowed.
- A commit message that only mentions "rm -rf /" or ".env" is allowed.
- `.env.example` is allowed.
- `git add -A && git commit` with an untracked `.env` is blocked.

### Task 1: Guard hooks (test first)
**Files:** create `tests/hooks/test-guards.sh`, `hooks/guard-destructive`, `hooks/guard-secrets`; modify `hooks/hooks.json` (PreToolUse, matcher `Bash`).
**Interfaces:** hook JSON on stdin (`tool_input.command`, `cwd`); exit 0 or 2.
- [ ] Write tests covering the Review Focus plus: `git push -f`, `rm -rf /`, `rm -rf ~`, `rm -rf .git` blocked; `git add .env` and committing a staged `id_rsa` blocked. Run: FAIL.
- [ ] Implement both scripts. Run `bash tests/hooks/test-guards.sh`: all pass. Commit.

### Task 2: Rules loaded at session start
**Files:** create `rules/core.md`, `hooks/load-rules`, `tests/hooks/test-load-rules.sh`; modify `hooks/hooks.json`.
**Interfaces:** emits `{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":...}}`.
- [ ] Test: output is valid JSON and contains the three rules. Run: FAIL.
- [ ] Implement, run: PASS. Commit.

### Task 3: Skills and agents
**Files:** create `skills/{security-review,writing-commit-messages,updating-docs}/SKILL.md`, `agents/{code-reviewer,test-runner}.md`; modify `README.md`.
- [ ] Write each with `name` and `description` frontmatter. Test-runner reports only failures; reviewer does not edit files.
- [ ] Check frontmatter, run existing hook tests, commit.
