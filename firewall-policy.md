# Inter-VLAN Firewall Policy

Default stance: **deny everything between VLANs**, then allow only what each zone needs. Rules are applied *inbound* on the source VLAN interface in OPNsense.

## Policy Matrix

| Source ↓ / Dest → | MGMT (10) | WIN (20) | LINUX (30) | SERVER (40) | CLIENT (50) | DMZ (60) | Internet |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| **MGMT (10)** | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **WIN (20)** | ❌ | ✅ | ⚠️ syslog | ❌ | ⚠️ AD/GPO | ❌ | ✅ |
| **LINUX (30)** | ❌ | ⚠️ DNS | ✅ | ⚠️ monitoring | ❌ | ⚠️ monitoring | ✅ |
| **SERVER (40)** | ❌ | ⚠️ DNS/AD | ⚠️ syslog | ✅ | ❌ | ❌ | ✅ |
| **CLIENT (50)** | ❌ | ⚠️ AD/DNS | ❌ | ⚠️ Jellyfin | ✅ | ❌ | ✅ |
| **DMZ (60)** | ❌ | ❌ | ⚠️ syslog | ❌ | ❌ | ✅ | ✅ |
| **WireGuard** | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |

✅ allowed &nbsp; ⚠️ specific ports only (below) &nbsp; ❌ denied

## Service Port Aliases (OPNsense → Firewall → Aliases)

| Alias | Ports | Used For |
|---|---|---|
| `AD_Ports` | TCP/UDP 53, 88, 123, 135, 389, 445, 464, 636, 3268-3269, 49152-65535 | Domain join, auth, GPO |
| `DNS_Ports` | TCP/UDP 53 | Name resolution |
| `Syslog_Ports` | UDP 514, TCP 514/6514 | Log shipping to lnx01 |
| `Jellyfin_Ports` | TCP 8096, 8920 | Media streaming |
| `Monitor_Ports` | ICMP, TCP 80/443, UDP 161 | Uptime Kuma / SNMP |

## Key Principles

1. **Management is a privileged zone.** Only VLAN 10 and VPN users can reach device admin interfaces (SSH, Proxmox 8006, OPNsense web GUI).
2. **DMZ can't start connections inward.** It can only send logs to lnx01 and reach the internet.
3. **Clients are untrusted.** They get AD/DNS and Jellyfin only.
4. **Log everything that's blocked.** Enable logging on default-deny rules for troubleshooting practice.
5. **Anti-lockout:** keep OPNsense's anti-lockout rule on VLAN 10 until VPN access is tested.
