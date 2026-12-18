# IP Addressing Plan

## Addressing Convention (every VLAN)

| Range | Use |
|---|---|
| `.1` | Default gateway (OPNsense VLAN interface) |
| `.2 – .9` | Network infrastructure (routers, switches, APs) |
| `.10 – .49` | Static servers & VMs |
| `.50 – .200` | DHCP pool (Windows Server DHCP) |
| `.201 – .254` | Reserved / DHCP reservations / future use |

## Subnets

| VLAN | Name | Network | Gateway | Usable Hosts | DHCP Scope |
|:---:|---|---|---|:---:|---|
| 10 | Management | 10.X.10.0/24 | 10.X.10.1 | 254 | 10.X.10.50 – .200 |
| 20 | Windows | 10.X.20.0/24 | 10.X.20.1 | 254 | 10.X.20.50 – .200 |
| 30 | Linux | 10.X.30.0/24 | 10.X.30.1 | 254 | 10.X.30.50 – .200 |
| 40 | Server | 10.X.40.0/24 | 10.X.40.1 | 254 | 10.X.40.50 – .200 |
| 50 | Client | 10.X.50.0/24 | 10.X.50.1 | 254 | 10.X.50.50 – .200 |
| 60 | DMZ | 10.X.60.0/24 | 10.X.60.1 | 254 | Static only |
| — | WireGuard tunnel | 10.Y.0.0/24 | 10.Y.0.1 | 254 | Static per peer |

## Static Assignments

| Hostname | IP | VLAN | Notes |
|---|---|:---:|---|
| opnsense | 10.X.10.1 | 10 | Gateway for VLAN 10 (also .1 on every VLAN) |
| isr4331 | 10.X.10.2 | 10 | Core router, management |
| c2960 | 10.X.10.3 | 10 | Switch management SVI |
| pve01 | 10.X.10.4 | 10 | Proxmox VE — `https://10.X.10.4:8006` |
| dc01 | 10.X.20.10 | 20 | AD DS, DNS, DHCP, AD CS |
| lnx01 | 10.X.30.10 | 30 | Docker, logging, tools |
| jellyfin01 | 10.X.40.10 | 40 | Media streaming (internal only) |
| dmz01 | 10.X.60.10 | 60 | Public / test services |

## DHCP Scope Options (served by dc01)

| VLAN | Option 003 Router | Option 006 DNS | Option 015 Domain |
|:---:|---|---|---|
| 10 | 10.X.10.1 | 10.X.20.10 | lab.internal |
| 20 | 10.X.20.1 | 10.X.20.10 | lab.internal |
| 30 | 10.X.30.1 | 10.X.20.10 | lab.internal |
| 40 | 10.X.40.1 | 10.X.20.10 | lab.internal |
| 50 | 10.X.50.1 | 10.X.20.10 | lab.internal |

> DHCP clients outside VLAN 20 reach the DHCP server through **DHCP relay** on OPNsense (or `ip helper-address` on the ISR4331 in alternate mode). See [`configs/opnsense/dhcp-relay.md`](../configs/opnsense/dhcp-relay.md).

> **Domain name:** `lab.internal` is used because `.internal` is reserved for private networks. Avoid `.local`, which conflicts with mDNS.
