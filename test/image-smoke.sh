#!/usr/bin/env bash
set -Eeuo pipefail

cd /workspace
shellcheck .devcontainer/scripts/*.sh bootstrap/*.sh scripts/*.sh test/*.sh
/usr/local/bin/doctor.sh

tools=(
  fd gh git-lfs just tree unzip zip tar sudo less vim nano tmux yq shellcheck
  pre-commit pip pipx ruff pytest ipython pnpm tsx tsc sqlite3 pandoc pdftotext
  dot duckdb ipset iptables ip6tables
)

for tool in "${tools[@]}"; do
  command -v "${tool}" >/dev/null || {
    printf 'Missing required command: %s\n' "${tool}" >&2
    exit 1
  }
done

printf 'Image smoke test passed.\n'
