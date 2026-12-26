#!/usr/bin/env bash
# Tests for hooks/guard-destructive and hooks/guard-secrets.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
FAIL=0

json() { python3 -c 'import json,sys; print(json.dumps({"tool_name":"Bash","cwd":sys.argv[2],"tool_input":{"command":sys.argv[1]}}))' "$1" "$2"; }

check() { # guard expected_rc command [cwd]
  json "$3" "${4:-$TMP}" | bash "$ROOT/hooks/run-hook.cmd" "$1" >/dev/null 2>&1
  local rc=$?
  if [ "$rc" = "$2" ]; then echo "  [PASS] $1 $2: $3"
  else echo "  [FAIL] $1 expected $2 got $rc: $3"; FAIL=1; fi
}

D=guard-destructive
for c in 'git push -f' 'git push --force origin main' 'git push origin +main' \
  'cd x && git push -f' 'git -C repo push --force' 'rm -rf /' 'rm -rf ~' 'rm -fr "$HOME"' \
  'sudo rm -r -f /etc' 'rm -rf .git' 'rm -rf ./*' 'ls; rm --recursive --force /'; do
  check $D 2 "$c"
done
for c in 'git push --force-with-lease' 'git push -u origin feature' 'rm -rf node_modules' \
  'rm -rf build/ dist' 'rm -f a.txt' 'git commit -m "never run rm -rf / or git push -f"' \
  $'git commit -F - <<\'MSG\'\nrm -rf /\nMSG' 'echo "git push --force"'; do
  check $D 0 "$c"
done

check $D 2 $'ls # don\'t\nrm -rf /'
check $D 0 'ls # rm -rf /'

S=guard-secrets
repo() { rm -rf "$TMP/r"; git init -q "$TMP/r"; }
repo; touch "$TMP/r/.env" "$TMP/r/.env.example" "$TMP/r/app.js"
check $S 2 'git add .env' "$TMP/r"
check $S 2 'git add -A && git commit -m x' "$TMP/r"
check $S 2 'git add .' "$TMP/r"
check $S 2 'cd r && git add --all' "$TMP"
check $S 0 'git add app.js .env.example' "$TMP/r"
check $S 0 'git commit -m "document .env handling"' "$TMP/r"
check $S 0 'git add -u' "$TMP/r"
repo; touch "$TMP/r/id_rsa"; git -C "$TMP/r" add id_rsa
check $S 2 'git commit -m keys' "$TMP/r"
check $S 2 'git -C r commit -m keys' "$TMP"
check $S 0 'git status' "$TMP/r"
repo; echo '.env' > "$TMP/r/.gitignore"; touch "$TMP/r/.env"
check $S 0 'git add -A' "$TMP/r"

[ "$FAIL" = 0 ] && echo "STATUS: PASSED" || echo "STATUS: FAILED"
exit "$FAIL"
