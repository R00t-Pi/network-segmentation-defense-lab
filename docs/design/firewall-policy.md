# Firewall Policy

**Device:** fw01 (pfSense CE 2.9.2)
**Policy version:** Phase 2 baseline
**Next revision:** Phase 3 introduces the inter-zone policy matrix and replaces the broad LAN allow rule with least-privilege rules.

## 1. Policy Principles

1. **Default deny.** New interfaces carry no pass rules until a documented requirement exists.
2. **Explicit containment first.** Each lab zone is denied access to production and host networks before any workload is attached to it.
3. **Specific before general.** Rules are evaluated top-down with first-match semantics. Deny rules for restricted destinations sit above general allow rules.
4. **Justified and tested.** Each rule has a stated purpose and at least one test case.
5. **Logged denies.** Containment denies are logged to provide audit evidence and to corroborate negative test results.

## 2. Aliases

| Alias | Type | Members | Purpose |
|---|---|---|---|
| `NET_OUTSIDE_LAB` | Network | 192.168.0.0/16, 172.16.0.0/12 | Private address space outside the lab, including the production home network and the VMware NAT and host-only networks |

## 3. LAN Ruleset

| Order | ID | Action | Protocol | Source | Destination | Log | Justification | Tests |
|---|---|---|---|---|---|---|---|---|
| 1 | Built-in | Pass | TCP 22, 80, 443 | Any | LAN address | No | Anti-lockout: keeps administrative access to fw01 | NET-001 |
| 2 | FW-001 | Block | Any (IPv4) | LAN subnets | `NET_OUTSIDE_LAB` | Yes | Prevents lateral movement from the lab into the production network and the hypervisor host | FW-001a, FW-001c, REG-001 |
| 3 | Default | Pass | Any (IPv4) | LAN subnets | Any | No | Interim outbound access. To be replaced in Phase 3. | FW-001b |
| 4 | Default | Pass | Any (IPv6) | LAN subnets | Any | No | Interim. IPv6 policy is pending. | None |

## 4. WAN Ruleset

| Rule | Action | Justification | Tests |
|---|---|---|---|
| Block private networks (RFC1918) | Block | Drops unsolicited inbound traffic sourced from private address space | NET-003, NET-062 |
| Block bogon networks | Block | Drops traffic from unallocated or reserved address space | None |
| Implicit default deny | Block | No inbound services are published | NET-003 |

## 5. Deny Action

Block (silent drop) is used instead of Reject for containment rules. A silent drop gives a scanning host no confirmation that a filtering device exists or that a destination is live, and it increases the time cost of reconnaissance. Because of this, negative tests complete on timeout rather than on an immediate error.

## 6. Outbound NAT

| Setting | Value | Justification |
|---|---|---|
| Mode | Automatic | A single WAN uplink. New internal subnets are translated without manual rules. |
| Translation | Interface address, randomized source port | Standard hide NAT |

## 7. Planned Changes

| Phase | Change |
|---|---|
| 3 | Inter-zone policy matrix (source zone, destination zone, service, justification, action, test ID) |
| 3 | Replace the LAN allow-any rule with service-specific rules |
| 3 | Restrict management access to designated administrative sources |
| 3 | Apply the FW-001 equivalent to every new zone before any workload is attached |
