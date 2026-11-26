# Changelog

All notable changes to the lab are recorded here, grouped by phase.

## [Unreleased]

### Phase 3: Network Segmentation (in progress)
- DMZ, management and additional zones, inter-zone policy matrix, management-plane restriction.

## [0.3.0] - 2026-11-23

### Phase 2: Firewall Policy and Core Services

**Added**
- Alias `NET_OUTSIDE_LAB` and containment rule FW-001 (logged deny to production and host networks).
- DHCP reservation for ubuntu01 (10.10.10.20) and DHCP registration in DNS.
- NTP synchronization of clients against fw01.
- LAN baseline regression suite (12 test cases).

**Changed**
- DNS Resolver set to forwarding mode (ISS-002).
- DHCP backend migrated from ISC DHCP to Kea (ISS-005).

**Validated**
- FW-001a to FW-001c, NET-020 to NET-025, NET-030 to NET-033, REG-001 (12/12).

## [0.2.0] - 2026-11-22

### Phase 1: Firewall Deployment

**Added**
- LAN virtual switch VMnet10 (host-only, no host adapter, no VMware DHCP).
- fw01 running pfSense CE 2.9.2: WAN on VMware NAT, LAN 10.10.10.1/24.
- Client workstations ubuntu01 and windows01.
- Initial configuration: hostname, domain, NTP, timezone, WAN filtering, administrator credential.

**Validated**
- PRE-003, NET-061, NET-010, NET-001, NET-062, NET-003.

## [0.1.0] - 2026-11-21

### Phase 0: Host Preparation

**Added**
- Project directory structure, naming standard and addressing plan.

**Validated**
- PRE-001, PRE-002.
