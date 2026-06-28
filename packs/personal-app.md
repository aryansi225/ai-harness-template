# Personal app pack

## When to use it

Use this pack for a local tool or application designed primarily for one person or a small trusted group.

## Files and folders to add

<!-- pack-files:start -->
```text
PROJECT.md
product-spec.md
schema.md
src/
data/
docs/
```
<!-- pack-files:end -->

## Instructions to append to AGENTS.md

<!-- pack-agents:start -->
- Start with local-first design.
- Prefer simple storage first.
- Do not overbuild authentication, cloud sync, or complex infrastructure unless requested.
- Make data exportable.
<!-- pack-agents:end -->

## Initial tasks for the agent

1. Describe the user, core job, and smallest useful workflow in `product-spec.md`.
2. Propose the simplest durable data model in `schema.md`.
3. Identify an export format and a recovery path before implementation.
