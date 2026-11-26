# 02 Firewall Policy and Core Services

| Item | Detail |
|---|---|
| Phase | 2 |
| Objective | Contain the lab, establish centrally managed DNS, NTP and DHCP, verify the routing and NAT path, and baseline the configuration with a regression suite |
| Prerequisites | [01 Firewall Deployment](01-firewall-deployment.md) completed |
| Outputs | Containment rule FW-001, DNS forwarding with DHCP registration, NTP for clients, DHCP reservation, Kea DHCP backend, regression suite |
| Test cases | FW-001a to FW-001c, NET-020 to NET-025, NET-030 to NET-033, REG-001 |
| Next | 03 Network Segmentation (Phase 3) |

## Contents

1. [Lab Containment (FW-001)](#1-lab-containment-fw-001)
2. [DNS Resolution](#2-dns-resolution)
3. [Time Synchronization](#3-time-synchronization)
4. [DHCP Reservation and DNS Registration](#4-dhcp-reservation-and-dns-registration)
5. [Routing and NAT Verification](#5-routing-and-nat-verification)
6. [DHCP Backend Migration to Kea](#6-dhcp-backend-migration-to-kea)
7. [Regression Baseline](#7-regression-baseline)
8. [Phase Closure](#8-phase-closure)

## 1. Lab Containment (FW-001)

### 1.1 Risk

The default LAN rule permits traffic to any destination. Upstream connectivity runs through VMware NAT, so "any" includes the production home network (192.168.1.0/24) and the hypervisor host. Later phases introduce adversarial tooling into the lab, and without containment a compromised or hostile lab host could reach production devices. That would turn a controlled test environment into a lateral movement path. The lab must therefore be contained before any untrusted workload is introduced.

### 1.2 Baseline (Pre-Change)

From ubuntu01, the home router responded to ICMP and HTTPS, which confirms the exposure.

![Pre-change reachability](../../evidence/02-firewall-policy-and-core-services/01-fw-001a-pre-change-home-network-reachable.png)

*Figure 1. Pre-change: the production gateway 192.168.1.1 is reachable from the lab.*

### 1.3 Create the Alias

Go to **Firewall > Aliases > IP > Add**.

| Field | Value |
|---|---|
| Name | NET_OUTSIDE_LAB |
| Description | Private networks outside the lab (home LAN, VMware host networks) |
| Type | Network(s) |
| Networks | 192.168.0.0/16, 172.16.0.0/12 |

An alias keeps the restricted destinations in one maintained object. A single rule covers them all, and new ranges are added without changing the ruleset.

![Alias](../../evidence/02-firewall-policy-and-core-services/02-alias-net-outside-lab.png)

*Figure 2. Alias definition.*

### 1.4 Create the Rule

Go to **Firewall > Rules > LAN > Add** and use the option that adds the rule at the top of the list.

| Field | Value | Reason |
|---|---|---|
| Action | Block | Silent drop. The source receives no confirmation. |
| Interface / Address family / Protocol | LAN / IPv4 / Any | Covers all IPv4 protocols |
| Source | LAN subnets | All hosts in 10.10.10.0/24. Not "LAN address", which matches the firewall interface only. |
| Destination | Address or Alias: NET_OUTSIDE_LAB | Restricted destinations |
| Log | Enabled | Audit evidence and negative-test corroboration |
| Description | Block lab LAN to home and host networks | Shown in the firewall log |

![Rule definition](../../evidence/02-firewall-policy-and-core-services/03-fw-001-rule-definition.png)

*Figure 3. FW-001 rule definition.*

Confirm that FW-001 sits above the default allow rule. pfSense evaluates rules top-down and applies the first match, so a block placed below an allow rule would never be reached.

![LAN ruleset](../../evidence/02-firewall-policy-and-core-services/04-fw-001-lan-ruleset.png)

*Figure 4. LAN ruleset order after the change.*

### 1.5 Verification

| Test | Method | Expected | Result |
|---|---|---|---|
| FW-001a | `ping` and `curl` to 192.168.1.1 | No response | 100% loss, connection timeout |
| FW-001b | `ping 8.8.8.8` | Replies | 11/11 replies |
| FW-001c | Status > System Logs > Firewall | Deny entries attributed to FW-001 | ICMP and TCP SYN to 192.168.1.1 logged against tracker 1795358685 |

![Post-change](../../evidence/02-firewall-policy-and-core-services/05-fw-001a-post-change-home-network-blocked.png)

*Figure 5. Post-change: production gateway unreachable, internet reachable. The name resolution failure shown is a separate issue, addressed in Section 2.*

![Firewall log](../../evidence/02-firewall-policy-and-core-services/09-fw-001c-firewall-log.png)

*Figure 6. Firewall log. LAN entries are attributed to FW-001. WAN entries (tracker 12004) are the built-in RFC1918 filter dropping the host's management access attempt (NET-003).*

## 2. DNS Resolution

### 2.1 Issue (ISS-002)

ICMP to external addresses succeeded, but name resolution failed, and `dig @10.10.10.1` returned SERVFAIL.

![DNS failure](../../evidence/02-firewall-policy-and-core-services/06-iss-002-dns-resolution-failure.png)

*Figure 7. Network path functional, DNS resolution failing.*

### 2.2 Analysis

| Check | Result | Conclusion |
|---|---|---|
| ICMP to 8.8.8.8 | Success | Routing, NAT and filtering are functional |
| Client resolver (`resolvectl status`) | 10.10.10.1 | Client configuration is correct |
| `dig @10.10.10.1` | SERVFAIL | Failure is in the firewall's resolver |

Root cause: in its default recursive mode, Unbound queries root and authoritative servers directly, and these queries failed through the double NAT path (VMware NAT, then the home router and ISP).

### 2.3 Remediation

Go to **Services > DNS Resolver > General Settings**, enable **DNS Query Forwarding**, then save and apply. Unbound forwards to the upstream servers set during deployment (1.1.1.1, 8.8.8.8). Clients continue to use fw01 as their resolver, so DNS control remains centralized (ADR-007).

![DNS restored](../../evidence/02-firewall-policy-and-core-services/07-net-020-dns-resolution-restored.png)

*Figure 8. NET-020: name resolution restored. HTTPS request returns 200.*

## 3. Time Synchronization

Consistent time across hosts is required to correlate firewall logs with client activity. Configure ubuntu01 to use fw01 as its NTP source:

```bash
sudo timedatectl set-timezone Asia/Kolkata
echo "server 10.10.10.1 iburst prefer" | sudo tee /etc/chrony/sources.d/lab.sources
sudo chronyc reload sources
chronyc sources -v                   # expected: ^* fw01.lab.internal
timedatectl | grep synchronized      # expected: yes
```

![NTP synchronization](../../evidence/02-firewall-policy-and-core-services/08-net-021-ntp-synchronisation.png)

*Figure 9. NET-021: fw01 is the selected time source.*

## 4. DHCP Reservation and DNS Registration

The administrative workstation receives a fixed address through a DHCP reservation. Address management stays centralized, and later phases can restrict administrative access to a known source address.

### 4.1 Create the Static Mapping

Go to **Services > DHCP Server > LAN > DHCP Static Mappings > Add**.

| Field | Value | Reason |
|---|---|---|
| MAC address | 00:0c:29:2f:42:d9 | ubuntu01 adapter |
| IP address | 10.10.10.20 | Within the reserved range, outside the dynamic pool |
| Hostname | ubuntu01 | Registered in DNS |
| Description | Admin workstation - fixed IP | Record keeping |

![Lease before reservation](../../evidence/02-firewall-policy-and-core-services/10-dhcp-lease-pre-reservation.png)

*Figure 10. Pre-change: dynamic lease from the pool.*

![Static mapping](../../evidence/02-firewall-policy-and-core-services/11-dhcp-static-mapping.png)

*Figure 11. Static mapping configuration.*

### 4.2 Enable DNS Registration (ISS-004)

Go to **Services > DNS Resolver** and enable **Register DHCP leases in the DNS Resolver** and **Register DHCP static mappings in the DNS Resolver**. Without these options, client hostnames do not resolve.

### 4.3 Verification

```bash
sudo nmcli device disconnect ens33 && sudo nmcli device connect ens33
ip -4 addr show ens33                          # expected: 10.10.10.20/24
dig +short ubuntu01.lab.internal @10.10.10.1   # expected: 10.10.10.20
dig +short -x 10.10.10.20 @10.10.10.1          # expected: ubuntu01.lab.internal.
```

![Reservation active](../../evidence/02-firewall-policy-and-core-services/12-net-022-dhcp-reservation-active.png)

*Figure 12. NET-022: reservation active.*

![DNS registration](../../evidence/02-firewall-policy-and-core-services/13-net-023-dns-registration.png)

*Figure 13. NET-023: forward and reverse resolution.*

## 5. Routing and NAT Verification

This section traces a single ICMP session from ubuntu01 to 8.8.8.8 and confirms each stage of the path.

### 5.1 Routing Table (NET-030)

Go to **Diagnostics > Routes**. The default route points to 192.168.200.2 through em0 (flags UGS).

![Routing table](../../evidence/02-firewall-policy-and-core-services/14-net-030-routing-table.png)

*Figure 14. Routing table.*

### 5.2 Outbound NAT (NET-031)

Go to **Firewall > NAT > Outbound**. The mode is Automatic, and the automatic rule translates 10.10.10.0/24 to the WAN interface address with source port randomization.

![Outbound NAT](../../evidence/02-firewall-policy-and-core-services/15-net-031-outbound-nat.png)

*Figure 15. Outbound NAT configuration.*

### 5.3 Packet Capture (NET-032)

Go to **Diagnostics > Packet Capture**. Capture on LAN (em1) and then on WAN (em0), filtered on host 8.8.8.8 and protocol ICMP, while pinging from ubuntu01.

| Interface | Observed source | Interpretation |
|---|---|---|
| LAN (em1) | 10.10.10.20 | Original client address |
| WAN (em0) | 192.168.200.144 | Translated to the WAN interface address |

![LAN capture](../../evidence/02-firewall-policy-and-core-services/16-net-032-capture-lan.png)

*Figure 16. LAN capture.*

![WAN capture](../../evidence/02-firewall-policy-and-core-services/17-net-032-capture-wan.png)

*Figure 17. WAN capture.*

### 5.4 State Table (NET-033)

Go to **Diagnostics > States** and filter on 8.8.8.8.

```
LAN  icmp  10.10.10.20:5273 -> 8.8.8.8:8
WAN  icmp  192.168.200.144:46763 (10.10.10.20:5273) -> 8.8.8.8:8
```

The WAN entry records the translated address and ICMP identifier, with the original values in parentheses. This confirms that a single session was translated. The UDP entry to 8.8.8.8:53 is fw01 forwarding DNS queries.

![State table](../../evidence/02-firewall-policy-and-core-services/18-net-033-state-table.png)

*Figure 18. State table showing the original and translated tuples.*

## 6. DHCP Backend Migration to Kea

pfSense reports that ISC DHCP has reached end of life (ISS-005). Running unsupported software on a security appliance is an unacceptable risk, so the service was migrated under change control.

### 6.1 Change Procedure

| Step | Action |
|---|---|
| 1. Backup | Export the configuration (Diagnostics > Backup & Restore) and take a VM snapshot |
| 2. Pre-change baseline | Record the ubuntu01 address and the forward and reverse DNS results |
| 3. Implement | System > Advanced > Networking > DHCP Options > Server Backend: Kea DHCP > Save |
| 4. Post-change validation | Force a new lease and repeat the baseline commands |
| 5. Rollback (if required) | Revert the Server Backend to ISC DHCP, or restore the configuration export |

Do not use "Ignore Deprecation Warning". It suppresses the notice and leaves the risk in place.

![Kea backend](../../evidence/02-firewall-policy-and-core-services/19-kea-backend-selection.png)

*Figure 19. DHCP server backend set to Kea.*

![Kea LAN scope](../../evidence/02-firewall-policy-and-core-services/20-kea-lan-scope.png)

*Figure 20. LAN scope and static mapping preserved after migration.*

### 6.2 Post-Change Validation

| Test | Expected | Result |
|---|---|---|
| NET-024 | kea-dhcp4 running, and ubuntu01 receives 10.10.10.20 after a new lease | Pass |
| NET-025 | Forward and reverse DNS results identical to the baseline | Pass |

![Kea service status](../../evidence/02-firewall-policy-and-core-services/21-net-024-kea-service-status.png)

*Figure 21. Service status after migration.*

![Post-change verification](../../evidence/02-firewall-policy-and-core-services/22-net-025-kea-post-change-verification.png)

*Figure 22. Pre-change and post-change results on ubuntu01.*

## 7. Regression Baseline

The suite [`lan-baseline-regression.sh`](../../tests/regression/lan-baseline-regression.sh) runs on ubuntu01 after every configuration change. It contains 9 positive tests (required access) and 3 negative tests (prohibited access).

```bash
mkdir -p ~/lab-tests
cp lan-baseline-regression.sh ~/lab-tests/
chmod +x ~/lab-tests/lan-baseline-regression.sh
~/lab-tests/lan-baseline-regression.sh
```

![Regression results](../../evidence/02-firewall-policy-and-core-services/23-reg-001-regression-results.png)

*Figure 23. REG-001: 12 of 12 tests passed.*

A negative test can pass for reasons unrelated to the control, for example when the destination is offline. Each negative result is therefore corroborated against the firewall log.

![Log correlation](../../evidence/02-firewall-policy-and-core-services/24-reg-001-firewall-log-correlation.png)

*Figure 24. Firewall log entries matching the three negative tests. The repeated TCP SYN entries from source port 41602 are client retransmissions against a silently dropped connection. The timestamps align with the test run because the hosts share a synchronized time source.*

## 8. Phase Closure

| Item | Status |
|---|---|
| Configuration export `fw01-config_2026-11-23_P2-complete.xml` | Stored offline |
| Snapshots `P2-complete` (fw01, ubuntu01) | Taken |
| Regression suite | 12/12 pass |

### 8.1 Deferred Work

The phase plan includes three fault-injection exercises. These are deferred and documented here for later execution.

| ID | Injected fault | Expected detection |
|---|---|---|
| DRL-001 | FW-001 moved below the allow rule | Negative tests fail, and no deny entries are logged. Remediation includes clearing existing states. |
| DRL-002 | DNS Resolver service stopped | NET-020 and NET-023 fail while ICMP tests pass |
| DRL-003 | Incorrect gateway issued through DHCP | Off-subnet tests fail while on-subnet tests pass |

## 9. Verification Summary

| Test | Objective | Status |
|---|---|---|
| FW-001a | Lab denied access to the production gateway | Pass |
| FW-001b | Internet access retained | Pass |
| FW-001c | Denies logged against FW-001 | Pass |
| NET-020 | DNS resolution through fw01 | Pass (after ISS-002) |
| NET-021 | Client time synchronized with fw01 | Pass |
| NET-022 | DHCP reservation applied | Pass |
| NET-023 | DHCP clients registered in DNS | Pass (after ISS-004) |
| NET-024 | Reservation honoured by Kea | Pass |
| NET-025 | DNS registration under Kea | Pass |
| NET-030 | Default route through the WAN | Pass |
| NET-031 | Outbound NAT covers the LAN | Pass |
| NET-032 | Translation observed on the wire | Pass |
| NET-033 | Session translation confirmed in the state table | Pass |
| REG-001 | Regression baseline | 12/12 Pass |
