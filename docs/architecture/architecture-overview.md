# Architecture Overview

## 1. Design Summary

The lab is a hub-and-spoke design in which a single pfSense firewall (`fw01`) connects every zone. Each zone is a separate VMware virtual switch with no host adapter and no hypervisor DHCP service. As a result, the firewall is the only routing, addressing and policy enforcement point between zones. Upstream connectivity is provided through VMware NAT, so the lab is never bridged onto the physical network.

## 2. Current Topology (Phase 2)

```
                    Internet
                       |
           Home router 192.168.1.1          Production network (out of scope, denied)
                       |
           Windows 11 host, VMware NAT
                       |
        +--------------+---------------+
        | WAN   VMnet8 (NAT)           |
        |       192.168.200.0/24       |
        |       fw01 em0 (DHCP)        |
        +--------------+---------------+
                       |
                 +-----+-----+
                 |   fw01    |   pfSense CE 2.9.2
                 +-----+-----+
                       |
        +--------------+---------------+
        | LAN   VMnet10 (host-only)    |
        |       10.10.10.0/24          |
        |       fw01 em1   10.10.10.1  |
        |       ubuntu01   10.10.10.20 |
        |       windows01  DHCP pool   |
        +------------------------------+
```

A formal topology diagram will be added under `docs/architecture/` after all zones are implemented.

## 3. Trust Zones

| Zone | Trust level | Network | Hosts | Status |
|---|---|---|---|---|
| WAN | Untrusted | 192.168.200.0/24 | VMware NAT gateway | Implemented |
| LAN | Trusted (internal users, administration) | 10.10.10.0/24 | ubuntu01, windows01 | Implemented |
| DMZ | Semi-trusted (exposed services) | 10.10.20.0/24 | web01 | Phase 3 |
| MGMT | Restricted (administration only) | 10.10.30.0/24 | Admin endpoint | Phase 3 |
| ATTACK | Untrusted (adversary simulation) | 10.10.40.0/24 | kali01 | Phase 4 |
| MONITOR | Restricted (sensor) | 10.10.50.0/24 | ids01 | Phase 5 |

## 4. Trust Boundaries

| Boundary | Control | Status |
|---|---|---|
| Lab to production home network and hypervisor host | FW-001 block rule, logged | Enforced |
| WAN to firewall management interface | Default deny on WAN, RFC1918 and bogon filtering | Enforced |
| Host to lab segments | No host adapter on lab virtual switches | Enforced |
| Inter-zone traffic | Zone-to-zone policy matrix | Phase 3 |

## 5. Traffic Flow: LAN Host to Internet

1. `ubuntu01` forwards traffic for off-subnet destinations to its default gateway, 10.10.10.1.
2. `fw01` evaluates the LAN ruleset from top to bottom. FW-001 does not match, and the LAN allow rule permits the traffic.
3. A state entry is created, so return traffic is permitted without a separate inbound rule.
4. The default route sends the packet through the WAN interface `em0`.
5. Outbound NAT translates the source to the WAN interface address and randomizes the source port.
6. VMware NAT and the home router perform further translation before the packet reaches the destination.

This flow was verified through packet captures and the firewall state table. See tests NET-030 to NET-033.
