---
name: docker-and-ci
description: Use when writing or changing a Dockerfile, docker-compose file, CI or CD workflow, GitHub Actions, build pipeline or deployment script.
---

# Docker and CI

A pipeline is code that runs with your credentials. Keep it small, and make a bad release recoverable.

## Rules

| Topic | Rule |
|---|---|
| Image | Multi-stage, pinned major version, non-root user, `.dockerignore` excludes `.env*`, keys and `.git` |
| Secrets | Never in the image, build args, workflow file or logs |
| CI | Install from the lockfile; test before build; build before deploy |
| Permissions | `contents: read` by default; add more per job |
| Third-party actions | Pin to a full commit SHA |
| Release tag | The commit SHA, never only `latest` |

## Deploys must roll back

Record the running image before replacing it. If the new one fails its health check, start the old one again and fail the job.

```bash
previous=$(docker inspect -f '{{.Config.Image}}' api 2>/dev/null || true)
if ! start_and_wait_healthy "$IMAGE"; then
  [ -n "$previous" ] && start_and_wait_healthy "$previous"
  exit 1
fi
```

`start_and_wait_healthy` is your function: replace the container, then poll its health status with a time limit.

## Before calling it done

Build the image and run the tests locally where you can. Say plainly what was not run. Never deploy unless your human partner asked.
