---
name: api-design
description: Use when designing, adding or changing an HTTP or REST API - endpoints, request and response shapes, status codes, errors, pagination or versioning - or when frontend and backend work must agree on a contract.
---

# API Design

An API is a contract other people build against. Write it down before building either side.

**An existing project's conventions win.** Read its routes first. Use these defaults only where it has none.

## Defaults

| Topic | Default |
|---|---|
| Paths | `/api/v1`, plural nouns, at most one level of nesting |
| Fields | `camelCase`, ISO 8601 UTC timestamps, IDs as strings |
| Lists | `?limit=&cursor=`; default 20, max 100; `{ "data": [], "page": { "nextCursor": null } }` |
| Errors | `application/problem+json` (RFC 9457) plus `code` and, for fields, `errors[]` |
| Create | `201` with `Location`; accept `Idempotency-Key` where a retry would duplicate |
| Delete | `204` |
| Hidden records | `404`, not `403` |
| Breaking change | New version. Adding optional fields is not breaking |

## The contract

For each endpoint: method and path, who may call it, request fields with limits, success response, error codes. Keep it in the spec so every builder reads the same one.

## Common mistakes

- Checking login but not ownership of the record.
- Returning the database row, including columns the caller must not see.
- Accepting unknown or server-owned fields (`role`, `ownerId`) from the request body.
