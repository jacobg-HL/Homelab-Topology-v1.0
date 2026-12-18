<#
.SYNOPSIS
    Quick health check of key homelab hosts from Windows.
    Run from VLAN 10 or over WireGuard:  .\Test-LabConnectivity.ps1
#>

# Set to your real first two octets (repo uses placeholders)
$Prefix = '10.X'

$hosts = @(
    @{ Name = 'OPNsense GW';       IP = "$Prefix.10.1";  Port = 443  }
    @{ Name = 'ISR4331';           IP = "$Prefix.10.2";  Port = 22   }
    @{ Name = 'C2960';             IP = "$Prefix.10.3";  Port = 22   }
    @{ Name = 'Proxmox VE';        IP = "$Prefix.10.4";  Port = 8006 }
    @{ Name = 'dc01 DNS';          IP = "$Prefix.20.10"; Port = 53   }
    @{ Name = 'dc01 LDAP';         IP = "$Prefix.20.10"; Port = 389  }
    @{ Name = 'lnx01 Portainer';   IP = "$Prefix.30.10"; Port = 9443 }
    @{ Name = 'lnx01 Uptime Kuma'; IP = "$Prefix.30.10"; Port = 3001 }
    @{ Name = 'Jellyfin';          IP = "$Prefix.40.10"; Port = 8096 }
)

$results = foreach ($h in $hosts) {
    $ok = Test-NetConnection -ComputerName $h.IP -Port $h.Port -InformationLevel Quiet -WarningAction SilentlyContinue
    [pscustomobject]@{ Host = $h.Name; IP = $h.IP; Port = $h.Port; Result = if ($ok) { 'PASS' } else { 'FAIL' } }
}

try {
    $dns = Resolve-DnsName -Name 'dc01.lab.internal' -Server "$Prefix.20.10" -ErrorAction Stop
    $results += [pscustomobject]@{ Host = 'DNS dc01.lab.internal'; IP = $dns.IPAddress; Port = 53; Result = 'PASS' }
} catch {
    $results += [pscustomobject]@{ Host = 'DNS dc01.lab.internal'; IP = '-'; Port = 53; Result = 'FAIL' }
}

$results | Format-Table -AutoSize
$failed = ($results | Where-Object Result -eq 'FAIL').Count
Write-Host "Failed checks: $failed" -ForegroundColor ($(if ($failed) { 'Red' } else { 'Green' }))
