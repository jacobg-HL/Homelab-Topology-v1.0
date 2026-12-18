#!/usr/bin/env bash
# verify-connectivity.sh: quick health check of key homelab hosts.
# Run from a host on VLAN 10 or over WireGuard.  Usage: ./verify-connectivity.sh

set -u

# Set to your real first two octets (repo uses placeholders)
PREFIX="10.X"
GREEN='\033[0;32m'; RED='\033[0;31m'; NC='\033[0m'
pass=0; fail=0

# name|ip|tcp-port (0 = ping only)
HOSTS=(
  "OPNsense GW|${PREFIX}.10.1|443"
  "ISR4331|${PREFIX}.10.2|22"
  "C2960|${PREFIX}.10.3|22"
  "Proxmox VE|${PREFIX}.10.4|8006"
  "dc01 DNS|${PREFIX}.20.10|53"
  "dc01 LDAP|${PREFIX}.20.10|389"
  "lnx01 Portainer|${PREFIX}.30.10|9443"
  "lnx01 Uptime Kuma|${PREFIX}.30.10|3001"
  "Jellyfin|${PREFIX}.40.10|8096"
  "VLAN 50 GW|${PREFIX}.50.1|0"
  "VLAN 60 GW|${PREFIX}.60.1|0"
)

check_port() { timeout 2 bash -c "echo > /dev/tcp/$1/$2" 2>/dev/null; }

printf "%-20s %-16s %-6s %s\n" "HOST" "IP" "PORT" "RESULT"
printf '%.0s-' {1..55}; echo
for entry in "${HOSTS[@]}"; do
  IFS='|' read -r name ip port <<< "$entry"
  if [[ "$port" == "0" ]]; then
    ping -c1 -W2 "$ip" &>/dev/null && ok=1 || ok=0
  else
    check_port "$ip" "$port" && ok=1 || ok=0
  fi
  if [[ $ok -eq 1 ]]; then
    printf "%-20s %-16s %-6s ${GREEN}PASS${NC}\n" "$name" "$ip" "$port"; ((pass++))
  else
    printf "%-20s %-16s %-6s ${RED}FAIL${NC}\n" "$name" "$ip" "$port"; ((fail++))
  fi
done

echo
if command -v dig &>/dev/null; then
  if dig +short @${PREFIX}.20.10 dc01.lab.internal | grep -q ${PREFIX}.20.10; then
    echo -e "DNS lookup dc01.lab.internal: ${GREEN}PASS${NC}"; ((pass++))
  else
    echo -e "DNS lookup dc01.lab.internal: ${RED}FAIL${NC}"; ((fail++))
  fi
fi

echo "Passed: $pass   Failed: $fail"
[[ $fail -eq 0 ]]
