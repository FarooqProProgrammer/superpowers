---
name: setup-project-rules
description: Use when a task finishes, when setting up project instruction files, or when persisting learned rules, conventions, and gotchas across GEMINI.md, AGENTS.md, and CLAUDE.md
---

# Setup Project Rules

## Overview

Ensure every project has **`GEMINI.md`**, **`AGENTS.md`**, and **`CLAUDE.md`** at the repository root, and keep all three updated with verified project rules and learnings so Gemini, Codex/agents, and Claude Code share the same memory.

**Core principle:** Always maintain all three files (`GEMINI.md`, `AGENTS.md`, `CLAUDE.md`) additively—never skip one and never overwrite existing rules.

## When to Use

**Use when:**
- Finishing any implementation, fix, or setup task (always run before wrapping up)
- Setting up or onboarding to a project (alongside `setup-project`)
- The user corrects an agent mistake or establishes a project convention
- Solving a non-obvious bug, environment quirk, or build/test gotcha that future sessions should remember

**When NOT to use:**
- Ephemeral one-off task notes that do not apply to future sessions

## Workflow

### 1. Inspect Existing Root Files
Read `GEMINI.md`, `AGENTS.md`, and `CLAUDE.md` at the project root (whichever exist) before editing.
- If any of the three is missing, create it.
- Preserve all existing headers, imports (`@./...`), and rules intact.

### 2. Write or Append Rules & Learnings
Use concise, concrete, verified facts—never vague advice or guessed commands:
- **`## Project Rules`:** Stack, exact build/test/lint commands, architecture boundaries, and non-negotiable conventions.
- **`## Learnings`:** Date or short topic title, root cause of the gotcha/correction, and the exact rule to follow next time.

### 3. Sync All Three Files
Update **`GEMINI.md`**, **`AGENTS.md`**, and **`CLAUDE.md`** together so none of the three drifts behind:
- Keep the same core `## Project Rules` and `## Learnings` entries across all three (or, if a harness-specific file uses `@AGENTS.md` imports, ensure the imported target AND all three files stay accurate and present).
- Never skip `GEMINI.md`, `AGENTS.md`, or `CLAUDE.md` on the assumption that a tool reads another file.

## Red Flags

| Thought | Reality |
|---------|---------|
| "Only `AGENTS.md` is needed; skip `GEMINI.md` and `CLAUDE.md`" | Always create and update all three: `GEMINI.md`, `AGENTS.md`, and `CLAUDE.md`. |
| "I'll just rewrite the file cleanly" | Never overwrite existing rules or imports. Append or merge additively. |
| "This fix was obvious, no need to record it" | If it wasted time or came from a user correction, add it to `## Learnings`. |
| "Task is done, I can just reply now" | Always run `setup-project-rules` when a task finishes to sync `GEMINI.md`, `AGENTS.md`, and `CLAUDE.md`. |
