param([int]$CeilingSec = 600, [switch]$PassOnly)
$ErrorActionPreference = 'Stop'
$A    = 'C:\Program Files (x86)\Steam\steamapps\common\Arma 3'
$WS   = 'C:\Program Files (x86)\Steam\steamapps\workshop\content\107410'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Run  = Join-Path $env:TEMP ("aght-autotest-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$Mods = "$WS\450814997;$WS\463939057"   # CBA_A3; ACE3
New-Item -ItemType Directory -Force $Run | Out-Null

@"
class TestMissions
{
    class Pass
    {
        campaign = "";
        mission = "$Here\aght_auto_pass.VR";
    };
    class Fail
    {
        campaign = "";
        mission = "$Here\aght_auto_fail.VR";
    };
};
"@ | Set-Content -Encoding ASCII "$Run\autotest.cfg"
if ($PassOnly) { ((Get-Content "$Run\autotest.cfg" -Raw) -replace '(?s)    class Fail.*?};\r?\n', '') | Set-Content -Encoding ASCII "$Run\autotest.cfg" }

$t0 = Get-Date
$p = Start-Process -FilePath (Join-Path $A 'arma3_x64.exe') -WorkingDirectory $A -PassThru -ArgumentList @(
    "`"-autotest=$Run\autotest.cfg`"", "`"-profiles=$Run`"", '-name=autotest', "`"-mod=$Mods`"",
    '-window', '-noPause', '-noPauseAudio', '-noSound', '-skipIntro', '-noSplash', '-world=empty', '-showScriptErrors')
Write-Output "started arma3_x64.exe pid=$($p.Id)"
$exitedBySelf = $false
try {
    $exitedBySelf = $p.WaitForExit($CeilingSec * 1000)
}
finally {
    if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue; $p.WaitForExit(10000) | Out-Null }
}
Write-Output ("exitedBySelf={0} exitCode={1} after {2:N0}s, run dir {3}" -f $exitedBySelf, $p.ExitCode, ((Get-Date) - $t0).TotalSeconds, $Run)
$rpt = Get-ChildItem $Run -Filter *.rpt | Sort-Object LastWriteTime | Select-Object -Last 1
Write-Output "--- $($rpt.Name)"
Select-String -Path $rpt.FullName -Pattern 'AGHT_AUTO|AutoTest|autotest|EndMode|Mission =|Error' | Select-Object -First 60 | ForEach-Object { $_.Line }
