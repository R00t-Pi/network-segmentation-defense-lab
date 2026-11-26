# Evidence

Screenshots supporting the [test plan](../tests/test-plan.md). Each folder corresponds to an implementation guide in [`docs/implementation`](../docs/implementation/).

Sanitization: host global IPv6 addresses and the Netgate Device ID are redacted. See [SECURITY.md](../SECURITY.md).

## 00 Host Preparation

| File | Description |
|---|---|
| [01-pre-001-installer-hash-and-host-ipconfig.png](00-host-preparation/01-pre-001-installer-hash-and-host-ipconfig.png) | Installer SHA-256 verification and host interface configuration (global IPv6 redacted) |
| [02-pre-002-host-ipv4-route-table.png](00-host-preparation/02-pre-002-host-ipv4-route-table.png) | Host IPv4 routing table |

## 01 Firewall Deployment

| File | Description |
|---|---|
| [01-pre-003-vmnet10-configuration.png](01-firewall-deployment/01-pre-003-vmnet10-configuration.png) | VMnet10 configuration |
| [02-iss-001-vmnet10-not-listed.png](01-firewall-deployment/02-iss-001-vmnet10-not-listed.png) | VMnet10 not listed before Workstation restart |
| [03-fw01-wan-adapter-mac.png](01-firewall-deployment/03-fw01-wan-adapter-mac.png) | fw01 WAN adapter MAC address |
| [04-fw01-lan-adapter-mac.png](01-firewall-deployment/04-fw01-lan-adapter-mac.png) | fw01 LAN adapter MAC address |
| [05-installer-wan-interface-selection.png](01-firewall-deployment/05-installer-wan-interface-selection.png) | Installer WAN interface selection |
| [07-installer-lan-unassigned.png](01-firewall-deployment/07-installer-lan-unassigned.png) | Installer LAN unassigned by default |
| [08-installer-lan-static-addressing.png](01-firewall-deployment/08-installer-lan-static-addressing.png) | Installer LAN static addressing |
| [09-installer-disk-layout.png](01-firewall-deployment/09-installer-disk-layout.png) | Installer disk layout |
| [10-installer-version-selection.png](01-firewall-deployment/10-installer-version-selection.png) | Installer version selection |
| [11-console-interface-status.png](01-firewall-deployment/11-console-interface-status.png) | Console interface status (Device ID redacted) |
| [12-net-061-wan-connectivity.png](01-firewall-deployment/12-net-061-wan-connectivity.png) | Upstream connectivity from the console |
| [13-ubuntu01-network-adapter.png](01-firewall-deployment/13-ubuntu01-network-adapter.png) | ubuntu01 network adapter |
| [14-ubuntu01-shared-folders-disabled.png](01-firewall-deployment/14-ubuntu01-shared-folders-disabled.png) | ubuntu01 shared folders disabled |
| [15-net-010-lan-dhcp-and-routing.png](01-firewall-deployment/15-net-010-lan-dhcp-and-routing.png) | LAN DHCP lease and default route |
| [16-net-001-setup-wizard-general.png](01-firewall-deployment/16-net-001-setup-wizard-general.png) | Setup wizard, general configuration |
| [18-dashboard-baseline.png](01-firewall-deployment/18-dashboard-baseline.png) | Dashboard baseline (Device ID redacted) |
| [19-net-003-gui-unreachable-from-wan.png](01-firewall-deployment/19-net-003-gui-unreachable-from-wan.png) | Management interface unreachable from the WAN side |

## 02 Firewall Policy and Core Services

| File | Description |
|---|---|
| [01-fw-001a-pre-change-home-network-reachable.png](02-firewall-policy-and-core-services/01-fw-001a-pre-change-home-network-reachable.png) | Pre-change: production gateway reachable |
| [02-alias-net-outside-lab.png](02-firewall-policy-and-core-services/02-alias-net-outside-lab.png) | Alias NET_OUTSIDE_LAB |
| [03-fw-001-rule-definition.png](02-firewall-policy-and-core-services/03-fw-001-rule-definition.png) | FW-001 rule definition |
| [04-fw-001-lan-ruleset.png](02-firewall-policy-and-core-services/04-fw-001-lan-ruleset.png) | LAN ruleset order |
| [05-fw-001a-post-change-home-network-blocked.png](02-firewall-policy-and-core-services/05-fw-001a-post-change-home-network-blocked.png) | Post-change: production gateway denied |
| [06-iss-002-dns-resolution-failure.png](02-firewall-policy-and-core-services/06-iss-002-dns-resolution-failure.png) | DNS resolution failure |
| [07-net-020-dns-resolution-restored.png](02-firewall-policy-and-core-services/07-net-020-dns-resolution-restored.png) | DNS resolution restored |
| [08-net-021-ntp-synchronisation.png](02-firewall-policy-and-core-services/08-net-021-ntp-synchronisation.png) | NTP synchronization with fw01 |
| [09-fw-001c-firewall-log.png](02-firewall-policy-and-core-services/09-fw-001c-firewall-log.png) | Firewall log, FW-001 and WAN denies |
| [10-dhcp-lease-pre-reservation.png](02-firewall-policy-and-core-services/10-dhcp-lease-pre-reservation.png) | Dynamic lease before reservation |
| [11-dhcp-static-mapping.png](02-firewall-policy-and-core-services/11-dhcp-static-mapping.png) | DHCP static mapping |
| [12-net-022-dhcp-reservation-active.png](02-firewall-policy-and-core-services/12-net-022-dhcp-reservation-active.png) | DHCP reservation active |
| [13-net-023-dns-registration.png](02-firewall-policy-and-core-services/13-net-023-dns-registration.png) | Forward and reverse DNS registration |
| [14-net-030-routing-table.png](02-firewall-policy-and-core-services/14-net-030-routing-table.png) | Routing table |
| [15-net-031-outbound-nat.png](02-firewall-policy-and-core-services/15-net-031-outbound-nat.png) | Outbound NAT configuration |
| [16-net-032-capture-lan.png](02-firewall-policy-and-core-services/16-net-032-capture-lan.png) | Packet capture, LAN interface |
| [17-net-032-capture-wan.png](02-firewall-policy-and-core-services/17-net-032-capture-wan.png) | Packet capture, WAN interface |
| [18-net-033-state-table.png](02-firewall-policy-and-core-services/18-net-033-state-table.png) | State table with translated session |
| [19-kea-backend-selection.png](02-firewall-policy-and-core-services/19-kea-backend-selection.png) | DHCP backend set to Kea |
| [20-kea-lan-scope.png](02-firewall-policy-and-core-services/20-kea-lan-scope.png) | LAN scope after migration |
| [21-net-024-kea-service-status.png](02-firewall-policy-and-core-services/21-net-024-kea-service-status.png) | Service status after migration |
| [22-net-025-kea-post-change-verification.png](02-firewall-policy-and-core-services/22-net-025-kea-post-change-verification.png) | Post-change verification on ubuntu01 |
| [23-reg-001-regression-results.png](02-firewall-policy-and-core-services/23-reg-001-regression-results.png) | Regression suite results |
| [24-reg-001-firewall-log-correlation.png](02-firewall-policy-and-core-services/24-reg-001-firewall-log-correlation.png) | Firewall log correlation for negative tests |
