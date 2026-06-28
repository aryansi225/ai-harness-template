#!/usr/bin/env bash
set -Eeuo pipefail

readonly IPV4_CHAIN="AI_HARNESS_EGRESS"
readonly IPV6_CHAIN="AI_HARNESS_EGRESS_V6"
readonly LIVE_IPSET="ai_harness_allowed"
readonly NEXT_IPSET="ai_harness_allowed_next"
readonly STATE_DIR="/run/ai-harness"
readonly STATE_FILE="${STATE_DIR}/firewall-status.json"

if [[ ${EUID} -ne 0 ]]; then
  exec sudo --preserve-env=AI_HARNESS_ALLOWED_DOMAINS "${BASH_SOURCE[0]}" "$@"
fi

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

cleanup() {
  ipset destroy "${NEXT_IPSET}" 2>/dev/null || true
}
trap cleanup EXIT

allowlist=${AI_HARNESS_ALLOWED_DOMAINS:-}
allowlist=${allowlist//,/ }

declare -a domains=()
declare -A seen_domains=()
declare -A seen_ips=()
resolved_ip_count=0
github_range_count=0

ipset destroy "${NEXT_IPSET}" 2>/dev/null || true
ipset create "${NEXT_IPSET}" hash:net family inet

for domain in ${allowlist}; do
  domain=${domain,,}
  if [[ ! ${domain} =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$ || ${domain} == *..* ]]; then
    fail "Invalid allowlist domain: ${domain}"
  fi
  if [[ -n ${seen_domains[${domain}]+present} ]]; then
    continue
  fi

  seen_domains[${domain}]=1
  domains+=("${domain}")

  mapfile -t domain_ips < <(
    getent ahostsv4 "${domain}" 2>/dev/null \
      | awk '{print $1}' \
      | sort -u
  )
  ((${#domain_ips[@]} > 0)) || fail "Could not resolve allowlisted domain: ${domain}"

  for ip in "${domain_ips[@]}"; do
    [[ ${ip} =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] \
      || fail "Resolver returned an invalid IPv4 address for ${domain}: ${ip}"
    ipset add "${NEXT_IPSET}" "${ip}" -exist
    if [[ -z ${seen_ips[${ip}]+present} ]]; then
      seen_ips[${ip}]=1
      ((resolved_ip_count += 1))
    fi
  done
done

# GitHub publishes authoritative service CIDRs. DNS answers remain in the set as
# well because raw content and object storage can use separate CDN addresses.
if [[ -n ${seen_domains[github.com]+present} || -n ${seen_domains[api.github.com]+present} ]]; then
  if github_meta=$(curl -4fsS --connect-timeout 5 --max-time 15 https://api.github.com/meta 2>/dev/null) \
    && jq -e '(.web | type) == "array" and (.api | type) == "array" and (.git | type) == "array"' \
      <<<"${github_meta}" >/dev/null; then
    mapfile -t github_ranges < <(
      jq -r '[.web, .api, .git] | add | unique[]' <<<"${github_meta}"
    )
    for range in "${github_ranges[@]}"; do
      [[ ${range} == *:* ]] && continue
      if ipset add "${NEXT_IPSET}" "${range}" -exist 2>/dev/null; then
        ((github_range_count += 1))
      else
        fail "GitHub metadata contained an invalid IPv4 CIDR: ${range}"
      fi
    done
  else
    printf 'Warning: GitHub service CIDRs were unavailable; using verified DNS results.\n' >&2
  fi
fi

ipset create "${LIVE_IPSET}" hash:net family inet -exist
ipset swap "${NEXT_IPSET}" "${LIVE_IPSET}"
ipset destroy "${NEXT_IPSET}"
trap - EXIT

iptables -w -N "${IPV4_CHAIN}" 2>/dev/null || true
iptables -w -F "${IPV4_CHAIN}"
iptables -w -A "${IPV4_CHAIN}" -o lo -j RETURN
iptables -w -A "${IPV4_CHAIN}" -m conntrack --ctstate ESTABLISHED,RELATED -j RETURN
iptables -w -A "${IPV4_CHAIN}" -p udp --dport 53 -j RETURN
iptables -w -A "${IPV4_CHAIN}" -p tcp --dport 53 -j RETURN
iptables -w -A "${IPV4_CHAIN}" \
  -m set --match-set "${LIVE_IPSET}" dst \
  -p tcp -m multiport --dports 80,443 \
  -j RETURN
iptables -w -A "${IPV4_CHAIN}" -j REJECT

while iptables -w -C OUTPUT -j "${IPV4_CHAIN}" 2>/dev/null; do
  iptables -w -D OUTPUT -j "${IPV4_CHAIN}"
done
iptables -w -I OUTPUT 1 -j "${IPV4_CHAIN}"

command -v ip6tables >/dev/null 2>&1 || fail "ip6tables is required in strict mode"
ip6tables -w -N "${IPV6_CHAIN}" 2>/dev/null || true
ip6tables -w -F "${IPV6_CHAIN}"
ip6tables -w -A "${IPV6_CHAIN}" -o lo -j RETURN
ip6tables -w -A "${IPV6_CHAIN}" -j REJECT
while ip6tables -w -C OUTPUT -j "${IPV6_CHAIN}" 2>/dev/null; do
  ip6tables -w -D OUTPUT -j "${IPV6_CHAIN}"
done
ip6tables -w -I OUTPUT 1 -j "${IPV6_CHAIN}"

iptables -w -C OUTPUT -j "${IPV4_CHAIN}" 2>/dev/null \
  || fail "IPv4 OUTPUT chain is not attached"
iptables -w -C "${IPV4_CHAIN}" -j REJECT 2>/dev/null \
  || fail "IPv4 default-deny rule is missing"
ip6tables -w -C OUTPUT -j "${IPV6_CHAIN}" 2>/dev/null \
  || fail "IPv6 OUTPUT chain is not attached"
ip6tables -w -C "${IPV6_CHAIN}" -j REJECT 2>/dev/null \
  || fail "IPv6 default-deny rule is missing"

blocked_probe=""
for candidate in example.com example.net example.org; do
  if [[ -z ${seen_domains[${candidate}]+present} ]]; then
    blocked_probe=${candidate}
    break
  fi
done
if [[ -n ${blocked_probe} ]] \
  && curl -4fsS --noproxy '*' --connect-timeout 5 --max-time 5 \
    "https://${blocked_probe}" >/dev/null 2>&1; then
  fail "Firewall verification failed: reached unlisted domain ${blocked_probe}"
fi

mkdir -p "${STATE_DIR}"
domain_string=$(printf '%s ' "${domains[@]}")
jq -n \
  --arg status verified \
  --arg mode strict \
  --arg domains "${domain_string% }" \
  --argjson resolved_ipv4 "${resolved_ip_count}" \
  --argjson github_cidrs "${github_range_count}" \
  '{
    status: $status,
    mode: $mode,
    allowed_domains: ($domains | split(" ") | map(select(length > 0))),
    resolved_ipv4: $resolved_ipv4,
    github_cidrs: $github_cidrs,
    ipv6: "blocked-except-loopback"
  }' > "${STATE_FILE}"
chmod 0444 "${STATE_FILE}"

printf 'AI Harness firewall enabled and verified (default-deny outbound).\n'
printf 'Allowed domains:\n'
if ((${#domains[@]} == 0)); then
  printf '  (none)\n'
else
  for domain in "${domains[@]}"; do
    printf '  - %s\n' "${domain}"
  done
fi
printf 'Resolved IPv4 destinations: %s\n' "${resolved_ip_count}"
printf 'GitHub service CIDRs: %s\n' "${github_range_count}"
printf 'IPv6 outbound: blocked (except loopback)\n'
printf 'Effective state: %s\n' "${STATE_FILE}"
