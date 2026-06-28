#!/usr/bin/env bash
set -Eeuo pipefail

firewall_mode=${AI_HARNESS_FIREWALL:-off}

if [[ ${firewall_mode} == "strict" ]]; then
  sudo -n --preserve-env=AI_HARNESS_ALLOWED_DOMAINS /usr/local/bin/init-firewall.sh
fi

if sudo -n mkdir -p /home/vscode/.codex /home/vscode/.claude /home/vscode/.cache /commandhistory \
  && sudo -n chown -R vscode:vscode \
    /home/vscode/.codex /home/vscode/.claude /home/vscode/.cache /commandhistory; then
  touch /commandhistory/.zsh_history /commandhistory/.bash_history
else
  printf 'Warning: could not initialize one or more persistent directories.\n' >&2
fi

printf '\nAI Harness ready\n'
printf '  Workspace: /workspace\n'
printf '  User: %s\n' "$(whoami)"
if [[ ${firewall_mode} == "strict" ]]; then
  printf '  Firewall: strict (verified)\n\n'
else
  printf '  Firewall: off\n\n'
fi

/usr/local/bin/doctor.sh || printf 'Doctor found missing core tools; see the report above.\n' >&2
exit 0
