<#
  The acceptance suite's runner. Runs the checks of a milestone through harness\run.ps1 and reports each check per run.

  .\acceptance\run.ps1 -Milestone m00                          # every check of M00, in every run of its suite file
  .\acceptance\run.ps1 -Milestone m00 -Checks US-009-1,CTL-01-hold
  .\acceptance\run.ps1 -Finding acceptance\findings\m00\001-....md
  .\acceptance\run.ps1 -Milestone m00 -Runs sp-cba,dedicated-cba
  .\acceptance\run.ps1 -Milestone m00 -List                    # the checks and runs, nothing started

  See acceptance\README.md.
#>
param(
    [string]$Milestone,
    [string[]]$Checks,
    [string]$Finding,
    [string[]]$Runs,
    [switch]$NoBuild,
    [switch]$List
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$acc = $PSScriptRoot
$harness = Join-Path $root 'harness\run.ps1'

function Split-List([string[]]$items) {
    if (-not $items) { return @() }
    return @($items | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}
$Checks = Split-List $Checks
$Runs = Split-List $Runs

if ($Finding) {
    $fpath = if ([IO.Path]::IsPathRooted($Finding)) { $Finding } else { Join-Path $root $Finding }
    $text = Get-Content -LiteralPath $fpath -Raw
    if ($text -match '(?m)^milestone:\s*"?([Mm]\d+)"?\s*$') { if (-not $Milestone) { $Milestone = $Matches[1] } }
    if ($text -match '(?m)^checks:\s*\[([^\]]*)\]') {
        $Checks += @($Matches[1] -split ',' | ForEach-Object { $_.Trim().Trim('"').Trim("'") } | Where-Object { $_ })
    } else { throw "No checks: line in $fpath" }
}
if (-not $Milestone) { throw 'Give -Milestone or -Finding.' }
$Milestone = $Milestone.ToLower()
$suiteFile = Join-Path $acc "suite\$Milestone.psd1"
if (-not (Test-Path $suiteFile)) { throw "No suite file $suiteFile" }
$suite = Import-PowerShellDataFile $suiteFile

# Which mission and run serve which checks. A check may be written "<check>@<run>" to name one run.
$wanted = @{}
foreach ($c in $Checks) {
    $id, $run = $c -split '@', 2
    if (-not $wanted.ContainsKey($id)) { $wanted[$id] = @() }
    if ($run) { $wanted[$id] += $run }
}
$plan = @()
foreach ($m in $suite.Missions) {
    $ids = @($m.Checks)
    if ($wanted.Count -gt 0) { $ids = @($ids | Where-Object { $wanted.ContainsKey($_) }) }
    if ($ids.Count -eq 0) { continue }
    foreach ($r in $m.Runs) {
        if ($Runs.Count -gt 0 -and $Runs -notcontains $r.Name) { continue }
        $runIds = @($ids | Where-Object { -not $wanted.ContainsKey($_) -or $wanted[$_].Count -eq 0 -or $wanted[$_] -contains $r.Name })
        if ($r.Args -contains 'sp') { $runIds = @($runIds | Where-Object { @($m.MultiplayerOnly) -notcontains $_ }) }
        if ($runIds.Count -eq 0) { continue }
        $plan += [pscustomobject]@{ Mission = $m.Mission; Ceiling = $m.CeilingSec; Run = $r.Name; Args = $r.Args; Checks = $runIds; Machines = $(if ($r.Args -contains "sp") { @{} } elseif ($m.MultiplayerMachines) { $m.MultiplayerMachines } else { @{} }); Filtered = ($wanted.Count -gt 0) }
    }
}
$unknown = @($wanted.Keys | Where-Object { $id = $_; -not ($suite.Missions | Where-Object { $_.Checks -contains $id }) })
if ($unknown.Count -gt 0) { throw "Unknown checks for ${Milestone}: $($unknown -join ', ')" }
if ($plan.Count -eq 0) { throw 'Nothing to run.' }

if ($List) {
    $plan | ForEach-Object { '{0,-24} {1,-20} {2}' -f $_.Mission, $_.Run, ($_.Checks -join ',') }
    return
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$work = Join-Path $env:TEMP "agh-acceptance-$Milestone-$stamp"
New-Item -ItemType Directory -Path $work | Out-Null
$rows = @()
$built = [bool]$NoBuild
foreach ($p in $plan) {
    # A copy of the mission, with the filter of the checks to run, so the suite's source is never changed by a run.
    $leaf = Split-Path -Leaf $p.Mission
    $copy = Join-Path $work "$($p.Run)\$leaf"
    New-Item -ItemType Directory -Path $copy | Out-Null
    Copy-Item -Path (Join-Path $acc "$($p.Mission)\*") -Destination $copy -Recurse
    $missionDir = if (Test-Path (Join-Path $copy 'mission')) { Join-Path $copy 'mission' } else { $copy }
    $only = if ($p.Filtered) { ($p.Checks | ForEach-Object { '"' + $_ + '"' }) -join ', ' } else { '' }
    Set-Content -LiteralPath (Join-Path $missionDir 'acc_checks.sqf') -Value "acc_only = [$only];" -Encoding ASCII

    $hargs = @('-Mission', $copy) + $p.Args + @('-CeilingSec', [string]$p.Ceiling)
    if ($built) { $hargs += '-NoBuild' }
    Write-Host "== $($p.Mission) $($p.Run): $($p.Checks -join ',')"
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $harness @hargs 2>&1 | ForEach-Object { "$_" }
    $exit = $LASTEXITCODE
    $built = $true
    $resLine = $out | Where-Object { $_ -match '^result: ' } | Select-Object -Last 1
    $result = if ($resLine) { $resLine.Substring(8).Trim() } else { $null }
    $lines = if ($result -and (Test-Path $result)) { Get-Content -LiteralPath $result } else { @() }
    $verdict = ($lines | Where-Object { $_ -match '^verdict=' } | Select-Object -First 1)
    foreach ($id in $p.Checks) {
        $pat = '"?AGH_CHECK\|' + [regex]::Escape($id) + '\|(PASS|FAIL)\|'
        $hits = @($lines | Where-Object { $_ -match $pat })
        $fails = @($hits | Where-Object { $_ -match ('AGH_CHECK\|' + [regex]::Escape($id) + '\|FAIL\|') })
        $state = if ($hits.Count -eq 0) { 'MISSING' } elseif ($fails.Count -gt 0) { 'FAIL' } else { 'PASS' }
        if ($state -eq "PASS" -and $p.Machines.ContainsKey($id)) {
            $absent = @($p.Machines[$id] | Where-Object { $mm = $_; -not ($hits | Where-Object { $_ -match ("machine=" + [regex]::Escape($mm) + "( |$)") }) })
            if ($absent.Count -gt 0) { $state = "MISSING " + ($absent -join ",") }
        }
        $rows += [pscustomobject]@{ Check = $id; Run = $p.Run; State = $state; Lines = $hits.Count; Result = $result }
    }
    $rows += [pscustomobject]@{ Check = '(run verdict)'; Run = $p.Run; State = $(if ($verdict) { $verdict } else { "no result (exit $exit)" }); Lines = 0; Result = $result }
}
Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue

$rows | Format-Table Check, Run, State, Lines -AutoSize | Out-String -Width 200 | Write-Host
$rows | Where-Object { $_.Check -eq '(run verdict)' } | ForEach-Object { Write-Host "result $($_.Run): $($_.Result)" }
$bad = @($rows | Where-Object { ($_.Check -ne '(run verdict)' -and $_.State -ne 'PASS') -or ($_.Check -eq '(run verdict)' -and $_.State -ne 'verdict=PASS') })
if ($bad.Count -gt 0) { exit 1 } else { exit 0 }
