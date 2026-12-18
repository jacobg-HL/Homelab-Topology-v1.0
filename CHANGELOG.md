# Changelog

All notable changes to this homelab are documented here.
Versioning follows [Semantic Versioning](https://semver.org/):

- **MAJOR** (`v2.0.0`): redesign or new core hardware (e.g., new firewall, new switch, re-IP)
- **MINOR** (`v1.1.0`): new service, VLAN, VM, or capability added
- **PATCH** (`v1.0.1`): fixes, hardening tweaks, documentation updates

## [Unreleased]
### Planned
- Centralized logging (Graylog or Wazuh) on VLAN 30
- SNMP monitoring for all network devices
- AD Certificate Services internal PKI
- OSPF between OPNsense and ISR4331
- Suricata IDS/IPS on OPNsense

---

## [v1.0.1] - 2026-12-18
### Security
- Sanitized all lab IP addressing for public showcase: subnets now use placeholder `10.X.<VLAN>.0/24` and the VPN tunnel uses `10.Y.0.0/24`
- Replaced the topology diagram with a version that has addresses blurred
- Added a `PREFIX` variable to the verification scripts
- Documented the placeholder scheme in the README

## [v1.0.0] - 2026-12-17
### Enterprise-Style Homelab: Initial Build

#### Added
- **Network design:** 6 segmented VLANs (Management, Windows, Linux, Server, Client, DMZ) with an unused native VLAN (999) on all trunks
- **OPNsense:** edge firewall, inter-VLAN routing, default-deny firewall policy per VLAN, DHCP relay to Windows Server
- **Cisco Catalyst 2960:** VLAN database, 802.1Q trunks, port security on client ports, BPDU Guard, SSH-only management
- **Cisco ISR4331:** management baseline, plus an alternate router-on-a-stick config for CCNA practice
- **WireGuard VPN:** split-tunnel remote access to lab VLANs
- **Proxmox VE:** VLAN-aware bridge with tagged VMs
- **Windows Server (dc01):** PowerShell automation for AD DS forest `lab.internal`, DNS zones and records, DHCP scopes
- **Linux (lnx01):** Docker stack with Portainer, Uptime Kuma, and syslog
- **Jellyfin:** internal media server on VLAN 40
- **Docs:** IP plan, VLAN/port map, firewall policy matrix, build guide, troubleshooting
- **Scripts:** connectivity verification for Linux/macOS and Windows
