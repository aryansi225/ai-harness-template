#!/usr/bin/env bash
set -Eeuo pipefail

export AI_HARNESS_ALLOWED_DOMAINS=${AI_HARNESS_ALLOWED_DOMAINS:-example.com}

sudo --preserve-env=AI_HARNESS_ALLOWED_DOMAINS /usr/local/bin/init-firewall.sh
sudo --preserve-env=AI_HARNESS_ALLOWED_DOMAINS /usr/local/bin/init-firewall.sh

curl -4fsS --connect-timeout 5 --max-time 10 https://example.com >/dev/null

jump_count=$(sudo iptables -S OUTPUT | grep -c -- '-j AI_HARNESS_EGRESS')
[[ ${jump_count} -eq 1 ]]
sudo iptables -C AI_HARNESS_EGRESS -j REJECT
sudo ip6tables -C AI_HARNESS_EGRESS_V6 -j REJECT
sudo ipset list ai_harness_allowed >/dev/null

[[ $(jq -r '.status' /run/ai-harness/firewall-status.json) == "verified" ]]
[[ $(jq -r '.ipv6' /run/ai-harness/firewall-status.json) == "blocked-except-loopback" ]]

if curl -4fsS --noproxy '*' --connect-timeout 3 --max-time 3 \
  https://example.net >/dev/null 2>&1; then
  printf 'Unexpected access to an unlisted domain.\n' >&2
  exit 1
fi

printf 'Firewall allow, deny, IPv6, state, and idempotency tests passed.\n'
