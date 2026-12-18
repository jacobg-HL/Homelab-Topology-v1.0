# Proxmox VM Inventory

| VMID | Name | OS | vCPU | RAM | Disk | Bridge | VLAN Tag | IP | Role |
|:---:|---|---|:---:|:---:|:---:|---|:---:|---|---|
| 100 | dc01 | Windows Server 2022 | 2 | 4 GB | 60 GB | vmbr0 | 20 | 10.X.20.10 | AD DS, DNS, DHCP, AD CS |
| 101 | lnx01 | Ubuntu Server 24.04 LTS | 2 | 4 GB | 64 GB | vmbr0 | 30 | 10.X.30.10 | Docker, logging, tools |
| 102 | jellyfin01 | Ubuntu Server 24.04 LTS | 2 | 4 GB | 32 GB + media | vmbr0 | 40 | 10.X.40.10 | Jellyfin |
| 103 | win-client01 | Windows 11 | 2 | 4 GB | 64 GB | vmbr0 | 50 | DHCP | Domain-joined test client |
| 104 | dmz01 | Debian 12 | 1 | 1 GB | 16 GB | vmbr0 | 60 | 10.X.60.10 | Public/test services |
| 110+ | lab-* | Various | — | — | — | vmbr0 | as needed | — | Testing, security tools |

## Creating a Tagged VM NIC (CLI)

```bash
# Example: put VM 103 on the Client VLAN
qm set 103 --net0 virtio,bridge=vmbr0,tag=50,firewall=1
```

## Recommended VM Settings

- **Windows VMs:** Machine `q35`, BIOS `OVMF (UEFI)`, add an EFI disk + TPM v2.0 (needed for Windows 11), and use **VirtIO** drivers (mount the `virtio-win.iso`).
- **Linux VMs:** Enable **QEMU Guest Agent** (`apt install qemu-guest-agent`).
- **Backups:** *Datacenter → Backup* nightly snapshot to separate storage.
