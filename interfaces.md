# OPNsense Interfaces

## Physical Interfaces

| OPNsense Name | NIC (example) | Mode | Address |
|---|---|---|---|
| WAN | `igb0` | DHCP from ISP | Public IP (dynamic) |
| LAN (parent) | `igb1` | 802.1Q trunk parent | *none*, carries tagged VLANs only |

## VLAN Devices — *Interfaces → Other Types → VLAN*

| Device | Parent | Tag | Description |
|---|---|:---:|---|
| `vlan0.10` | igb1 | 10 | MGMT |
| `vlan0.20` | igb1 | 20 | WINDOWS |
| `vlan0.30` | igb1 | 30 | LINUX |
| `vlan0.40` | igb1 | 40 | SERVER |
| `vlan0.50` | igb1 | 50 | CLIENT |
| `vlan0.60` | igb1 | 60 | DMZ |

## Assignments — *Interfaces → Assignments*

| Interface | Device | IPv4 | Enable |
|---|---|---|:---:|
| MGMT | vlan0.10 | 10.X.10.1/24 | ✅ |
| WINDOWS | vlan0.20 | 10.X.20.1/24 | ✅ |
| LINUX | vlan0.30 | 10.X.30.1/24 | ✅ |
| SERVER | vlan0.40 | 10.X.40.1/24 | ✅ |
| CLIENT | vlan0.50 | 10.X.50.1/24 | ✅ |
| DMZ | vlan0.60 | 10.X.60.1/24 | ✅ |
| WG_LAB | wg0 | 10.Y.0.1/24 | ✅ |

## System Settings

- **System → Settings → General:** Hostname `opnsense`, Domain `lab.internal`, DNS `10.X.20.10` (after dc01 is built) with `1.1.1.1` as fallback.
- **Services → Unbound DNS:** optional. Clients should use dc01 for DNS; dc01 forwards to Unbound or a public resolver.
- **Services → Network Time:** enable on MGMT so switches and routers can sync NTP from `10.X.10.1`.
- **System → Settings → Administration:** restrict the web GUI to the MGMT and WG_LAB interfaces only.
- **Backups:** *System → Configuration → Backups*. Download `config.xml` after every change, but **never commit it to Git**, because it contains password hashes and private keys.
