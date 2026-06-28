#!/usr/bin/env bash
set -uo pipefail

core_tools=(git node npm python uv rg jq)
optional_tools=(codex claude)
missing_core=0

printf 'AI Harness doctor\n'
printf 'Workspace: /workspace\n'
printf 'Current user: %s\n' "$(whoami)"
printf 'Current directory: %s\n' "$(pwd)"
printf 'Firewall mode: %s\n' "${AI_HARNESS_FIREWALL:-off}"
if [[ -r /run/ai-harness/firewall-status.json ]]; then
  printf 'Firewall enforcement: %s\n' "$(jq -r '.status' /run/ai-harness/firewall-status.json)"
else
  printf 'Firewall enforcement: unverified\n'
fi
printf 'Allowed domains: %s\n' "${AI_HARNESS_ALLOWED_DOMAINS:-(none)}"
printf '\nCore tools:\n'

for tool in "${core_tools[@]}"; do
  if command -v "${tool}" >/dev/null 2>&1; then
    printf '  [ok] '
    "${tool}" --version 2>&1 | head -n 1
  else
    printf '  [missing] %s\n' "${tool}"
    missing_core=1
  fi
done

printf '\nAgent tools:\n'
for tool in "${optional_tools[@]}"; do
  if command -v "${tool}" >/dev/null 2>&1; then
    printf '  [ok] '
    "${tool}" --version 2>&1 | head -n 1
  else
    printf '  [optional missing] %s\n' "${tool}"
  fi
done

exit "${missing_core}"
