---
name: auth-and-sessions
description: Use when adding or changing login, signup, logout, sessions, cookies, JWT or other tokens, password reset, OAuth or SSO, roles or permission checks.
---

# Auth and Sessions

Use the project's existing auth library or provider. Do not write password or token cryptography yourself.

## Defaults

| Topic | Default |
|---|---|
| Web login | Server-side session in an `HttpOnly`, `Secure`, `SameSite=Lax` cookie; no tokens in `localStorage` |
| Third-party sign-in | OpenID Connect through a maintained library |
| Passwords | argon2id |
| Session ID | New one at login; revoke all sessions on password change or reset |
| Reset and email links | Random 32 bytes, store only the hash, single use, 30 minutes |
| Cross-site requests | CSRF token or strict `Origin` check on state-changing requests |
| Abuse | Rate limit login, signup and reset by IP and by account |
| Permissions | Checked on the server, per record, deny by default |

## Before calling it done

Test that each of these fails: another user's record, a logged-out cookie, a reused or expired reset link, repeated wrong passwords. Responses must not reveal whether an account exists.

Run superpowers:security-review on the diff.
