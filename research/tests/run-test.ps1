# Runs one engine test from research/tests/<Test> on this machine, with nobody at the keyboard.
# See research/14-test-automation.md and research/tests/index.md.
#
# The runner builds the test's mission in %TEMP%: the test folder's files, a generated mission.sqm
# with playable riflemen p1..pN and headless-client slots hc1..hcN, skipLobby = 1 put in front of the
# test's description.ext, and two files the test calls:
#   aght_run.sqf   returns a hashmap: test, setup, clients, lateClients, hcs
#   aght_done.sqf  [ok] call compile preprocessFileLineNumbers "aght_done.sqf" logs AGHT_TEST|DONE and
#                  ends the run: endMission END1/LOSER in singleplayer, #shutdown on a dedicated server.
# It then starts the game (singleplayer through -autotest; dedicated as a local server, game clients
# and headless clients), waits for the end with a ceiling, collects every AGHT_ line and script error
# from every RPT into result.txt in the run folder, and stops every process it started.
#
# On a dedicated server the mission steers the game clients by logging on the server:
#   AGHT_TEST|START|<name>  starts the game client <name> (p1..pN), restarting it if it runs
#   AGHT_TEST|KILL|<name>   ends the game client <name>'s process, as a crash would
# Clients p1..p<Clients> start at once; p<Clients+1>..p<Clients+LateClients> only on START.
# A client's profile name is its <name>; the slot it gets is the first free one.
# -Define puts a #define in front of the test's description.ext.
# -Mods takes Workshop mods by short name (cba, ace, agt) and test addons as <test folder>/<addon>, for
# example hook-projectile/aght_t08: the runner builds research/tests/<test folder>/addons/<addon> with
# HEMTT into %TEMP%\aght-addons\@<addon> and loads that. A test folder with a mission/ subfolder uses
# it as the mission; otherwise the test folder's own files are the mission.
# With -autoInit (the default) the server starts the mission before anyone joins, so every client
# joins in progress (didJIP true). -NoAutoInit leaves it out: the server waits in the lobby, the
# first clients join before the mission starts, and only late clients join in progress.
#
# -Manual is for the in-game checks a person does at the screen. The game clients start with sound,
# the mission has the debug console (enableDebugConsole = 2), aght_run.sqf has manual = true so the
# test adds its scroll actions instead of driving itself, and aght_done.sqf only logs AGHT_TEST|DONE.
# The run has no ceiling unless -CeilingSec is given, and ends when the game (singleplayer), the server
# or every game client (dedicated) exits, or when run-test.ps1 -Stop is run. Then it stops every
# process it started and writes result.txt as usual. Each scroll action logs AGHT_MANUAL when used.
[CmdletBinding(DefaultParameterSetName = 'run')]
param(
    [Parameter(Mandatory, ParameterSetName = 'run')][string]$Test,
    [Parameter(Mandatory, ParameterSetName = 'stop')][switch]$Stop,
    [switch]$Manual,
    [ValidateSet('sp', 'dedicated')][string]$Setup = 'dedicated',
    [int]$Clients = 2,
    [int]$LateClients = 0,
    [int]$HeadlessClients = 0,
    [string[]]$Mods = @('cba'),
    [string[]]$Define = @(),
    [switch]$NoAutoInit,
    [int]$CeilingSec = 600
)
$ErrorActionPreference = 'Stop'
$StopFile = Join-Path $env:TEMP 'aght-manual.stop'
if ($Stop) { New-Item -ItemType File -Force $StopFile | Out-Null; "asked the manual run to stop"; return }
# A manual run has no ceiling unless one is given.
$Ceiling = if ($Manual -and -not $PSBoundParameters.ContainsKey('CeilingSec')) { [double]::PositiveInfinity } else { $CeilingSec }
if ($Manual) { Remove-Item -Force $StopFile -ErrorAction SilentlyContinue }
function Test-StopAsked { $Manual -and (Test-Path $StopFile) }
$A        = 'C:\Program Files (x86)\Steam\steamapps\common\Arma 3'
$WS       = 'C:\Program Files (x86)\Steam\steamapps\workshop\content\107410'
$Workshop = @{ cba = '450814997'; ace = '463939057'; agt = '2935338016' }
# Without a running Steam client the game exits at once (code 53) and Steam starts it through the launcher.
if (-not (Get-Process steam -ErrorAction SilentlyContinue)) { throw 'Steam is not running: start Steam, log in, and run again' }
$TestDir  = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) $Test
if (-not (Test-Path $TestDir)) { throw "no test folder $TestDir" }
if ($Setup -eq 'sp') { $Clients = 1; $LateClients = 0; $HeadlessClients = 0 }
$Slots = $Clients + $LateClients

$Stamp   = Get-Date -Format 'yyyyMMdd-HHmmss'
$Run     = Join-Path $env:TEMP "aght-$Test-$Setup-$Stamp"
$Name    = 'aght_' + ($Test -replace '[^A-Za-z0-9]', '_')
$Mission = Join-Path $Run "$Name.VR"
$Port    = 2402
$JoinPw  = 'aghtjoin'
$CmdPw   = 'aghtcmd' + (Get-Random)
New-Item -ItemType Directory -Force $Run, $Mission | Out-Null

# Builds a test addon with HEMTT in a throwaway project (HEMTT needs a version table, git_hash 0 outside
# a git repository, and a $PBOPREFIX$ file) and returns the @mod folder that holds its PBO.
function Build-TestAddon($spec) {
    $folder, $addon = $spec -split '/', 2
    $src = Join-Path (Split-Path -Parent $TestDir) "$folder\addons\$addon"
    if (-not (Test-Path $src)) { throw "no test addon $src" }
    $build = Join-Path $env:TEMP "aght-addons-build\$addon"
    $out = Join-Path $env:TEMP "aght-addons\@$addon\addons"
    Remove-Item -Recurse -Force $build, (Split-Path -Parent $out) -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force "$build\.hemtt", "$build\addons", $out | Out-Null
    Copy-Item -Recurse $src "$build\addons\$addon"
    # The prefix is the addon name, so a config that names its own files as \<addon>\... finds them.
    $addon | Set-Content -Encoding ASCII -NoNewline "$build\addons\$addon\`$PBOPREFIX`$"
    "name = `"$addon`"`nprefix = `"$addon`"`n`n[version]`nmajor = 0`nminor = 0`npatch = 0`nbuild = 0`ngit_hash = 0`n" |
        Set-Content -Encoding ASCII "$build\.hemtt\project.toml"
    $hemtt = (Get-Command hemtt -ErrorAction SilentlyContinue).Source
    if (-not $hemtt) { $hemtt = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\BrettMayson.HEMTT_Microsoft.Winget.Source_8wekyb3d8bbwe\hemtt.exe' }
    Push-Location $build
    # cmd captures HEMTT's output: PowerShell 5.1 would turn its warnings on stderr into errors.
    try { cmd /c "`"$hemtt`" build > hemtt.log 2>&1"; if ($LASTEXITCODE -ne 0) { throw "hemtt build failed for $spec, see $build\hemtt.log" } }
    finally { Pop-Location }
    Copy-Item "$build\.hemttout\build\addons\*.pbo" $out
    Split-Path -Parent $out
}
$ModArg = ($Mods | Where-Object { $_ } | ForEach-Object {
    if ($_ -like '*/*') { Build-TestAddon $_ }
    elseif ($Workshop.ContainsKey($_)) { Join-Path $WS $Workshop[$_] }
    else { throw "unknown mod $_" } }) -join ';'

# --- mission -----------------------------------------------------------------------------------
$MissionSrc = if (Test-Path (Join-Path $TestDir 'mission')) { Join-Path $TestDir 'mission' } else { $TestDir }
Get-ChildItem $MissionSrc -Exclude 'README.md', '*.ps1', '*.txt', 'addons' | Copy-Item -Destination $Mission -Recurse
$ext = Join-Path $Mission 'description.ext'
$extBody = if (Test-Path $ext) { Get-Content $ext -Raw } else { '' }
$defines = ($Define | Where-Object { $_ } | ForEach-Object { "#define $_`r`n" }) -join ''
$manualExt = ''
if ($Manual) {
    # A test's own enableDebugConsole gives way to the runner's, so the key is set once.
    $extBody = $extBody -replace '(?m)^\s*enableDebugConsole\s*=.*$', ''
    $manualExt = "enableDebugConsole = 2;`r`n"
}
$defines + "skipLobby = 1;`r`n" + $manualExt + $extBody | Set-Content -Encoding ASCII $ext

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
# An empty object whose init field marks, on the server, that the mission is up and clients can join.
# It exists whether or not the mission fills empty slots with AI (disabledAI).
$items += Item $items.Count @"
			dataType="Object";
			class PositionInfo
			{
				position[]={1000,0,990};
			};
			side="Empty";
			class Attributes
			{
				init="if (isServer) then { diag_log ""AGHT_TEST|SERVER_UP""; };";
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
	author="aght";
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
"@ | Set-Content -Encoding ASCII (Join-Path $Mission 'mission.sqm')

@"
createHashMapFromArray [["test", "$Test"], ["setup", "$Setup"], ["clients", $Clients], ["lateClients", $LateClients], ["hcs", $HeadlessClients], ["manual", $(if ($Manual) { 'true' } else { 'false' })]]
"@ | Set-Content -Encoding ASCII (Join-Path $Mission 'aght_run.sqf')

if ($Manual) {
    @"
params [["_ok", true]];
diag_log format ["AGHT_TEST|DONE|ok=%1", _ok];
format ["AGHT: the test script is done (ok=%1). The run stays up until it is stopped.", _ok] remoteExec ["systemChat", 0];
"@ | Set-Content -Encoding ASCII (Join-Path $Mission 'aght_done.sqf')
}
else {
    @"
params [["_ok", true]];
diag_log format ["AGHT_TEST|DONE|ok=%1", _ok];
if (!isMultiplayer) exitWith { endMission (["LOSER", "END1"] select _ok) };
if (isDedicated) then { "$CmdPw" serverCommand "#shutdown" };
"@ | Set-Content -Encoding ASCII (Join-Path $Mission 'aght_done.sqf')
}

# A scroll action for a manual check, on the local player:
#   ["Title", { code, run spawned with the arguments as _this }, arguments] call AGHT_fnc_manualAction;
# Using it logs AGHT_MANUAL|<player name>|<title>. aght_manual.sqf defines the function; a test runs it
# with call compile preprocessFileLineNumbers "aght_manual.sqf" before it adds its actions.
if ($Manual) { @"
AGHT_fnc_manualAction = {
    params ["_title", "_code", ["_args", []]];
    player addAction [_title, {
        (_this select 3) params ["_title", "_code", "_args"];
        diag_log format ["AGHT_MANUAL|%1|%2", name player, _title];
        _args spawn _code;
    }, [_title, _code, _args], 0.5, false, true];
};
AGHT_fnc_onServer = {
    params ["_code", ["_args", []]];
    [_args, _code] remoteExec ["call", 2];
};
"@ | Set-Content -Encoding ASCII (Join-Path $Mission 'aght_manual.sqf') }

# --- run ---------------------------------------------------------------------------------------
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
        "class TestMissions { class T { campaign = `"`"; mission = `"$Mission`"; }; };" |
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
        Copy-Item -Recurse $Mission $MpMission
        @"
hostname = "aght $Test";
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
            if (-not (Wait-Rpt $profiles[0] 'AGHT_TEST\|SERVER_UP')) { throw 'server did not load the mission' }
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
                if ($line -match 'AGHT_TEST\|START\|(p\d+)') { Start-Client $Matches[1] }
                elseif ($line -match 'AGHT_TEST\|KILL\|(p\d+)') {
                    if ($game.ContainsKey($Matches[1])) { Stop-Process -Id $game[$Matches[1]].Id -Force -ErrorAction SilentlyContinue }
                }
                elseif ($line -match 'AGHT_TEST\|DONE') { $outcome = 'DONE' }
            }
            if ($outcome -eq 'DONE' -and -not $Manual) { break }
            Start-Sleep -Milliseconds 500
        }
        $t1 = Get-Date
        while (-not $procs[0].HasExited -and ((Get-Date) - $t1).TotalSeconds -lt 20) { Start-Sleep -Milliseconds 500 }
    }
}
finally {
    foreach ($p in $procs) { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
    foreach ($p in $procs) { $p.WaitForExit(10000) | Out-Null }
    if (Test-Path $MpMission) { Remove-Item -Recurse -Force $MpMission -ErrorAction SilentlyContinue }
}

# --- result ------------------------------------------------------------------------------------
$lines = @("test=$Test setup=$Setup clients=$Clients lateClients=$LateClients hcs=$HeadlessClients mods=$($Mods -join ',') define=$($Define -join ',') autoInit=$(-not $NoAutoInit) outcome=$outcome seconds=$([int]((Get-Date) - $t0).TotalSeconds)$(if ($Manual) { ' manual=True' })")
foreach ($d in $profiles) {
    # A client started again writes a second RPT in the same folder.
    $rpts = @(Get-ChildItem $d -Filter *.rpt -ErrorAction SilentlyContinue | Sort-Object LastWriteTime)
    if ($rpts.Count -eq 0) { $lines += "--- $(Split-Path -Leaf $d): no RPT"; continue }
    foreach ($rpt in $rpts) {
        $lines += "--- $(Split-Path -Leaf $d) $($rpt.Name)"
        $lines += Select-String -Path $rpt.FullName -Pattern 'AGHT_|<AutoTest|EndMode|Error in expression|Error position|Error Undefined|Error Missing|Error Type' |
            ForEach-Object { $_.Line }
    }
}
$lines | Set-Content -Encoding UTF8 "$Run\result.txt"
$lines
"result: $Run\result.txt"
