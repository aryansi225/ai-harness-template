# AI Harness Template

## What this is

A reusable devcontainer and minimal agent protocol for running Codex, Claude Code, and other AI harnesses inside an isolated project workspace. It gives a new repository a consistent toolchain and practical containment without deciding what kind of project the repository must become.

## What this is not

- Not a full project scaffold.
- Not a Life OS.
- Not a NotebookLM clone.
- Not a perfect security boundary.
- Not a replacement for human review.

## Why this exists

Every future project should be able to start with a safe, reproducible AI-agent environment without overcommitting to a repository structure before the project intent is known.

## Design

The template has four layers:

1. **Base environment:** a non-root devcontainer with general development, data, document, Python, and JavaScript tools.
2. **Agent tools:** configurable installations of the Codex and Claude Code CLIs, with persistent container-owned configuration volumes.
3. **Minimal universal agent protocol:** a short [`AGENTS.md`](AGENTS.md) that establishes safe, repo-local working behavior.
4. **Optional packs:** small structures for coding, learning, research, personal apps, writing, and inventories. Packs are never applied automatically.

## Quick start

1. Clone this repository.
2. Open it in VS Code or Cursor with the Dev Containers extension installed.
3. Choose **Reopen in Container**.
4. Run `.devcontainer/scripts/doctor.sh`.
5. Log in to Codex and Claude Code inside the container if needed.

The project is mounted at `/workspace`, and day-to-day commands run as the non-root `vscode` user.

Strict firewall initialization is part of startup. If its policy cannot be installed and verified, the devcontainer startup task fails instead of silently continuing with unrestricted network access.

## Use in another repo

Run the installer from this template checkout:

```bash
./bootstrap/install.sh /path/to/my-project
```

It copies `.devcontainer/` and `AGENTS.md`. Existing files are reported and left untouched. To intentionally replace files with the template versions:

```bash
./bootstrap/install.sh --force /path/to/my-project
```

The Docker build context is limited to `.devcontainer/`; project source, untracked files, and repository secrets are not sent to the image builder.

## Use as an OCI Dev Container Template

Published releases can be applied with the Dev Container CLI:

```bash
devcontainer templates apply \
  --workspace-folder /path/to/my-project \
  --template-id ghcr.io/OWNER/ai-harness-template/ai-harness:latest
```

Replace `OWNER` with the GitHub owner after publishing. The release workflow packages the canonical root `.devcontainer/` and `AGENTS.md`, so OCI installs and direct installs use the same files.

## Apply an optional pack

Apply a pack only after the repository's purpose is clear:

```bash
./bootstrap/apply-pack.sh learning /path/to/my-project
```

Other pack names are `coding`, `research`, `personal-app`, `writing`, and `inventory`. See [`packs/README.md`](packs/README.md) for details. The script creates only missing files and folders, then appends a clearly marked section to `AGENTS.md`. It is safe to run again.

## Included tools

The image includes common shell and Git utilities; Python with pip, pipx, uv, Ruff, pytest, IPython, and pre-commit; Node.js with npm, pnpm, TypeScript, and tsx; and the SQLite and DuckDB CLIs, Pandoc, Poppler, and Graphviz. Jupyter, ImageMagick, ffmpeg, and Yarn are intentionally left as project-level opt-ins to keep the base image smaller.

## Security notes

- The selected repository is the only host path mounted into the container, at `/workspace`.
- Tools run inside the container as the non-root `vscode` user.
- Outbound IPv4 is default-denied in strict mode except for loopback, DNS, and HTTP/HTTPS to an atomic IP set built from allowed domains. GitHub's published service CIDRs supplement verified DNS results. Outbound IPv6 is blocked except for loopback.
- Codex configuration, Claude configuration, caches, and shell history live in Docker named volumes—not host-directory mounts.
- Host paths such as `~/.ssh`, cloud-provider configuration, the full `~/.config`, and external `.env` files are deliberately not mounted.
- Do not put long-lived secrets in the repository. Prefer short-lived or repository-scoped credentials where possible.

This is practical containment, not a formal security boundary. Anything available inside the container can potentially be read by a tool running there. IP-based domain filtering cannot distinguish two hostnames on a shared address; CDNs, DNS changes, Docker privileges, and software vulnerabilities also limit what it can guarantee. Review agent actions and sensitive inputs accordingly.

VS Code, Cursor, and Codespaces add a separate IDE control plane for extension RPC, port forwarding, browser callbacks, and editor-managed operations. The iptables policy constrains ordinary container network traffic, not every IDE-mediated capability. Treat the editor and installed extensions as trusted host-side code; use a plain CLI container or a stronger VM boundary for the most sensitive work.

The `NET_ADMIN` and `NET_RAW` capabilities are added solely so the startup script can configure the egress firewall. Do not add broader privileges unless a project genuinely requires them.

## Customizing allowed domains

The space- or comma-separated `AI_HARNESS_ALLOWED_DOMAINS` value in [`.devcontainer/devcontainer.json`](.devcontainer/devcontainer.json) controls the allowlist. Its default is limited to OpenAI, Anthropic, GitHub, npm, Python package, and Debian package endpoints used by the environment.

Edit that environment variable when a project needs another service, then restart the container so the firewall resolves the updated list and atomically replaces its IP set. Every configured domain must resolve; an invalid or unresolved entry stops strict startup. A package host and its download or CDN host may need separate entries. Avoid wildcards: the script accepts explicit domain names only.

Set `AI_HARNESS_FIREWALL` to `off` only when unrestricted egress is an intentional choice. Successful strict startup writes a read-only effective-policy summary to `/run/ai-harness/firewall-status.json`; `doctor.sh` reports whether enforcement was verified.

## Customizing tool versions

The image exposes these Docker build arguments in [`.devcontainer/devcontainer.json`](.devcontainer/devcontainer.json):

```text
PYTHON_VERSION=3.12
PYTHON_IMAGE_DIGEST=sha256:...
NODE_VERSION=22
CODEX_VERSION=latest
CLAUDE_CODE_VERSION=latest
PNPM_VERSION=latest
```

The Microsoft Python base image is pinned by digest. When changing `PYTHON_VERSION`, update `PYTHON_IMAGE_DIGEST` to the matching multi-architecture manifest digest. `latest` keeps agent and pnpm tooling current but makes rebuilds less reproducible; replace those values with published npm versions when stability matters. `NODE_VERSION` selects a NodeSource major release.

Renovate is configured for a weekly dependency window, a seven-day release-age buffer, grouped container-tool updates, base-image digest refreshes, and immutable GitHub Action references. Dependabot provides a second check for GitHub Actions. Rebuild after accepting version changes.

## Persistent state

Docker named volumes retain these paths across rebuilds:

```text
/home/vscode/.codex
/home/vscode/.claude
/home/vscode/.cache
/commandhistory
```

Volume names use `${devcontainerId}`, keeping state isolated between projects while preserving it across rebuilds of the same devcontainer. Removing the volumes signs tools out and clears their container-local state.

## Maintenance and verification

Run the local checks with:

```bash
./scripts/sync-template.sh --check
./test/bootstrap.sh
docker build -t ai-harness-template-test -f .devcontainer/Dockerfile .devcontainer
```

GitHub Actions additionally runs ShellCheck, `doctor.sh`, the complete tool audit, and firewall allow/deny, IPv6, state, and idempotency tests. When canonical root harness files change, run `./scripts/sync-template.sh` and commit the synchronized OCI template copies. Publishing a `v*` tag or manually dispatching the release workflow publishes `src/ai-harness` to GHCR. Keep the manifest's semantic version in sync with the intended release.

## Troubleshooting

**Codex or Claude says it is not logged in**  
Run the CLI's login flow inside the container. Credentials are not copied from the host. Confirm the relevant authentication domains are allowed.

**A package install is blocked**  
Find every hostname used by the registry and its download CDN, add only those domains to `AI_HARNESS_ALLOWED_DOMAINS`, and restart the container. Strict filtering occurs after the image build, so rebuilding alone does not update a running firewall.

**GitHub authentication is missing**  
Run `gh auth login` inside the container. HTTPS access is supported by default; SSH-based Git access is not enabled because host SSH keys are not mounted and outbound SSH is not allowed.

**A tool version did not change**  
After changing build arguments or the Dockerfile, use **Dev Containers: Rebuild Container** rather than merely restarting it.

**Startup reports that firewall initialization failed**  
Strict startup now stops rather than opening an unrestricted session. Confirm the container was launched with both `NET_ADMIN` and `NET_RAW`, verify every allowlisted domain resolves, then run `sudo --preserve-env=AI_HARNESS_ALLOWED_DOMAINS /usr/local/bin/init-firewall.sh` and inspect its error. Do not disable strict mode merely to dismiss the failure.

**Something else looks wrong**  
Run `.devcontainer/scripts/doctor.sh` from `/workspace`. Missing core tools produce a nonzero exit status; missing agent CLIs are reported without failing the check.
