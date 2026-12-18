# WireGuard on OPNsense

OPNsense 24.x+ includes WireGuard natively: *VPN → WireGuard*.

## 1. Instance (server)

| Field | Value |
|---|---|
| Name | `wg-lab` |
| Public / Private key | Click **Generate** (keep the private key off GitHub) |
| Listen port | `51820` |
| Tunnel address | `10.Y.0.1/24` |
| Disable routes | unchecked |

## 2. Peer (one per device)

| Field | Value |
|---|---|
| Name | `jacob-laptop` |
| Public key | Laptop's public key |
| Allowed IPs | `10.Y.0.2/32` |
| Instance | `wg-lab` |

## 3. Assign & Firewall

1. *Interfaces → Assignments*: assign `wg0` as **WG_LAB**, enable it, and leave IPv4 as None (the instance sets the address).
2. *Firewall → Rules → WAN*: pass UDP `51820` to WAN address.
3. *Firewall → Rules → WG_LAB*: see [`firewall-rules.md`](../opnsense/firewall-rules.md#wg_lab-wireguard).
4. *VPN → WireGuard → General*: **Enable WireGuard** → Apply.

## 4. Generate Laptop Keys

```bash
wg genkey | tee laptop.key | wg pubkey > laptop.pub
```
Paste `laptop.pub` into the peer on OPNsense. Put `laptop.key` only in the local client config.

## 5. Test

```bash
sudo wg-quick up ./wg-lab.conf
ping 10.Y.0.1        # tunnel
ping 10.X.10.1     # OPNsense MGMT
ssh admin@10.X.10.3
```
Test from **outside** your network (phone hotspot), since many routers don't support hairpin NAT.

> Dynamic public IP? Use OPNsense's **Dynamic DNS** plugin (`os-ddclient`) and point `Endpoint` at the hostname.
