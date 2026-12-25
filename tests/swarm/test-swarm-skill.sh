#!/usr/bin/env bash
# Structural tests for skills/swarm-development.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SKILL_DIR="$REPO_ROOT/skills/swarm-development"
SKILL="$SKILL_DIR/SKILL.md"
REFS="$SKILL_DIR/references"

FAILURES=0
pass() { echo "  [PASS] $1"; }
fail() { echo "  [FAIL] $1"; FAILURES=$((FAILURES + 1)); }

has() { # file literal label
    if [[ -f "$1" ]] && grep -qF -- "$2" "$1"; then pass "$3"; else fail "$3 (missing '$2' in ${1#"$REPO_ROOT"/})"; fi
}

echo "=== Test: swarm-development skill ==="

if [[ ! -f "$SKILL" ]]; then
    fail "SKILL.md exists"
    echo "FAILED: SKILL.md missing"
    exit 1
fi

grep -q '^name: swarm-development$' "$SKILL" && pass "frontmatter name" || fail "frontmatter name"
grep -q '^description: Use when' "$SKILL" && pass "description starts Use when" || fail "description starts Use when"

size=$(wc -c <"$SKILL")
[[ "$size" -lt 20000 ]] && pass "SKILL.md under 20000 bytes ($size)" || fail "SKILL.md size $size"

for f in waves merging concurrency dependencies agent-briefs; do
    [[ -f "$REFS/$f.md" ]] && pass "references/$f.md exists" || fail "references/$f.md exists"
done

while IFS= read -r link; do
    [[ -f "$SKILL_DIR/$link" ]] && pass "link resolves: $link" || fail "broken link: $link"
done < <(grep -oE '\]\(references/[^)#]+' "$SKILL" | sed 's/^](//' | sort -u)

for lit in "Do not run" install node_modules coordinator; do
    has "$REFS/dependencies.md" "$lit" "dependencies.md has '$lit'"
done
has "$SKILL" "references/dependencies.md" "SKILL.md links dependencies.md"
has "$SKILL" "separate worktree" "SKILL.md has 'separate worktree'"

for lit in spec.md plan.md task-brief "never read the master" verbatim "agents/task-"; do
    has "$REFS/agent-briefs.md" "$lit" "agent-briefs.md has '$lit'"
done
has "$SKILL" "references/agent-briefs.md" "SKILL.md links agent-briefs.md"
has "$SKILL" "separate spec and plan" "SKILL.md has 'separate spec and plan'"

for lit in "4 tasks" swarm-waves swarm-worktree sdd-workspace finishing-a-development-branch \
    "fall back to superpowers:subagent-driven-development" "by its absolute path"; do
    has "$SKILL" "$lit" "SKILL.md has '$lit'"
done

grep -qE '(default|Default).*\b3\b|\b3\b.*(default|Default)' "$REFS/concurrency.md" \
    && pass "concurrency.md default 3" || fail "concurrency.md default 3"
grep -qE '(maximum|Maximum|max).*\b6\b|\b6\b.*(maximum|Maximum|max)' "$REFS/concurrency.md" \
    && pass "concurrency.md maximum 6" || fail "concurrency.md maximum 6"
has "$REFS/concurrency.md" "cost" "concurrency.md has 'cost'"

has "$REFS/merging.md" "plan order" "merging.md has 'plan order'"
has "$REFS/merging.md" "never resolve" "merging.md has 'never resolve'"

has "$SKILL" "git status" "SKILL.md inspects worktree before removing"
has "$SKILL" "commits ahead of BASE" "SKILL.md checks commits ahead of BASE"
has "$SKILL" "never lose work" "SKILL.md protects work on re-dispatch/park"
has "$SKILL" "overrides SDD's rule against parallel implementers" "SKILL.md reconciles SDD parallel rule"

if find "$SKILL_DIR" -name 'test-*.md' | grep -q .; then fail "no test-*.md under skill"; else pass "no test-*.md under skill"; fi

echo
if [[ "$FAILURES" -eq 0 ]]; then echo "PASS: all swarm skill tests passed"; else echo "FAILED: $FAILURES"; exit 1; fi
