<#
  The acceptance suite's runner. Runs the checks of a milestone through harness\run.ps1, all missions of a run in one
  game start, and reports each check per run.

  .\acceptance\run.ps1 -Milestone m00                          # each check in the setups its promise needs
  .\acceptance\run.ps1 -Milestone m00 -Quick                   # the quick runs only (singleplayer, CBA)
  .\acceptance\run.ps1 -Milestone m00 -Full                    # every check in every setup, before a milestone closes
  .\acceptance\run.ps1 -Milestone m00 -Checks US-009-1,CTL-01-hold
  .\acceptance\run.ps1 -Milestone m00 -Checks US-009-2#5       # one case of a check
  .\acceptance\run.ps1 -Finding acceptance\findings\m00\001-....md
  .\acceptance\run.ps1 -Milestone m00 -List                    # what would run; nothing starts

  See acceptance\README.md.
#>
param(
    [string]$Milestone,
    [string[]]$Checks,
    [string]$Finding,
    [string[]]$Runs,
    [switch]$Quick,
    [switch]$Full,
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

# A token is "<check>[#<case>][@<run>]".
function Parse-Token([string]$t) {
    $rest, $run = $t -split '@', 2
    $id, $case = $rest -split '#', 2
    [pscustomobject]@{ Id = $id; Case = $case; Run = $run; Text = $(if ($case) { "$id#$case" } else { $id }) }
}
$asked = @($Checks | ForEach-Object { Parse-Token $_ })
$allIds = @($suite.Missions | ForEach-Object { $_.Checks } | Select-Object -Unique)
$unknown = @($asked | Where-Object { $allIds -notcontains $_.Id })
if ($unknown.Count -gt 0) { throw "Unknown checks for ${Milestone}: $(($unknown | ForEach-Object { $_.Text }) -join ', ')" }
$runNames = @($suite.Runs | ForEach-Object { $_.Name })
$badRun = @($asked | Where-Object { $_.Run -and $runNames -notcontains $_.Run } | ForEach-Object { $_.Run }) + @($Runs | Where-Object { $runNames -notcontains $_ })
if ($badRun.Count -gt 0) { throw "Unknown runs: $($badRun -join ', ')" }

$plan = @()
foreach ($r in $suite.Runs) {
    if ($Runs.Count -gt 0 -and $Runs -notcontains $r.Name) { continue }
    if ($Quick -and @($suite.Quick) -notcontains $r.Name) { continue }
    $runTokens = if ($Full) { @($allIds | ForEach-Object { Parse-Token $_ }) } else { @($r.Checks | ForEach-Object { Parse-Token $_ }) }
    if ($asked.Count -gt 0) {
        $tokens = @()
        foreach ($a in $asked) {
            if ($a.Run) { if ($a.Run -eq $r.Name) { $tokens += $a }; continue }
            # An asked check runs where the setup rules (or -Full) put it, and only for the cases the run holds it for.
            $held = @($runTokens | Where-Object { $_.Id -eq $a.Id })
            if ($held.Count -eq 0) { continue }
            if ($a.Case) {
                if (@($held | Where-Object { -not $_.Case -or $_.Case -eq $a.Case }).Count -gt 0) { $tokens += $a }
            } elseif (@($held | Where-Object { -not $_.Case }).Count -gt 0) { $tokens += $a } else { $tokens += $held }
        }
    } else { $tokens = $runTokens }
    if ($tokens.Count -eq 0) { continue }
    $missions = @()
    foreach ($m in $suite.Missions) {
        $mt = @($tokens | Where-Object { $m.Checks -contains $_.Id -and (-not $_.Case -or @($m.Cases) -contains $_.Case) })
        if ($mt.Count -gt 0) { $missions += [pscustomobject]@{ Mission = $m.Mission; Ceiling = $m.CeilingSec; Tokens = $mt } }
    }
    if ($missions.Count -eq 0) { continue }
    $machines = if ($r.Args -contains 'sp') { @{} } elseif ($suite.MultiplayerMachines) { $suite.MultiplayerMachines } else { @{} }
    $plan += [pscustomobject]@{ Run = $r.Name; Args = $r.Args; Missions = $missions; Machines = $machines }
}
if ($plan.Count -eq 0) { throw 'Nothing to run.' }

function Token-List($m) { ($m.Tokens | ForEach-Object { $_.Text } | Select-Object -Unique) -join ',' }

if ($List) {
    foreach ($p in $plan) { foreach ($m in $p.Missions) { '{0,-18} {1,-22} {2}' -f $p.Run, $m.Mission, (Token-List $m) } }
    return
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$work = Join-Path $env:TEMP "agh-acceptance-$Milestone-$stamp"
New-Item -ItemType Directory -Path $work | Out-Null
$rows = @()
$built = [bool]$NoBuild
$t0 = Get-Date
foreach ($p in $plan) {
    # A copy of each mission, the shared files of missions\common first, with the filter of the checks to run, so the
    # suite's source is never changed by a run. All of a run's missions go to one game start.
    $copies = @()
    foreach ($m in $p.Missions) {
        $leaf = Split-Path -Leaf $m.Mission
        $missionDir = Join-Path $work "$($p.Run)\$leaf\mission"
        New-Item -ItemType Directory -Path $missionDir | Out-Null
        Copy-Item -Path (Join-Path $acc 'missions\common\*') -Destination $missionDir -Recurse
        Copy-Item -Path (Join-Path $acc "$($m.Mission)\mission\*") -Destination $missionDir -Recurse -Force
        $only = ($m.Tokens | ForEach-Object { '"' + $_.Text + '"' } | Select-Object -Unique) -join ', '
        Set-Content -LiteralPath (Join-Path $missionDir 'acc_checks.sqf') -Value "acc_only = [$only];" -Encoding ASCII
        $copies += (Split-Path -Parent $missionDir)
    }
    $ceiling = ($p.Missions | ForEach-Object { $_.Ceiling } | Measure-Object -Maximum).Maximum
    $hargs = @('-Mission', ($copies -join ',')) + $p.Args + @('-CeilingSec', [string]$ceiling)
    if ($built) { $hargs += '-NoBuild' }
    Write-Host "== $($p.Run): $(($p.Missions | ForEach-Object { "$(Split-Path -Leaf $_.Mission)[$(Token-List $_)]" }) -join ' ')"
    $rs = Get-Date
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $harness @hargs 2>&1 | ForEach-Object { "$_" }
    $exit = $LASTEXITCODE
    $built = $true
    $secs = [int]((Get-Date) - $rs).TotalSeconds
    $results = @($out | Where-Object { $_ -match '^result: ' } | ForEach-Object { $_.Substring(8).Trim() })
    $lines = @()
    $logStates = @{}
    for ($i = 0; $i -lt $p.Missions.Count; $i++) {
        $res = if ($i -lt $results.Count) { $results[$i] } else { $null }
        $ml = if ($res -and (Test-Path $res)) { @(Get-Content -LiteralPath $res) } else { @() }
        $lines += $ml
        # A check the suite file judges from the log (LogChecks): the lines matching its pattern in the mission's
        # result.txt number what the mission's own line says.
        if ($suite.LogChecks) {
            foreach ($lc in $suite.LogChecks.Keys) {
                if (-not (@($p.Missions[$i].Tokens | ForEach-Object { $_.Id }) -contains $lc)) { continue }
                $rule = $suite.LogChecks[$lc]
                $got = @($ml | Where-Object { $_ -match $rule.Pattern }).Count
                $exp = $ml | Where-Object { $_ -match $rule.Expected } | Select-Object -First 1
                $want = if ($exp -and ($exp -match $rule.Expected)) { [int]$Matches[1] } else { -1 }
                $logStates[$lc] = if ($want -lt 0) { 'MISSING' } elseif ($got -eq $want) { 'PASS' } else { "FAIL (logged $got, expected $want)" }
            }
        }
        $verdict = ($ml | Where-Object { $_ -match '^verdict=' } | Select-Object -First 1)
        $mSecs = if ($ml.Count -gt 0 -and $ml[0] -match 'seconds=(\d+)') { $Matches[1] } else { '?' }
        $rows += [pscustomobject]@{ Check = "(verdict $(Split-Path -Leaf $p.Missions[$i].Mission))"; Run = $p.Run; State = $(if ($verdict) { "$verdict seconds=$mSecs" } else { "no result (exit $exit)" }); Lines = 0; Result = $res }
    }
    $ids = @($p.Missions | ForEach-Object { $_.Tokens } | ForEach-Object { $_.Id } | Select-Object -Unique)
    foreach ($id in $ids) {
        $pat = '"?AGH_CHECK\|' + [regex]::Escape($id) + '\|(PASS|FAIL)\|'
        $hits = @($lines | Where-Object { $_ -match $pat })
        $fails = @($hits | Where-Object { $_ -match ('AGH_CHECK\|' + [regex]::Escape($id) + '\|FAIL\|') })
        $state = if ($hits.Count -eq 0) { 'MISSING' } elseif ($fails.Count -gt 0) { 'FAIL' } else { 'PASS' }
        if ($logStates.ContainsKey($id)) { $state = $logStates[$id]; $hits = @($lines | Where-Object { $_ -match $suite.LogChecks[$id].Pattern }) }
        if ($state -eq 'PASS' -and $p.Machines.ContainsKey($id)) {
            $absent = @($p.Machines[$id] | Where-Object { $mm = $_; -not ($hits | Where-Object { $_ -match ('machine=' + [regex]::Escape($mm) + '( |$)') }) })
            if ($absent.Count -gt 0) { $state = 'MISSING ' + ($absent -join ',') }
        }
        $rows += [pscustomobject]@{ Check = $id; Run = $p.Run; State = $state; Lines = $hits.Count; Result = $null }
    }
    $rows += [pscustomobject]@{ Check = '(run seconds)'; Run = $p.Run; State = "$secs"; Lines = 0; Result = $null }
}
Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue

$rows | Format-Table Check, Run, State, Lines -AutoSize | Out-String -Width 220 | Write-Host
$rows | Where-Object { $_.Result } | ForEach-Object { Write-Host "result $($_.Run): $($_.Result)" }
Write-Host "suite seconds: $([int]((Get-Date) - $t0).TotalSeconds)"
$bad = @($rows | Where-Object { $_.Check -ne '(run seconds)' -and (($_.Check -like '(verdict*' -and $_.State -notlike 'verdict=PASS*') -or ($_.Check -notlike '(verdict*' -and $_.State -ne 'PASS')) })
if ($bad.Count -gt 0) { exit 1 } else { exit 0 }
