#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  printf 'Usage: %s PACK /path/to/target-project\n' "$(basename "$0")" >&2
}

if [[ $# -ne 2 ]]; then
  usage
  exit 2
fi

pack_name=$1
target=$2
if [[ ! ${pack_name} =~ ^[a-z0-9-]+$ ]]; then
  printf 'Invalid pack name: %s\n' "${pack_name}" >&2
  exit 2
fi

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
pack_file="${repo_root}/packs/${pack_name}.md"

if [[ ! -f ${pack_file} ]]; then
  printf 'Unknown pack: %s\nAvailable packs:\n' "${pack_name}" >&2
  find "${repo_root}/packs" -maxdepth 1 -name '*.md' ! -name README.md \
    -exec basename {} .md \; | sort | sed 's/^/  - /' >&2
  exit 2
fi

mkdir -p "${target}"
target=$(cd "${target}" && pwd)

extract_section() {
  local section=$1
  awk -v start="<!-- ${section}:start -->" -v end="<!-- ${section}:end -->" '
    $0 == start { copying = 1; next }
    $0 == end { copying = 0 }
    copying && $0 !~ /^```/ { print }
  ' "${pack_file}"
}

while IFS= read -r item; do
  [[ -n ${item} ]] || continue
  if [[ ${item} == */ ]]; then
    path="${target}/${item%/}"
    if [[ -d ${path} ]]; then
      printf 'skip  %s (already exists)\n' "${item}"
    else
      mkdir -p "${path}"
      printf 'mkdir %s\n' "${item}"
    fi
  else
    path="${target}/${item}"
    if [[ -e ${path} ]]; then
      printf 'skip  %s (already exists)\n' "${item}"
    else
      mkdir -p "$(dirname "${path}")"
      touch "${path}"
      printf 'touch %s\n' "${item}"
    fi
  fi
done < <(extract_section pack-files)

agents_file="${target}/AGENTS.md"
marker="<!-- AI-HARNESS-PACK:${pack_name}:START -->"
if [[ -f ${agents_file} ]] && grep -Fq "${marker}" "${agents_file}"; then
  printf 'skip  AGENTS.md guidance (already applied)\n'
else
  if [[ ! -e ${agents_file} ]]; then
    printf '# AGENTS.md\n' > "${agents_file}"
    printf 'touch AGENTS.md\n'
  fi
  {
    printf '\n%s\n' "${marker}"
    printf '## Optional pack: %s\n\n' "${pack_name}"
    extract_section pack-agents
    printf '<!-- AI-HARNESS-PACK:%s:END -->\n' "${pack_name}"
  } >> "${agents_file}"
  printf 'append AGENTS.md guidance\n'
fi

printf 'Applied the %s pack to %s\n' "${pack_name}" "${target}"
