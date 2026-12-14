
#requires -RunAsAdministrator
# AD Health Dashboard - Read-only monitoring
# Run on DC1 using elevated PowerShell.
# Press Ctrl+C to exit.

$RefreshSeconds = 30
$ErrorWindowHours = 24

Import-Module ActiveDirectory -ErrorAction Stop

$Services = @(
    'NTDS', 'DNS', 'Netlogon', 'KDC', 'ADWS', 'DFSR'
)

function Get-Check {
    param(
        [string]$Name,
        [scriptblock]$Test
    )

    try {
        $result = & $Test
        if ($result -is [bool]) {
            return [pscustomobject]@{
                Name = $Name
                Status = if ($result) { 'OK' } else { 'WARN' }
                Detail = if ($result) { 'Passed' } else { 'Check required' }
            }
        }

        return [pscustomobject]@{
            Name = $Name
            Status = 'OK'
            Detail = [string]$result
        }
    }
    catch {
        return [pscustomobject]@{
            Name = $Name
            Status = 'ERROR'
            Detail = $_.Exception.Message
        }
    }
}

function Show-Section {
    param([string]$Title)
    Write-Host "`n $Title" -ForegroundColor Cyan
    Write-Host ('-' * 88) -ForegroundColor DarkGray
}

function Show-Checks {
    param([object[]]$Items)

    foreach ($item in $Items) {
        $color = switch ($item.Status) {
            'OK'    { 'Green' }
            'WARN'  { 'Yellow' }
            'ERROR' { 'Red' }
            default { 'Gray' }
        }

        Write-Host (" [{0,-5}] {1,-27} {2}" -f
            $item.Status, $item.Name, $item.Detail) -ForegroundColor $color
    }
}

while ($true) {
    try {
        $domain = Get-ADDomain -ErrorAction Stop
        $forest = Get-ADForest -ErrorAction Stop
        $dcs = @(Get-ADDomainController -Filter * -ErrorAction Stop)
        $since = (Get-Date).AddHours(-$ErrorWindowHours)

        Clear-Host
        Write-Host '========================================================' -ForegroundColor Cyan
        Write-Host '           ACTIVE DIRECTORY HEALTH DASHBOARD' -ForegroundColor Cyan
        Write-Host '========================================================' -ForegroundColor Cyan
        Write-Host (" Server: {0} | Domain: {1}" -f $env:COMPUTERNAME, $domain.DNSRoot)
        Write-Host (" OS: {0} | Refreshed: {1}" -f
            (Get-CimInstance Win32_OperatingSystem).Caption,
            (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
        Write-Host (" Refresh: {0}s | Error window: {1}h" -f
            $RefreshSeconds, $ErrorWindowHours)

        # DOMAIN
        Show-Section 'DOMAIN & DOMAIN CONTROLLERS'
        Write-Host (" Forest: {0} | Domain mode: {1}" -f
            $forest.Name, $domain.DomainMode)
        Write-Host (" PDC Emulator: {0}" -f $domain.PDCEmulator)
        Write-Host (" Domain controllers found: {0}" -f $dcs.Count)

        $dcs | ForEach-Object {
            $roles = if ($_.OperationMasterRoles) {
                $_.OperationMasterRoles -join ', '
            } else { 'None' }

            Write-Host ("  {0,-28} IP: {1,-16} GC: {2,-5} Roles: {3}" -f
                $_.HostName, $_.IPv4Address, $_.IsGlobalCatalog, $roles)
        }

        # SERVICES
        Show-Section 'CORE SERVICES'
        $serviceChecks = foreach ($name in $Services) {
            $svc = Get-Service -Name $name -ErrorAction SilentlyContinue
            if (!$svc) {
                [pscustomobject]@{
                    Name = $name
                    Status = 'WARN'
                    Detail = 'Service not found'
                }
            } elseif ($svc.Status -eq 'Running') {
                [pscustomobject]@{
                    Name = $name
                    Status = 'OK'
                    Detail = 'Running'
                }
            } else {
                [pscustomobject]@{
                    Name = $name
                    Status = 'ERROR'
                    Detail = "Service is $($svc.Status)"
                }
            }
        }
        Show-Checks $serviceChecks

        # AD DIAGNOSTICS
        Show-Section 'ACTIVE DIRECTORY DIAGNOSTICS'
        $dcdiagOutput = & dcdiag.exe /s:$env:COMPUTERNAME /q 2>&1
        $dcdiagExit = $LASTEXITCODE

        if ($dcdiagExit -eq 0 -and !$dcdiagOutput) {
            Show-Checks @([pscustomobject]@{
                Name = 'DCDIAG'
                Status = 'OK'
                Detail = 'No quiet-mode failures reported'
            })
        } else {
            Show-Checks @([pscustomobject]@{
                Name = 'DCDIAG'
                Status = 'ERROR'
                Detail = (($dcdiagOutput | Out-String).Trim() -replace '\s+', ' ')
            })
        }

        # DNS
        Show-Section 'DNS RESOLUTION'
        $dnsChecks = @(
            Get-Check 'Domain DNS record' {
                Resolve-DnsName $domain.DNSRoot -Type SOA -ErrorAction Stop |
                    Select-Object -First 1 -ExpandProperty Name
            }
            Get-Check 'LDAP locator record' {
                Resolve-DnsName "_ldap._tcp.dc._msdcs.$($domain.DNSRoot)" `
                    -Type SRV -ErrorAction Stop |
                    Select-Object -First 1 -ExpandProperty NameTarget
            }
            Get-Check 'External DNS (example.com)' {
                Resolve-DnsName example.com -Type A -ErrorAction Stop |
                    Select-Object -First 1 -ExpandProperty IPAddress
            }
        )
        Show-Checks $dnsChecks

        # REPLICATION
        Show-Section 'REPLICATION'
        $repOutput = & repadmin.exe /replsummary 2>&1
        if ($LASTEXITCODE -eq 0) {
            $repOutput | ForEach-Object {
                Write-Host " $_" -ForegroundColor Gray
            }
            if ($dcs.Count -eq 1) {
                Write-Host ' Single DC: no partner replication is expected.' -ForegroundColor Yellow
            }
        } else {
            Write-Host ($repOutput | Out-String) -ForegroundColor Red
        }

        # SYSVOL
        Show-Section 'SYSVOL & NETLOGON'
        $shareChecks = foreach ($shareName in @('SYSVOL', 'NETLOGON')) {
            $share = Get-SmbShare -Name $shareName -ErrorAction SilentlyContinue
            [pscustomobject]@{
                Name = $shareName
                Status = if ($share) { 'OK' } else { 'ERROR' }
                Detail = if ($share) { $share.Path } else { 'Share missing' }
            }
        }
        Show-Checks $shareChecks

        $dfsrInfo = Get-CimInstance -Namespace root\MicrosoftDFS `
            -ClassName DfsrReplicatedFolderInfo -ErrorAction SilentlyContinue |
            Select-Object -First 5

        if ($dfsrInfo) {
            $dfsrInfo | ForEach-Object {
                $stateLabel = switch ($_.State) {
                    0 { 'Uninitialized' }
                    1 { 'Initialized' }
                    2 { 'Initial Sync' }
                    3 { 'Auto Recovery' }
                    4 { 'Normal' }
                    5 { 'Error' }
                    default { "State $($_.State)" }
                }
                $color = if ($_.State -eq 4) { 'Green' } else { 'Yellow' }
                Write-Host (" DFSR: {0} | {1}" -f
                    $_.ReplicatedFolderName, $stateLabel) -ForegroundColor $color
            }
        } else {
            Write-Host ' DFSR state unavailable or no replicated folders returned.' `
                -ForegroundColor Yellow
        }

        # TIME
        Show-Section 'TIME SYNCHRONIZATION'
        $timeStatus = & w32tm.exe /query /status 2>&1
        $timeStatus | ForEach-Object { Write-Host " $_" -ForegroundColor Gray }

        # EVENTS
        Show-Section "RECENT WARNINGS & ERRORS (LAST $ErrorWindowHours HOURS)"
        $logs = @('Directory Service', 'DFS Replication', 'DNS Server', 'System')
        $events = foreach ($log in $logs) {
            try {
                Get-WinEvent -FilterHashtable @{
                    LogName = $log
                    Level = 1, 2, 3
                    StartTime = $since
                } -MaxEvents 100 -ErrorAction Stop |
                    Select-Object -First 10
            } catch {
                # An unavailable or empty log is not a dashboard failure.
            }
        }

        $events = @($events | Sort-Object TimeCreated -Descending |
            Select-Object -First 12)

        if ($events.Count -eq 0) {
            Write-Host ' No matching events found.' -ForegroundColor Green
        } else {
            foreach ($event in $events) {
                $level = switch ($event.Level) {
                    1 { 'CRITICAL' }
                    2 { 'ERROR' }
                    3 { 'WARNING' }
                    default { 'INFO' }
                }
                $color = if ($event.Level -le 2) { 'Red' } else { 'Yellow' }
                $message = ($event.Message -replace '\s+', ' ').Trim()
                if ($message.Length -gt 145) {
                    $message = $message.Substring(0, 145) + '...'
                }

                Write-Host (" [{0}] {1:HH:mm:ss} {2} ID {3}: {4}" -f
                    $level, $event.TimeCreated, $event.LogName,
                    $event.Id, $message) -ForegroundColor $color
            }
        }

        Write-Host "`n Press Ctrl+C to stop. Refreshing in $RefreshSeconds seconds..." `
            -ForegroundColor Cyan
        Start-Sleep -Seconds $RefreshSeconds
    }
    catch {
        Write-Host "`nDashboard error: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host 'Retrying in 10 seconds...' -ForegroundColor Yellow
        Start-Sleep -Seconds 10
    }
}

