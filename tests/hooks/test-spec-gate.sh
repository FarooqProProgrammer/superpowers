#!/usr/bin/env bash
# Tests for hooks/guard-spec.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
FAIL=0; R="$TMP/r"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
unset SUPERPOWERS_SKIP_SPEC_GATE

check() { # label expected_rc file_path [key]
  printf '{"cwd":"%s","tool_input":{"%s":"%s","content":"x \\"file_path\\": y"}}' "$R" "${4:-file_path}" "$3" |
    bash "$ROOT/hooks/run-hook.cmd" guard-spec >/dev/null 2>&1
  local rc=$?
  if [ "$rc" = "$2" ]; then echo "  [PASS] $1"; else echo "  [FAIL] $1 (expected $2 got $rc)"; FAIL=1; fi
}
repo() { rm -rf "$R"; git init -q "$R"; mkdir -p "$R/docs/superpowers/specs" "$R/docs/superpowers/plans"; }
spec() { echo "# spec" > "$R/docs/superpowers/specs/s.md"; }
plan() { printf -- '- [%s] task\n' "${1:- }" > "$R/docs/superpowers/plans/p.md"; }
commit_at() { git -C "$R" add -A; GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git -C "$R" commit -qm c; }

repo
check "no spec, no plan: blocked" 2 "$R/app.js"
check "new file in new folder: blocked" 2 "$R/src/deep/app.js"
check "relative path: blocked" 2 "app.js"
check "notebook: blocked" 2 "$R/a.ipynb" notebook_path
check "markdown allowed" 0 "$R/README.md"
check "spec folder allowed" 0 "$R/docs/superpowers/specs/s.md"
check "outside any project allowed" 0 "$TMP/scratch/x.py"
echo 'tmp/' > "$R/.gitignore"
check "git-ignored allowed" 0 "$R/tmp/x.py"
spec; check "spec only: blocked" 2 "$R/app.js"
repo; plan; check "plan only: blocked" 2 "$R/app.js"
spec; check "spec and open plan: allowed" 0 "$R/app.js"
plan x; check "all tasks done: blocked" 2 "$R/app.js"
plan; commit_at "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
check "recently committed: allowed" 0 "$R/app.js"
repo; spec; plan; commit_at "2020-01-01T00:00:00Z"
check "old committed documents: blocked" 2 "$R/app.js"
SUPERPOWERS_SKIP_SPEC_GATE=1 check "human waiver: allowed" 0 "$R/app.js"

[ "$FAIL" = 0 ] && echo "STATUS: PASSED" || echo "STATUS: FAILED"
exit "$FAIL"
