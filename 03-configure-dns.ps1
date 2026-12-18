#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 3: DNS. Point dc01 at itself, add forwarders, reverse zones, and A records
    for lab infrastructure. Also creates a basic OU structure.
#>

$Zone = 'lab.internal'
$InterfaceAlias = (Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1).Name

# dc01 uses itself for DNS (loopback after its own IP)
Set-DnsClientServerAddress -InterfaceAlias $InterfaceAlias -ServerAddresses '10.X.20.10','127.0.0.1'

# Forwarders: OPNsense Unbound first, public fallback
Set-DnsServerForwarder -IPAddress '10.X.10.1','1.1.1.1' -PassThru

# Reverse lookup zones for every lab VLAN
foreach ($net in '10','20','30','40','50','60') {
    $netId = "10.X.$net.0/24"
    if (-not (Get-DnsServerZone -Name "$net.168.192.in-addr.arpa" -ErrorAction SilentlyContinue)) {
        Add-DnsServerPrimaryZone -NetworkId $netId -ReplicationScope 'Forest' -DynamicUpdate Secure
    }
}

# Static A + PTR records for infrastructure
$records = @(
    @{ Name = 'opnsense';   IP = '10.X.10.1'  }
    @{ Name = 'isr4331';    IP = '10.X.10.2'  }
    @{ Name = 'c2960';      IP = '10.X.10.3'  }
    @{ Name = 'pve01';      IP = '10.X.10.4'  }
    @{ Name = 'lnx01';      IP = '10.X.30.10' }
    @{ Name = 'jellyfin01'; IP = '10.X.40.10' }
    @{ Name = 'dmz01';      IP = '10.X.60.10' }
)
foreach ($r in $records) {
    if (-not (Get-DnsServerResourceRecord -ZoneName $Zone -Name $r.Name -ErrorAction SilentlyContinue)) {
        Add-DnsServerResourceRecordA -ZoneName $Zone -Name $r.Name -IPv4Address $r.IP -CreatePtr
        Write-Host "Added $($r.Name).$Zone -> $($r.IP)" -ForegroundColor Green
    }
}

# Friendly aliases
Add-DnsServerResourceRecordCName -ZoneName $Zone -Name 'proxmox' -HostNameAlias "pve01.$Zone" -ErrorAction SilentlyContinue
Add-DnsServerResourceRecordCName -ZoneName $Zone -Name 'media'   -HostNameAlias "jellyfin01.$Zone" -ErrorAction SilentlyContinue

# Basic OU structure
$base = (Get-ADDomain).DistinguishedName
New-ADOrganizationalUnit -Name 'Homelab' -Path $base -ErrorAction SilentlyContinue
foreach ($ou in 'Users','Workstations','Servers','Groups','Service Accounts') {
    New-ADOrganizationalUnit -Name $ou -Path "OU=Homelab,$base" -ErrorAction SilentlyContinue
}

Write-Host 'DNS + OU configuration complete.' -ForegroundColor Cyan
