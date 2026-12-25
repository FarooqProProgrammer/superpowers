# Dependencies: agents never install

Part of superpowers:swarm-development.

Every agent works in its own separate worktree, and the worktree's `node_modules` is a link to the main checkout's (a symlink, or a directory junction on Windows). Agents start immediately, no disk is duplicated, and all agents see one set of packages. Installing inside a worktree would write through the link into the shared tree while other agents run.

## The line for every implementer brief

> Do not run npm, pnpm, yarn or bun install, and do not add packages; `node_modules` here is shared. If the task needs a package that is not installed, stop and report which one.

## When an agent reports a missing package

You are the coordinator, so you install it, once, in the main checkout (the repository root, not a worktree): between waves, or when no agent is running that could be disturbed. Then tell the agent to retry. If several tasks will need packages, install them all before the first wave. Record the install in the ledger.

## Other directories

`swarm-worktree add` links only `node_modules` by default. For other dependency directories such as `.venv`, pass `--link DIR` (repeatable), for example `bash scripts/swarm-worktree add PLAN_SLUG 2 BASE --link .venv` (by its absolute path). A directory that is absent in the main checkout is skipped silently.

## Never delete a linked directory by hand

Remove a worktree only with `swarm-worktree remove`: it unlinks the links first (recorded in the `.links` manifest), then removes the worktree. Removing the worktree with `rm -rf` or `git worktree remove` directly can follow a link and delete the main checkout's `node_modules`.
