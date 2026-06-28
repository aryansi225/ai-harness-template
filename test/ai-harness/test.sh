#!/usr/bin/env bash
set -Eeuo pipefail

[[ $(whoami) == "vscode" ]]
[[ ${PWD} == "/workspace" ]]
command -v codex >/dev/null
command -v claude >/dev/null
command -v uv >/dev/null
command -v node >/dev/null
command -v python >/dev/null
/usr/local/bin/doctor.sh

printf 'OCI template smoke test passed.\n'
