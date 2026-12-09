#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
Sets the Windows 11 feature update target on an Azure Virtual Desktop session host including multi-session hosts.

.DESCRIPTION
Configures the machine-wide Windows Update policy values for selecting a target
Windows 11 feature update release. Run in elevated PowerShell on the session host.
A configured Group Policy or Intune policy can override these values. Windows
Update evaluates the target during its next scan.

.PARAMETER TargetVersion
The Windows 11 feature update release to target. Valid values are 24H2, 25H2,
and 26H2. The default is 26H2.

.EXAMPLE
.\Set-AVDWindows11FeatureUpdateTarget.ps1 -WhatIf

.EXAMPLE
.\Set-AVDWindows11FeatureUpdateTarget.ps1

.EXAMPLE
.\Set-AVDWindows11FeatureUpdateTarget.ps1 -TargetVersion 24H2

.EXAMPLE
.\Set-AVDWindows11FeatureUpdateTarget.ps1 -TargetVersion 25H2
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('24H2', '25H2', '26H2')]
    [string]$TargetVersion = '26H2'
)

$ErrorActionPreference = 'Stop'
$TargetVersion = $TargetVersion.ToUpperInvariant()
$policySubkey = 'SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
$policyPath = "HKLM:\$policySubkey"

if (-not $PSCmdlet.ShouldProcess($policyPath, "Set the feature update target to Windows 11 $TargetVersion")) {
    return
}

$localMachine = [Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine', 'Registry64')
try {
    $policyKey = $localMachine.CreateSubKey($policySubkey)
    try {
        $policyKey.SetValue('ProductVersion', 'Windows 11', 'String')
        $policyKey.SetValue('TargetReleaseVersionInfo', $TargetVersion, 'String')
        $policyKey.SetValue('TargetReleaseVersion', 1, 'DWord')

        [pscustomobject]@{
            ComputerName             = $env:COMPUTERNAME
            ProductVersion           = $policyKey.GetValue('ProductVersion')
            TargetReleaseVersionInfo = $policyKey.GetValue('TargetReleaseVersionInfo')
            TargetReleaseVersion     = $policyKey.GetValue('TargetReleaseVersion')
        }
    }
    finally {
        $policyKey.Dispose()
    }
}
finally {
    $localMachine.Dispose()
}
