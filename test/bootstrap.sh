#!/usr/bin/env bash
set -Eeuo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
test_root=$(mktemp -d "${TMPDIR:-/tmp}/ai-harness-bootstrap.XXXXXX")

preserve_target="${test_root}/preserve"
mkdir -p "${preserve_target}/.devcontainer"
printf 'keep me\n' > "${preserve_target}/AGENTS.md"
printf 'custom\n' > "${preserve_target}/.devcontainer/devcontainer.json"

"${repo_root}/bootstrap/install.sh" "${preserve_target}" >/dev/null
[[ $(<"${preserve_target}/AGENTS.md") == "keep me" ]]
[[ $(<"${preserve_target}/.devcontainer/devcontainer.json") == "custom" ]]
[[ -x "${preserve_target}/.devcontainer/scripts/doctor.sh" ]]

for pack in coding learning research personal-app writing inventory; do
  target="${test_root}/${pack}"
  "${repo_root}/bootstrap/apply-pack.sh" "${pack}" "${target}" >/dev/null
  "${repo_root}/bootstrap/apply-pack.sh" "${pack}" "${target}" >/dev/null
  [[ -f "${target}/AGENTS.md" ]]
  [[ $(grep -c "AI-HARNESS-PACK:${pack}:START" "${target}/AGENTS.md") -eq 1 ]]
done

force_target="${test_root}/force"
mkdir -p "${force_target}"
printf 'replace me\n' > "${force_target}/AGENTS.md"
"${repo_root}/bootstrap/install.sh" --force "${force_target}" >/dev/null
cmp -s "${repo_root}/AGENTS.md" "${force_target}/AGENTS.md"

printf 'Bootstrap and all optional packs passed.\n'
