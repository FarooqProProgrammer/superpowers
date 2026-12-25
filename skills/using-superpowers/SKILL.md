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

**Always spec, then plan.** For any task that creates or changes code, write a spec and get it approved (superpowers:brainstorming), then write a plan (superpowers:writing-plans), and only then implement. This holds for tiny changes and when the user says "just build it". Only a spike the user agreed to is exempt. Bug fixes start with superpowers:systematic-debugging.

Then announce "Using [skill] to [purpose]" and follow the skill exactly. If it has a checklist, create a todo per item.

## Skill Priority

When multiple skills apply, process skills come first — they set the approach, then implementation skills (frontend-design, etc.) carry it out. Brainstorming and systematic-debugging are Superpowers' most common process skills, but the rule holds for any of them.

- "Let's build X" → superpowers:brainstorming first, then implementation skills.
- "Fix this bug" → superpowers:systematic-debugging first, then domain skills.

### Frontend / UI Design Rule

When designing, building, reviewing, or polishing any frontend or UI, **always** use **UI Skills** (`https://www.ui-skills.com/`) after process skills (`brainstorming` → `writing-plans`) and before writing UI code:

1. Use the `ui-skills` MCP (`get_skill` with `ibelick/ui-skills-root`, then `list_skills` / `get_skill` as directed), or `npx ui-skills` CLI if MCP is unavailable.
2. Select and load the 1–3 smallest relevant UI skills for the task (route by topic, stack, and specificity).
3. Follow those loaded UI skills throughout implementation and polish.

### Code Quality Rule

When writing, refactoring, or reviewing production code in any language, **always** invoke `better-code` after process skills (`brainstorming` → `writing-plans`) and before finalizing implementation.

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
| "It's too small for a spec and plan" | Always spec, then plan. A tiny change gets a one-line spec. |
| "It's just a quick UI tweak, I don't need ui-skills" | Any frontend/UI design or edit requires `ui-skills`. Load the relevant 1–3 skills first. |
| "I already write clean code, I don't need better-code" | Writing, refactoring, or reviewing code always requires `better-code`. Invoke it before finalizing. |

## Platform Adaptation

If your harness appears here, read its reference file for special instructions:

- Claude Code: `references/claude-code-tools.md`
- Codex: `references/codex-tools.md`
- Pi: `references/pi-tools.md`
- Antigravity: `references/antigravity-tools.md`
- Hermes Agent: `references/hermes-tools.md`
- Muse: `references/muse-tools.md`

## User Instructions

User instructions (CLAUDE.md, AGENTS.md, GEMINI.md, etc, direct requests) take precedence over skills, which in turn override default behavior. Only skip skill workflows or instructions when your human partner has explicitly told you to.
