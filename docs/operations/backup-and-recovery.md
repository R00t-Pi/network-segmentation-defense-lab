# Backup and Recovery

## 1. Backup Types

| Type | Tool | Scope | Storage |
|---|---|---|---|
| Firewall configuration export | pfSense: Diagnostics > Backup & Restore > Download configuration as XML | Full fw01 configuration | Offline, in two locations. Never committed to this repository. |
| VM snapshot | VMware Workstation snapshot manager | Full VM state | Lab storage volume |

## 2. Backup Schedule

A configuration export and a snapshot are taken:

- before any planned change (pre-change checkpoint)
- at the close of every phase (phase checkpoint)

## 3. Checkpoint Register

| Checkpoint | Host | Type | Purpose |
|---|---|---|---|
| P0-empty-vm | fw01 | Snapshot | Clean VM before installation |
| P1-fresh-install | fw01 | Snapshot | Post-installation, pre-configuration |
| P1-admin-client-ready | ubuntu01 | Snapshot | Client baseline |
| P1-clean-clone | windows01 | Snapshot | Client baseline |
| P2-fw-001 | fw01 | Snapshot and export | After containment and DNS remediation |
| P2-complete | fw01, ubuntu01 | Snapshot and export | Phase 2 closure |

## 4. Recovery Procedures

### 4.1 Restore the Firewall Configuration

1. Go to **Diagnostics > Backup & Restore > Restore Backup**.
2. Select the area (All) and the XML export, then select **Restore Configuration**.
3. The firewall reboots. Run the regression suite to confirm the expected state.

### 4.2 Revert to a Snapshot

1. Power off the VM.
2. Open **VM > Snapshot > Snapshot Manager**, select the checkpoint and select **Go To**.
3. Power on the VM and run the regression suite.

## 5. Handling Requirements

Configuration exports contain password hashes and certificate material. They are stored offline, excluded by `.gitignore`, and never shared.
