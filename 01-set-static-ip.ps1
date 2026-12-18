#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 1: Static IP + hostname for dc01 (VLAN 20).
.NOTES
    The VM NIC must be tagged VLAN 20 in Proxmox. Reboots at the end.
#>

$InterfaceAlias = (Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1).Name
$IPAddress      = '10.X.20.10'
$PrefixLength   = 24
$Gateway        = '10.X.20.1'
$TempDNS        = '1.1.1.1'      # Changed to 127.0.0.1 after AD DS is installed
$NewHostname    = 'dc01'

Write-Host "Configuring $InterfaceAlias -> $IPAddress/$PrefixLength" -ForegroundColor Cyan

Set-NetIPInterface -InterfaceAlias $InterfaceAlias -Dhcp Disabled
Get-NetIPAddress -InterfaceAlias $InterfaceAlias -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Remove-NetIPAddress -Confirm:$false
Get-NetRoute -InterfaceAlias $InterfaceAlias -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
    Remove-NetRoute -Confirm:$false

New-NetIPAddress -InterfaceAlias $InterfaceAlias -IPAddress $IPAddress `
    -PrefixLength $PrefixLength -DefaultGateway $Gateway | Out-Null
Set-DnsClientServerAddress -InterfaceAlias $InterfaceAlias -ServerAddresses $TempDNS

Set-TimeZone -Id 'Eastern Standard Time'

if ($env:COMPUTERNAME -ne $NewHostname) {
    Rename-Computer -NewName $NewHostname -Force
    Write-Host "Renamed to $NewHostname. Rebooting..." -ForegroundColor Yellow
    Restart-Computer -Force
}
