param([int]$CeilingSec = 360, [switch]$NoClient)
$ErrorActionPreference = 'Stop'
$A    = 'C:\Program Files (x86)\Steam\steamapps\common\Arma 3'
$WS   = 'C:\Program Files (x86)\Steam\steamapps\workshop\content\107410'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Run  = Join-Path $env:TEMP ("aght-smoke-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$Mods = "$WS\450814997"   # CBA_A3
$Port = 2402
$Pw   = 'aghtjoin'
New-Item -ItemType Directory -Force $Run, "$Run\server", "$Run\hc1", "$Run\c1" | Out-Null

# The server loads missions from <Arma 3>\MPMissions.
$MissionDst = Join-Path $A 'MPMissions\aght_smoke.VR'
if (Test-Path $MissionDst) { Remove-Item -Recurse -Force $MissionDst }
Copy-Item -Recurse (Join-Path $Here 'aght_smoke.VR') $MissionDst

@"
hostname = "aght smoke";
password = "$Pw";
serverCommandPassword = "aghtsmoke";
loopback = 1;
kickDuplicate = 0;
BattlEye = 0;
verifySignatures = 0;
allowedFilePatching = 2;
persistent = 1;
headlessClients[] = { "127.0.0.1" };
localClient[] = { "127.0.0.1" };
class Missions
{
    class Smoke
    {
        template = "aght_smoke.VR";
        difficulty = "Regular";
    };
};
"@ | Set-Content -Encoding ASCII "$Run\server.cfg"

$procs = @()
function Start-Arma($exe, $argList) {
    $p = Start-Process -FilePath (Join-Path $A $exe) -ArgumentList $argList -WorkingDirectory $A -PassThru
    $script:procs += $p
    Write-Output ("started {0} pid={1}" -f $exe, $p.Id)
}
function Find-Rpt($dir) { Get-ChildItem $dir -Filter *.rpt -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1 }

$t0 = Get-Date
$result = 'TIMEOUT'
try {
    Start-Arma 'arma3server_x64.exe' @("-port=$Port", "`"-config=$Run\server.cfg`"", "`"-profiles=$Run\server`"", '-name=server', "`"-mod=$Mods`"", '-filePatching', '-autoInit')

    # Wait for the server to load the mission before clients join.
    while (((Get-Date) - $t0).TotalSeconds -lt $CeilingSec) {
        $rpt = Find-Rpt "$Run\server"
        if ($rpt -and (Select-String -Path $rpt.FullName -Pattern 'AGHT_SMOKE\|server\|init' -Quiet)) { break }
        Start-Sleep -Milliseconds 500
    }
    Write-Output ("server mission up after {0:N0}s" -f ((Get-Date) - $t0).TotalSeconds)

    $join = @('-connect=127.0.0.1', "-port=$Port", "-password=$Pw", "`"-mod=$Mods`"", '-filePatching', '-noSound')
    Start-Arma 'arma3server_x64.exe' ($join + @('-client', "`"-profiles=$Run\hc1`"", '-name=hc1'))
    if (-not $NoClient) {
        Start-Arma 'arma3_x64.exe' ($join + @("`"-profiles=$Run\c1`"", '-name=c1', '-window', '-noPause', '-noPauseAudio', '-skipIntro', '-noSplash', '-world=empty', '-showScriptErrors'))
    }

    while (((Get-Date) - $t0).TotalSeconds -lt $CeilingSec) {
        $rpt = Find-Rpt "$Run\server"
        if ($rpt -and (Select-String -Path $rpt.FullName -Pattern 'AGHT_SMOKE\|server\|DONE' -Quiet)) { $result = 'DONE'; break }
        Start-Sleep -Milliseconds 500
    }
    # Give the shutdown a moment to take effect, polling rather than sleeping a fixed time.
    $t1 = Get-Date
    while ((($procs | Where-Object { -not $_.HasExited }).Count -gt 0) -and ((Get-Date) - $t1).TotalSeconds -lt 20) { Start-Sleep -Milliseconds 500 }
}
finally {
    foreach ($p in $procs) {
        $p.Refresh()
        Write-Output ("pid={0} exited={1}" -f $p.Id, $p.HasExited)
        if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
    }
    Remove-Item -Recurse -Force $MissionDst -ErrorAction SilentlyContinue
}
Write-Output ("result={0} after {1:N0}s, run dir {2}" -f $result, ((Get-Date) - $t0).TotalSeconds, $Run)
foreach ($d in 'server', 'hc1', 'c1') {
    $rpt = Find-Rpt "$Run\$d"
    Write-Output "--- $d $($rpt.Name)"
    if ($rpt) { Select-String -Path $rpt.FullName -Pattern 'AGHT_SMOKE|Error|error in|Mission .* read|skipLobby|kick|Player .* connect|Roles assigned|Game started' | Select-Object -First 40 | ForEach-Object { $_.Line } }
}
