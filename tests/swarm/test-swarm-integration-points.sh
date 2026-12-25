#!/usr/bin/env bash
# Checks that swarm-development is wired into plans, SDD and harness notes.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
S="$REPO_ROOT/skills"

FAILURES=0
pass() { echo "  [PASS] $1"; }
fail() { echo "  [FAIL] $1"; FAILURES=$((FAILURES + 1)); }
has() { if grep -qF -- "$2" "$1"; then pass "$3"; else fail "$3 (missing '$2' in ${1#"$REPO_ROOT"/})"; fi; }

echo "=== Test: swarm integration points ==="

WP="$S/writing-plans/SKILL.md"
has "$WP" '**Depends on:** [task numbers, or none]' "writing-plans: Depends on line in Task Structure"
has "$WP" '- **Swarm** - ' "writing-plans: Swarm execution option"
has "$WP" '**If Swarm chosen:**' "writing-plans: If Swarm chosen"
has "$WP" 'Use superpowers:swarm-development' "writing-plans: swarm-development sub-skill"
# Depends on must sit directly above Files within the example
if grep -A1 -F '**Depends on:** [task numbers, or none]' "$WP" | grep -qF '**Files:**' \
   || grep -A3 -F '**Depends on:** [task numbers, or none]' "$WP" | grep -qF '**Files:**'; then
    pass "writing-plans: Depends on directly above Files"
else fail "writing-plans: Depends on directly above Files"; fi

has "$S/subagent-driven-development/SKILL.md" 'prefer superpowers:swarm-development' "SDD: prefers swarm when 4+ tasks"
has "$S/subagent-driven-development/SKILL.md" 'swarm-waves' "SDD: mentions swarm-waves"

CC="$S/using-superpowers/references/claude-code-tools.md"
has "$CC" '## Background subagents for swarm-development' "claude-code-tools: swarm section"
has "$CC" 'in the background' "claude-code-tools: background dispatch"

AG="$S/using-superpowers/references/antigravity-tools.md"
has "$AG" 'Dispatch a background subagent' "antigravity-tools: background dispatch row"
has "$AG" 'Wait for subagents' "antigravity-tools: wait row"
has "$AG" 'unverified' "antigravity-tools: unverified noted"
has "$AG" 'falls back to superpowers:subagent-driven-development' "antigravity-tools: SDD fallback"

echo
if [[ $FAILURES -eq 0 ]]; then echo "All integration-point checks passed."; else echo "$FAILURES check(s) FAILED."; exit 1; fi
