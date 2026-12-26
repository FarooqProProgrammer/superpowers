---
name: writing-commit-messages
description: Use when writing a commit message or a pull request title and description
---

# Writing Commit Messages

Read the actual diff first (`git diff --staged`, or the branch against its base). Describe what it does, not what you remember doing.

- Follow the repository's existing style (`git log`) and pull request template.
- Subject: imperative, about 70 characters or fewer, naming the effect.
- Body: why the change is needed, then anything a reviewer would not guess from the diff.
- Claim only what you verified. Name tests you ran; say so if you ran none.
- Unrelated changes belong in separate commits.
