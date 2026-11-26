# Decision Log

Architecture decisions recorded with their context, rationale and consequences.

| ID | Date | Decision | Rationale | Consequence |
|---|---|---|---|---|
| ADR-001 | 2026-11-21 | Connect the firewall WAN to VMware NAT (VMnet8) | Provides internet access for the online installer without bridging the lab onto the production network | NAT does not prevent the lab reaching the home network, so explicit containment is required (ADR-009) |
| ADR-002 | 2026-11-21 | Implement lab zones as host-only VMnets with no host adapter and no VMware DHCP | The firewall becomes the only routing and addressing authority, and the host cannot bypass policy | The firewall must be administered from inside the lab |
| ADR-003 | 2026-11-21 | Retain the existing exFAT filesystem on lab storage | Preserves existing data | No journaling. Requires clean shutdowns and offline configuration backups |
| ADR-004 | 2026-11-22 | Deploy client workstations as full clones of existing VMs | Shorter deployment time. Source images remain unchanged. | Client OS versions to be recorded |
| ADR-005 | 2026-11-22 | Adopt the `<function><nn>` naming standard and the `lab.internal` domain | Names are self-describing. `.internal` is reserved for private use. | None |
| ADR-006 | 2026-11-22 | Keep RFC1918 filtering enabled on the WAN, although the WAN subnet is private | No inbound services are required. Stateful return traffic is unaffected. | Verified by NET-062 |
| ADR-007 | 2026-11-22 | Run the DNS Resolver in forwarding mode to 1.1.1.1 and 8.8.8.8 | Recursive resolution failed through the double NAT path (ISS-002). Clients continue to use fw01, so DNS control stays centralized. | DNS over TLS to be evaluated in Phase 7 |
| ADR-008 | 2026-11-22 | Restrict management access to internal interfaces | Reduces management-plane exposure | Verified by NET-003. A dedicated MGMT zone follows in Phase 3. |
| ADR-009 | 2026-11-22 | Enforce containment with rule FW-001 (alias-based, ordered above the allow rule, logged, Block action) | Prevents lateral movement into production assets and produces audit evidence | Must be replicated for every new zone |
| ADR-010 | 2026-11-22 | Synchronize client time from fw01 | Consistent timestamps are needed for log correlation | Demonstrated in REG-001 |
| ADR-011 | 2026-11-23 | Assign the administrative workstation a DHCP reservation (10.10.10.20) and register DHCP clients in DNS | Centralized address management. Enables administrative source rules in Phase 3. | None |
| ADR-012 | 2026-11-23 | Migrate the DHCP service from ISC DHCP to Kea | ISC DHCP has reached end of life | Completed under change control. Verified by NET-024 and NET-025. |
| ADR-013 | 2026-11-23 | Keep outbound NAT in Automatic mode | A single uplink with no special translation requirements | Review if a zone needs dedicated NAT |
| ADR-014 | 2026-11-23 | Run a scripted regression suite after every configuration change | Detects policy regressions immediately and produces repeatable evidence | To be migrated to the Phase 6 automation framework |
| ADR-015 | 2026-11-23 | Close Phase 2 with fault-injection exercises deferred | Schedule | Exercises documented in the Phase 2 guide |
