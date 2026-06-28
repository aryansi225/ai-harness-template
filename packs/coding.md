# Coding pack

## When to use it

Use this pack for software libraries, services, command-line tools, websites, and other code-first projects.

## Files and folders to add

<!-- pack-files:start -->
```text
PROJECT.md
ARCHITECTURE.md
TASKS.md
docs/
tests/
```
<!-- pack-files:end -->

## Instructions to append to AGENTS.md

<!-- pack-agents:start -->
- Identify the stack before changing code.
- Prefer existing conventions.
- Add or update tests when changing behavior.
- Run lint, typecheck, and test commands where available.
<!-- pack-agents:end -->

## Initial tasks for the agent

1. Summarize the stack, entry points, and existing development commands in `PROJECT.md`.
2. Record only confirmed architectural decisions in `ARCHITECTURE.md`.
3. Add the smallest useful build or verification task to `TASKS.md`.
