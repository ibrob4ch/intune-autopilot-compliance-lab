<#
.SYNOPSIS
    Audits Intune-managed devices and reports those failing baseline compliance.

.DESCRIPTION
    Connects to Microsoft Graph, pulls all managed devices, and flags devices that:
      - Are marked non-compliant by Intune's own compliance policy evaluation
      - Have not checked in within a configurable staleness window (default: 14 days)
      - Report an outdated OS build below a configurable minimum

    Outputs a CSV report suitable for a compliance review or ticket creation.

.NOTES
    Requires: Microsoft.Graph.DeviceManagement module
    Scopes needed: DeviceManagementManagedDevices.Read.All

.EXAMPLE
    .\Get-NonCompliantDevices.ps1 -StaleDays 14 -MinOSBuild "22631" -OutputPath ".\compliance-report.csv"
#>

param(
    [int]$StaleDays = 14,
    [string]$MinOSBuild = "22631",  # Windows 11 23H2 build baseline example
    [string]$OutputPath = ".\compliance-report.csv"
)

# Connect to Graph with least-privilege read scope
Connect-MgGraph -Scopes "DeviceManagementManagedDevices.Read.All"

Write-Host "Fetching managed devices from Intune..." -ForegroundColor Cyan

$devices = Get-MgDeviceManagementManagedDevice -All

$staleThreshold = (Get-Date).AddDays(-$StaleDays)
$flaggedDevices = @()

foreach ($device in $devices) {

    $issues = @()

    # Check 1: Intune-reported compliance state
    if ($device.ComplianceState -ne "compliant") {
        $issues += "ComplianceState=$($device.ComplianceState)"
    }

    # Check 2: Last check-in staleness
    if ($device.LastSyncDateTime -lt $staleThreshold) {
        $daysSinceSync = (New-TimeSpan -Start $device.LastSyncDateTime -End (Get-Date)).Days
        $issues += "StaleCheckIn=${daysSinceSync}days"
    }

    # Check 3: OS build below minimum baseline (Windows only)
    if ($device.OperatingSystem -eq "Windows" -and $device.OSVersion) {
        $buildNumber = ($device.OSVersion -split '\.')[2]
        if ($buildNumber -and [int]$buildNumber -lt [int]$MinOSBuild) {
            $issues += "OutdatedBuild=$buildNumber"
        }
    }

    if ($issues.Count -gt 0) {
        $flaggedDevices += [PSCustomObject]@{
            DeviceName       = $device.DeviceName
            UserPrincipalName = $device.UserPrincipalName
            OS               = $device.OperatingSystem
            OSVersion        = $device.OSVersion
            LastSyncDateTime = $device.LastSyncDateTime
            ComplianceState  = $device.ComplianceState
            Issues           = ($issues -join "; ")
        }
    }
}

if ($flaggedDevices.Count -eq 0) {
    Write-Host "No non-compliant devices found. Fleet is clean." -ForegroundColor Green
} else {
    Write-Host "$($flaggedDevices.Count) device(s) flagged for review." -ForegroundColor Yellow
    $flaggedDevices | Export-Csv -Path $OutputPath -NoTypeInformation
    Write-Host "Report written to $OutputPath" -ForegroundColor Cyan
}

Disconnect-MgGraph
