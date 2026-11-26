# Threat Model

## 1. Assets

| Asset | Reason for protection |
|---|---|
| Production home network (192.168.1.0/24) and its devices | Out of scope for testing; must not be affected by lab activity |
| Hypervisor host | Compromise would expose every virtual machine and the host's personal data |
| Firewall management plane | Control of `fw01` would allow every policy to be bypassed |
| Lab services (DMZ, from Phase 3) | Targets for controlled adversary simulation |

## 2. Assumptions

- Any host inside the lab may be compromised or deliberately hostile. The attack zone (Phase 4) is hostile by design.
- The hypervisor isolates virtual switches correctly when no host adapter is attached.
- The WAN side, including the VMware NAT network, is untrusted.

## 3. Threats and Mitigations

| ID | Threat | Mitigation | Verification |
|---|---|---|---|
| T1 | Lateral movement from the lab into the production home network | FW-001 denies all lab traffic to `NET_OUTSIDE_LAB`. Lab switches are host-only with no bridging. | FW-001a, FW-001c, REG-001 |
| T2 | Lab host reaching the hypervisor host directly | No host adapter on lab VMnets. The VMware NAT host address is covered by FW-001. | PRE-003, FW-001f |
| T3 | Unauthorized access to the firewall management interface | The GUI is reachable from the LAN only, with WAN default deny, RFC1918 and bogon filtering, and a non-default administrator credential | NET-003 |
| T4 | Rogue DHCP or address conflicts | VMware DHCP is disabled on lab switches. The firewall is the only DHCP server. | PRE-003, NET-010 |
| T5 | Loss of log integrity through clock drift | Clients synchronize time with `fw01` | NET-021 |
| T6 | Data exfiltration through shared folders or clipboard | Shared folders are disabled on all lab VMs | Configuration review |
| T7 | Exposure of sensitive data through this repository | Configuration exports, credentials and unredacted images are excluded | SECURITY.md |

## 4. Out of Scope

- Physical attacks against the host.
- Vulnerabilities in the hypervisor itself.
- Attacks originating from the internet against the home router.
