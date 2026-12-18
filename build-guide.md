# Build Guide

Build order matters — each phase depends on the one before it.

## Phase 1 — Edge Firewall (OPNsense)
1. Install OPNsense on dedicated hardware (2+ NICs: WAN + LAN).
2. Assign **WAN** = DHCP from ISP, **LAN** = parent trunk interface (no IP).
3. Create VLANs 10, 20, 30, 40, 50, 60 on the LAN parent → [`configs/opnsense/interfaces.md`](../configs/opnsense/interfaces.md).
4. Give each VLAN interface its `.1` gateway address.
5. Apply firewall rules → [`configs/opnsense/firewall-rules.md`](../configs/opnsense/firewall-rules.md).

## Phase 2 — Switching (Catalyst 2960)
1. Console in, then paste [`configs/cisco/c2960-switch.cfg`](../configs/cisco/c2960-switch.cfg) (replace `<CHANGE_ME>` values first).
2. Generate RSA keys for SSH: `crypto key generate rsa modulus 2048`.
3. Verify: `show vlan brief`, `show interfaces trunk`, `ping 10.X.10.1`.

## Phase 3 — Core Router (ISR4331)
1. Paste [`configs/cisco/isr4331-router.cfg`](../configs/cisco/isr4331-router.cfg).
2. Verify: `show ip interface brief`, `ping 10.X.10.1`, SSH from VLAN 10.

## Phase 4 — Hypervisor (Proxmox VE)
1. Install Proxmox with management IP `10.X.10.4/24`, gateway `10.X.10.1`.
2. Replace `/etc/network/interfaces` with [`configs/proxmox/interfaces`](../configs/proxmox/interfaces) → `ifreload -a`.
3. Create VMs with the VLAN tags listed in [`configs/proxmox/vm-inventory.md`](../configs/proxmox/vm-inventory.md).

## Phase 5 — Identity (Windows Server)
Run the PowerShell scripts **in order** as Administrator on dc01:
1. `01-set-static-ip.ps1` → reboot
2. `02-install-adds.ps1` → automatic reboot
3. `03-configure-dns.ps1`
4. `04-configure-dhcp.ps1`
5. On OPNsense, enable **DHCP Relay** to `10.X.20.10` → [`configs/opnsense/dhcp-relay.md`](../configs/opnsense/dhcp-relay.md).

## Phase 6 — Linux & Apps
1. Apply [`configs/linux/netplan-01-lab.yaml`](../configs/linux/netplan-01-lab.yaml) → `sudo netplan apply`.
2. Install Docker, then `docker compose up -d` with [`configs/linux/docker-compose.yml`](../configs/linux/docker-compose.yml).
3. Deploy Jellyfin on jellyfin01 with [`configs/jellyfin/docker-compose.yml`](../configs/jellyfin/docker-compose.yml).

## Phase 7 — Remote Access (WireGuard)
1. Configure the WireGuard instance on OPNsense → [`configs/wireguard/opnsense-wg-server.md`](../configs/wireguard/opnsense-wg-server.md).
2. Build the laptop config from [`configs/wireguard/wg-client.conf.example`](../configs/wireguard/wg-client.conf.example).
3. Test from off-site (e.g., phone hotspot).

## Phase 8 — Verify
Run [`scripts/verify-connectivity.sh`](../scripts/verify-connectivity.sh) or [`scripts/Test-LabConnectivity.ps1`](../scripts/Test-LabConnectivity.ps1) from VLAN 10 and confirm every check passes.
