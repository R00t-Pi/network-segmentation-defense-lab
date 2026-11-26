# Naming Standard

## 1. Hosts

Format: `<function><nn>`, lowercase, with a two-digit index. The same name is used for the virtual machine, the operating system hostname and all documentation. The fully qualified name is `<host>.lab.internal`.

| Host | Function |
|---|---|
| fw01 | Firewall and router |
| ubuntu01 | Administrative workstation |
| windows01 | User workstation |
| web01 | DMZ web server |
| kali01 | Adversary simulation host |
| ids01 | Intrusion detection sensor |

The internal domain is `lab.internal`. The `.internal` top-level domain is reserved for private use and does not resolve publicly.

## 2. Firewall Objects

| Object | Format | Example |
|---|---|---|
| Interface | Uppercase zone name | `LAN`, `DMZ` |
| Alias | `<TYPE>_<NAME>`, uppercase | `NET_OUTSIDE_LAB`, `HOST_WEB01`, `PORT_WEB` |
| Rule reference | `FW-<nnn>` | `FW-001` |
| Rule description | Action, source, destination and intent | `Block lab LAN to home and host networks` |

## 3. Records

| Record | Format | Example |
|---|---|---|
| Test case | `<CATEGORY>-<nnn>` | `NET-022` |
| Test variant | Test case plus suffix: a (negative), b (positive), c (log evidence) | `FW-001a` |
| Regression run | `REG-<nnn>` | `REG-001` |
| Issue | `ISS-<nnn>` | `ISS-002` |
| Design decision | `ADR-<nnn>` | `ADR-007` |

Test categories: `PRE` preflight, `NET` network and services, `FW` firewall policy, `DET` detection, `REC` recovery.

## 4. Files

| Item | Format | Example |
|---|---|---|
| Documentation | Lowercase, hyphen-separated | `firewall-policy.md` |
| Implementation guide | `<phase>-<topic>.md` | `02-firewall-policy-and-core-services.md` |
| Evidence folder | Same name as the implementation guide | `evidence/02-firewall-policy-and-core-services/` |
| Evidence image | `<nn>-[<test-id>-]<description>.png`, lowercase | `09-fw-001c-firewall-log.png` |
| VM snapshot (offline) | `P<phase>-<description>` | `P2-complete` |
| Configuration export (offline) | `fw01-config_<yyyy-mm-dd>_<description>.xml` | `fw01-config_2026-11-23_P2-complete.xml` |
