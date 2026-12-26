# Claude Code Tool Notes

Claude Code is the reference harness: skills speak its vocabulary
(`Agent` for a subagent dispatch, todos, `Skill`). These notes cover the
one place Claude Code can run a plan cheaper than the skills' default
shape. It is opt-in by your human partner and changes nothing the skills
require.

## Cheaper orchestration for subagent-driven development

The controller session is the most expensive seat in a
superpowers:subagent-driven-development run: it reads every dispatch
result and every report, and it usually runs on the session's most
capable model. Claude Code supports nested subagents (three layers below
the main conversation by default; `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH`
adjusts it), so the whole loop can run one layer down.

When your human partner asks for it — or has said the session model is
too expensive to spend on coordination — dispatch ONE orchestrator
subagent on a mid-tier model with the plan path and the instruction to
use superpowers:subagent-driven-development end to end. The orchestrator
dispatches its own implementers and reviewers per that skill's Model
Selection; the workspace and ledger live on disk, so nothing is lost to
the extra layer. Its final message must carry the "Rulings I made" and
"Deferred minors" lists verbatim — those lists are how the decisions
reach your human partner, and you relay them, not summarize them.

Do this only for a whole plan. Nesting a single task's dispatch buys
nothing and adds a seat.

## Required Claude Code Plugins: Ponytail, Claude SEO, Understand-Anything, Ruflo, Headroom, CLI-Anything, Chrome DevTools MCP, TokenEconomizer & Sequential Thinking MCP

When running on Claude Code, **always** ensure these plugins are installed in your harness:

1. **[Ponytail](https://github.com/DietrichGebert/ponytail)** (prevents over-engineering and keeps changes minimal):
   ```bash
   /plugin marketplace add DietrichGebert/ponytail
   /plugin install ponytail@ponytail
   ```
2. **[Claude SEO](https://github.com/AgriciDaniel/claude-seo)** (technical SEO, Schema.org, E-E-A-T, GEO/AEO, and `llms.txt` audits):
   ```bash
   /plugin marketplace add AgriciDaniel/claude-seo
   /plugin install claude-seo@agricidaniel-claude-seo
   ```
3. **[Understand-Anything](https://github.com/KnowifyLab/Understand-Anything)** (interactive codebase knowledge graph for architecture exploration & onboarding via `/understand` and `/understand-chat`):
   ```bash
   /plugin marketplace add KnowifyLab/Understand-Anything
   /plugin install understand-anything
   ```
4. **[Ruflo](https://github.com/ruvnet/ruflo)** (multi-agent swarms, vector memory, and background orchestration):
   ```bash
   /plugin marketplace add ruvnet/ruflo
   /plugin install ruflo-core@ruflo
   /plugin install ruflo-swarm@ruflo
   /plugin install ruflo-autopilot@ruflo
   ```
5. **[Headroom](https://github.com/headroomlabs-ai/headroom)** (default context compression across harnesses via wrapper, MCP, or proxy):
   ```bash
   uv tool install "headroom-ai[all]"
   headroom wrap claude   # or: headroom mcp install / headroom proxy --port 8787
   ```
6. **[CLI-Anything](https://github.com/HKUDS/CLI-Anything)** (turns GUI/software codebases into agent-native Click CLIs with stateful REPL, JSON output, and pytest suites via a 7-phase pipeline: Analyze → Design → Implement → Plan Tests → Write Tests → Document → Publish):
   ```bash
   /plugin marketplace add HKUDS/CLI-Anything
   /plugin install cli-anything
   /reload-plugins
   ```
7. **[Chrome DevTools MCP](https://github.com/ChromeDevTools/chrome-devtools-mcp)** (live browser debugging, DOM/console/network inspection, and performance traces):
   ```bash
   claude mcp add chrome-devtools --scope user npx chrome-devtools-mcp@latest
   # or as plugin:
   /plugin marketplace add ChromeDevTools/chrome-devtools-mcp
   /plugin install chrome-devtools-mcp@chrome-devtools-plugins
   ```
8. **[TokenEconomizer](https://github.com/microsoft/TokenEconomizer)** (experience-driven cost control via micro-skills, tool pruning, and failure-loop intervention across Claude Code, Codex, Copilot CLI, and Pi; requires Python 3.10+):
   ```bash
   git clone https://github.com/microsoft/TokenEconomizer.git
   claude plugin marketplace add "$PWD/TokenEconomizer"
   claude plugin install tokeneconomizer@tokeneconomizer
   ```
9. **[Sequential Thinking MCP](https://mcp.directory/servers/sequential-thinking)** (structured step-by-step reasoning, hypothesis branching, and thought revision for complex problems):
   ```bash
   claude mcp add sequential-thinking --scope user npx -y @modelcontextprotocol/server-sequential-thinking
   ```

## Optional On-Demand Claude Code Plugins: Caveman & Firecrawl MCP

1. **[Caveman](https://github.com/JuliusBrussee/caveman)** — token-compressed responses, activated **only when the user explicitly asks** (e.g., `/caveman`, `/ultracave`, or requesting caveman/terse mode):
   ```bash
   /plugin marketplace add JuliusBrussee/caveman
   /plugin install caveman@caveman
   ```
2. **[Firecrawl MCP](https://mcp.firecrawl.dev/)** — optional web scraping/crawling/Markdown extraction server; **use first** when connected for web scraping tasks:
   ```bash
   claude mcp add --web firecrawl https://mcp.firecrawl.dev/v2/mcp-search
   # or local stdio with FIRECRAWL_API_KEY: npx -y firecrawl-mcp@latest
   ```
