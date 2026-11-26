# IP Addressing Plan

## 1. Addressing Convention

Each zone uses a /24 from the 10.10.0.0/16 block. The VMware virtual network number, the third octet of the subnet and the zone identifier share the same value. For example, VMnet20 carries 10.10.20.0/24 and hosts the DMZ.

| Address range (per zone) | Allocation |
|---|---|
| .1 | Firewall interface (default gateway, DNS, NTP) |
| .10 to .99 | Static assignments and DHCP reservations (servers, administrative hosts) |
| .100 to .199 | DHCP pool |
| .200 to .254 | Reserved |

## 2. Zone Allocation

| Zone | VMware network | Subnet | Gateway | DHCP pool | Status |
|---|---|---|---|---|---|
| WAN | VMnet8 (NAT) | 192.168.200.0/24 | 192.168.200.2 (VMware NAT) | VMware managed | Implemented |
| LAN | VMnet10 (host-only) | 10.10.10.0/24 | 10.10.10.1 | 10.10.10.100 to 10.10.10.199 | Implemented |
| DMZ | VMnet20 (host-only) | 10.10.20.0/24 | 10.10.20.1 | None | Planned |
| MGMT | VMnet30 (host-only) | 10.10.30.0/24 | 10.10.30.1 | 10.10.30.100 to 10.10.30.199 | Planned |
| ATTACK | VMnet40 (host-only) | 10.10.40.0/24 | 10.10.40.1 | None | Planned |
| MONITOR | VMnet50 (host-only) | 10.10.50.0/24 | 10.10.50.1 | None | Planned |

## 3. Host Assignments

| Host | Zone | Address | Method |
|---|---|---|---|
| fw01 (em0) | WAN | 192.168.200.144 | DHCP from VMware NAT |
| fw01 (em1) | LAN | 10.10.10.1 | Static |
| ubuntu01 | LAN | 10.10.10.20 | DHCP reservation (MAC 00:0c:29:2f:42:d9) |
| windows01 | LAN | Pool | DHCP |
| web01 | DMZ | 10.10.20.10 | Static (planned) |
| kali01 | ATTACK | 10.10.40.10 | Static (planned) |
| ids01 | MONITOR | 10.10.50.10 | Static (planned) |

## 4. External Networks (Denied from all lab zones)

| Network | Description |
|---|---|
| 192.168.1.0/24 | Production home network |
| 192.168.200.0/24 | VMware NAT network, including host adapter 192.168.200.1 |
| 192.168.56.0/24 | VMware VMnet1 host-only network (unused) |

These ranges are covered by the alias `NET_OUTSIDE_LAB` (192.168.0.0/16 and 172.16.0.0/12).

## 5. Overlap Validation

The host routing table was reviewed before deployment and contained no routes within 10.10.0.0/16 (test PRE-002).
