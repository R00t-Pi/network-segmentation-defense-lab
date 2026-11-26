# Test Plan

## 1. Approach

Each control is validated with a positive test (required access is permitted) and, where applicable, a negative test (prohibited access is denied). Negative results are corroborated against the firewall log, so that a failure for an unrelated reason, such as an offline destination, is not recorded as a pass. Test cases are rerun as a regression suite after every configuration change.

| Category | Prefix | Scope |
|---|---|---|
| Preflight | PRE | Host and media validation |
| Network services | NET | Addressing, DNS, NTP, routing, NAT, management access |
| Firewall policy | FW | Rule enforcement. Suffix a = negative, b = positive, c = log evidence. |
| Detection | DET | IDS/IPS alerting (Phase 5) |
| Recovery | REC | Backup and restore (Phase 7) |

## 2. Test Cases

### 2.1 Phase 0: Host Preparation

| ID | Objective | Procedure | Expected result | Status | Evidence |
|---|---|---|---|---|---|
| PRE-001 | Installer integrity | SHA-256 of the installer compared with the vendor checksum | Hashes match | Pass | [Image](../evidence/00-host-preparation/01-pre-001-installer-hash-and-host-ipconfig.png) |
| PRE-002 | No address overlap | `route print -4` on the host | No routes in 10.10.0.0/16 | Pass | [Image](../evidence/00-host-preparation/02-pre-002-host-ipv4-route-table.png) |

### 2.2 Phase 1: Firewall Deployment

| ID | Objective | Procedure | Expected result | Status | Evidence |
|---|---|---|---|---|---|
| PRE-003 | Host not attached to the LAN segment | VMnet10 settings, host `ipconfig` | No host adapter on VMnet10 | Pass | [Image](../evidence/01-firewall-deployment/01-pre-003-vmnet10-configuration.png) |
| NET-061 | Firewall upstream connectivity | Console interface status, ping 8.8.8.8 | WAN lease obtained, replies received | Pass | [Image](../evidence/01-firewall-deployment/12-net-061-wan-connectivity.png) |
| NET-010 | LAN addressing and routing | `ip a`, `ip route`, ping gateway and 8.8.8.8 | Pool address, gateway 10.10.10.1 | Pass | [Image](../evidence/01-firewall-deployment/15-net-010-lan-dhcp-and-routing.png) |
| NET-001 | Management access from the LAN | Browse to https://10.10.10.1 | Web interface loads | Pass | [Image](../evidence/01-firewall-deployment/16-net-001-setup-wizard-general.png) |
| NET-062 | WAN lease with RFC1918 filtering | Dashboard interface status | WAN address present | Pass | [Image](../evidence/01-firewall-deployment/18-dashboard-baseline.png) |
| NET-003 | No management access from the WAN | Browse to https://192.168.200.144 from the host | Timeout, logged by WAN filter | Pass | [Image](../evidence/01-firewall-deployment/19-net-003-gui-unreachable-from-wan.png) |

### 2.3 Phase 2: Firewall Policy and Core Services

| ID | Objective | Procedure | Expected result | Status | Evidence |
|---|---|---|---|---|---|
| FW-001a | Lab denied access to the production gateway | `ping`, `curl` to 192.168.1.1 before and after the change | Reachable before, no response after | Pass | [Before](../evidence/02-firewall-policy-and-core-services/01-fw-001a-pre-change-home-network-reachable.png), [After](../evidence/02-firewall-policy-and-core-services/05-fw-001a-post-change-home-network-blocked.png) |
| FW-001b | Internet access retained | ping 8.8.8.8 | Replies received | Pass | [Image](../evidence/02-firewall-policy-and-core-services/05-fw-001a-post-change-home-network-blocked.png) |
| FW-001c | Denies attributed to FW-001 | Firewall log review | Entries for FW-001 (tracker 1795358685) | Pass | [Image](../evidence/02-firewall-policy-and-core-services/09-fw-001c-firewall-log.png) |
| NET-020 | DNS resolution through fw01 | `dig`, HTTPS request by hostname | Resolution succeeds, HTTP 200 | Pass after ISS-002 | [Image](../evidence/02-firewall-policy-and-core-services/07-net-020-dns-resolution-restored.png) |
| NET-021 | Time synchronized from fw01 | `chronyc sources -v`, `timedatectl` | fw01 selected, clock synchronized | Pass | [Image](../evidence/02-firewall-policy-and-core-services/08-net-021-ntp-synchronisation.png) |
| NET-022 | DHCP reservation | Lease renewal, `ip -4 addr` | 10.10.10.20 | Pass | [Image](../evidence/02-firewall-policy-and-core-services/12-net-022-dhcp-reservation-active.png) |
| NET-023 | DHCP clients registered in DNS | Forward and reverse `dig` | 10.10.10.20 and ubuntu01.lab.internal | Pass after ISS-004 | [Image](../evidence/02-firewall-policy-and-core-services/13-net-023-dns-registration.png) |
| NET-024 | Reservation honoured by Kea | Service status, lease renewal | kea-dhcp4 running, 10.10.10.20 assigned | Pass | [Image](../evidence/02-firewall-policy-and-core-services/21-net-024-kea-service-status.png) |
| NET-025 | DNS registration under Kea | Forward and reverse `dig` after migration | Identical to the pre-change baseline | Pass | [Image](../evidence/02-firewall-policy-and-core-services/22-net-025-kea-post-change-verification.png) |
| NET-030 | Default route through the WAN | Diagnostics > Routes | default via 192.168.200.2 on em0 | Pass | [Image](../evidence/02-firewall-policy-and-core-services/14-net-030-routing-table.png) |
| NET-031 | Outbound NAT covers the LAN | Firewall > NAT > Outbound | 10.10.10.0/24 translated to the WAN address | Pass | [Image](../evidence/02-firewall-policy-and-core-services/15-net-031-outbound-nat.png) |
| NET-032 | Translation observed on the wire | Packet capture on em1 and em0 | LAN source 10.10.10.20, WAN source 192.168.200.144 | Pass | [LAN](../evidence/02-firewall-policy-and-core-services/16-net-032-capture-lan.png), [WAN](../evidence/02-firewall-policy-and-core-services/17-net-032-capture-wan.png) |
| NET-033 | Session translation confirmed | Diagnostics > States | WAN state shows original and translated tuples | Pass | [Image](../evidence/02-firewall-policy-and-core-services/18-net-033-state-table.png) |

## 3. Regression Suite

Script: [`regression/lan-baseline-regression.sh`](regression/lan-baseline-regression.sh). Executed on ubuntu01.

| Test | Type | Check |
|---|---|---|
| NET-010 | Positive | Gateway 10.10.10.1 responds |
| NET-022 | Positive | Interface holds 10.10.10.20/24 |
| NET-001 | Positive | fw01 web interface reachable |
| NET-020 | Positive | External name resolves through fw01 |
| NET-023 | Positive | ubuntu01.lab.internal resolves to 10.10.10.20 |
| NET-023r | Positive | 10.10.10.20 resolves to ubuntu01.lab.internal |
| FW-001b | Positive | ICMP to 8.8.8.8 |
| FW-001d | Positive | HTTPS to an external site |
| NET-021 | Positive | chrony synchronized to 10.10.10.1 |
| FW-001a | Negative | ICMP to 192.168.1.1 denied |
| FW-001e | Negative | HTTP to 192.168.1.1 denied |
| FW-001f | Negative | ICMP to 192.168.200.1 (hypervisor host) denied |

### Execution Record

| Run | Date | Trigger | Result | Evidence |
|---|---|---|---|---|
| REG-001 | 2026-11-23 | Post-change validation after the Kea migration | 12/12 pass. Negative results corroborated in the firewall log. | [Results](../evidence/02-firewall-policy-and-core-services/23-reg-001-regression-results.png), [Log](../evidence/02-firewall-policy-and-core-services/24-reg-001-firewall-log-correlation.png) |

## 4. Pending

| ID | Description | Phase |
|---|---|---|
| DRL-001 to DRL-003 | Fault-injection exercises (rule order, DNS service, DHCP gateway) | Deferred from Phase 2 |
| FW-002 onward | Inter-zone policy matrix test cases | 3 |
