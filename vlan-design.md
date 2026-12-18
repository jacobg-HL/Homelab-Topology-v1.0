# VLAN & Switching Design

## VLAN Database

| VLAN ID | Name | Type |
|:---:|---|---|
| 10 | MANAGEMENT | Infrastructure |
| 20 | WINDOWS | Servers |
| 30 | LINUX | Servers |
| 40 | SERVER | Servers / apps |
| 50 | CLIENT | Endpoints |
| 60 | DMZ | Isolated |
| 999 | NATIVE_UNUSED | Trunk native VLAN (no hosts) |
| 998 | BLACKHOLE | Unused access ports (shut down) |

## Catalyst 2960 Port Map (example 24-port + 2 uplinks)

| Port | Mode | VLAN(s) | Connected To |
|---|---|---|---|
| Gi0/1 | Trunk | 10,20,30,40,50,60 | OPNsense LAN (parent interface for VLANs) |
| Gi0/2 | Trunk | 10,20,30,40,50,60 | Cisco ISR4331 Gi0/0/1 |
| Fa0/1 | Trunk | 10,20,30,40,50,60 | Proxmox VE NIC (vmbr0, VLAN-aware) |
| Fa0/2 – Fa0/4 | Access | 10 | Management workstation / spare infra |
| Fa0/5 – Fa0/12 | Access | 50 | Client PCs / laptops |
| Fa0/13 – Fa0/14 | Access | 60 | Physical DMZ hosts (optional) |
| Fa0/15 – Fa0/24 | Access | 998 | Unused — administratively shut down |

## Trunk Standards

- 802.1Q only, DTP disabled (`switchport nonegotiate`)
- Native VLAN **999** on every trunk (both ends must match)
- Explicit `allowed vlan` lists — no "allow all"

## Physical vs. Logical Note

The topology diagram shows OPNsense → ISR4331 → C2960 as a stack. Physically, a router can't pass an 802.1Q trunk straight through, so the cabling is:

- **OPNsense LAN ↔ C2960 Gi0/1** (trunk) — OPNsense is the gateway (`.1`) for every VLAN.
- **ISR4331 ↔ C2960 Gi0/2** (trunk) — managed at `10.X.10.2` and used for routing labs.

To practice router-on-a-stick on the ISR, use [`isr4331-intervlan-alt.cfg`](../configs/cisco/isr4331-intervlan-alt.cfg) and disable the matching VLAN interfaces on OPNsense so the two don't both claim `.1`.
