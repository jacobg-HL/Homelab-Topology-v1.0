#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 4: Install DHCP, authorize it in AD, and create scopes for VLANs 10-50.
.NOTES
    VLAN 60 (DMZ) is static only. Clients outside VLAN 20 reach this server
    through DHCP relay on OPNsense (see configs/opnsense/dhcp-relay.md).
#>

$DnsServer = '10.X.20.10'
$Domain    = 'lab.internal'
$DcFqdn    = "dc01.$Domain"

Install-WindowsFeature -Name DHCP -IncludeManagementTools

# Create the DHCP security groups and authorize the server in AD
netsh dhcp add securitygroups | Out-Null
Restart-Service dhcpserver
Add-DhcpServerInDC -DnsName $DcFqdn -IPAddress $DnsServer

# Clear the Server Manager "post-install configuration" flag
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12' -Name 'ConfigurationState' -Value 2

$scopes = @(
    @{ Vlan = 10; Name = 'VLAN10-Management' }
    @{ Vlan = 20; Name = 'VLAN20-Windows'    }
    @{ Vlan = 30; Name = 'VLAN30-Linux'      }
    @{ Vlan = 40; Name = 'VLAN40-Server'     }
    @{ Vlan = 50; Name = 'VLAN50-Clients'    }
)

foreach ($s in $scopes) {
    $net   = "10.X.$($s.Vlan)"
    $scope = "$net.0"

    if (-not (Get-DhcpServerv4Scope -ScopeId $scope -ErrorAction SilentlyContinue)) {
        Add-DhcpServerv4Scope -Name $s.Name `
            -StartRange "$net.50" -EndRange "$net.200" `
            -SubnetMask 255.255.255.0 -LeaseDuration (New-TimeSpan -Days 8) -State Active
    }

    Set-DhcpServerv4OptionValue -ScopeId $scope `
        -Router "$net.1" -DnsServer $DnsServer -DnsDomain $Domain

    Write-Host "Scope $scope ($($s.Name)) : $net.50 - $net.200  GW $net.1" -ForegroundColor Green
}

# Clients get shorter leases
Set-DhcpServerv4Scope -ScopeId '10.X.50.0' -LeaseDuration (New-TimeSpan -Days 1)

# Dynamic DNS updates for clients
Set-DhcpServerv4DnsSetting -DynamicUpdates Always -DeleteDnsRROnLeaseExpiry $true

Get-DhcpServerv4Scope | Format-Table ScopeId, Name, StartRange, EndRange, State -AutoSize
