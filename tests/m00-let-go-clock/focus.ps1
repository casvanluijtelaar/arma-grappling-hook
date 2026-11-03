# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
#
# Runs beside harness/run.ps1 for tests/m00-let-go-clock with -Define T_FOCUS, and does what each
# AGH_T|steal|<action>|<n> line of the game's log asks: "minimize" minimises the game's window, "restore"
# gives the game its window and the focus back. It writes what it did, and which window had the focus after,
# to -Log. It stops after the restore or at -CeilingSec.
param([int]$CeilingSec = 1500, [Parameter(Mandatory)][string]$Log)

Add-Type -Namespace AghFocus -Name Win -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int cmd);
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
[DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
'@

$start = Get-Date
$done = @{}
function Write-Log($text) { Add-Content -Path $Log -Value ("{0:HH:mm:ss.fff} {1}" -f (Get-Date), $text) }
function Get-Foreground {
    $h = [AghFocus.Win]::GetForegroundWindow(); $fgPid = [uint32]0
    [void][AghFocus.Win]::GetWindowThreadProcessId($h, [ref]$fgPid)
    $p = Get-Process -Id $fgPid -ErrorAction SilentlyContinue
    "foreground=$($p.ProcessName)/$fgPid"
}

Write-Log "start ceiling=$CeilingSec"
$last = $false
for ($i = 0; $i -lt $CeilingSec * 2 -and -not $last; $i++) {
    Start-Sleep -Milliseconds 500
    $rpts = @(Get-ChildItem "$env:TEMP\agh-m00-let-go-clock*" -Recurse -Filter *.rpt -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt $start })
    $game = Get-Process arma3_x64 -ErrorAction SilentlyContinue | Where-Object { $_.StartTime -gt $start } | Select-Object -First 1
    foreach ($rpt in $rpts) {
        $lines = @(Select-String -Path $rpt.FullName -Pattern 'AGH_T\|steal\|(\w+)\|(\d+)' -ErrorAction SilentlyContinue)
        foreach ($l in $lines) {
            $key = "$($rpt.FullName)|$($l.Matches[0].Value)"
            if ($done.ContainsKey($key)) { continue }
            $done[$key] = $true
            $action = $l.Matches[0].Groups[1].Value
            $n = $l.Matches[0].Groups[2].Value
            if (-not $game) { Write-Log "$action $n noGame"; continue }
            switch ($action) {
                'minimize' {
                    $ok = [AghFocus.Win]::ShowWindow($game.MainWindowHandle, 6)
                    Write-Log "minimize $n done=$ok $(Get-Foreground)"
                }
                'restore' {
                    [void][AghFocus.Win]::ShowWindow($game.MainWindowHandle, 9)
                    # A background process may give the focus away only right after a key event.
                    [AghFocus.Win]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero); [AghFocus.Win]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
                    $ok = [AghFocus.Win]::SetForegroundWindow($game.MainWindowHandle)
                    Write-Log "restore $n set=$ok $(Get-Foreground)"
                    $last = $true
                }
            }
        }
    }
}
Write-Log "end last=$last"
