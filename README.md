# Network Segmentation and Defense Validation Lab

Design, implementation and validation of a zone-based network security architecture using pfSense. The project covers perimeter and internal segmentation, core network services, adversary simulation, intrusion detection and automated policy validation. Every security control is tied to a documented test case and to supporting evidence.

![pfSense CE](https://img.shields.io/badge/pfSense_CE-2.9.2-212121)
![VMware Workstation](https://img.shields.io/badge/VMware_Workstation_Pro-25H2-607078)
![Regression](https://img.shields.io/badge/regression-12%2F12_pass-2ea44f)
![Phase](https://img.shields.io/badge/current_phase-3_of_8-0366d6)

## Overview

Flat networks allow a single compromised host to reach every other asset. This lab shows how a stateful firewall enforcing trust zones limits lateral movement, protects the management plane and keeps untrusted workloads away from production assets. The project treats every control as unverified until a test shows otherwise:

- Each firewall rule has a documented purpose and an associated test case.
- Each test case has a defined expected result and supporting evidence.
- A scripted regression suite is executed after every configuration change.

## Objectives

1. Build a multi-zone network (LAN, DMZ, management, attack, monitoring) behind a single pfSense firewall.
2. Enforce least-privilege inter-zone policy using a documented policy matrix.
3. Isolate the lab from the production home network and the hypervisor host.
4. Simulate adversary activity within a defined scope and verify that the controls respond as designed.
5. Detect and analyze malicious traffic with IDS/IPS and packet analysis.
6. Automate policy validation so that regressions are found immediately.

## Architecture

| Zone | Network | Function | Status |
|---|---|---|---|
| WAN | 192.168.200.0/24 (VMware NAT) | Upstream connectivity | Implemented |
| LAN | 10.10.10.0/24 | User and administrative workstations | Implemented |
| DMZ | 10.10.20.0/24 | Service hosting | Planned (Phase 3) |
| MGMT | 10.10.30.0/24 | Dedicated management path | Planned (Phase 3) |
| ATTACK | 10.10.40.0/24 | Adversary simulation | Planned (Phase 4) |
| MONITOR | 10.10.50.0/24 | IDS and traffic analysis | Planned (Phase 5) |

The full topology, addressing and trust boundaries are documented in the [architecture overview](docs/architecture/architecture-overview.md). A topology diagram will be published when all zones are in place.

## Implementation Status

| Phase | Scope | Status |
|---|---|---|
| 0 | Host preparation and preflight validation | Complete |
| 1 | Firewall deployment and initial network | Complete |
| 2 | Firewall policy and core network services | Complete |
| 3 | Network segmentation, DMZ and management-plane protection | In progress |
| 4 | Adversary simulation and control validation | Planned |
| 5 | Traffic analysis and intrusion detection | Planned |
| 6 | Policy validation automation | Planned |
| 7 | Resilience and hardening | Planned |
| 8 | Final report and technical review | Planned |

## Key Results (Phases 0 to 2)

| Area | Result |
|---|---|
| Containment | Lab traffic to the home network and the hypervisor host is denied and logged by rule FW-001. This was confirmed with before and after testing and with firewall log correlation. |
| Management plane | The firewall web interface is reachable from the LAN only. Access attempts from the WAN side are dropped. |
| Core services | DHCP with reservations, DNS resolution with dynamic registration, and NTP time synchronization are provided centrally by the firewall. |
| NAT verification | Address and port translation were confirmed through packet captures on both interfaces and through the firewall state table. |
| Change control | The DHCP service was migrated from ISC DHCP (end of life) to Kea using a documented pre-change and post-change validation procedure. |
| Regression testing | The baseline suite contains 12 test cases: 9 positive and 3 negative. All 12 passed, and the negative results were corroborated by firewall log entries. |

### Evidence Highlights

**Containment rule and firewall log.** The block rule sits above the general allow rule and logs every match.

![LAN ruleset](evidence/02-firewall-policy-and-core-services/04-fw-001-lan-ruleset.png)

**NAT state entry.** The same ICMP session as seen on the LAN interface (10.10.10.20) and on the WAN interface (192.168.200.144), with the original source recorded.

![State table](evidence/02-firewall-policy-and-core-services/18-net-033-state-table.png)

**Regression suite results.**

![Regression results](evidence/02-firewall-policy-and-core-services/23-reg-001-regression-results.png)

## Validation Summary

| Category | Test cases | Passed |
|---|---|---|
| Preflight (PRE) | 3 | 3 |
| Network services (NET) | 15 | 15 |
| Firewall policy (FW) | 3 | 3 |
| Regression run REG-001 | 12 | 12 |

Full results with procedures and evidence references are in the [test plan](tests/test-plan.md).

## Repository Structure

```
network-segmentation-defense-lab/
├── README.md
├── CHANGELOG.md
├── SECURITY.md
├── LICENSE
├── docs/
│   ├── architecture/
│   │   └── architecture-overview.md
│   ├── design/
│   │   ├── threat-model.md
│   │   ├── ip-addressing-plan.md
│   │   ├── naming-standard.md
│   │   ├── firewall-policy.md
│   │   └── decision-log.md
│   ├── implementation/
│   │   ├── 00-host-preparation.md
│   │   ├── 01-firewall-deployment.md
│   │   ├── 02-firewall-policy-and-core-services.md
│   │   ├── 03-network-segmentation.md            (Phase 3)
│   │   ├── 04-adversary-simulation.md            (Phase 4)
│   │   ├── 05-traffic-analysis-and-ids.md        (Phase 5)
│   │   ├── 06-policy-validation-automation.md    (Phase 6)
│   │   └── 07-resilience-and-hardening.md        (Phase 7)
│   ├── operations/
│   │   ├── backup-and-recovery.md
│   │   └── troubleshooting.md
│   └── reports/
│       └── final-report.md                       (Phase 8)
├── tests/
│   ├── test-plan.md
│   └── regression/
│       └── lan-baseline-regression.sh
├── tools/                                        (Phase 6)
├── detections/                                   (Phase 5)
├── inventory/
│   ├── network-inventory.yaml
│   └── vm-inventory.yaml
└── evidence/
    ├── README.md
    ├── 00-host-preparation/
    ├── 01-firewall-deployment/
    └── 02-firewall-policy-and-core-services/
```

Items marked with a phase number are added when that phase is completed.

## Getting Started

Each implementation guide lists its prerequisites, the full procedure with configuration values and the reason for each, the verification steps and the rollback steps. Complete the guides in order:

1. [Host preparation](docs/implementation/00-host-preparation.md)
2. [Firewall deployment](docs/implementation/01-firewall-deployment.md)
3. [Firewall policy and core services](docs/implementation/02-firewall-policy-and-core-services.md)

Reference documents: [IP addressing plan](docs/design/ip-addressing-plan.md), [naming standard](docs/design/naming-standard.md), [firewall policy](docs/design/firewall-policy.md), [decision log](docs/design/decision-log.md), [troubleshooting](docs/operations/troubleshooting.md).

## Environment

| Component | Version |
|---|---|
| Hypervisor | VMware Workstation Pro 25H2 on Windows 11 |
| Host | AMD Ryzen 9 9955HX, 32 GB RAM, external NVMe storage |
| Firewall | pfSense CE 2.9.2-RELEASE (amd64) |
| DHCP service | Kea DHCP |
| Administrative workstation | Ubuntu Desktop |

## Security Considerations

The lab will host adversarial tooling, so it is treated as an untrusted environment and isolated from all production networks. Firewall configuration exports, credentials, virtual disks and unredacted captures are excluded from this repository. See [SECURITY.md](SECURITY.md).

**Known limitations at the current phase:**
- Only the WAN and LAN zones are implemented.
- The LAN retains a broad outbound allow rule pending the Phase 3 policy matrix.
- IPv6 policy has not yet been defined.
- The web interface uses a self-signed certificate.

## License

Released under the [MIT License](LICENSE).
