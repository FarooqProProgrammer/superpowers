# Superpowers

> A complete, skill-driven software engineering workflow for AI coding agents — enforcing spec-first design, TDD, code quality, security review, frontend craft, and cross-harness project memory.

Repository: [https://github.com/FarooqProProgrammer/superpowers](https://github.com/FarooqProProgrammer/superpowers)

---

## How It Works

Superpowers activates automatically at the start of every session via `using-superpowers`:

1. **Project Rules First (`setup-project-rules`)** — Checks or creates `GEMINI.md`, `AGENTS.md`, and `CLAUDE.md` before work begins and updates them when tasks finish.
2. **Spec Before Code (`brainstorming`)** — Clarifies intent, explores the codebase, and gets a written design spec approved before touching implementation files.
3. **Bite-Sized Plans (`writing-plans`)** — Breaks approved specs into concrete tasks with exact file paths and verification steps.
4. **Disciplined Execution (`subagent-driven-development` / `executing-plans`)** — Dispatches focused subagents (or executes inline) with strict `test-driven-development` (RED → GREEN → REFACTOR).
5. **Domain & Craft Enforcement** — Automatically applies specialized skills for frontend/UI, NestJS/Express backends, security reviews, and browser verification.
6. **Verification & Branch Finish (`verification-before-completion`, `finishing-a-development-branch`)** — Requires fresh command/test output before claiming success.

> [!IMPORTANT]
> Skills trigger automatically based on task context. Process skills (`brainstorming`, `systematic-debugging`) always run before implementation skills.

---

## Installation

Install directly from **[FarooqProProgrammer/superpowers](https://github.com/FarooqProProgrammer/superpowers)** for your coding harness:

| Harness | Install Command |
| :--- | :--- |
| **Claude Code** | `/plugin marketplace add FarooqProProgrammer/superpowers` then `/plugin install superpowers` |
| **Antigravity** | `agy plugin install https://github.com/FarooqProProgrammer/superpowers` |
| **Gemini CLI** | `gemini extensions install https://github.com/FarooqProProgrammer/superpowers` |
| **Devin CLI** | `devin plugins install FarooqProProgrammer/superpowers` |
| **Factory Droid** | `droid plugin marketplace add https://github.com/FarooqProProgrammer/superpowers` then `droid plugin install superpowers@superpowers` |
| **Kimi Code** | `/plugins install https://github.com/FarooqProProgrammer/superpowers` |
| **OpenCode** | Fetch and follow `https://raw.githubusercontent.com/FarooqProProgrammer/superpowers/refs/heads/main/.opencode/INSTALL.md` |
| **Pi** | `pi install git:github.com/FarooqProProgrammer/superpowers` |
| **Qwen Code** | `qwen extensions install FarooqProProgrammer/superpowers` |
| **Hermes Agent** | `hermes plugins install FarooqProProgrammer/superpowers --enable` |
| **Muse** | `git clone https://github.com/FarooqProProgrammer/superpowers.git && muse plugins install ./superpowers && muse plugins approve superpowers` |

### Local Development / Manual Clone

```bash
git clone https://github.com/FarooqProProgrammer/superpowers.git
cd superpowers
```

---

## What's Inside

### Skills (`skills/`)

| Category | Skills |
| :--- | :--- |
| **Process & Planning** | `task-breakdown`, `using-superpowers`, `brainstorming`, `writing-plans`, `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents`, `using-git-worktrees`, `finishing-a-development-branch` |
| **Testing & Debugging** | `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `verification-using-playwright`, `agent-browser`, `diagnosing-superpowers` |
| **Code Review & Security** | `requesting-code-review`, `receiving-code-review`, `security-review` |
| **Frontend & Design** | `ui-skills`, `ui-ux-pro-max`, `hallmark`, `scroll-craft`, `awwwards`, `responsive-design`, `shadcn`, `always-use-shadcn`, `migrate-radix-to-base`, `dashboard-design`, `vercel-react-best-practices`, `web-design-guidelines`, `frontend-design`, `emil-design-eng`, `improve-animations` |
| **3D (Three.js)** | 18 `threejs-*` skills from [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills) ([license](THIRD_PARTY_NOTICES.md)) |
| **Backend** | `nestjs-best-practices` (NestJS only), `express-typescript` (Express.js only), `supabase-postgres-best-practices` (Postgres only), `api-design`, `auth-and-sessions`, `docker-and-ci` |
| **Product Management** | 72 skills from [phuryn/pm-skills](https://github.com/phuryn/pm-skills): discovery, strategy, execution, research, analytics, go-to-market, marketing ([license](THIRD_PARTY_NOTICES.md)) |
| **Docs, Meta & Hygiene** | `setup-project-rules`, `find-skills`, `writing-skills`, `create-readme`, `updating-docs`, `writing-commit-messages`, `humanizer` |

> [!NOTE]
> Additional community skills installed via `npx skills add` (such as `caveman`) are also available under `.agents/skills/`.

### Subagents (`agents/`)

| Agent | Responsibility |
| :--- | :--- |
| `coordinator` | Leads multi-agent plan execution across specialist subagents |
| `planner` | Produces task-level implementation plans from approved specs |
| `developer` | Implements planned backend/core tasks with TDD |
| `frontend-developer` | Two-stage UI workflow (approved mockup → implementation using `hallmark`, `scroll-craft`, `taste-skill`, `ui-skills`, and `ui-ux-pro-max`) |
| `test-runner` | Executes test suites and reports exact pass/fail output |
| `verifier` | Independently verifies acceptance criteria before completion |
| `code-reviewer` | Audits diffs for bugs, edge cases, and broken contracts |
| `security-reviewer` | Runs `security-review` against diffs without modifying files |
| `docs-writer` | Updates documentation to match implemented behavior |
| `api-architect` | Writes the API contract before endpoints are built |
| `database-reviewer` | Reviews schema, queries and migrations without editing |
| `devops` | Implements Docker, CI and deployment tasks |

---

## Integrated Plugins & MCP Servers

Superpowers is configured to leverage these companion plugins and MCP servers across harnesses:

- **Context & Docs:** `Context7` (up-to-date library/SDK docs), `Headroom` (context compression), `TokenEconomizer` (session cost & loop control)
- **Reasoning & Codebase Mapping:** `Sequential Thinking MCP`, `Understand-Anything` (interactive codebase knowledge graph)
- **Browser, Scraping & SEO:** `Chrome DevTools MCP`, `Firecrawl MCP` (optional, use first when scraping), `Claude SEO`
- **Orchestration & Tooling:** `Ruflo` (multi-agent swarms), `CLI-Anything` (7-phase software-to-CLI generator), `Ponytail` (Claude Code anti-bloat plugin), `Caveman` (on-demand terse output when explicitly requested)

---

## Verification & Tests

Run plugin-infrastructure tests from the repository root:

```bash
npm test
```
