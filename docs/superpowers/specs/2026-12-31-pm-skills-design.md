# Load pm-skills from the plugin

**Why:** the 72 `phuryn/pm-skills` skills are vendored in `.agents/skills` but the plugin only loads `skills/`.
**Goal:** all 72 are listed by the plugin, unchanged, with the MIT notice.
**Non-goals:** the upstream slash commands, rewording skills, a PR upstream.
**Approaches:** copy into `skills/` (picked: what was asked; adds 72 entries to every session's list); install upstream's own plugins (switchable per group, but not part of this repo).
