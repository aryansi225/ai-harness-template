# Inventory pack

## When to use it

Use this pack for wardrobes, books, movies, gear, bucket lists, certificates, wishlists, and other personal collections.

## Files and folders to add

<!-- pack-files:start -->
```text
PROJECT.md
schema.md
items/
views/
decisions.md
wishlist.md
```
<!-- pack-files:end -->

## Instructions to append to AGENTS.md

<!-- pack-agents:start -->
- Treat data as structured inventory.
- Keep the schema simple.
- Support tags, status, priority, cost, and notes.
- Make it easy to export to CSV or JSON later.
<!-- pack-agents:end -->

## Initial tasks for the agent

1. Define the collection's purpose and key decisions in `PROJECT.md`.
2. Propose a minimal record format in `schema.md` using only fields that serve those decisions.
3. Add one representative item and one useful view before expanding the schema.
