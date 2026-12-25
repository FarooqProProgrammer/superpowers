#!/usr/bin/env bash
# Tests for swarm-waves: groups plan tasks into parallel-safe waves.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
WAVES="$REPO_ROOT/skills/swarm-development/scripts/swarm-waves"

FAILURES=0
TEST_ROOT=""

pass() { echo "  [PASS] $1"; }
fail() {
    echo "  [FAIL] $1"
    FAILURES=$((FAILURES + 1))
}

cleanup() {
    if [[ -n "$TEST_ROOT" && -d "$TEST_ROOT" ]]; then
        rm -rf "$TEST_ROOT"
    fi
}

# make_plan FILE then task specs on stdin-like args: "N|depends|file1,file2"
# depends: "none", "1, 3", or "-" to omit the line; files "-" omits the list.
make_plan() {
    local out=$1 spec n deps files f
    shift
    : >"$out"
    for spec in "$@"; do
        IFS='|' read -r n deps files <<<"$spec"
        {
            echo "### Task $n: Thing $n"
            echo
            [[ "$deps" == "-" ]] || echo "**Depends on:** $deps"
            if [[ "$files" != "-" ]]; then
                echo
                echo "**Files:**"
                IFS=',' read -ra fs <<<"$files"
                for f in "${fs[@]}"; do echo "- Modify: \`$f\`"; done
            fi
            echo
            echo "- [ ] **Step 1: Do it**"
            echo
        } >>"$out"
    done
}

# expect NAME EXPECTED_STDOUT PLAN [ARGS...]
expect() {
    local name=$1 want=$2 plan=$3 got
    shift 3
    got=$(bash "$WAVES" "$plan" "$@" 2>/dev/null) || true
    if [[ "$got" == "$want" ]]; then pass "$name"; else
        fail "$name"
        echo "    want: $(printf '%s' "$want" | tr '\n' '/')"
        echo "    got:  $(printf '%s' "$got" | tr '\n' '/')"
    fi
}

# expect_error NAME STDERR_SUBSTRING PLAN [ARGS...]
expect_error() {
    local name=$1 needle=$2 plan=$3 out err rc=0
    shift 3
    out=$(bash "$WAVES" "$plan" "$@" 2>"$TEST_ROOT/err") || rc=$?
    err=$(cat "$TEST_ROOT/err")
    if [[ $rc -eq 1 && -z "$out" && "$err" == *"$needle"* ]]; then pass "$name"; else
        fail "$name (rc=$rc stdout='$out' stderr='$err')"
    fi
}

main() {
    echo "=== Test: swarm-waves ==="
    TEST_ROOT="$(mktemp -d)"
    trap cleanup EXIT
    local p="$TEST_ROOT/plan.md"

    make_plan "$p" "1|none|a.txt" "2|none|b.txt" "3|1, 2|c.txt" "4|3|d.txt"
    expect independent_then_chain $'mode: swarm\nwave 1: 1 2\nwave 2: 3\nwave 3: 4' "$p"

    make_plan "$p" "1|none|src/a.py" "2|none|src/a.py" "3|none|src/a.py" "4|none|src/a.py"
    expect shared_file_serializes $'mode: sdd\nwave 1: 1\nwave 2: 2\nwave 3: 3\nwave 4: 4' "$p"

    make_plan "$p" "1|none|a" "2|none|b" "3|none|c"
    expect under_four_tasks_is_sdd $'mode: sdd\nwave 1: 1 2 3' "$p"

    make_plan "$p" "1|none|a" "2|none|b" "3|-|c" "4|none|d"
    expect missing_fields_run_alone \
        $'mode: swarm\nwave 1: 1 2 4\nwave 2: 3*\n* = missing Files or Depends on; ran alone' "$p"

    make_plan "$p" "1|none|a" "2|none|b" "3|none|-" "4|none|d"
    expect missing_files_run_alone \
        $'mode: swarm\nwave 1: 1 2 4\nwave 2: 3*\n* = missing Files or Depends on; ran alone' "$p"

    make_plan "$p" "1|none|a" "2|none|b" "3|none|c" "4|none|d" "5|none|e"
    expect cap_default $'mode: swarm\nwave 1: 1 2 3\nwave 2: 4 5' "$p"
    expect cap_two $'mode: swarm\nwave 1: 1 2\nwave 2: 3 4\nwave 3: 5' "$p" --cap 2

    make_plan "$p" "1|none|./src/a.py" "2|none|src/a.py:12-30" "3|none|x" "4|none|y"
    expect path_normalization $'mode: swarm\nwave 1: 1 3 4\nwave 2: 2' "$p"

    make_plan "$p" "1|none|a.txt" "2|none|b.txt" "3|1, 2|c.txt" "4|3|d.txt"
    local want crlf="$TEST_ROOT/crlf.md"
    want=$(bash "$WAVES" "$p")
    sed 's/$/\r/' "$p" >"$crlf"
    expect crlf_plan "$want" "$crlf"

    make_plan "$p" "1|2|a" "2|1|b" "3|none|c" "4|none|d"
    expect_error err_cycle cycle "$p"
    make_plan "$p" "1|none|a" "2|9|b" "3|none|c" "4|none|d"
    expect_error err_unknown_dep "unknown task 9" "$p"
    make_plan "$p" "1|none|a" "2|none|b" "3|none|c" "4|none|d"
    expect_error err_cap_zero cap "$p" --cap 0
    expect_error err_cap_seven cap "$p" --cap 7
    expect_error err_cap_text cap "$p" --cap x
    expect_error err_missing_file "cannot read" "$TEST_ROOT/nope.md"

    if [[ $FAILURES -eq 0 ]]; then
        echo "=== All tests passed ==="
    else
        echo "=== $FAILURES failure(s) ==="
        exit 1
    fi
}

main "$@"
