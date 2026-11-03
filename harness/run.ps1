# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
#
# Runs test missions on this machine, with nobody at the keyboard (spec/07-tech-stack.md, section 6.7;
# docs/harness.md says how to use it). Grown from research/tests/run-test.ps1, it serves the backend tests in
# tests/, the acceptance suite in acceptance/ and the research tests in research/tests/.
#
#   harness/run.ps1 -Mission <folder>[,<folder>...] -Setup sp|dedicated [-Clients n] [-LateClients n]
#                   [-HeadlessClients n] [-Mods cba[,ace]] [-Define NAME] [-CeilingSec n] [-StallSec n]
#                   [-NoAutoInit] [-Manual] [-NoBuild]
#   harness/run.ps1 -Stop
#
# It builds the mod with HEMTT (unless -NoBuild), builds each mission in %TEMP% from the folder's files (its
# mission\ subfolder if it has one), a generated mission.sqm with playable riflemen p1..pN and headless-client
# slots hc1..hcN, skipLobby = 1 and any -Define put in front of the folder's description.ext, and the files a
# mission calls:
#   agh_run.sqf     returns a hashmap: mission, setup, clients, lateClients, hcs, manual, index, missions
#   agh_done.sqf    [ok] call compile preprocessFileLineNumbers "agh_done.sqf" logs AGH_TEST|DONE|ok=<ok> and
#                   ends the mission: endMission END1 or LOSER in singleplayer; on a dedicated server it sends
#                   every client away and loads the next mission of the run; after the last, the harness stops
#                   every client and then the server
#   agh_manual.sqf  in manual mode: AGH_fnc_manualAction ["Title", {code}, args] adds a scroll action that logs
#                   AGH_MANUAL|<player>|<title> when used
# and the same three as aght_run.sqf, aght_done.sqf and aght_manual.sqf (AGHT_ lines) for research tests.
# An object in each mission logs on every machine AGH_RUN|mission|<folder>|<index> and AGH_RUN|versions|...
# with the game's and every mod's version, and on the server AGH_TEST|SERVER_UP once the mission is up.
#
# Several missions run in one game start, one after another: in singleplayer as one -autotest list, on a
# dedicated server as its mission cycle. On a server every client and headless client of a mission is stopped
# at its DONE and fresh ones start once the next mission is up, so each joins in progress as in the first.
# Each mission has its own ceiling and its own result.txt. A manual run, and a -NoAutoInit run on a dedicated
# server, take one mission. Each window's title names its machine.
#
# The mod and CBA are always loaded; -Mods adds ace, agt, or a research test addon as <folder>/<addon>.
# Singleplayer runs through -autotest. A dedicated run starts a local server, the headless clients and the
# game clients p1..p<Clients>; p<Clients+1>..p<Clients+LateClients> start when the server logs
# AGH_TEST|START|<name>, which also restarts a running client, and AGH_TEST|KILL|<name> ends a client's
# process as a crash would. With -autoInit (the default) every client joins the first mission in progress;
# -NoAutoInit lets the first clients join before it starts.
#
# The run ends after the last mission's AGH_TEST|DONE, when the game (singleplayer) or the server exits, at a
# mission's ceiling, or at a stall: no machine has logged a line for -StallSec seconds. Every process it started
# is stopped, pass or fail. Each mission's result.txt holds every AGH_ and AGHT_ line, every AGH| line and
# every script error that each machine logged during that mission, and a verdict line: PASS when the mission
# ended with AGH_TEST|DONE|ok=true (or the research DONE line), no check logged FAIL, and no machine logged a
# script error. The script exits 0 when every mission passed and 1 otherwise.
#
# -Manual is for the user's in-game checks: sound on, the debug console, agh_run.sqf has manual = true, and
# agh_done.sqf only logs. The run has no ceiling unless -CeilingSec is given and no stall detector, and ends
# when the game, the server or every game client exits, or when harness/run.ps1 -Stop is run.
[CmdletBinding(DefaultParameterSetName = 'run')]
param(
    [Parameter(Mandatory, ParameterSetName = 'run')][string[]]$Mission,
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
    [int]$CeilingSec = 600,
    [int]$StallSec = 90
)
$ErrorActionPreference = 'Stop'
$StopFile = Join-Path $env:TEMP 'agh-manual.stop'
if ($Stop) { New-Item -ItemType File -Force $StopFile | Out-Null; "asked the manual run to stop"; return }
$Ceiling = if ($Manual -and -not $PSBoundParameters.ContainsKey('CeilingSec')) { [double]::PositiveInfinity } else { $CeilingSec }
$Stall = if ($Manual -or $StallSec -le 0) { [double]::PositiveInfinity } else { $StallSec }
if ($Manual) { Remove-Item -Force $StopFile -ErrorAction SilentlyContinue }
function Test-StopAsked { $Manual -and (Test-Path $StopFile) }

$Root     = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$A        = 'C:\Program Files (x86)\Steam\steamapps\common\Arma 3'
$WS       = 'C:\Program Files (x86)\Steam\steamapps\workshop\content\107410'
$Workshop = @{ cba = '450814997'; ace = '463939057'; agt = '2935338016' }
# Without a running Steam client the game exits at once (code 53).
if (-not (Get-Process steam -ErrorAction SilentlyContinue)) { throw 'Steam is not running: start Steam, log in, and run again' }
# powershell -File hands a list over as one string, so the list is split on commas.
$Mission = @($Mission | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
if ($Manual -and $Mission.Count -gt 1) { throw 'a manual run runs one mission' }
# A server waiting in the lobby for its first clients went back to the first mission of its cycle once they
# joined, not on to the next (docs/harness.md), so a -NoAutoInit run takes one mission.
if ($NoAutoInit -and $Setup -eq 'dedicated' -and $Mission.Count -gt 1) { throw 'a -NoAutoInit run on a dedicated server runs one mission' }
if ($Setup -eq 'sp') { $Clients = 1; $LateClients = 0; $HeadlessClients = 0 }
$Slots = $Clients + $LateClients

$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$MS = @()
foreach ($folder in $Mission) {
    $dir = if ([IO.Path]::IsPathRooted($folder)) { $folder } else { Join-Path $Root $folder }
    if (-not (Test-Path $dir)) { throw "no mission folder $dir" }
    $dir = (Resolve-Path $dir).Path
    $leaf = Split-Path -Leaf $dir
    # The mission's name does not begin with the mod's tag, so no log line about the mission reads as one from
    # the mod. A folder listed twice gets a number, so each copy has its own name.
    $name = 'aghtest_' + ($leaf -replace '[^A-Za-z0-9]', '_')
    if ($MS | Where-Object { $_.Name -eq $name }) { $name += "_$($MS.Count + 1)" }
    $MS += [pscustomobject]@{ Index = $MS.Count + 1; Dir = $dir; Leaf = $leaf; Name = $name; Out = ''; ResultDir = ''; Done = $null; Began = $null }
}
$MCount = $MS.Count
$Run = Join-Path $env:TEMP "agh-$($MS[0].Leaf)$(if ($MCount -gt 1) { "-and-$($MCount - 1)" })-$Setup-$Stamp"
foreach ($m in $MS) {
    $m.Out = Join-Path $Run "$($m.Name).VR"
    $m.ResultDir = if ($MCount -eq 1) { $Run } else { Join-Path $Run ("{0:D2}-{1}" -f $m.Index, $m.Leaf) }
    New-Item -ItemType Directory -Force $m.Out, $m.ResultDir | Out-Null
}
$Port    = 2402
$JoinPw  = 'aghjoin'
$CmdPw   = 'aghcmd' + (Get-Random)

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

# --- missions ---------------------------------------------------------------------------------
function Item($i, $body) { "`t`tclass Item$i`r`n`t`t{`r`n$body`t`t};`r`n" }
function Build-Mission($m) {
    $out = $m.Out
    $last = $m.Index -eq $MCount
    $src = if (Test-Path (Join-Path $m.Dir 'mission')) { Join-Path $m.Dir 'mission' } else { $m.Dir }
    Get-ChildItem $src -Exclude 'README.md', '*.ps1', '*.txt', 'addons' | Copy-Item -Destination $out -Recurse
    $ext = Join-Path $out 'description.ext'
    $extBody = if (Test-Path $ext) { Get-Content $ext -Raw } else { '' }
    $defines = ($Define | Where-Object { $_ } | ForEach-Object { "#define $_`r`n" }) -join ''
    $manualExt = ''
    if ($Manual) {
        $extBody = $extBody -replace '(?m)^\s*enableDebugConsole\s*=.*$', ''
        $manualExt = "enableDebugConsole = 2;`r`n"
    }
    $header = if ($extBody -match '(?i)class\s+Header') { '' } else { "class Header { gameType = `"Coop`"; minPlayers = 1; maxPlayers = $([Math]::Max(1, $Slots + $HeadlessClients)); };`r`n" }
    $defines + "skipLobby = 1;`r`n" + $header + $manualExt + $extBody | Set-Content -Encoding ASCII $ext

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
    # An empty object whose init field runs on every machine: it logs which mission of the run this is and the
    # versions, and on the server that the mission is up and clients can join.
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
"@ | Set-Content -Encoding ASCII (Join-Path $out 'mission.sqm')

    @"
diag_log text format ["AGH_RUN|mission|%1|%2", "$($m.Leaf)", $($m.Index)];
"@ + @'
private _v = { params ["_patch"]; private _c = configFile >> "CfgPatches" >> _patch; if (isClass _c) then { getText (_c >> "versionStr") } else { "-" } };
diag_log text format ["AGH_RUN|versions|game=%1.%2 %3|agh=%4|cba=%5|ace=%6|machine=%7", productVersion select 2, productVersion select 3, productVersion select 4,
    ["agh_main"] call _v, ["cba_main"] call _v, ["ace_main"] call _v, [["client", "headless"] select (!hasInterface), "server"] select isServer];
if (isServer) then { diag_log "AGH_TEST|SERVER_UP" };
'@ | Set-Content -Encoding ASCII (Join-Path $out 'agh_versions.sqf')

    foreach ($tag in 'agh', 'aght') {
        $T = $tag.ToUpper()
        @"
createHashMapFromArray [["mission", "$($m.Leaf)"], ["test", "$($m.Leaf)"], ["setup", "$Setup"], ["clients", $Clients], ["lateClients", $LateClients], ["hcs", $HeadlessClients], ["manual", $(if ($Manual) { 'true' } else { 'false' })], ["index", $($m.Index)], ["missions", $MCount]]
"@ | Set-Content -Encoding ASCII (Join-Path $out "${tag}_run.sqf")
        if ($Manual) {
            @"
params [["_ok", true]];
diag_log format ["${T}_TEST|DONE|ok=%1", _ok];
format ["The test script is done (ok=%1). The run stays up until it is stopped.", _ok] remoteExec ["systemChat", 0];
"@ | Set-Content -Encoding ASCII (Join-Path $out "${tag}_done.sqf")
        }
        elseif ($last) {
            @"
params [["_ok", true]];
diag_log format ["${T}_TEST|DONE|ok=%1", _ok];
if (!isMultiplayer) exitWith { endMission (["LOSER", "END1"] select _ok) };
// On a dedicated server the harness stops every client and then the server once it sees DONE. Should it not,
// the server shuts down when nobody is connected, so no machine logs the errors of a mission ending under it.
if (isServer) then {
    [] spawn {
        private _t = diag_tickTime;
        waitUntil { sleep 0.5; (allUsers findIf { ((getUserInfo _x) param [1, 2]) != 2 }) == -1 || { diag_tickTime - _t > 40 } };
        "$CmdPw" serverCommand "#shutdown";
    };
};
"@ | Set-Content -Encoding ASCII (Join-Path $out "${tag}_done.sqf")
        }
        else {
            @"
params [["_ok", true]];
diag_log format ["${T}_TEST|DONE|ok=%1", _ok];
if (!isMultiplayer) exitWith { endMission (["LOSER", "END1"] select _ok) };
// On a dedicated server the harness ends every client's and headless client's process at DONE, and the server
// goes on to the next mission once all have left; the harness starts the machines again for it. A machine
// still listed when the next mission loads keeps its slot there, and the server lists an ended process for
// about 15 s, so the server sends away (#kick) each machine as soon as it stops answering. One sent away while
// it still runs comes back, a headless client at once, so the server waits for the answers to stop first.
if (isServer) then {
    [] spawn {
        private _t = diag_tickTime;
        aghtest_pongs = createHashMap;
        "aghtest_pong" addPublicVariableEventHandler { aghtest_pongs set [_this select 1, diag_tickTime] };
        [[], { if (!isServer) then { [] spawn { while { true } do { aghtest_pong = clientOwner; publicVariableServer "aghtest_pong"; sleep 0.25 } } } }] remoteExec ["call", 0];
        private _kicked = [];
        waitUntil {
            sleep 0.1;
            {
                private _i = getUserInfo _x;
                private _o = _i param [1, 2];
                if (_o != 2 && { !(_o in _kicked) } && { diag_tickTime - (aghtest_pongs getOrDefault [_o, _t]) > 1.5 }) then {
                    _kicked pushBack _o;
                    "$CmdPw" serverCommand format ["#kick %1", _i param [3, ""]];
                };
            } forEach allUsers;
            (allUsers findIf { ((getUserInfo _x) param [1, 2]) != 2 }) == -1 || { diag_tickTime - _t > 30 }
        };
        diag_log text format ["AGH_RUN|left|%1|seconds=%2", $($m.Index), (diag_tickTime - _t) toFixed 1];
        "$CmdPw" serverCommand "#mission $($MS[$m.Index].Name).VR";
    };
};
"@ | Set-Content -Encoding ASCII (Join-Path $out "${tag}_done.sqf")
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
"@ | Set-Content -Encoding ASCII (Join-Path $out "${tag}_manual.sqf")
    }
}
foreach ($m in $MS) { Build-Mission $m }

# --- run --------------------------------------------------------------------------------------
if (-not ('AghHarness.Win' -as [type])) {
    Add-Type -Namespace AghHarness -Name Win -MemberDefinition '[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern bool SetWindowText(IntPtr hWnd, string text);'
}
$procs = @()
$machineOf = @{}      # process id -> machine name, for the window titles
$profiles = @()
$profileMission = @{} # profile folder -> the mission running when its machine started
$watch = @{}          # profile folder -> @{ Rpt; Length; Last }, for the stall detector
function Start-Arma($exe, $argList, $machine, $dir) {
    $p = Start-Process -FilePath (Join-Path $A $exe) -ArgumentList $argList -WorkingDirectory $A -PassThru
    $script:procs += $p
    $script:machineOf[$p.Id] = $machine
    $script:profiles += $dir
    $script:profileMission[$dir] = $script:startMission
    $p
}
function Find-Rpt($dir) { Get-ChildItem $dir -Filter *.rpt -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1 }
function Get-Length($path) {
    try { $s = [IO.File]::Open($path, 'Open', 'Read', 'ReadWrite, Delete'); try { $s.Length } finally { $s.Dispose() } } catch { -1 }
}
# Notes which machines logged since the last poll; returns the seconds since any machine last did.
function Update-Activity {
    $now = Get-Date
    foreach ($d in $script:profiles) {
        if (-not $script:watch.ContainsKey($d)) { $script:watch[$d] = @{ Rpt = $null; Length = -1; Last = $now } }
        $w = $script:watch[$d]
        $rpt = Find-Rpt $d
        if (-not $rpt) { continue }
        $len = Get-Length $rpt.FullName
        if ($rpt.FullName -ne $w.Rpt -or $len -ne $w.Length) { $w.Rpt = $rpt.FullName; $w.Length = $len; $w.Last = $now; $script:lastActivity = $now }
    }
    ($now - $script:lastActivity).TotalSeconds
}
function Get-StallReason {
    $last = ($script:watch.GetEnumerator() | Sort-Object { $_.Value.Last } | ForEach-Object { "$(Split-Path -Leaf $_.Key) $($_.Value.Last.ToString('HH:mm:ss'))" }) -join ', '
    "stall: no machine logged a line for $StallSec s (last line: $last)"
}
# Each window's title names its machine, so the user can tell the windows apart.
function Set-Titles {
    foreach ($p in $script:procs) {
        if ($p.HasExited) { continue }
        $want = "$($script:machineOf[$p.Id]) - Arma 3"
        $p.Refresh()
        if ($p.MainWindowHandle -ne [IntPtr]::Zero -and $p.MainWindowTitle -ne $want) { [AghHarness.Win]::SetWindowText($p.MainWindowHandle, $want) | Out-Null }
    }
}
# Reads the lines added to a file since the last call; $state holds the path, the position and a partial line.
function Read-NewLines($state) {
    if (-not $state.Path) { return @() }
    try { $s = [IO.File]::Open($state.Path, 'Open', 'Read', 'ReadWrite, Delete') } catch { return @() }
    try {
        if ($s.Length -le $state.Pos) { return @() }
        $s.Position = $state.Pos
        $buf = New-Object byte[] ($s.Length - $state.Pos)
        $read = $s.Read($buf, 0, $buf.Length)
        $state.Pos += $read
    }
    finally { $s.Dispose() }
    $text = $state.Rest + [Text.Encoding]::UTF8.GetString($buf, 0, $read)
    $parts = $text -split "`r?`n"
    $state.Rest = $parts[-1]
    if ($parts.Count -gt 1) { $parts[0..($parts.Count - 2)] } else { @() }
}

$t0 = Get-Date
$lastActivity = $t0
$outcome = 'TIMEOUT'
$cur = 1
$startMission = 1
$repeated = $false
$MS[0].Began = $t0
$MpMissions = @($MS | ForEach-Object { Join-Path $A "MPMissions\$($_.Name).VR" })
$game = @{}          # machine name -> its running process, on a dedicated run
$lead = @{ Path = $null; Pos = 0; Rest = '' }
try {
    if ($Setup -eq 'sp') {
        $leadDir = Join-Path $Run 'sp'
        New-Item -ItemType Directory -Force $leadDir | Out-Null
        $tests = ($MS | ForEach-Object { "class T$($_.Index) { campaign = `"`"; mission = `"$($_.Out)`"; };" }) -join ' '
        "class TestMissions { $tests };" | Set-Content -Encoding ASCII "$Run\autotest.cfg"
        $leadProc = Start-Arma 'arma3_x64.exe' (@("`"-autotest=$Run\autotest.cfg`"", "`"-profiles=$leadDir`"", '-name=p1',
            "`"-mod=$ModArg`"", '-window', '-noPause', '-noPauseAudio', '-skipIntro', '-noSplash', '-world=empty', '-showScriptErrors') +
            @(if (-not $Manual) { '-noSound' })) 'p1' $leadDir
    }
    else {
        # The dedicated server loads missions from <Arma 3>\MPMissions.
        foreach ($m in $MS) {
            $mp = Join-Path $A "MPMissions\$($m.Name).VR"
            if (Test-Path $mp) { Remove-Item -Recurse -Force $mp }
            Copy-Item -Recurse $m.Out $mp
        }
        $cycle = ($MS | ForEach-Object { "class T$($_.Index) { template = `"$($_.Name).VR`"; difficulty = `"Regular`"; };" }) -join ' '
        @"
hostname = "agh $($MS[0].Leaf)";
password = "$JoinPw";
serverCommandPassword = "$CmdPw";
loopback = 1;
kickDuplicate = 0;
BattlEye = 0;
verifySignatures = 0;
allowedFilePatching = 2;
persistent = 1;
kickTimeout[] = { {0, 0}, {1, 0}, {2, 0}, {3, 0} };
headlessClients[] = { "127.0.0.1" };
localClient[] = { "127.0.0.1" };
class Missions { $cycle };
"@ | Set-Content -Encoding ASCII "$Run\server.cfg"
        $leadDir = Join-Path $Run 'server'
        New-Item -ItemType Directory -Force $leadDir | Out-Null
        $serverArgs = @("-port=$Port", "`"-config=$Run\server.cfg`"", "`"-profiles=$leadDir`"",
            '-name=server', "`"-mod=$ModArg`"", '-filePatching')
        $leadProc = Start-Arma 'arma3server_x64.exe' ($serverArgs + @(if (-not $NoAutoInit) { '-autoInit' })) 'server' $leadDir
        $join = @('-connect=127.0.0.1', "-port=$Port", "-password=$JoinPw", "`"-mod=$ModArg`"", '-filePatching')
        # A restarted machine gets its own profile folder, so each start's RPT stays apart.
        function New-Profile($name) {
            $d = Join-Path $Run $name
            for ($k = 2; Test-Path $d; $k++) { $d = Join-Path $Run "$name-$k" }
            New-Item -ItemType Directory -Force $d | Out-Null
            $d
        }
        function Start-Client($cname) {
            if ($game.ContainsKey($cname) -and -not $game[$cname].HasExited) { Stop-Process -Id $game[$cname].Id -Force; $game[$cname].WaitForExit(10000) | Out-Null }
            $d = New-Profile $cname
            if ($cname -like 'hc*') { $game[$cname] = Start-Arma 'arma3server_x64.exe' ($join + @('-noSound', '-client', "`"-profiles=$d`"", "-name=$cname")) $cname $d }
            else {
                $game[$cname] = Start-Arma 'arma3_x64.exe' ($join + @(if (-not $Manual) { '-noSound' }) + @("`"-profiles=$d`"", "-name=$cname", '-window', '-noPause', '-noPauseAudio',
                    '-skipIntro', '-noSplash', '-world=empty', '-showScriptErrors')) $cname $d
            }
        }
        # The headless clients and the first game clients of a mission.
        function Start-Machines {
            for ($n = 1; $n -le $HeadlessClients; $n++) { Start-Client "hc$n" }
            for ($n = 1; $n -le $Clients; $n++) { Start-Client "p$n" }
        }
        # Between two missions every client and headless client leaves: the harness ends their processes at DONE
        # and the server sends them away (agh_done.sqf). Machines kept connected through a mission change were, in
        # about one change in two, left behind in a mission they never loaded (docs/harness.md), so each mission
        # gets machines of its own.
        function Stop-Machines {
            foreach ($p in @($game.Values)) { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
            foreach ($p in @($game.Values)) { $p.WaitForExit(10000) | Out-Null }
            $game.Clear()
        }
        $started = $false
    }

    # Follow the lead machine's RPT (the game in singleplayer, the server on a dedicated run) for each mission's
    # start, START, KILL and DONE, until the last mission's DONE, the lead process exiting, a ceiling or a stall.
    # A manual run goes on past DONE, until it is stopped or every game client has exited.
    $finished = $false
    while ($true) {
        # Whether the lead process has exited is read before its last lines, so none of them is missed.
        $leadExited = $leadProc.HasExited
        if (-not $lead.Path) { $r = Find-Rpt $leadDir; if ($r) { $lead.Path = $r.FullName } }
        foreach ($line in Read-NewLines $lead) {
            if ($line -match 'AGH_RUN\|mission\|[^|]*\|(\d+)') {
                $k = [int]$Matches[1]
                # A mission that already ended starting again means the run lost its order; it ends here.
                if ($k -ge 1 -and $k -le $MCount -and $MS[$k - 1].Done) { $outcome = "MISSION $k AGAIN"; $repeated = $true; break }
                if ($k -ne $cur -and $k -ge 1 -and $k -le $MCount) {
                    $cur = $k; $startMission = $k
                    if (-not $MS[$cur - 1].Began) { $MS[$cur - 1].Began = Get-Date }
                }
            }
            if ($line -match 'AGHT?_TEST\|SERVER_UP' -and $Setup -eq 'dedicated' -and -not $started) {
                # A mission's machines start once it is up; with -NoAutoInit, once the server waits in the lobby.
                $started = $true
                Stop-Machines
                Start-Machines
            }
            elseif ($line -match 'sessionID:' -and $Setup -eq 'dedicated' -and $NoAutoInit -and -not $started) {
                $started = $true
                Start-Machines
            }
            elseif ($line -match 'AGHT?_TEST\|START\|(p\d+)' -and $Setup -eq 'dedicated') { Start-Client $Matches[1] }
            elseif ($line -match 'AGHT?_TEST\|KILL\|(p\d+)' -and $Setup -eq 'dedicated') {
                if ($game.ContainsKey($Matches[1])) { Stop-Process -Id $game[$Matches[1]].Id -Force -ErrorAction SilentlyContinue }
            }
            elseif ($line -match 'AGHT?_TEST\|DONE') {
                $m = $MS[$cur - 1]
                if (-not $m.Done) { $m.Done = Get-Date }
                if ($cur -lt $MCount) {
                    $MS[$cur].Began = Get-Date
                    $startMission = $cur + 1
                    # This mission's machines end here; the server sends them away once they stop answering
                    # (agh_done.sqf), and the next mission's start once it is up, so they join in progress as in
                    # the first.
                    if ($Setup -eq 'dedicated' -and -not $Manual) { Stop-Machines; $started = $false }
                }
                else { $finished = $true }
            }
        }
        if ($finished -and $Setup -eq 'dedicated' -and -not $Manual) {
            # Every client and headless client leaves first, then the server: nobody is left to log the errors
            # of a mission ending under it.
            foreach ($p in $procs | Where-Object { $_.Id -ne $leadProc.Id }) { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
            foreach ($p in $procs | Where-Object { $_.Id -ne $leadProc.Id }) { $p.WaitForExit(10000) | Out-Null }
            $outcome = 'DONE'
            break
        }
        if ($finished -and $Setup -eq 'dedicated' -and $Manual) { $finished = $false; $outcome = 'DONE' }
        if ($repeated) { break }
        if ($leadExited) { $outcome = if ($Setup -eq 'sp') { "EXIT $($leadProc.ExitCode)" } else { 'SERVER EXITED' }; break }
        if (Test-StopAsked) { $outcome = 'STOPPED'; break }
        # Each mission has its own ceiling, counted from the end of the one before.
        $open = @($MS | Where-Object { -not $_.Done }) + @($MS[-1])
        if (((Get-Date) - $open[0].Began).TotalSeconds -ge $Ceiling) { $outcome = 'TIMEOUT'; break }
        if ((Update-Activity) -ge $Stall) { $outcome = 'STALL'; break }
        if ($Setup -eq 'dedicated' -and $Manual -and $game.Count -and -not ($game.GetEnumerator() | Where-Object { $_.Key -like 'p*' -and -not $_.Value.HasExited })) { $outcome = 'CLIENTS EXITED'; break }
        Set-Titles
        Start-Sleep -Milliseconds 500
    }
}
finally {
    foreach ($p in $procs) { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
    foreach ($p in $procs) { $p.WaitForExit(10000) | Out-Null }
    foreach ($mp in $MpMissions) { if (Test-Path $mp) { Remove-Item -Recurse -Force $mp -ErrorAction SilentlyContinue } }
}
$tEnd = Get-Date

# --- results ----------------------------------------------------------------------------------
# Each machine's RPT is cut into the missions it took part in: a mission's part begins at the engine's
# "Starting mission:" line before that mission's AGH_RUN|mission line, so its pre-init lines are its own.
$errorPattern = 'Error in expression|Error position|Error Undefined|Error Missing|Error Type|Error Generic|Error Zero|Error Foreign|Error Reserved|Error Local|Error Invalid|Error Bad|Error Division|Error Too|Error Unknown'
$keepPattern = "AGHT?_|AGH\||<AutoTest|EndMode|Warning Message|$errorPattern"
$lines = @{}; $errors = @{}
foreach ($m in $MS) { $lines[$m.Index] = New-Object System.Collections.ArrayList; $errors[$m.Index] = 0 }
foreach ($d in $profiles) {
    $machine = Split-Path -Leaf $d
    $rpts = @(Get-ChildItem $d -Filter *.rpt -ErrorAction SilentlyContinue | Sort-Object LastWriteTime)
    if ($rpts.Count -eq 0) { [void]$lines[$profileMission[$d]].Add("--- ${machine}: no RPT"); continue }
    foreach ($rpt in $rpts) {
        $all = @(Get-Content $rpt.FullName)
        # Where each mission's part of this log begins.
        $cuts = @(); $lastStart = -1; $prevCut = -1
        for ($i = 0; $i -lt $all.Count; $i++) {
            if ($all[$i] -match 'Starting mission:') { $lastStart = $i }
            elseif ($all[$i] -match 'AGH_RUN\|mission\|[^|]*\|(\d+)') {
                $k = [int]$Matches[1]
                if ($cuts.Count -and $cuts[-1].Mission -eq $k) { continue }
                $at = if ($lastStart -gt $prevCut) { $lastStart } else { $i }
                $cuts += [pscustomobject]@{ At = $at; Mission = $k }; $prevCut = $at
            }
        }
        $k = if ($cuts.Count) { $cuts[0].Mission } else { $profileMission[$d] }
        $c = 0
        [void]$lines[$k].Add("--- $machine $($rpt.Name)")
        for ($i = 0; $i -lt $all.Count; $i++) {
            if ($c -lt $cuts.Count -and $i -ge $cuts[$c].At) {
                if ($cuts[$c].Mission -ne $k) { $k = $cuts[$c].Mission; [void]$lines[$k].Add("--- $machine $($rpt.Name)") }
                $c++
            }
            $l = $all[$i]
            if ($l -match $keepPattern) { [void]$lines[$k].Add($l) }
            if ($l -match $errorPattern) { $errors[$k]++ }
        }
    }
}

$allPass = $true
foreach ($m in $MS) {
    # A mission that logged DONE ended as it should; the one running when the run ended takes the run's outcome.
    $o = if ($MCount -eq 1) { $outcome }
         elseif ($m.Done) { 'DONE' }
         elseif ($m.Index -eq @($MS | Where-Object { -not $_.Done })[0].Index) { $outcome }
         else { 'NOT STARTED' }
    $mLines = @($lines[$m.Index])
    $doneLines = @($mLines | Where-Object { $_ -match 'AGHT?_TEST\|DONE\|ok=' })
    $failed = @($mLines | Where-Object { $_ -match 'AGH_CHECK\|[^|]*\|FAIL' }).Count
    $why = @()
    if ($o -notin 'DONE', 'EXIT 0') { $why += "outcome $o" }
    if ($o -eq 'STALL') { $why += Get-StallReason }
    if ($doneLines.Count -eq 0) { $why += 'no DONE line' } elseif ($doneLines | Where-Object { $_ -notmatch 'ok=true' }) { $why += 'DONE with ok=false' }
    if ($failed -gt 0) { $why += "$failed failed checks" }
    if ($errors[$m.Index] -gt 0) { $why += "$($errors[$m.Index]) script error lines" }
    $verdict = if ($Manual) { 'MANUAL' } elseif ($why.Count -eq 0) { 'PASS' } else { 'FAIL' }
    if ($verdict -ne 'PASS') { $allPass = $false }
    $from = if ($m.Index -eq 1) { $t0 } elseif ($m.Began) { $m.Began } else { $tEnd }
    $to = if ($m.Done) { $m.Done } else { $tEnd }
    if ($MCount -eq 1) { $from = $t0; $to = $tEnd }
    $head = "mission=$($m.Leaf) setup=$Setup clients=$Clients lateClients=$LateClients hcs=$HeadlessClients mods=$($Mods -join ',') define=$($Define -join ',') autoInit=$(-not $NoAutoInit) outcome=$o seconds=$([int]($to - $from).TotalSeconds)$(if ($MCount -gt 1) { " run=$($m.Index)/$MCount" })$(if ($Manual) { ' manual=True' })"
    $vline = "verdict=$verdict$(if ($why.Count) { ' (' + ($why -join '; ') + ')' })"
    @($head, $vline) + $mLines | Set-Content -Encoding UTF8 (Join-Path $m.ResultDir 'result.txt')
    $head
    $vline
    "result: $(Join-Path $m.ResultDir 'result.txt')"
}
if ($MCount -gt 1) { "run: $MCount missions in one game start, seconds=$([int]($tEnd - $t0).TotalSeconds), folder $Run" }
if (-not $allPass -and -not $Manual) { exit 1 }
