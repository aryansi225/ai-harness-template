# Optional packs

Packs add a small, repo-specific structure after the project intent is known. They are documentation templates and input to `bootstrap/apply-pack.sh`; none is applied by the base harness.

Apply one from the template repository:

```bash
./bootstrap/apply-pack.sh coding /path/to/project
```

Available packs: `coding`, `learning`, `research`, `personal-app`, `writing`, and `inventory`. Applying a pack creates only missing paths and appends a marked, idempotent section to the target's `AGENTS.md`.
