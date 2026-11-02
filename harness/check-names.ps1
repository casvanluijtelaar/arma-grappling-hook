# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
#
# Gate G2 (spec/07-tech-stack.md, section 5; PLAT-02): every file and folder under addons/ is lower case, and
# every path the config and scripts name matches a file in case. The paths it checks: each #include, each
# \z\agh\addons\... path written in a string, and each CfgFunctions entry AGH_CFGFUNC(name,file), whose file
# is functions\fn_<file>.sqf of its addon. A path into include/ is checked there; a path into the game's own
# files (\A3\...) is not, since those are not in the repository. $PBOPREFIX$ is HEMTT's prefix file, which
# does not ship in the PBO.
#
#   harness/check-names.ps1      prints each problem, and exits 0 when there is none, 1 otherwise
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Addons = Join-Path $Root 'addons'
$problems = @()

# The exact-case path under the base, or $null when a segment does not match in case.
function Resolve-Exact($base, $relative) {
    $here = $base
    foreach ($part in ($relative -split '[\\/]' | Where-Object { $_ -and $_ -ne '.' })) {
        if ($part -eq '..') { $here = Split-Path -Parent $here; continue }
        $match = Get-ChildItem -LiteralPath $here -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ceq $part }
        if (-not $match) { return $null }
        $here = $match.FullName
    }
    $here
}
# A path as the game names it, mapped to the repository.
function Resolve-GamePath($path, $fromDir) {
    if ($path -match '^\\z\\agh\\addons\\(.+)$') { return Resolve-Exact $Addons $Matches[1] }
    if ($path -match '^\\x\\cba\\(.+)$') { return Resolve-Exact (Join-Path $Root 'include\x\cba') $Matches[1] }
    if ($path -match '^\\') { return 'outside' }
    Resolve-Exact $fromDir $path
}

foreach ($item in Get-ChildItem -LiteralPath $Addons -Recurse -Force) {
    if ($item.Name -eq '$PBOPREFIX$') { continue }
    if ($item.Name -cne $item.Name.ToLowerInvariant()) { $problems += "not lower case: $($item.FullName.Substring($Root.Length + 1))" }
}

foreach ($file in Get-ChildItem -Path $Addons -Recurse -File -Include *.sqf, *.cpp, *.hpp) {
    $text = Get-Content -LiteralPath $file.FullName -Raw
    $rel = $file.FullName.Substring($Root.Length + 1)
    $addon = ($file.FullName.Substring($Addons.Length + 1) -split '\\')[0]
    $paths = @()
    $paths += [regex]::Matches($text, '(?m)^\s*#include\s+"([^"]+)"') | ForEach-Object { $_.Groups[1].Value }
    $paths += [regex]::Matches($text, '(\\z\\agh\\addons\\[A-Za-z0-9_\\.]+)') | ForEach-Object { $_.Groups[1].Value }
    foreach ($p in $paths | Select-Object -Unique) {
        $found = Resolve-GamePath $p $file.DirectoryName
        if (-not $found) { $problems += "${rel}: no file matches $p in case" }
    }
    $body = [regex]::Replace($text, '(?m)^\s*#define.*$', '')
    foreach ($m in [regex]::Matches($body, 'AGH_CFGFUNC\(\s*\w+\s*,\s*(\w+)\s*\)')) {
        $want = "$addon\functions\fn_$($m.Groups[1].Value).sqf"
        if (-not (Resolve-Exact $Addons $want)) { $problems += "${rel}: no file matches addons\$want in case" }
    }
}

if ($problems.Count) { $problems; "check-names: $($problems.Count) problems"; exit 1 }
"check-names: every name under addons/ is lower case and every named path matches in case"
