#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Step 2: Install AD DS + DNS and promote dc01 to a new forest: lab.internal
.NOTES
    Prompts for the DSRM (Safe Mode) password so it is never stored in the script.
    The server reboots automatically when promotion finishes.
#>

$DomainName  = 'lab.internal'
$NetBIOSName = 'LAB'

Install-WindowsFeature -Name AD-Domain-Services, DNS, RSAT-AD-Tools, RSAT-DNS-Server `
    -IncludeManagementTools

$DSRMPassword = Read-Host -AsSecureString 'Enter DSRM (Safe Mode) password'

Import-Module ADDSDeployment
Install-ADDSForest `
    -DomainName $DomainName `
    -DomainNetbiosName $NetBIOSName `
    -DomainMode 'WinThreshold' `
    -ForestMode 'WinThreshold' `
    -InstallDns:$true `
    -CreateDnsDelegation:$false `
    -DatabasePath 'C:\Windows\NTDS' `
    -LogPath 'C:\Windows\NTDS' `
    -SysvolPath 'C:\Windows\SYSVOL' `
    -SafeModeAdministratorPassword $DSRMPassword `
    -NoRebootOnCompletion:$false `
    -Force:$true
