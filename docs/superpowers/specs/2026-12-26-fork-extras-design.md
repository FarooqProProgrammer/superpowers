# Fork extras: skills, agents, hooks, rules

**Intent:** this fork does more for its owner automatically. General-purpose, not tied to a language.

**Goals**
- Skills: security review; commit and PR descriptions; updating docs after a change.
- Agents: code reviewer; test runner that reports only failures.
- Hooks: block destructive commands (force-push, recursive delete of important folders); stop secret files being committed.
- Rules: one short file (no secrets in code, run tests before claiming done, keep changes small), loaded at session start.

**Non-goals:** upstream contribution; support beyond Claude Code; third-party dependencies; rewording existing skills.

**Approaches**
1. Inside this plugin (`skills/`, `agents/`, `hooks/`, `rules/`). Installs as one; upstream merges may touch `hooks/hooks.json`. **Chosen:** it is what was asked ("add to this").
2. A separate companion plugin. Cleaner upstream merges, but a second install.
3. Project-level `.claude/` files. Simplest, but only works inside this repo.

**Left to the builder:** names, exact patterns the hooks match, tests.
