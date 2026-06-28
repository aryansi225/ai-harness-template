#!/usr/bin/env bash
set -Eeuo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
destination="${repo_root}/src/ai-harness"
check_only=0

if [[ ${1:-} == "--check" ]]; then
  check_only=1
elif [[ $# -ne 0 ]]; then
  printf 'Usage: %s [--check]\n' "$(basename "$0")" >&2
  exit 2
fi

files=(
  AGENTS.md
  .devcontainer/Dockerfile
  .devcontainer/devcontainer.json
  .devcontainer/scripts/init-firewall.sh
  .devcontainer/scripts/post-start.sh
  .devcontainer/scripts/doctor.sh
)

for relative in "${files[@]}"; do
  source_file="${repo_root}/${relative}"
  destination_file="${destination}/${relative}"
  if ((check_only)); then
    if [[ ! -f ${destination_file} ]] || ! cmp -s "${source_file}" "${destination_file}"; then
      printf 'Template copy is out of sync: %s\n' "${relative}" >&2
      exit 1
    fi
  else
    mkdir -p "$(dirname "${destination_file}")"
    cp -p "${source_file}" "${destination_file}"
    printf 'sync  src/ai-harness/%s\n' "${relative}"
  fi
done

if ((check_only)); then
  printf 'OCI template files match the root harness.\n'
fi
