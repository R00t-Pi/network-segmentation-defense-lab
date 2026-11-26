# 00 Host Preparation

| Item | Detail |
|---|---|
| Phase | 0 |
| Objective | Confirm the integrity of the installation media and confirm that the lab address space does not overlap any network known to the host |
| Prerequisites | Windows 11 host with VMware Workstation Pro, administrative PowerShell, lab storage volume |
| Outputs | Verified installer, host network inventory, confirmed free address block 10.10.0.0/16 |
| Test cases | PRE-001, PRE-002 |
| Next | [01 Firewall Deployment](01-firewall-deployment.md) |

## 1. Purpose

The firewall image is the root of trust for every later control, so it is validated against the vendor checksum before use. The host networks are inventoried to make sure that the lab addressing cannot collide with existing routes. A collision would cause asymmetric routing and unreliable test results.

## 2. Procedure

### 2.1 Prepare the Project Directory

Create a single project directory on the lab storage volume:

```
<drive>\Cyber Security\Segmented Network\
├── 00-Project-Control\
├── 01-Install-Media\
├── 02-VMs\
├── 03-Backups\
└── 04-Evidence\
```

Installation media, virtual machines and configuration backups stay in this directory and are never committed to the repository.

### 2.2 Verify the Installation Media (PRE-001)

1. Download `netgate-installer-v1.2-RELEASE-amd64.iso.gz` from the Netgate store.
2. Compute the SHA-256 hash:

   ```powershell
   Get-FileHash -Algorithm SHA256 "<drive>\...\01-Install-Media\netgate-installer-v1.2-RELEASE-amd64.iso.gz"
   ```

3. Compare the output with the checksum published by Netgate.

| File | SHA-256 | Result |
|---|---|---|
| netgate-installer-v1.2-RELEASE-amd64.iso.gz | 184514FE7DF0D339362C1E33FA051C464577A450528759B343ADE894C7C57955 | Match |

Note: Netgate publishes the checksum of the compressed archive. The extracted ISO has a different hash, and this is expected.

### 2.3 Inventory Host Networks (PRE-002)

Run the following from an administrative PowerShell session and record every active network:

```powershell
ipconfig
route print -4
```

| Adapter | Network | Role |
|---|---|---|
| Wi-Fi | 192.168.1.0/24, gateway 192.168.1.1 | Production home network (must not be reachable from the lab) |
| VMware VMnet1 | 192.168.56.0/24 | Default host-only network (not used) |
| VMware VMnet8 | 192.168.200.0/24 | NAT network, to be used as the firewall WAN |

## 3. Verification

| Test | Expected result | Actual result | Status |
|---|---|---|---|
| PRE-001 | Computed hash matches the vendor checksum | Match | Pass |
| PRE-002 | No routes within 10.10.0.0/16 | No matching routes | Pass |

![Installer hash and host ipconfig](../../evidence/00-host-preparation/01-pre-001-installer-hash-and-host-ipconfig.png)

*Figure 1. Installer hash and host interface configuration. Global IPv6 addresses are redacted.*

![Host routing table](../../evidence/00-host-preparation/02-pre-002-host-ipv4-route-table.png)

*Figure 2. Host IPv4 routing table. There are no entries within 10.10.0.0/16.*
