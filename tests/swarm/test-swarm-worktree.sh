#!/usr/bin/env bash
# Tests for swarm-worktree: one git worktree and branch per swarm task,
# with node_modules (and other chosen directories) linked, never installed.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
WT="$REPO_ROOT/skills/swarm-development/scripts/swarm-worktree"

FAILURES=0
TEST_ROOT=""

pass() { echo "  [PASS] $1"; }
fail() {
    echo "  [FAIL] $1"
    FAILURES=$((FAILURES + 1))
}

cleanup() {
    if [[ -n "$TEST_ROOT" && -d "$TEST_ROOT" ]]; then
        # Remove links first so rm -rf can never reach a shared directory.
        local d
        for d in "$TEST_ROOT"/repo*/.superpowers/swarm/*/task-*; do
            [[ -e "$d" ]] || continue
            bash "$WT" remove "$(basename "$(dirname "$d")")" "${d##*task-}" \
                >/dev/null 2>&1 || true
        done
        rm -rf "$TEST_ROOT"
    fi
}

# new_repo NAME: temp git repo with one commit on main; node_modules and
# vendor are git-ignored. Prints its path.
new_repo() {
    local r="$TEST_ROOT/$1"
    mkdir -p "$r"
    git -C "$r" init -q -b main
    git -C "$r" config user.email t@example.com
    git -C "$r" config user.name Test
    git -C "$r" config core.autocrlf false
    printf 'node_modules\nvendor\n' >"$r/.gitignore"
    echo hello >"$r/readme.txt"
    git -C "$r" add .
    git -C "$r" commit -q -m init
    echo "$r"
}

with_node_modules() {
    mkdir -p "$1/node_modules/pkg"
    printf 'shared' >"$1/node_modules/pkg/index.js"
}

# in_repo REPO ARGS...: run swarm-worktree from REPO, stdout only.
in_repo() {
    local r=$1
    shift
    (cd "$r" && bash "$WT" "$@")
}

main() {
    echo "=== Test: swarm-worktree ==="
    TEST_ROOT="$(mktemp -d)"
    trap cleanup EXIT
    local r out rc err path

    r=$(new_repo repo1)
    out=$(in_repo "$r" add p 1 main)
    if [[ -d "$out" && "$(git -C "$out" branch --show-current)" == "swarm/p/task-1" \
        && -z "$(git -C "$r" status --porcelain)" ]]; then
        pass add_creates_worktree_and_branch
    else
        fail "add_creates_worktree_and_branch (out='$out')"
    fi
    path=$out

    echo keep >"$path/mine.txt"
    rc=0
    in_repo "$r" add p 1 main >/dev/null 2>"$TEST_ROOT/err" || rc=$?
    err=$(cat "$TEST_ROOT/err")
    if [[ $rc -eq 1 && "$err" == *"already exists"* && -f "$path/mine.txt" ]]; then
        pass add_refuses_existing
    else
        fail "add_refuses_existing (rc=$rc err='$err')"
    fi

    git -C "$r" worktree remove --force "$path"
    rc=0
    in_repo "$r" add p 1 main >/dev/null 2>"$TEST_ROOT/err" || rc=$?
    err=$(cat "$TEST_ROOT/err")
    if [[ $rc -eq 1 && "$err" == *"already exists"* && ! -e "$path" ]]; then
        pass add_refuses_existing_branch
    else
        fail "add_refuses_existing_branch (rc=$rc err='$err')"
    fi

    r=$(new_repo repo2)
    path=$(in_repo "$r" add p 1 main)
    rc=0
    in_repo "$r" remove p 1 >/dev/null 2>"$TEST_ROOT/err" || rc=$?
    if [[ $rc -eq 0 && ! -e "$path" && -z "$(git -C "$r" branch --list 'swarm/p/task-1')" ]]; then
        pass remove_cleans_up
    else
        fail "remove_cleans_up (rc=$rc)"
    fi

    rc=0
    in_repo "$r" remove p 9 >/dev/null 2>"$TEST_ROOT/err" || rc=$?
    err=$(cat "$TEST_ROOT/err")
    if [[ $rc -eq 0 && -z "$err" ]]; then pass remove_absent_is_quiet; else
        fail "remove_absent_is_quiet (rc=$rc err='$err')"
    fi

    r=$(new_repo repo3)
    local p1 p2
    p1=$(in_repo "$r" add p 1 main)
    p2=$(in_repo "$r" add p 2 main)
    echo x >"$p1/only1.txt"
    git -C "$p1" add only1.txt
    git -C "$p1" commit -q -m one
    if [[ -f "$p1/only1.txt" && ! -e "$p2/only1.txt" ]]; then pass two_tasks_are_isolated; else
        fail two_tasks_are_isolated
    fi

    mkdir -p "$TEST_ROOT/notrepo"
    rc=0
    (cd "$TEST_ROOT/notrepo" && GIT_CEILING_DIRECTORIES="$TEST_ROOT" bash "$WT" add p 1 main) \
        >/dev/null 2>&1 || rc=$?
    if [[ $rc -eq 1 ]]; then pass outside_repo_fails; else fail "outside_repo_fails (rc=$rc)"; fi

    r=$(new_repo repo4)
    with_node_modules "$r"
    path=$(in_repo "$r" add p 1 main)
    echo more >"$r/node_modules/pkg/later.js"
    local ok=1
    [[ "$(cat "$path/node_modules/pkg/index.js")" == "shared" ]] || ok=0
    [[ "$(cat "$path/node_modules/pkg/later.js")" == "more" ]] || ok=0
    [[ -z "$(git -C "$path" status --porcelain)" ]] || ok=0
    if ! command -v cygpath >/dev/null 2>&1; then [[ -L "$path/node_modules" ]] || ok=0; fi
    if [[ $ok -eq 1 ]]; then pass links_shared_node_modules; else fail links_shared_node_modules; fi

    in_repo "$r" remove p 1
    if [[ "$(cat "$r/node_modules/pkg/index.js" 2>/dev/null)" == "shared" \
        && "$(cat "$r/node_modules/pkg/later.js" 2>/dev/null)" == "more" && ! -e "$path" ]]; then
        pass remove_keeps_shared_node_modules
    else
        fail remove_keeps_shared_node_modules
    fi

    r=$(new_repo repo5)
    rc=0
    path=$(in_repo "$r" add p 1 main) || rc=$?
    if [[ $rc -eq 0 && -d "$path" && ! -e "$path/node_modules" ]]; then pass no_node_modules_is_fine; else
        fail "no_node_modules_is_fine (rc=$rc)"
    fi

    r=$(new_repo repo6)
    mkdir -p "$r/vendor"
    echo vx >"$r/vendor/x.txt"
    path=$(in_repo "$r" add p 1 main --link vendor --link missing)
    if [[ "$(cat "$path/vendor/x.txt")" == "vx" && ! -e "$path/missing" ]]; then pass extra_link_dir; else
        fail extra_link_dir
    fi
    in_repo "$r" remove p 1
    [[ "$(cat "$r/vendor/x.txt" 2>/dev/null)" == "vx" ]] && pass remove_keeps_extra_link_source \
        || fail remove_keeps_extra_link_source


    # Review fix 1: remove must unlink node_modules even with no manifest.
    r=$(new_repo repo7)
    with_node_modules "$r"
    path=$(in_repo "$r" add p 1 main)
    rm -f "$r/.superpowers/swarm/p/task-1.links"
    in_repo "$r" remove p 1
    if [[ "$(cat "$r/node_modules/pkg/index.js" 2>/dev/null)" == "shared" && ! -e "$path" ]]; then
        pass remove_without_manifest_keeps_node_modules
    else
        fail remove_without_manifest_keeps_node_modules
    fi

    # Review fix 2: the exclude entry is what keeps status clean when
    # .gitignore says `node_modules/` (which does not match a link).
    r=$(new_repo repo8)
    printf 'node_modules/\n' >"$r/.gitignore"
    git -C "$r" commit -q -am gi
    with_node_modules "$r"
    path=$(in_repo "$r" add p 1 main)
    local ex
    ex=$(cd "$path" && p=$(git rev-parse --git-path info/exclude) \
        && case "$p" in /* | ?:*) echo "$p" ;; *) echo "$PWD/$p" ;; esac)
    if grep -qxF '/node_modules' "$ex" && [[ -z "$(git -C "$path" status --porcelain)" ]]; then
        pass add_writes_exclude_entry
    else
        fail add_writes_exclude_entry
    fi
    if [[ $FAILURES -eq 0 ]]; then
        echo "=== All tests passed ==="
    else
        echo "=== $FAILURES failure(s) ==="
        exit 1
    fi
}

main "$@"
