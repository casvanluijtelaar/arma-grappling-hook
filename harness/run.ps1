# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
#
# Runs one test mission on this machine, with nobody at the keyboard (spec/07-tech-stack.md, section 6.7;
# docs/harness.md says how to use it). Grown from research/tests/run-test.ps1, it serves the backend tests in
# tests/, the acceptance suite in acceptance/ and the research tests in research/tests/.
#
#   harness/run.ps1 -Mission <folder> -Setup sp|dedicated [-Clients n] [-LateClients n] [-HeadlessClients n]
#                   [-Mods cba[,ace]] [-Define NAME] [-CeilingSec n] [-NoAutoInit] [-Manual] [-NoBuild]
#   harness/run.ps1 -Stop
#
# It builds the mod with HEMTT (unless -NoBuild), builds the mission in %TEMP% from the folder's files (its
# mission\ subfolder if it has one), a generated mission.sqm with playable riflemen p1..pN and headless-client
# slots hc1..hcN, skipLobby = 1 and any -Define put in front of the folder's description.ext, and the files a
# mission calls:
#   agh_run.sqf     returns a hashmap: mission, setup, clients, lateClients, hcs, manual
#   agh_done.sqf    [ok] call compile preprocessFileLineNumbers "agh_done.sqf" logs AGH_TEST|DONE|ok=<ok> and
#                   ends the run: endMission END1 or LOSER in singleplayer, #shutdown on a dedicated server
#   agh_manual.sqf  in manual mode: AGH_fnc_manualAction ["Title", {code}, args] adds a scroll action that logs
#                   AGH_MANUAL|<player>|<title> when used
# and the same three as aght_run.sqf, aght_done.sqf and aght_manual.sqf (AGHT_ lines) for research tests.
# An object in the mission logs on every machine AGH_RUN|versions|... with the game's and every mod's
# version, and on the server AGH_TEST|SERVER_UP once the mission is up.
#
# The mod and CBA are always loaded; -Mods adds ace, agt, or a research test addon as <folder>/<addon>.
# Singleplayer runs through -autotest. A dedicated run starts a local server, the headless clients and the
# game clients p1..p<Clients>; p<Clients+1>..p<Clients+LateClients> start when the server logs
# AGH_TEST|START|<name>, which also restarts a running client, and AGH_TEST|KILL|<name> ends a client's
# process as a crash would. With -autoInit (the default) every client joins in progress; -NoAutoInit lets the
# first clients join before the mission starts.
#
# The run ends at AGH_TEST|DONE, when the game (singleplayer) or the server exits, or at the ceiling. Every
# process it started is stopped, pass or fail. result.txt in the run folder holds every AGH_ and AGHT_ line,
# every AGH| line and every script error of every machine, and a verdict line: PASS when the run ended with
# AGH_TEST|DONE|ok=true (or the research DONE line), no check logged FAIL, and no machine logged a script
# error. The script exits 0 on PASS and 1 otherwise.
#
# -Manual is for the user's in-game checks: sound on, the debug console, agh_run.sqf has manual = true, and
# agh_done.sqf only logs. The run has no ceiling unless -CeilingSec is given, and ends when the game, the
# server or every game client exits, or when harness/run.ps1 -Stop is run.
[CmdletBinding(DefaultParameterSetName = 'run')]
param(
    [Parameter(Mandatory, ParameterSetName = 'run')][string]$Mission,
    [Parameter(Mandatory, ParameterSetName = 'stop')][switch]$Stop,
    [switch]$Manual,
    [ValidateSet('sp', 'dedicated')][string]$Setup = 'sp',
    [int]$Clients = 2,
    [int]$LateClients = 0,
    [int]$HeadlessClients = 0,
    [string[]]$Mods = @('cba'),
    [string[]]$Define = @(),
    [switch]$NoAutoInit,
    [switch]$NoBuild,
    [int]$CeilingSec = 600
)
$ErrorActionPreference = 'Stop'
$StopFile = Join-Path $env:TEMP 'agh-manual.stop'
if ($Stop) { New-Item -ItemType File -Force $StopFile | Out-Null; "asked the manual run to stop"; return }
$Ceiling = if ($Manual -and -not $PSBoundParameters.ContainsKey('CeilingSec')) { [double]::PositiveInfinity } else { $CeilingSec }
if ($Manual) { Remove-Item -Force $StopFile -ErrorAction SilentlyContinue }
function Test-StopAsked { $Manual -and (Test-Path $StopFile) }

$Root     = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$A        = 'C:\Program Files (x86)\Steam\steamapps\common\Arma 3'
$WS       = 'C:\Program Files (x86)\Steam\steamapps\workshop\content\107410'
$Workshop = @{ cba = '450814997'; ace = '463939057'; agt = '2935338016' }
# Without a running Steam client the game exits at once (code 53).
if (-not (Get-Process steam -ErrorAction SilentlyContinue)) { throw 'Steam is not running: start Steam, log in, and run again' }
$MissionDir = if ([IO.Path]::IsPathRooted($Mission)) { $Mission } else { Join-Path $Root $Mission }
if (-not (Test-Path $MissionDir)) { throw "no mission folder $MissionDir" }
$MissionDir = (Resolve-Path $MissionDir).Path
$Leaf = Split-Path -Leaf $MissionDir
if ($Setup -eq 'sp') { $Clients = 1; $LateClients = 0; $HeadlessClients = 0 }
$Slots = $Clients + $LateClients

$Stamp   = Get-Date -Format 'yyyyMMdd-HHmmss'
$Run     = Join-Path $env:TEMP "agh-$Leaf-$Setup-$Stamp"
# The mission's name does not begin with the mod's tag, so no log line about the mission reads as one from the mod.
$Name    = 'aghtest_' + ($Leaf -replace '[^A-Za-z0-9]', '_')
$MissionOut = Join-Path $Run "$Name.VR"
$Port    = 2402
$JoinPw  = 'aghjoin'
$CmdPw   = 'aghcmd' + (Get-Random)
New-Item -ItemType Directory -Force $Run, $MissionOut | Out-Null

$hemtt = (Get-Command hemtt -ErrorAction SilentlyContinue).Source
if (-not $hemtt) { $hemtt = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\BrettMayson.HEMTT_Microsoft.Winget.Source_8wekyb3d8bbwe\hemtt.exe' }

# --- the mod ----------------------------------------------------------------------------------
# The mod has no model or animation yet, so HEMTT builds it without binarizing (docs/harness.md).
$ModDir = Join-Path $Root '.hemttout\build'
if (-not $NoBuild) {
    Push-Location $Root
    # cmd captures HEMTT's output: PowerShell 5.1 would turn its warnings on stderr into errors.
    try { cmd /c "`"$hemtt`" build --no-bin > `"$Run\hemtt.log`" 2>&1"; if ($LASTEXITCODE -ne 0) { throw "hemtt build failed, see $Run\hemtt.log" } }
    finally { Pop-Location }
}
if (-not (Test-Path (Join-Path $ModDir 'addons\agh_main.pbo'))) { throw "no build of the mod in $ModDir" }

# Builds a research test addon with HEMTT in a throwaway project and returns the @mod folder that holds it.
function Build-TestAddon($spec) {
    $folder, $addon = $spec -split '/', 2
    $src = Join-Path $Root "research\tests\$folder\addons\$addon"
    if (-not (Test-Path $src)) { throw "no test addon $src" }
    $build = Join-Path $env:TEMP "agh-addons-build\$addon"
    $out = Join-Path $env:TEMP "agh-addons\@$addon\addons"
    Remove-Item -Recurse -Force $build, (Split-Path -Parent $out) -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force "$build\.hemtt", "$build\addons", $out | Out-Null
    Copy-Item -Recurse $src "$build\addons\$addon"
    $addon | Set-Content -Encoding ASCII -NoNewline "$build\addons\$addon\`$PBOPREFIX`$"
    "name = `"$addon`"`nprefix = `"$addon`"`n`n[version]`nmajor = 0`nminor = 0`npatch = 0`nbuild = 0`ngit_hash = 0`n" |
        Set-Content -Encoding ASCII "$build\.hemtt\project.toml"
    Push-Location $build
    try { cmd /c "`"$hemtt`" build > hemtt.log 2>&1"; if ($LASTEXITCODE -ne 0) { throw "hemtt build failed for $spec, see $build\hemtt.log" } }
    finally { Pop-Location }
    Copy-Item "$build\.hemttout\build\addons\*.pbo" $out
    Split-Path -Parent $out
}
$modList = @($ModDir) + @($Mods | Where-Object { $_ } | ForEach-Object { $_ -split ',' } | Where-Object { $_ } | ForEach-Object {
    if ($_ -like '*/*') { Build-TestAddon $_ }
    elseif ($Workshop.ContainsKey($_)) { Join-Path $WS $Workshop[$_] }
    else { throw "unknown mod $_" } })
if (-not ($Mods -join ',' -match '\bcba\b')) { $modList += Join-Path $WS $Workshop['cba'] }
$ModArg = $modList -join ';'

# --- mission ----------------------------------------------------------------------------------
$MissionSrc = if (Test-Path (Join-Path $MissionDir 'mission')) { Join-Path $MissionDir 'mission' } else { $MissionDir }
Get-ChildItem $MissionSrc -Exclude 'README.md', '*.ps1', '*.txt', 'addons' | Copy-Item -Destination $MissionOut -Recurse
$ext = Join-Path $MissionOut 'description.ext'
$extBody = if (Test-Path $ext) { Get-Content $ext -Raw } else { '' }
$defines = ($Define | Where-Object { $_ } | ForEach-Object { "#define $_`r`n" }) -join ''
$manualExt = ''
if ($Manual) {
    $extBody = $extBody -replace '(?m)^\s*enableDebugConsole\s*=.*$', ''
    $manualExt = "enableDebugConsole = 2;`r`n"
}
$header = if ($extBody -match '(?i)class\s+Header') { '' } else { "class Header { gameType = `"Coop`"; minPlayers = 1; maxPlayers = $([Math]::Max(1, $Slots)); };`r`n" }
$defines + "skipLobby = 1;`r`n" + $header + $manualExt + $extBody | Set-Content -Encoding ASCII $ext

function Item($i, $body) { "`t`tclass Item$i`r`n`t`t{`r`n$body`t`t};`r`n" }
$items = @(); $id = 0
for ($n = 1; $n -le $Slots; $n++) {
    $player = if ($n -eq 1) { "`t`t`t`t`t`t`tisPlayer=1;`r`n" } else { '' }
    $items += Item $items.Count @"
			dataType="Group";
			side="West";
			class Entities
			{
				items=1;
				class Item0
				{
					dataType="Object";
					class PositionInfo
					{
						position[]={$(1000 + 5 * $n),5,1000};
					};
					side="West";
					flags=$(if ($n -eq 1) { 7 } else { 5 });
					class Attributes
					{
						name="p$n";
$player							isPlayable=1;
					};
					id=$($id + 1);
					type="B_Soldier_F";
				};
			};
			class Attributes
			{
			};
			id=$id;

"@
    $id += 2
}
for ($n = 1; $n -le $HeadlessClients; $n++) {
    $items += Item $items.Count @"
			dataType="Logic";
			class PositionInfo
			{
				position[]={$(1000 + 5 * $n),5,1010};
			};
			name="hc$n";
			isPlayable=1;
			id=$id;
			type="HeadlessClient_F";

"@
    $id += 1
}
# An empty object whose init field runs on every machine: it logs the versions, and on the server that the
# mission is up and clients can join.
$items += Item $items.Count @"
			dataType="Object";
			class PositionInfo
			{
				position[]={1000,0,990};
			};
			side="Empty";
			class Attributes
			{
				init="call compile preprocessFileLineNumbers ""agh_versions.sqf"";";
			};
			id=$id;
			type="Land_HelipadEmpty_F";

"@
@"
version=54;
binarizationWanted=0;
addons[]={"A3_Characters_F","A3_Modules_F"};
randomSeed=1;
class ScenarioData
{
	author="agh";
};
class Mission
{
	class Intel
	{
		timeOfChanges=1800.0002;
		startWeather=0;
		startWind=0.1;
		forecastWeather=0;
		forecastWind=0.1;
		year=2035;
		month=6;
		day=24;
		hour=12;
		minute=0;
	};
	class Entities
	{
		items=$($items.Count);
$($items -join '')	};
};
"@ | Set-Content -Encoding ASCII (Join-Path $MissionOut 'mission.sqm')

@'
private _v = { params ["_patch"]; private _c = configFile >> "CfgPatches" >> _patch; if (isClass _c) then { getText (_c >> "versionStr") } else { "-" } };
diag_log text format ["AGH_RUN|versions|game=%1.%2 %3|agh=%4|cba=%5|ace=%6|machine=%7", productVersion select 2, productVersion select 3, productVersion select 4,
    ["agh_main"] call _v, ["cba_main"] call _v, ["ace_main"] call _v, [["client", "headless"] select (!hasInterface), "server"] select isServer];
if (isServer) then { diag_log "AGH_TEST|SERVER_UP" };
'@ | Set-Content -Encoding ASCII (Join-Path $MissionOut 'agh_versions.sqf')

foreach ($tag in 'agh', 'aght') {
    $T = $tag.ToUpper()
    @"
createHashMapFromArray [["mission", "$Leaf"], ["test", "$Leaf"], ["setup", "$Setup"], ["clients", $Clients], ["lateClients", $LateClients], ["hcs", $HeadlessClients], ["manual", $(if ($Manual) { 'true' } else { 'false' })]]
"@ | Set-Content -Encoding ASCII (Join-Path $MissionOut "${tag}_run.sqf")
    if ($Manual) {
        @"
params [["_ok", true]];
diag_log format ["${T}_TEST|DONE|ok=%1", _ok];
format ["The test script is done (ok=%1). The run stays up until it is stopped.", _ok] remoteExec ["systemChat", 0];
"@ | Set-Content -Encoding ASCII (Join-Path $MissionOut "${tag}_done.sqf")
    }
    else {
        @"
params [["_ok", true]];
diag_log format ["${T}_TEST|DONE|ok=%1", _ok];
if (!isMultiplayer) exitWith { endMission (["LOSER", "END1"] select _ok) };
// On a dedicated server the harness stops every client once it sees DONE, and the server shuts down
// when nobody is connected, so no machine logs the errors of a mission ending under it.
if (isServer) then {
    [] spawn {
        private _t = diag_tickTime;
        waitUntil { sleep 0.5; (allUsers findIf { ((getUserInfo _x) param [1, 2]) != 2 }) == -1 || { diag_tickTime - _t > 40 } };
        "$CmdPw" serverCommand "#shutdown";
    };
};
"@ | Set-Content -Encoding ASCII (Join-Path $MissionOut "${tag}_done.sqf")
    }
    @"
${T}_fnc_manualAction = {
    params ["_title", "_code", ["_args", []]];
    player addAction [_title, {
        (_this select 3) params ["_title", "_code", "_args"];
        diag_log format ["${T}_MANUAL|%1|%2", name player, _title];
        _args spawn _code;
    }, [_title, _code, _args], 0.5, false, true];
};
${T}_fnc_onServer = {
    params ["_code", ["_args", []]];
    [_args, _code] remoteExec ["call", 2];
};
"@ | Set-Content -Encoding ASCII (Join-Path $MissionOut "${tag}_manual.sqf")
}

# --- run --------------------------------------------------------------------------------------
$procs = @()
function Start-Arma($exe, $argList) {
    $p = Start-Process -FilePath (Join-Path $A $exe) -ArgumentList $argList -WorkingDirectory $A -PassThru
    $script:procs += $p
}
function Find-Rpt($dir) { Get-ChildItem $dir -Filter *.rpt -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1 }
function Wait-Rpt($dir, $pattern) {
    while (((Get-Date) - $script:t0).TotalSeconds -lt $Ceiling) {
        $rpt = Find-Rpt $dir
        if ($rpt -and (Select-String -Path $rpt.FullName -Pattern $pattern -Quiet)) { return $true }
        if ($script:procs[0].HasExited -or (Test-StopAsked)) { return $false }
        Start-Sleep -Milliseconds 500
    }
    $false
}

$t0 = Get-Date
$outcome = 'TIMEOUT'
$profiles = @()
$MpMission = Join-Path $A "MPMissions\$Name.VR"
try {
    if ($Setup -eq 'sp') {
        $profiles += Join-Path $Run 'sp'
        New-Item -ItemType Directory -Force $profiles[0] | Out-Null
        "class TestMissions { class T { campaign = `"`"; mission = `"$MissionOut`"; }; };" |
            Set-Content -Encoding ASCII "$Run\autotest.cfg"
        Start-Arma 'arma3_x64.exe' (@("`"-autotest=$Run\autotest.cfg`"", "`"-profiles=$($profiles[0])`"", '-name=p1',
            "`"-mod=$ModArg`"", '-window', '-noPause', '-noPauseAudio', '-skipIntro', '-noSplash', '-world=empty', '-showScriptErrors') +
            @(if (-not $Manual) { '-noSound' }))
        if (-not $Manual) { if ($procs[0].WaitForExit($CeilingSec * 1000)) { $outcome = "EXIT $($procs[0].ExitCode)" } }
        else {
            while (((Get-Date) - $t0).TotalSeconds -lt $Ceiling -and -not $procs[0].HasExited -and -not (Test-StopAsked)) { Start-Sleep -Milliseconds 500 }
            if ($procs[0].HasExited) { $outcome = "EXIT $($procs[0].ExitCode)" } elseif (Test-StopAsked) { $outcome = 'STOPPED' }
        }
    }
    else {
        # The dedicated server loads missions from <Arma 3>\MPMissions.
        if (Test-Path $MpMission) { Remove-Item -Recurse -Force $MpMission }
        Copy-Item -Recurse $MissionOut $MpMission
        @"
hostname = "agh $Leaf";
password = "$JoinPw";
serverCommandPassword = "$CmdPw";
loopback = 1;
kickDuplicate = 0;
BattlEye = 0;
verifySignatures = 0;
allowedFilePatching = 2;
persistent = 1;
headlessClients[] = { "127.0.0.1" };
localClient[] = { "127.0.0.1" };
class Missions { class T { template = "$Name.VR"; difficulty = "Regular"; }; };
"@ | Set-Content -Encoding ASCII "$Run\server.cfg"
        $profiles += Join-Path $Run 'server'
        New-Item -ItemType Directory -Force $profiles[0] | Out-Null
        $serverArgs = @("-port=$Port", "`"-config=$Run\server.cfg`"", "`"-profiles=$($profiles[0])`"",
            '-name=server', "`"-mod=$ModArg`"", '-filePatching')
        if ($NoAutoInit) {
            # The server logs its session ID when it is up and waiting in the lobby.
            Start-Arma 'arma3server_x64.exe' $serverArgs
            if (-not (Wait-Rpt $profiles[0] 'sessionID:')) { throw 'server did not come up' }
        }
        else {
            Start-Arma 'arma3server_x64.exe' ($serverArgs + '-autoInit')
            if (-not (Wait-Rpt $profiles[0] 'AGH_TEST\|SERVER_UP')) { throw 'server did not load the mission' }
        }

        $join = @('-connect=127.0.0.1', "-port=$Port", "-password=$JoinPw", "`"-mod=$ModArg`"", '-filePatching')
        for ($n = 1; $n -le $HeadlessClients; $n++) {
            $d = Join-Path $Run "hc$n"; $profiles += $d; New-Item -ItemType Directory -Force $d | Out-Null
            Start-Arma 'arma3server_x64.exe' ($join + @('-noSound', '-client', "`"-profiles=$d`"", "-name=hc$n"))
        }
        $game = @{}
        function Start-Client($cname) {
            if ($game.ContainsKey($cname) -and -not $game[$cname].HasExited) { Stop-Process -Id $game[$cname].Id -Force; $game[$cname].WaitForExit(10000) | Out-Null }
            # A restarted client gets its own profile folder, so each start's RPT stays apart.
            $d = Join-Path $Run $cname
            for ($k = 2; Test-Path $d; $k++) { $d = Join-Path $Run "$cname-$k" }
            $script:profiles += $d; New-Item -ItemType Directory -Force $d | Out-Null
            Start-Arma 'arma3_x64.exe' ($join + @(if (-not $Manual) { '-noSound' }) + @("`"-profiles=$d`"", "-name=$cname", '-window', '-noPause', '-noPauseAudio',
                '-skipIntro', '-noSplash', '-world=empty', '-showScriptErrors'))
            $game[$cname] = $script:procs[-1]
        }
        for ($n = 1; $n -le $Clients; $n++) { Start-Client "p$n" }

        # Follow the server RPT for START, KILL and DONE until DONE, the server exiting, or the ceiling.
        # A manual run goes on past DONE, until it is stopped or every game client has exited.
        $seen = 0
        $serverRpt = (Find-Rpt $profiles[0]).FullName
        while (((Get-Date) - $t0).TotalSeconds -lt $Ceiling -and -not $procs[0].HasExited) {
            if (Test-StopAsked) { $outcome = 'STOPPED'; break }
            if ($Manual -and -not ($game.Values | Where-Object { -not $_.HasExited })) { $outcome = 'CLIENTS EXITED'; break }
            $new = @(Get-Content $serverRpt | Select-Object -Skip $seen)
            $seen += $new.Count
            foreach ($line in $new) {
                if ($line -match 'AGHT?_TEST\|START\|(p\d+)') { Start-Client $Matches[1] }
                elseif ($line -match 'AGHT?_TEST\|KILL\|(p\d+)') {
                    if ($game.ContainsKey($Matches[1])) { Stop-Process -Id $game[$Matches[1]].Id -Force -ErrorAction SilentlyContinue }
                }
                elseif ($line -match 'AGHT?_TEST\|DONE') { $outcome = 'DONE' }
            }
            if ($outcome -eq 'DONE' -and -not $Manual) {
                # Every client and headless client leaves first; the server then shuts down by itself.
                foreach ($p in $procs | Select-Object -Skip 1) { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
                break
            }
            Start-Sleep -Milliseconds 500
        }
        $t1 = Get-Date
        # After DONE the server shuts down by itself once every client has left; give it a minute.
        if ($outcome -eq 'DONE' -and -not $Manual) {
            while (-not $procs[0].HasExited -and ((Get-Date) - $t1).TotalSeconds -lt 60) { Start-Sleep -Milliseconds 500 }
        }
    }
}
finally {
    foreach ($p in $procs) { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
    foreach ($p in $procs) { $p.WaitForExit(10000) | Out-Null }
    if (Test-Path $MpMission) { Remove-Item -Recurse -Force $MpMission -ErrorAction SilentlyContinue }
}

# --- result -----------------------------------------------------------------------------------
$errorPattern = 'Error in expression|Error position|Error Undefined|Error Missing|Error Type|Error Generic|Error Zero|Error Foreign|Error Reserved|Error Local|Error Invalid|Error Bad|Error Division|Error Too|Error Unknown'
$lines = @()
$scriptErrors = 0
foreach ($d in $profiles) {
    $rpts = @(Get-ChildItem $d -Filter *.rpt -ErrorAction SilentlyContinue | Sort-Object LastWriteTime)
    if ($rpts.Count -eq 0) { $lines += "--- $(Split-Path -Leaf $d): no RPT"; continue }
    foreach ($rpt in $rpts) {
        $lines += "--- $(Split-Path -Leaf $d) $($rpt.Name)"
        $lines += Select-String -Path $rpt.FullName -Pattern "AGHT?_|AGH\||<AutoTest|EndMode|Warning Message|$errorPattern" | ForEach-Object { $_.Line }
        $scriptErrors += @(Select-String -Path $rpt.FullName -Pattern $errorPattern).Count
    }
}
$doneLines = @($lines | Where-Object { $_ -match 'AGHT?_TEST\|DONE\|ok=' })
$failed = @($lines | Where-Object { $_ -match 'AGH_CHECK\|[^|]*\|FAIL' }).Count
$why = @()
if ($outcome -notin 'DONE', 'EXIT 0') { $why += "outcome $outcome" }
if ($doneLines.Count -eq 0) { $why += 'no DONE line' } elseif ($doneLines | Where-Object { $_ -notmatch 'ok=true' }) { $why += 'DONE with ok=false' }
if ($failed -gt 0) { $why += "$failed failed checks" }
if ($scriptErrors -gt 0) { $why += "$scriptErrors script error lines" }
$verdict = if ($Manual) { 'MANUAL' } elseif ($why.Count -eq 0) { 'PASS' } else { 'FAIL' }
$head = "mission=$Leaf setup=$Setup clients=$Clients lateClients=$LateClients hcs=$HeadlessClients mods=$($Mods -join ',') define=$($Define -join ',') autoInit=$(-not $NoAutoInit) outcome=$outcome seconds=$([int]((Get-Date) - $t0).TotalSeconds)$(if ($Manual) { ' manual=True' })"
@($head, "verdict=$verdict$(if ($why.Count) { ' (' + ($why -join '; ') + ')' })") + $lines | Set-Content -Encoding UTF8 "$Run\result.txt"
$head
"verdict=$verdict$(if ($why.Count) { ' (' + ($why -join '; ') + ')' })"
"result: $Run\result.txt"
if ($verdict -ne 'PASS' -and -not $Manual) { exit 1 }
