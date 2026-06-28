#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  printf 'Usage: %s [--force] /path/to/target-project\n' "$(basename "$0")" >&2
}

force=0
target=""
for arg in "$@"; do
  case "${arg}" in
    --force) force=1 ;;
    -*) usage; exit 2 ;;
    *)
      if [[ -n ${target} ]]; then
        usage
        exit 2
      fi
      target=${arg}
      ;;
  esac
done

if [[ -z ${target} ]]; then
  usage
  exit 2
fi

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
mkdir -p "${target}"
target=$(cd "${target}" && pwd)

copy_file() {
  local source=$1
  local destination=$2

  mkdir -p "$(dirname "${destination}")"
  if [[ -e ${destination} && ${force} -ne 1 ]]; then
    printf 'skip  %s (already exists)\n' "${destination#"${target}"/}"
    return
  fi

  cp -p "${source}" "${destination}"
  printf 'copy  %s\n' "${destination#"${target}"/}"
}

while IFS= read -r -d '' source; do
  relative=${source#"${repo_root}"/}
  copy_file "${source}" "${target}/${relative}"
done < <(find "${repo_root}/.devcontainer" -type f -print0)

copy_file "${repo_root}/AGENTS.md" "${target}/AGENTS.md"
printf 'Harness installation complete: %s\n' "${target}"
