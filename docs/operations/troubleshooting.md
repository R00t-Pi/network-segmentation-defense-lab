# Troubleshooting

Issues encountered during implementation, with the analysis and resolution for each.

## Issue Register

| ID | Phase | Symptom | Root cause | Resolution | Status |
|---|---|---|---|---|---|
| ISS-001 | 1 | New VMnet not listed in the VM adapter settings | VMware Workstation caches the network list | Restart VMware Workstation | Closed |
| ISS-002 | 2 | ICMP succeeds, DNS returns SERVFAIL | Unbound recursive resolution failing through double NAT | Enable DNS Query Forwarding | Closed |
| ISS-003 | 2 | Client clock unsynchronized, wrong timezone | Settings inherited from the cloned VM. NTP name resolution affected by ISS-002. | Set timezone. Configure chrony to use fw01. | Closed |
| ISS-004 | 2 | Client hostnames do not resolve | DHCP registration disabled in the DNS Resolver | Enable registration of leases and static mappings | Closed |
| ISS-005 | 2 | ISC DHCP end-of-life notice | Default DHCP backend | Migrate to Kea under change control | Closed |

## ISS-001: VMnet Not Listed in VM Settings

| Field | Detail |
|---|---|
| Symptom | VMnet10 was created in the Virtual Network Editor but was not offered under Custom: Specific virtual network |
| Root cause | The network list is cached by the running VMware Workstation process |
| Resolution | Restart VMware Workstation |
| Prevention | Restart Workstation after adding a VMnet and before assigning it to a VM |

![ISS-001](../../evidence/01-firewall-deployment/02-iss-001-vmnet10-not-listed.png)

## ISS-002: DNS Resolution Failure

| Field | Detail |
|---|---|
| Symptom | `ping 8.8.8.8` succeeded. `curl` reported "Could not resolve host". `dig @10.10.10.1` returned SERVFAIL. |
| Analysis | IP connectivity was functional, so routing, NAT and filtering were excluded. The client resolver was correctly set to 10.10.10.1. The fault was isolated to the firewall's resolver. |
| Root cause | Unbound in recursive mode could not complete resolution through the double NAT upstream path |
| Resolution | Services > DNS Resolver > enable DNS Query Forwarding (upstream 1.1.1.1, 8.8.8.8) |
| Verification | NET-020: HTTPS request by hostname returns 200 |

## ISS-003: Client Time Not Synchronized

| Field | Detail |
|---|---|
| Symptom | `timedatectl` reported UTC and "System clock synchronized: no" |
| Root cause | Timezone inherited from the cloned VM. NTP pool names could not be resolved while ISS-002 was open. |
| Resolution | `timedatectl set-timezone Asia/Kolkata`. Add the chrony source `server 10.10.10.1 iburst prefer`. |
| Verification | NET-021: `^* fw01.lab.internal` |

## ISS-004: Client Hostname Not Resolvable

| Field | Detail |
|---|---|
| Symptom | `ping ubuntu01.lab.internal` returned "Name or service not known" |
| Root cause | The DNS Resolver was not registering DHCP leases or static mappings |
| Resolution | Enable "Register DHCP leases" and "Register DHCP static mappings" in the DNS Resolver |
| Verification | NET-023: forward and reverse lookups resolve |

## ISS-005: ISC DHCP End of Life

| Field | Detail |
|---|---|
| Symptom | End-of-life notice on DHCP configuration pages |
| Risk | Unsupported software on a security appliance receives no security fixes |
| Resolution | Migrate the backend to Kea under change control. See [02 Firewall Policy and Core Services, Section 6](../implementation/02-firewall-policy-and-core-services.md#6-dhcp-backend-migration-to-kea). |
| Verification | NET-024, NET-025 |

## Operational Notes

| Situation | Observation | Action |
|---|---|---|
| Installer interface assignment | LAN is unassigned by default | Assign em1 explicitly, identified by MAC address |
| Installer LAN defaults | Default 192.168.1.1/24 overlaps the production network | Set 10.10.10.1/24 |
| Rule editor | "The field Destination is required" | Enter the alias name after selecting Address or Alias |
| Client has link but no address | Network connection disabled in the client OS | Enable the connection. Confirm the `inet` entry in `ip a`. |
