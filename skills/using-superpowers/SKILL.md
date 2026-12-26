---
name: using-superpowers
description: Use when starting any conversation - establishes how to find and use skills, requiring skill invocation before ANY response including clarifying questions
---

<SUBAGENT-STOP>
If you were dispatched as a subagent to execute a specific task, ignore this skill.
</SUBAGENT-STOP>

<EXTREMELY-IMPORTANT>
If you think there is even a 1% chance a skill might apply to what you are doing, you ABSOLUTELY MUST invoke the skill.

IF A SKILL APPLIES TO YOUR TASK, YOU DO NOT HAVE A CHOICE. YOU MUST USE IT.

This is not negotiable. You cannot rationalize your way out of this.
</EXTREMELY-IMPORTANT>

## The Rule

**Invoke relevant or requested skills BEFORE any response or action** — including clarifying questions, exploring the codebase, or checking files. If it turns out wrong for the situation, you don't have to use it.

**Before entering plan mode:** if you haven't already brainstormed, invoke the brainstorming skill first.

Then announce "Using [skill] to [purpose]" and follow the skill exactly. If it has a checklist, create a todo per item.

## Skill Priority

When multiple skills apply, process skills come first — they set the approach, then implementation skills (frontend-design, etc.) carry it out. Brainstorming and systematic-debugging are Superpowers' most common process skills, but the rule holds for any of them.

- "Let's build X" → superpowers:brainstorming first, then implementation skills.
- "Fix this bug" → superpowers:systematic-debugging first, then domain skills.

## Spec, Plan and Tasks First

Do not write or change code until all three exist:

1. **Spec** - what and why, in `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md` (superpowers:brainstorming)
2. **Plan** - how, in `docs/superpowers/plans/YYYY-MM-DD-<feature-name>.md` (superpowers:writing-plans)
3. **Tasks** - the plan's `- [ ]` task list, also entered in your todo tool if you have one

This applies to small changes and fixes too: their spec and plan can be a few lines each, but they are written down first. It overrides any shortcut in another skill that skips a document. Reading, searching and answering questions need none of the three. Only your human partner can waive it.

## Frontend Development

Always use superpowers:ui-skills for frontend development, before writing frontend code. When the user asks for **high-level design** (or UI/UX design systems, visual direction, or full-page UX), also invoke `ui-ux-pro-max` (`nextlevelbuilder/ui-ux-pro-max-skill`).

## Backend Development (NestJS)

When working on a **NestJS** backend (and only for NestJS projects), **always** invoke `nestjs-best-practices` before writing or refactoring backend code.

## Backend Development (Express.js)

When working on an **Express.js** backend (and only for Express.js projects), **always** invoke `express-typescript` before writing or refactoring backend code.

## Testing in a Browser

To explore a web app or anything else seen in a browser, use superpowers:agent-browser. To verify a change works before calling it done, use superpowers:verification-using-playwright and state the testing credentials. Both add to superpowers:test-driven-development; neither replaces automated tests.

## Project Rules & Learning

1. **Before performing any task:** Always check/create project rules first (`GEMINI.md`, `AGENTS.md`, `CLAUDE.md` via `setup-project-rules`) if they are missing or if the task introduces a new rule/requirement.
2. **When a task finishes or adds/updates anything:** Updating the rules in `GEMINI.md`, `AGENTS.md`, and `CLAUDE.md` is **mandatory** — record any new convention, change, setup quirk, or learning before wrapping up.

## Documentation Lookup (Context7)

When looking up library, framework, or SDK APIs and version-specific docs, **always** use the **Context7** MCP server before guessing from memory.

## Security Review

When auditing code, diffs, auth flows, APIs, or security-sensitive changes, **always** invoke `security-review` (or dispatch `security-reviewer`) to map the attack surface, validate findings, and report concrete fixes.

## SEO & Agent Readiness

When working on SEO, metadata, Schema.org structured data, GEO/AEO, or `llms.txt` audits, use **[Claude SEO](https://github.com/AgriciDaniel/claude-seo)** (`/seo audit`, `/seo setup`, or install via `/plugin marketplace add AgriciDaniel/claude-seo` && `/plugin install claude-seo@agricidaniel-claude-seo`).

## Red Flags

These thoughts mean STOP—you're rationalizing:

| Thought | Reality |
|---------|---------|
| "This is just a simple question" | Questions are tasks. Check for skills. |
| "I need more context first" | Skill check comes BEFORE clarifying questions. |
| "Let me explore the codebase first" | Skills tell you HOW to explore. Check first. |
| "I can check git/files quickly" | Files lack conversation context. Check for skills. |
| "Let me gather information first" | Skills tell you HOW to gather information. |
| "This doesn't need a formal skill" | If a skill exists, use it. |
| "I remember this skill" | Skills evolve. Read current version. |
| "This doesn't count as a task" | Action = task. Check for skills. |
| "The skill is overkill" | Simple things become complex. Use it. |
| "I'll just do this one thing first" | Check BEFORE doing anything. |
| "This feels productive" | Undisciplined action wastes time. Skills prevent this. |
| "I know what that means" | Knowing the concept ≠ using the skill. Invoke it. |
| "Updating one instruction file is enough" | Always use `setup-project-rules` first and at task end to keep `GEMINI.md`, `AGENTS.md`, and `CLAUDE.md` created and synced. |
| "I remember this library's API" | APIs change across versions. Query Context7 for up-to-date docs first. |
| "This change is small, skip security review" | Auth, API, or input-handling changes require `security-review` before shipping. |

## Platform Adaptation

If your harness appears here, read its reference file for special instructions:

- Claude Code: `references/claude-code-tools.md` (always ensure `DietrichGebert/ponytail` and `AgriciDaniel/claude-seo` are installed)
- Codex: `references/codex-tools.md`
- Pi: `references/pi-tools.md`
- Antigravity: `references/antigravity-tools.md`
- Hermes Agent: `references/hermes-tools.md`
- Muse: `references/muse-tools.md`

## User Instructions

User instructions (CLAUDE.md, AGENTS.md, GEMINI.md, etc, direct requests) take precedence over skills, which in turn override default behavior. Only skip skill workflows or instructions when your human partner has explicitly told you to.
