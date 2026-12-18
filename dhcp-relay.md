# DHCP Relay → Windows Server

dc01 (`10.X.20.10`) is the only DHCP server. Clients on other VLANs send DHCP broadcasts, which don't cross routers, so OPNsense relays them as unicast to dc01.

## OPNsense Steps

1. **Disable** OPNsense's own DHCP server (*Services → ISC DHCPv4 / Kea*) on every VLAN interface.
2. **Services → DHCRelay → Destinations:** add `dc01` = `10.X.20.10`.
3. **Services → DHCRelay → Relays:** add a relay for each of **MGMT, LINUX, SERVER, CLIENT**, all pointing to destination `dc01`.
   - Not needed on WINDOWS (dc01 is on that VLAN). Not used on DMZ (static only).
4. **Firewall:** OPNsense itself sends the relayed packets, so no extra inter-VLAN rule is needed. Confirm UDP 67 is allowed *into* each VLAN interface from its clients (the default rules above do this).

## How dc01 Picks the Right Scope

The relay fills in the **giaddr** field with the VLAN interface IP (for example `10.X.50.1`). Windows DHCP matches that address to the `10.X.50.0` scope automatically.

## Cisco Equivalent (alt mode)

```
interface GigabitEthernet0/0/1.50
 ip helper-address 10.X.20.10
```
