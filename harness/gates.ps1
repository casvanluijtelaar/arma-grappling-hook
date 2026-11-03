# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
#
# Runs gates G1 to G5 of spec/07-tech-stack.md, section 5, on this machine, and says which pass.
#
#   harness/gates.ps1 [-Gate G1,G2,G3,G4,G5] [-Mission tests/<folder>,...] [-Mods cba|cba,ace]
#
# G1  hemtt check and hemtt build (without binarizing while the mod has nothing to binarize); a warning fails.
# G2  harness/check-names.ps1.
# G3  the missions in singleplayer, all in one game start, with CBA, and with CBA and ACE.
# G4  the missions on a local dedicated server with two game clients, one headless client and one client
#     joining late, all in one server start, with CBA, and with CBA and ACE.
# G5  tests/g5-start on a dedicated server with one game client, with CBA, and with CBA and ACE; then every
#     machine's log is read for a warning box or a warning or error naming the mod.
# -Mods names one mod set, as harness/run.ps1 takes it, and runs G3 to G5 with that set alone. The missions
# default to every folder in tests/ but the spikes (spk-*) and g5-start. The mod is built once, first. Every run
# stops every process it started. Exits 0 when every gate run passes, 1 otherwise.
param(
    [string[]]$Gate = @('G1', 'G2', 'G3', 'G4', 'G5'),
    [string[]]$Mission = @(),
    [string[]]$Mods = @()
)
$ErrorActionPreference = 'Stop'
# powershell -File hands a list over as one string, so the lists are split on commas; a mod set keeps its commas.
$Gate = @($Gate | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$Mission = @($Mission | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$ModSets = if ($Mods) { @(($Mods | Where-Object { $_ }) -join ',') } else { @('cba', 'cba,ace') }
if ($Gate | Where-Object { $_ -notin 'G1', 'G2', 'G3', 'G4', 'G5' }) { throw "unknown gate in $($Gate -join ',')" }
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Root = Split-Path -Parent $Here
$Run = Join-Path $Here 'run.ps1'
if (-not $Mission) {
    $Mission = Get-ChildItem (Join-Path $Root 'tests') -Directory | Where-Object { $_.Name -notlike 'spk-*' -and $_.Name -ne 'g5-start' } |
        ForEach-Object { "tests/$($_.Name)" }
}
$hemtt = (Get-Command hemtt -ErrorAction SilentlyContinue).Source
if (-not $hemtt) { $hemtt = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\BrettMayson.HEMTT_Microsoft.Winget.Source_8wekyb3d8bbwe\hemtt.exe' }
$results = @()
function Add-Result($name, $ok, $detail) {
    $script:results += [pscustomobject]@{ Gate = $name; Result = $(if ($ok) { 'PASS' } else { 'FAIL' }); Detail = $detail }
    "$name $(if ($ok) { 'PASS' } else { 'FAIL' }) $detail"
}
# Runs HEMTT in the repository root; passes when it exits 0 and prints no warning or error.
function Invoke-Hemtt($argList) {
    Push-Location $Root
    try {
        $log = Join-Path $env:TEMP "agh-gate-hemtt-$($argList -join '-').log"
        cmd /c "`"$hemtt`" $($argList -join ' ') > `"$log`" 2>&1"
        $code = $LASTEXITCODE
        $text = Get-Content $log -Raw
        $bad = [regex]::Matches($text, '(?m)(warning|error)\[[^\]]+\]').Count
        [pscustomobject]@{ Ok = ($code -eq 0 -and $bad -eq 0); Detail = "exit $code, $bad warnings or errors, log $log" }
    }
    finally { Pop-Location }
}
# Runs missions through the harness in one game start; returns, per mission, whether it passed and its folder.
function Invoke-Missions($argList) {
    $out = @(& powershell -ExecutionPolicy Bypass -File $Run @argList -NoBuild 2>&1 | ForEach-Object { "$_" })
    $heads = @($out | Where-Object { $_ -like 'mission=*' })
    $verdicts = @($out | Where-Object { $_ -like 'verdict=*' })
    $paths = @($out | Where-Object { $_ -like 'result: *' } | ForEach-Object { $_ -replace '^result: ', '' })
    if ($paths.Count -eq 0) { return [pscustomobject]@{ Mission = '?'; Ok = $false; Folder = ''; Detail = ($out | Select-Object -Last 3) -join ' ' } }
    for ($i = 0; $i -lt $paths.Count; $i++) {
        $name = $heads[$i] -replace '^mission=(\S+).*', '$1'
        [pscustomobject]@{ Mission = $name; Ok = ($verdicts[$i] -eq 'verdict=PASS'); Folder = (Split-Path -Parent $paths[$i]); Detail = "$($verdicts[$i]) $($paths[$i])" }
    }
}

if ('G1' -in $Gate) {
    $c = Invoke-Hemtt @('check'); Add-Result 'G1 hemtt check' $c.Ok $c.Detail
    $b = Invoke-Hemtt @('build', '--no-bin'); Add-Result 'G1 hemtt build' $b.Ok $b.Detail
}
else {
    $b = Invoke-Hemtt @('build', '--no-bin')
    if (-not $b.Ok) { Add-Result 'build' $false $b.Detail }
}
if ('G2' -in $Gate) {
    $out = & powershell -ExecutionPolicy Bypass -File (Join-Path $Here 'check-names.ps1') 2>&1 | ForEach-Object { "$_" }
    Add-Result 'G2 names' ($LASTEXITCODE -eq 0) ($out | Select-Object -Last 1)
}
$list = $Mission -join ','
foreach ($mods in $ModSets) {
    if ('G3' -in $Gate) {
        foreach ($r in Invoke-Missions @('-Mission', $list, '-Setup', 'sp', '-Mods', $mods, '-CeilingSec', '600')) { Add-Result "G3 $($r.Mission) sp $mods" $r.Ok $r.Detail }
    }
    if ('G4' -in $Gate) {
        foreach ($r in Invoke-Missions @('-Mission', $list, '-Setup', 'dedicated', '-Clients', '2', '-LateClients', '1', '-HeadlessClients', '1', '-Mods', $mods, '-CeilingSec', '900')) {
            Add-Result "G4 $($r.Mission) dedicated $mods" $r.Ok $r.Detail
        }
    }
    if ('G5' -in $Gate) {
        $r = @(Invoke-Missions @('-Mission', 'tests/g5-start', '-Setup', 'dedicated', '-Clients', '1', '-Mods', $mods, '-CeilingSec', '300'))[0]
        $bad = @()
        if ($r.Folder -and (Test-Path $r.Folder)) {
            foreach ($rpt in Get-ChildItem $r.Folder -Recurse -Filter *.rpt) {
                # A warning box shows only on a game client; the dedicated server logs its own start-up warnings.
                if ($rpt.Directory.Name -ne 'server') {
                    $bad += Select-String -Path $rpt.FullName -Pattern 'Warning Message' | ForEach-Object { "$($rpt.Directory.Name): $($_.Line)" }
                }
                # The command line at the top of each log names the run folder, not the mod.
                $bad += Select-String -Path $rpt.FullName -Pattern '(?i)\bagh' |
                    Where-Object { $_.Line -match '(?i)(error|warning|missing|cannot|not found|no entry)' -and $_.Line -cnotmatch 'AGH_|AGH\|' -and $_.Line -notmatch '^==' } |
                    ForEach-Object { "$($rpt.Directory.Name): $($_.Line)" }
            }
        }
        else { $bad += 'no run folder' }
        $bad | Select-Object -First 10
        Add-Result "G5 start $mods" ($r.Ok -and $bad.Count -eq 0) "$($r.Detail); $($bad.Count) warning or error lines from the mod"
    }
}

''
$results | Format-Table -AutoSize | Out-String -Width 250
if ($results | Where-Object { $_.Result -eq 'FAIL' }) { exit 1 }
