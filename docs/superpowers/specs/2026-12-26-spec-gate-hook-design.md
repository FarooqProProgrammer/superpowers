# Spec gate hook

**Intent:** enforce "no code until spec, plan and tasks exist" (using-superpowers) instead of relying on the instruction.

**Behavior:** before Edit, Write, MultiEdit or NotebookEdit changes a code file in a project, require
- a current spec in `docs/superpowers/specs/`, and
- a current plan in `docs/superpowers/plans/` with an open `- [ ]` task.

**Current** = uncommitted, or committed within the last 7 days; otherwise one old spec would open the gate forever.

**Not gated:** Markdown files, `docs/superpowers/`, git-ignored files, files outside any project.
**Waiver:** the human starts the session with `SUPERPOWERS_SKIP_SPEC_GATE=1`.

**Approaches:** (1) file-edit hook, chosen: simple and predictable. (2) Also parsing shell commands that write files: fragile. (3) Instruction only: what we had.

**Limits:** shell commands can still write files; the hook cannot judge whether a spec fits the change.
