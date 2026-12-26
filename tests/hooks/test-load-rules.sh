#!/usr/bin/env bash
# hooks/load-rules must emit valid SessionStart JSON containing the rules.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
if CLAUDE_PLUGIN_ROOT="$ROOT" bash "$ROOT/hooks/run-hook.cmd" load-rules | python3 -c '
import json,sys
o=json.load(sys.stdin)["hookSpecificOutput"]
assert o["hookEventName"]=="SessionStart"
for s in ("secrets","tests","small"): assert s in o["additionalContext"], s
'; then echo "STATUS: PASSED"; else echo "STATUS: FAILED"; exit 1; fi
