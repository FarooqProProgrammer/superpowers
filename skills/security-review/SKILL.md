---
name: security-review
description: Use when a change touches user input, authentication, permissions, secrets, file paths, shell commands, queries or network calls, or when your human partner asks for a security check
---

# Security Review

Review the diff, plus the code that feeds it. Report findings; fix only when asked.

1. List where untrusted data enters (requests, files, env, third-party responses).
2. Follow each to where it is used: query, shell, file path, HTML, redirect, deserializer, log.
3. Check access control on every new or changed entry point: who may call it, and whose data can they reach?
4. Check for secrets in code, config, logs and error messages.
5. Check new dependencies: needed, maintained, spelled correctly.

For each finding give the file and line, the input that exploits it, what the attacker gets, and the fix. A concern with no concrete path is labelled "unconfirmed". If nothing is found, say what was checked and what was not.
