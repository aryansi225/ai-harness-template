# AI Harness

The project is mounted at `/workspace` and runs as the non-root `vscode` user. Codex and Claude configuration, caches, and command history use project-specific Docker volumes.

Strict outbound filtering is enabled by default. Edit `AI_HARNESS_ALLOWED_DOMAINS` in `.devcontainer/devcontainer.json` before rebuilding when the project needs additional services.

After the container starts, run:

```bash
.devcontainer/scripts/doctor.sh
```

See the source repository README for the security model, optional packs, version pinning, and troubleshooting guidance.
