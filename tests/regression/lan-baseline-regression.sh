#!/usr/bin/env bash
# lan-baseline-regression.sh - LAN baseline regression suite
#
# Run on: ubuntu01 (LAN, 10.10.10.20)
# Usage:  ./lan-baseline-regression.sh
# Exit:   0 if all tests pass, 1 if any test fails
#
# Positive tests verify required access.
# Negative tests verify prohibited access. Corroborate each negative result
# against the pfSense firewall log.

PASS=0; FAIL=0

check() {   # check <ID> <description> <command>
  if bash -c "$3" >/dev/null 2>&1; then
    printf "PASS  %-8s %s\n" "$1" "$2"; PASS=$((PASS+1))
  else
    printf "FAIL  %-8s %s\n" "$1" "$2"; FAIL=$((FAIL+1))
  fi
}

echo "=== Regression suite  $(hostname)  $(date '+%F %T %Z') ==="

# Positive tests (required access)
check NET-010  "Gateway fw01 answers"            "ping -c2 -W2 10.10.10.1"
check NET-022  "Has reserved IP 10.10.10.20"     "ip -4 addr show ens33 | grep -q '10.10.10.20/24'"
check NET-001  "fw01 GUI reachable from LAN"     "curl -sk -o /dev/null --max-time 5 https://10.10.10.1"
check NET-020  "External DNS via fw01"           '[ -n "$(dig +short +time=3 example.com @10.10.10.1)" ]'
check NET-023  "Internal name -> 10.10.10.20"    '[ "$(dig +short ubuntu01.lab.internal @10.10.10.1)" = "10.10.10.20" ]'
check NET-023r "Reverse 10.10.10.20 -> name"     '[ "$(dig +short -x 10.10.10.20 @10.10.10.1)" = "ubuntu01.lab.internal." ]'
check FW-001b  "Internet ping 8.8.8.8"           "ping -c2 -W2 8.8.8.8"
check FW-001d  "Internet HTTPS works"            "curl -s -o /dev/null --max-time 8 https://example.com"
check NET-021  "Time synced to fw01"             "chronyc -n sources | grep '^\^\*' | grep -q 10.10.10.1"

# Negative tests (prohibited access, enforced by FW-001)
check FW-001a  "Home router 192.168.1.1 BLOCKED"   "! ping -c2 -W2 192.168.1.1"
check FW-001e  "Home router web BLOCKED"           "! curl -s -o /dev/null --max-time 5 http://192.168.1.1"
check FW-001f  "VMware host 192.168.200.1 BLOCKED" "! ping -c2 -W2 192.168.200.1"

echo "=== Result: $PASS passed, $FAIL failed ==="
[ "$FAIL" -eq 0 ]
