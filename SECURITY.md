# Security Policy

## 1. Lab Isolation Requirements

The lab will host adversarial tooling and intentionally exposed services, so it is classified as an untrusted environment. The following controls separate it from production assets:

| Control | Implementation |
|---|---|
| No layer 2 adjacency with production networks | Lab virtual machines never use bridged networking |
| Host separation | Lab virtual switches are host-only with no host adapter |
| Network containment | Each zone denies traffic to production and host address space (FW-001 for the LAN) before any workload is attached |
| No inbound exposure | No port forwards or published services on the WAN interface |
| Data path separation | Shared folders are disabled on all lab VMs |
| Scoped testing | Offensive activity (Phase 4 onward) targets lab assets only, under a written scope |

## 2. Repository Content Policy

| Excluded | Reason |
|---|---|
| pfSense configuration exports (XML) | Contain password hashes, keys and certificate material |
| Credentials, tokens, private keys | Sensitive |
| Virtual disks, snapshots, installation media | Size and licensing |
| Raw packet captures | May contain unrelated or personal traffic |
| Unredacted screenshots | May expose public addressing or device identifiers |

These exclusions are enforced through `.gitignore` and manual review before each commit.

## 3. Evidence Sanitization

| Data | Treatment |
|---|---|
| Host global IPv6 addresses | Redacted |
| Netgate Device ID | Redacted |
| RFC1918 addresses, VMware virtual MAC addresses | Retained. Not routable or attributable outside the lab, and needed to reproduce the build. |

## 4. Reporting

If sensitive information is identified in this repository, open an issue describing its location without reproducing the data.
