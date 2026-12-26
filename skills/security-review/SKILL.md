---
name: security-review
description: Use when reviewing code, diffs, APIs, auth flows, or infrastructure for security vulnerabilities, or when dispatched as security-reviewer
---

# Security Review

## Overview

Perform a structured, evidence-based security audit of code, diffs, and configurations—mapping the attack surface, checking high-impact vulnerability classes, validating findings against real execution paths, and reporting exact fixes.

**Core principle:** Every finding must be grounded in observed code (file, line, and trigger path) and paired with a concrete remediation. Never invent vulnerabilities or generate weaponized exploit scripts.

## When to Use

**Use when:**
- Reviewing a diff or PR for security risks (dispatched via `security-reviewer`)
- Auditing authentication, authorization, input handling, file/network I/O, or secrets management
- Checking an application against OWASP Top 10 and business-logic flaws on authorized codebases

**When NOT to use:**
- Unauthorized external targets or requests to generate functional exploit payloads

## Workflow

### 1. Scope & Attack-Surface Mapping
- Identify entry points touched or exposed: HTTP routes, RPC/GraphQL endpoints, webhooks, CLI args, file uploads, background jobs, and third-party callbacks.
- Note trust boundaries (unauthenticated → authenticated → admin/tenant-scoped) and data sinks (DB queries, HTML/DOM, shell/exec, HTTP clients, filesystem).

### 2. Vulnerability Class Audit
Check each entry point and sink systematically:
- **Access Control & Auth (IDOR / BOLA / Privilege Escalation):** Missing ownership/tenant checks, role bypasses, weak JWT/session validation, CSRF on state-changing routes.
- **Injection & Boundary Safety:** SQL/NoSQL injection, command injection, path traversal, SSTI, XSS/unescaped HTML interpolation, prototype pollution.
- **SSRF & External Requests:** Unvalidated URLs passed to `fetch`/HTTP clients, redirect following to internal metadata/loopback IPs.
- **Secrets & Exposure:** Hardcoded keys/tokens, sensitive fields leaked in logs/errors/API responses, missing rate limits or replay protection on webhooks.
- **Business Logic & Race Conditions:** TOCTOU flaws, negative quantities/amounts, missing idempotency on payments or state transitions.

### 3. Validation Gate
Before reporting any issue, trace the full path from source to sink:
- Confirm no upstream middleware, schema validator, or ORM parameterization already blocks it.
- Discard theoretical guesses without a concrete code path.

### 4. Structured Report
Order findings **Critical → High → Medium → Low**. For each finding include:
1. **Location:** Exact file path and line range.
2. **Mechanism:** How untrusted input or missing checks reach the sink (conceptual impact, not weaponized payloads).
3. **Fix:** Minimal, idiomatic code or architectural remediation.

If no issues are found, state that clearly and list which surfaces were not checked.

## Red Flags

| Thought | Reality |
|---------|---------|
| "Auth middleware probably handles this route" | Verify the route actually uses the middleware and checks resource ownership. |
| "This internal helper only receives trusted data" | Trace all callers to confirm no untrusted input reaches it. |
| "I'll just list generic OWASP advice" | Report only verified findings with file, line, trigger path, and concrete fix. |
