# OPNsense Firewall Rules

Rules are evaluated top-down, first match wins, on the **inbound** interface. Each VLAN ends with an implicit deny; add an explicit logged block for visibility. Port aliases are defined in [`docs/firewall-policy.md`](../../docs/firewall-policy.md).

Create alias **`RFC1918`** = `10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16` so "internet only" rules are easy to write.

## MGMT (VLAN 10)
| # | Action | Proto | Source | Destination | Port | Description |
|:-:|---|---|---|---|---|---|
| 1 | Pass | any | MGMT net | any | any | Management has full access |

## WINDOWS (VLAN 20)
| # | Action | Proto | Source | Destination | Port | Description |
|:-:|---|---|---|---|---|---|
| 1 | Pass | TCP/UDP | WINDOWS net | WINDOWS net | any | Intra-VLAN |
| 2 | Pass | UDP/TCP | WINDOWS net | 10.X.30.10 | Syslog_Ports | Logs to lnx01 |
| 3 | Pass | any | 10.X.20.10 | CLIENT net | AD_Ports | DC → clients (GPO / RPC) |
| 4 | Block (log) | any | WINDOWS net | RFC1918 | any | Block other internal |
| 5 | Pass | any | WINDOWS net | !RFC1918 | any | Internet |

## LINUX (VLAN 30)
| # | Action | Proto | Source | Destination | Port | Description |
|:-:|---|---|---|---|---|---|
| 1 | Pass | TCP/UDP | LINUX net | 10.X.20.10 | DNS_Ports | DNS |
| 2 | Pass | any | 10.X.30.10 | SERVER net, DMZ net | Monitor_Ports | Uptime Kuma checks |
| 3 | Block (log) | any | LINUX net | RFC1918 | any | Block other internal |
| 4 | Pass | any | LINUX net | !RFC1918 | any | Internet |

## SERVER (VLAN 40)
| # | Action | Proto | Source | Destination | Port | Description |
|:-:|---|---|---|---|---|---|
| 1 | Pass | TCP/UDP | SERVER net | 10.X.20.10 | AD_Ports | DNS / domain services |
| 2 | Pass | UDP/TCP | SERVER net | 10.X.30.10 | Syslog_Ports | Logs |
| 3 | Block (log) | any | SERVER net | RFC1918 | any | Block other internal |
| 4 | Pass | any | SERVER net | !RFC1918 | any | Internet |

## CLIENT (VLAN 50)
| # | Action | Proto | Source | Destination | Port | Description |
|:-:|---|---|---|---|---|---|
| 1 | Pass | TCP/UDP | CLIENT net | 10.X.20.10 | AD_Ports | Domain join, auth, DNS |
| 2 | Pass | TCP | CLIENT net | 10.X.40.10 | Jellyfin_Ports | Media |
| 3 | Block (log) | any | CLIENT net | RFC1918 | any | Block other internal |
| 4 | Pass | any | CLIENT net | !RFC1918 | any | Internet |

## DMZ (VLAN 60)
| # | Action | Proto | Source | Destination | Port | Description |
|:-:|---|---|---|---|---|---|
| 1 | Pass | TCP/UDP | DMZ net | DMZ address | 53 | DNS via OPNsense Unbound (not AD) |
| 2 | Pass | UDP/TCP | DMZ net | 10.X.30.10 | Syslog_Ports | Logs only |
| 3 | Block (log) | any | DMZ net | RFC1918 | any | **No inbound pivoting** |
| 4 | Pass | any | DMZ net | !RFC1918 | any | Internet |

## WG_LAB (WireGuard)
| # | Action | Proto | Source | Destination | Port | Description |
|:-:|---|---|---|---|---|---|
| 1 | Pass | any | WG_LAB net | MGMT net | any | Admin access |
| 2 | Pass | any | WG_LAB net | WINDOWS net, LINUX net, SERVER net | any | Lab services |
| 3 | Block (log) | any | WG_LAB net | any | any | Everything else |

## WAN
| # | Action | Proto | Source | Destination | Port | Description |
|:-:|---|---|---|---|---|---|
| 1 | Pass | UDP | any | WAN address | 51820 | WireGuard |
| — | Block | any | any | any | any | Default deny (built-in) |

> Optional DMZ publishing: add a **Port Forward** (NAT) on WAN → `10.X.60.10` only for the specific service port, never to other VLANs.
