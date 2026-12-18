# 🏠 Enterprise-Style Homelab Network

> A segmented, enterprise-style home lab built for hands-on practice with **routing & switching, firewalling, VPN, Active Directory, virtualization, and Linux services**.

**Owner:** Jacob Gresham &nbsp;|&nbsp; **Environment:** Isolated home lab &nbsp;|&nbsp; **Focus:** Networking · Server Admin · Security

![Stack](https://img.shields.io/badge/Firewall-OPNsense-orange)
![Stack](https://img.shields.io/badge/Routing-Cisco%20ISR4331-blue)
![Stack](https://img.shields.io/badge/Switching-Catalyst%202960-blue)
![Stack](https://img.shields.io/badge/Hypervisor-Proxmox%20VE-E57000)
![Stack](https://img.shields.io/badge/Identity-Windows%20Server%20AD-0078D6)
![Stack](https://img.shields.io/badge/VPN-WireGuard-88171A)

![Homelab Network Topology](docs/images/topology.png)

---

## 📌 Overview

This lab mirrors a small enterprise network:

- **OPNsense** is the edge firewall, VPN endpoint, and default gateway for every VLAN.
- A **Cisco Catalyst 2960** provides Layer 2 switching with 802.1Q trunks.
- A **Cisco ISR4331** sits on the management network for core-routing practice (and can take over inter-VLAN routing in an alternate lab mode).
- **Proxmox VE** hosts the Windows, Linux, and application VMs on a VLAN-aware bridge.
- **Windows Server** provides AD DS, DNS, DHCP, and Certificate Services for the whole lab.
- **WireGuard** gives encrypted remote access from anywhere.

## 🔒 Sanitized Addressing

The real addressing is kept private. Throughout this repo:

| Placeholder | Meaning |
|---|---|
| `10.X.<VLAN>.0/24` | Lab subnets. The third octet matches the VLAN ID (e.g., `10.X.20.0/24` = VLAN 20) |
| `10.Y.0.0/24` | WireGuard tunnel network |
| `<CHANGE_ME>` | Passwords and secrets |
| `<YOUR_PUBLIC_IP_OR_DDNS>` | WAN endpoint |

To use these configs, find-and-replace `10.X` and `10.Y` with your own prefixes. The verification scripts have a single `PREFIX` variable at the top.

## 🗺️ Logical Topology

```mermaid
flowchart TB
    ISP((Internet / ISP)) -- "WAN (DHCP)" --> FW
    LAPTOP["💻 Remote Laptop"] -. "WireGuard VPN" .-> FW

    FW["🔥 OPNsense Firewall<br/>Edge · VPN · Inter-VLAN Routing<br/>10.X.10.1"]
    FW == "802.1Q trunk" ==> SW
    RTR["Cisco ISR4331<br/>Core routing lab<br/>10.X.10.2"] == "802.1Q trunk" ==> SW
    SW["Cisco Catalyst 2960<br/>L2 Switching · VLANs<br/>10.X.10.3"]

    SW == "trunk" ==> PVE["Proxmox VE<br/>10.X.10.4"]
    SW -- "access VLAN 50" --> CLIENTS["User PCs / Laptops"]

    PVE --> V20["VLAN 20 · Windows Server<br/>AD DS / DNS / DHCP<br/>10.X.20.10"]
    PVE --> V30["VLAN 30 · Linux Server<br/>Docker / Logging<br/>10.X.30.10"]
    PVE --> V40["VLAN 40 · Jellyfin<br/>10.X.40.10"]
    PVE --> V60["VLAN 60 · DMZ<br/>10.X.60.10"]
```

## 🧱 VLAN Design

| VLAN | Name | Subnet | Gateway | Purpose |
|:---:|---|---|---|---|
| 10 | Management | 10.X.10.0/24 | 10.X.10.1 | Network devices, Proxmox, OPNsense |
| 20 | Windows | 10.X.20.0/24 | 10.X.20.1 | AD, DNS, DHCP, GPO, Windows VMs |
| 30 | Linux | 10.X.30.0/24 | 10.X.30.1 | Linux services, Docker, logging, tools |
| 40 | Server | 10.X.40.0/24 | 10.X.40.1 | General server VMs / apps (Jellyfin, etc.) |
| 50 | Client | 10.X.50.0/24 | 10.X.50.1 | Test endpoints (user PCs, laptops, VMs) |
| 60 | DMZ | 10.X.60.0/24 | 10.X.60.1 | Public-facing / isolated services |
| 999 | Native-Unused | — | — | Unused native VLAN for trunks (hardening) |

## 📍 Key Device Addressing

| Device | IP Address | VLAN | Role |
|---|---|:---:|---|
| OPNsense (LAN) | 10.X.10.1 | 10 | Default gateway, inter-VLAN routing, firewall, VPN |
| Cisco ISR4331 | 10.X.10.2 | 10 | Core router (lab routing, optional) |
| Cisco C2960 | 10.X.10.3 | 10 | L2 switch (management SVI) |
| Proxmox VE | 10.X.10.4 | 10 | Hypervisor — web UI `https://10.X.10.4:8006` |
| Windows Server (AD) | 10.X.20.10 | 20 | AD DS, DNS, DHCP, Certificate Services |
| Linux Server | 10.X.30.10 | 30 | Docker, logging, security tools |
| Jellyfin VM | 10.X.40.10 | 40 | Internal media streaming |
| DMZ Host | 10.X.60.10 | 60 | Public / test services (optional) |

Full IP plan: [`docs/ip-plan.md`](docs/ip-plan.md)

## 🔄 Network Flow

1. A remote laptop connects to OPNsense through a **WireGuard** tunnel.
2. OPNsense grants VPN users secure access to the **Management VLAN** (10.X.10.0/24) and lab services.
3. VLANs are routed by **OPNsense** (default) or the **ISR4331** (alternate lab mode), with firewall policy between them.
4. **Proxmox** hosts the Windows, Linux, and application VMs.
5. **Windows Server** provides AD, DNS, and DHCP; OPNsense relays DHCP requests from each VLAN to it.

## 📂 Repository Structure

```
homelab-network/
├── README.md
├── docs/
│   ├── images/topology.png          # Full topology diagram
│   ├── ip-plan.md                   # Subnets, statics, DHCP scopes, reservations
│   ├── vlan-design.md               # VLANs, trunks, port map
│   ├── firewall-policy.md           # Inter-VLAN rule matrix
│   ├── build-guide.md               # Step-by-step build order
│   └── troubleshooting.md           # Common issues + verification commands
├── configs/
│   ├── cisco/
│   │   ├── c2960-switch.cfg               # VLANs, trunks, access ports, SSH, hardening
│   │   ├── isr4331-router.cfg             # Management + core router baseline
│   │   └── isr4331-intervlan-alt.cfg      # Alt mode: router-on-a-stick practice
│   ├── opnsense/
│   │   ├── interfaces.md                  # VLAN interfaces & assignments
│   │   ├── firewall-rules.md              # Rules per interface
│   │   └── dhcp-relay.md                  # Relay to Windows DHCP
│   ├── wireguard/
│   │   ├── opnsense-wg-server.md          # Server setup in OPNsense
│   │   └── wg-client.conf.example         # Remote laptop template
│   ├── windows-server/
│   │   ├── 01-set-static-ip.ps1
│   │   ├── 02-install-adds.ps1
│   │   ├── 03-configure-dns.ps1
│   │   └── 04-configure-dhcp.ps1
│   ├── proxmox/
│   │   ├── interfaces                     # /etc/network/interfaces (VLAN-aware bridge)
│   │   └── vm-inventory.md
│   ├── linux/
│   │   ├── netplan-01-lab.yaml
│   │   └── docker-compose.yml             # Portainer, Uptime Kuma, syslog
│   └── jellyfin/
│       └── docker-compose.yml
└── scripts/
    ├── verify-connectivity.sh             # Ping/port sweep of key hosts (Linux/macOS)
    └── Test-LabConnectivity.ps1           # Same check from Windows
```

## 🛠️ Skills Demonstrated

- **Network design:** VLAN segmentation, IP addressing plan, 802.1Q trunking, native-VLAN hardening
- **Cisco IOS / IOS XE:** VLANs, trunks, SVIs, SSH, port security, router-on-a-stick, DHCP relay (`ip helper-address`)
- **Firewalling:** zone-based inter-VLAN policy, DMZ isolation, default-deny
- **Remote access:** WireGuard site access with least privilege
- **Windows Server:** AD DS forest, DNS zones & forwarders, DHCP scopes via PowerShell
- **Virtualization:** Proxmox VE VLAN-aware bridging, VM tagging
- **Linux / Docker:** Netplan, containerized monitoring and logging

## 🚀 Roadmap

- [ ] Centralized logging (Graylog or Wazuh) on VLAN 30
- [ ] SNMP + monitoring dashboards for all network devices
- [ ] Internal PKI with AD Certificate Services for HTTPS on lab apps
- [ ] Group Policy baselines (CIS-aligned) for Windows clients
- [ ] OSPF between OPNsense and ISR4331
- [ ] Config backups to Git (Oxidized / RANCID)
- [ ] IDS/IPS with Suricata on OPNsense

## ⚠️ Notes

- All passwords, keys, and public IPs in this repo are **placeholders** (`<CHANGE_ME>`). Never commit real secrets.
- This lab is isolated from production/home networks except through the OPNsense WAN.

## 📄 License

[MIT](LICENSE)
