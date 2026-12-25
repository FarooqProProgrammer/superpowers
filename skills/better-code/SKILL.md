---
name: better-code
description: Use when writing, refactoring, or reviewing production code across any language, before finalizing implementation
---

# Better Code

## Overview

Write code a senior engineer would approve without comments: correct first, concise, non-duplicative, and explicit about failures.

**Core principle:** Clean structure is cheaper than debugging clever or rushed shortcuts later.

## When to Use

**Use when:**
- Implementing new features, modules, or bug fixes
- Refactoring existing code or resolving review feedback
- Reviewing your own diff before declaring work complete

**When NOT to use:**
- Throwaway prototypes or spikes the user explicitly asked to keep quick-and-dirty

## Core Rules

1. **Eliminate duplication:** If two blocks share structure or normalization (e.g., trimming inputs in every handler), normalize once or extract one parameterized helper.
2. **Keep functions small with shallow nesting:** One clear responsibility per function; use early returns and guard clauses instead of nested `if/else` chains.
3. **Handle variants uniformly:** Replace `if/elif` or `switch` sprawl with a lookup table or shared code path. Guard dynamic key lookups (`Object.hasOwn` / `Map.get`) so inherited keys like `toString` cannot match.
4. **Fail loudly and log with context:** Never silently swallow errors or drop requested logging. Preserve original error causes, distinguish invalid input from transient failures, and log failures with actionable context.
5. **Guard boundaries and edge cases:** Escape/sanitize untrusted data at format boundaries (e.g., HTML, SQL, shell), validate inputs before acting, and keep edge-case guards when unifying variants.
6. **Reuse before reinventing:** Use the repository's existing helpers, types, and conventions.
7. **Comment *why*, not *what*:** Document non-obvious invariants or trade-offs; keep docstrings concise.

## Core Pattern

```typescript
// ❌ BAD: Repeated normalization, unguarded lookup, unescaped HTML, silent retry failure
const handler = HANDLERS[channel]; // 'toString' passes!
if (handler) {
  // each handler repeats payload.title.trim(), interpolates raw HTML, and swallows logs
}

// ✅ GOOD: Normalize once, guard lookup, escape at boundary, log failures
const handler = Object.hasOwn(HANDLERS, channel) ? HANDLERS[channel] : undefined;
if (!handler) return { ok: false, error: `Unsupported channel: ${channel}` };

const clean = { title: payload.title.trim(), body: payload.body.trim() };
if (!clean.title || !clean.body) return { ok: false, error: 'Title and body required.' };
```

## Pre-Finish Checklist

Before finalizing code:
- [ ] Normalized shared inputs once instead of repeating in each branch?
- [ ] Dynamic object lookups guarded against prototype keys (`Object.hasOwn` / `Map`)?
- [ ] Untrusted strings escaped/validated at HTML/SQL/shell boundaries?
- [ ] Errors logged with context and never silently swallowed?
- [ ] Functions short, flat (early returns), and free of copy-pasted blocks?

## Red Flags

| Thought | Reality |
|---------|---------|
| "I'll just copy this block once to ship faster" | Copy-paste diverges immediately. Parameterize it now. |
| "Error logging can wait until later" | Silent failures hide production bugs. Log with context now. |
| "It's internal data, no need to escape" | Boundary bugs start as "internal" strings. Escape at the boundary. |
| "One more `else if` is harmless" | Variant sprawl grows fast. Use a table or shared path. |
