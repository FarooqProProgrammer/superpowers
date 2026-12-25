---
name: setup-project
description: Use when onboarding to a repository or asked to set up skills, plugins, or MCP servers tailored to a project's tech stack
---

# Setup Project

## Overview

Inspect a repository's stack, audit what is already installed, and recommend only the missing, verified **skills** and **MCP servers/plugins** that fit the project.

**Core principle:** Detect from actual project files, verify from live registries (`search_marketplace` and `npx skills find`), and ask before installing.

## When to Use

**Use when:**
- The user asks to set up skills, plugins, or MCP servers for a repository
- Onboarding to an unfamiliar codebase and checking which agent tooling is missing

**When NOT to use:**
- The user is asking a general how-to question or already named the exact package to install

## Workflow

### 1. Detect the Project Stack
Read root manifests and config files (do not guess from memory):
- **JS/TS:** `package.json`, `components.json`, `tsconfig.json`, `next.config.*`, `vite.config.*`
- **Database / ORM:** `prisma/schema.prisma`, `drizzle.config.*`, `supabase/`
- **Infra / Hosting:** `vercel.json`, `netlify.toml`, `firebase.json`, `.firebaserc`, `Dockerfile`, `docker-compose.*`
- **Other runtimes:** `pyproject.toml`, `requirements.txt`, `go.mod`, `Cargo.toml`

### 2. Audit Already-Installed Tooling
Check what is already active before searching so you do not recommend duplicates:
- Project-local: `.agents/skills/`, `.agents/plugins/`, `AGENTS.md`, `GEMINI.md`
- Global/user: `~/.gemini/config/skills/`, `~/.gemini/config/mcp_config.json`, and installed MCP servers / `list_plugin_accounts`

### 3. Search Live Registries for Missing Capabilities
For each detected technology **not** already covered:
- **Plugins & MCP servers:** Call `search_marketplace` with short keywords (1–3 variants per capability, e.g. `["stripe"]`, `["postgres", "postgresql"]`). Never invent catalog IDs.
- **Open agent skills:** Run `npx skills find <query>` (and check `skills.sh` reputation: prefer official orgs, ≥1K installs, or ≥100 GitHub stars).
- **Frontend/UI:** Note that `ui-skills` MCP (if connected) already covers UI craft; check `shadcn` / `tailwind` skills if `components.json` or Tailwind is present.

### 4. Present & Confirm Before Installing
Group findings into **Already Active** vs **Recommended Additions**:
- For **Marketplace plugins / MCP servers:** Render `<plugin-card catalog-id="<id>"></plugin-card>` on its own line with a one-sentence reason (never install Marketplace plugins yourself).
- For **CLI skills:** List the skill name, source/install count, and exact `npx skills add <package>` command.
- **Ask before running `npx skills add`** and confirm scope: project-local (`.agents/skills/`) vs global (`-g`).

## Red Flags

| Thought | Reality |
|---------|---------|
| "I know what plugins exist, no need to search" | Always query `search_marketplace` and `npx skills find` live. Never guess IDs. |
| "I'll install all matching skills right away" | Present the list and ask for confirmation + scope first. |
| "Let me recommend everything for React/Node" | Only recommend tools for technologies actually present in the repo and not already installed. |
