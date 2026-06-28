# AGENTS.md

## Universal agent protocol

You are working inside this repository only.

### Before acting

- Inspect the repo structure before making changes.
- Read existing `README.md`, `PROJECT.md`, or relevant docs if present.
- Check `git status` before large or destructive changes.
- Prefer small, reviewable edits.
- Do not delete, rename, or overwrite important files without a clear reason.
- Do not install new dependencies unless they are necessary for the task.

### Scope

- Stay inside the repository workspace.
- Do not access host paths outside the mounted workspace.
- Do not request or expose secrets.
- Do not assume the repo type before inspecting it.

### When intent is unclear

- First summarize what the repo appears to be.
- Propose the smallest useful structure.
- Ask for confirmation only if the next action would be costly, destructive, or direction-setting.

### Work style

- Make changes incrementally.
- Prefer simple solutions over clever ones.
- Keep generated structure minimal.
- Explain important tradeoffs.
- Verify work with the smallest relevant check.

### Done means

- The requested change is implemented.
- Relevant checks were run or a reason is given for not running them.
- Any follow-up tasks are listed clearly.
