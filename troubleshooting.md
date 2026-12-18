# Troubleshooting & Verification

## Quick Verification Commands

### Cisco C2960
```
show vlan brief
show interfaces trunk
show interfaces status
show mac address-table dynamic
show port-security interface fa0/5
show ip interface brief
```

### Cisco ISR4331
```
show ip interface brief
show ip route
show interfaces gi0/0/1.10
show running-config | section interface
```

### Proxmox
```
cat /etc/network/interfaces
bridge vlan show
ip -br addr
qm config <vmid> | grep net
```

### Windows Server
```powershell
Get-NetIPConfiguration
Get-DhcpServerv4Scope
Get-DhcpServerv4Lease -ScopeId 10.X.50.0
Resolve-DnsName dc01.lab.internal
dcdiag /q
```

### Linux
```bash
ip -br addr
ip route
resolvectl status
docker ps
```

## Common Problems

| Symptom | Likely Cause | Fix |
|---|---|---|
| Clients on VLAN 50 get 169.254.x.x | DHCP relay not set up | Enable DHCP Relay on OPNsense for VLAN 50 → 10.X.20.10; allow UDP 67/68 |
| VM can't reach its gateway | Missing VLAN tag on the VM NIC, or bridge not VLAN-aware | Set the VLAN tag in Proxmox; confirm `bridge-vlan-aware yes` |
| Trunk up but no traffic on one VLAN | VLAN missing from `allowed vlan` list on one side | `show interfaces trunk` on both ends |
| `%CDP-4-NATIVE_VLAN_MISMATCH` | Native VLAN differs between ends | Set `native vlan 999` on both ends |
| Can't SSH to switch | No RSA keys, or wrong VLAN 10 default gateway | `crypto key generate rsa modulus 2048`; `ip default-gateway 10.X.10.1` |
| Domain join fails from VLAN 50 | AD ports blocked or client using the wrong DNS | Confirm the `AD_Ports` rule; client DNS must be 10.X.20.10 |
| VPN connects but can't reach the lab | WireGuard interface rules missing or AllowedIPs wrong | Add rules on the WG interface; check client `AllowedIPs` |
| Two devices answer at `.1` | ISR alt mode and OPNsense both active | Disable the matching OPNsense VLAN interface while using alt mode |
