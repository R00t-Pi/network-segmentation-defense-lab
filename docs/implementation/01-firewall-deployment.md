# 01 Firewall Deployment

| Item | Detail |
|---|---|
| Phase | 1 |
| Objective | Deploy pfSense as the single enforcement point between an isolated LAN and the upstream network, and onboard the first managed client |
| Prerequisites | [00 Host Preparation](00-host-preparation.md) completed, verified installer |
| Outputs | fw01 operational (WAN on VMware NAT, LAN 10.10.10.0/24), ubuntu01 on the LAN, management interface restricted to the LAN |
| Test cases | PRE-003, NET-061, NET-010, NET-001, NET-062, NET-003 |
| Next | [02 Firewall Policy and Core Services](02-firewall-policy-and-core-services.md) |

## 1. Design Rationale

| Requirement | Implementation |
|---|---|
| The lab must not be bridged onto the production network | WAN uses VMware NAT (VMnet8). No lab VM uses bridged networking. |
| The firewall must be the only path into and out of each zone | Lab switches are host-only, with the host virtual adapter disabled |
| The firewall must be the only addressing authority | VMware DHCP is disabled on lab switches |
| The management interface must not be exposed upstream | The GUI is reachable on the LAN only. The WAN applies default deny. |

## 2. Procedure

### 2.1 Create the LAN Virtual Switch (VMnet10)

Open **Edit > Virtual Network Editor > Change Settings > Add Network** and select VMnet10.

| Setting | Value | Reason |
|---|---|---|
| Type | Host-only | Private switch with no external connectivity of its own |
| Connect a host virtual adapter | Disabled | Removes the host from the segment, so it cannot bypass the firewall |
| Use local DHCP service | Disabled | Prevents a second DHCP server on the segment |
| Subnet | 10.10.10.0 / 255.255.255.0 | Follows the addressing plan |

After applying the change, confirm with `ipconfig` that the host has no VMnet10 adapter (PRE-003).

![VMnet10 configuration](../../evidence/01-firewall-deployment/01-pre-003-vmnet10-configuration.png)

*Figure 1. VMnet10 is host-only, with no host adapter and no VMware DHCP.*

Note: restart VMware Workstation if a new VMnet does not appear in the VM network adapter list (ISS-001).

### 2.2 Create the Firewall Virtual Machine (fw01)

| Setting | Value | Reason |
|---|---|---|
| Guest OS | Other, FreeBSD 64-bit | pfSense is based on FreeBSD |
| vCPU / Memory | 2 / 2 GB | Sufficient for routing, filtering, DNS and DHCP at lab scale |
| Disk | 32 GB, SCSI | Recommended controller type |
| Network adapter 1 | NAT (VMnet8) | WAN uplink |
| Network adapter 2 | Custom, VMnet10 | LAN |
| USB controller, sound card | Removed | Not required. Reduces attack surface. |
| CD/DVD | Verified installer ISO | Installation source |

Record the MAC address of each adapter under **Network Adapter > Advanced**. The guest identifies interfaces as `em0` and `em1`, and the MAC address is the reliable way to map them to their VMware networks.

| VMware adapter | Network | MAC address | pfSense interface |
|---|---|---|---|
| Adapter 1 | VMnet8 (NAT) | 00:50:56:3B:8F:6A | WAN (em0) |
| Adapter 2 | VMnet10 | 00:50:56:36:FA:79 | LAN (em1) |

![WAN adapter MAC](../../evidence/01-firewall-deployment/03-fw01-wan-adapter-mac.png)

*Figure 2. WAN adapter MAC address.*

![LAN adapter MAC](../../evidence/01-firewall-deployment/04-fw01-lan-adapter-mac.png)

*Figure 3. LAN adapter MAC address.*

Take snapshot `P0-empty-vm` before installation.

### 2.3 Install pfSense

The Netgate Installer retrieves packages during installation and needs WAN connectivity.

| Installer step | Selection |
|---|---|
| WAN interface | em0, identified by MAC 00:50:56:3b:8f:6a |
| WAN mode | DHCP client, VLAN tagging disabled |
| Interface assignment | LAN is unassigned by default. Select Assign/Configure and assign em1. |
| LAN mode | Static 10.10.10.1/24, DHCP enabled, range 10.10.10.100 to 10.10.10.199. The default 192.168.1.1/24 is replaced because it overlaps the production network. |
| Filesystem | ZFS, GPT, Stripe (single disk), da0 |
| Edition and version | pfSense CE 2.9.2 |

![WAN interface selection](../../evidence/01-firewall-deployment/05-installer-wan-interface-selection.png)

*Figure 4. WAN interface selected by MAC address.*

![LAN unassigned](../../evidence/01-firewall-deployment/07-installer-lan-unassigned.png)

*Figure 5. The LAN is unassigned by default and must be assigned explicitly.*

![LAN addressing](../../evidence/01-firewall-deployment/08-installer-lan-static-addressing.png)

*Figure 6. LAN static addressing and DHCP range.*

![Disk layout](../../evidence/01-firewall-deployment/09-installer-disk-layout.png)

*Figure 7. Disk layout.*

![Version selection](../../evidence/01-firewall-deployment/10-installer-version-selection.png)

*Figure 8. Version selection.*

When installation completes, detach the ISO, reboot and take snapshot `P1-fresh-install`.

### 2.4 Validate from the Console

Confirm the interface assignment and the upstream connectivity:

```
WAN (wan) -> em0 -> v4/DHCP4: 192.168.200.144/24
LAN (lan) -> em1 -> v4: 10.10.10.1/24
```

Use console option 7 to ping 8.8.8.8 (NET-061).

![Console status](../../evidence/01-firewall-deployment/11-console-interface-status.png)

*Figure 9. Console interface status. The Netgate Device ID is redacted.*

![WAN connectivity](../../evidence/01-firewall-deployment/12-net-061-wan-connectivity.png)

*Figure 10. Upstream connectivity check.*

### 2.5 Onboard the Administrative Workstation (ubuntu01)

1. Create a full clone of the source Ubuntu VM (**VM > Manage > Clone > Full clone**).
2. Configure a single network adapter on VMnet10 and remove any additional adapters.
3. Disable shared folders. A shared folder is a data path to the host that bypasses network controls.
4. Start fw01 first, then the client. Set IPv4 to Automatic (DHCP).

![ubuntu01 network adapter](../../evidence/01-firewall-deployment/13-ubuntu01-network-adapter.png)

*Figure 11. Single adapter on VMnet10.*

![Shared folders disabled](../../evidence/01-firewall-deployment/14-ubuntu01-shared-folders-disabled.png)

*Figure 12. Shared folders disabled.*

Validate addressing and routing (NET-010):

```bash
ip a                  # expected: ens33 inet 10.10.10.1xx/24 dynamic
ip route              # expected: default via 10.10.10.1
ping -c 3 10.10.10.1
ping -c 3 8.8.8.8
```

![LAN DHCP and routing](../../evidence/01-firewall-deployment/15-net-010-lan-dhcp-and-routing.png)

*Figure 13. DHCP lease from fw01 and default route through 10.10.10.1. The TTL of 127, against 128 observed from the firewall, confirms one routed hop. The hostname was later standardized to ubuntu01.*

### 2.6 Complete the Setup Wizard

From ubuntu01, browse to `https://10.10.10.1` and complete the wizard.

| Setting | Value | Reason |
|---|---|---|
| Hostname / Domain | fw01 / lab.internal | Naming standard |
| DNS servers | 1.1.1.1, 8.8.8.8 | Upstream resolvers |
| NTP server / Timezone | 2.pfsense.pool.ntp.org / Asia/Kolkata | Accurate timestamps for log correlation |
| WAN | DHCP. Block RFC1918 and Block bogon networks enabled. | No inbound services are required (ADR-006) |
| LAN | 10.10.10.1/24 | Addressing plan |
| Administrator password | Changed from default | Removes the default credential. Stored in a password manager. |

![Setup wizard](../../evidence/01-firewall-deployment/16-net-001-setup-wizard-general.png)

*Figure 14. General configuration, reached from the LAN (NET-001).*

![Dashboard baseline](../../evidence/01-firewall-deployment/18-dashboard-baseline.png)

*Figure 15. Post-deployment dashboard baseline. The Netgate Device ID is redacted.*

### 2.7 Validate Management-Plane Exposure (NET-003)

From the Windows host, browse to the WAN address `https://192.168.200.144`. The request must time out.

![GUI unreachable from WAN](../../evidence/01-firewall-deployment/19-net-003-gui-unreachable-from-wan.png)

*Figure 16. Management interface unreachable from the WAN side.*

## 3. Verification

| Test | Objective | Expected result | Status |
|---|---|---|---|
| PRE-003 | Host is not attached to the lab LAN | No VMnet10 adapter on the host | Pass |
| NET-061 | Firewall upstream connectivity | WAN lease obtained, ping replies received | Pass |
| NET-010 | LAN addressing from fw01 | Lease from pool, default gateway 10.10.10.1 | Pass |
| NET-001 | Management access from the LAN | Web interface loads | Pass |
| NET-062 | WAN lease retained with RFC1918 filtering | WAN address present | Pass |
| NET-003 | No management access from the WAN | Connection timeout | Pass |

## 4. Rollback

| Checkpoint | Use |
|---|---|
| Snapshot `P0-empty-vm` | Reinstall from a clean VM |
| Snapshot `P1-fresh-install` | Return to a fresh installation before the wizard |
