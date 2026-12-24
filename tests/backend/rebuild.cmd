@echo off
rem SPDX-License-Identifier: GPL-2.0-or-later
rem arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
rem terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
rem NO WARRANTY; see the LICENSE file at the root of the repository.
rem
rem The rebuild of the mod agh (spec/07-tech-stack.md, section 6.7). It takes no argument: the game folder is
rem the `game` key of shakedown.local.toml at the root, the one place that names this machine's folders.
rem It copies the changed loose files of addons\ to the same paths below z\agh\addons in the game folder,
rem which the game reads through file patching, and writes no file the game holds. When no game process
rem runs, as at a game restart, it first runs `hemtt build`, which binarizes the models and animations.
rem Run by hand before a turn's first `shakedown session start`, it mirrors the worktree's addons\ into the
rem game folder. The models, the animations and their sources are left out of the copy, and taken out of
rem it where one lies there, so the game plays the binarized files of the build, as a release ships them.
setlocal
set "ROOT=%~dp0..\.."
set "LOCAL=%ROOT%\shakedown.local.toml"
set "GAME="
if not exist "%LOCAL%" goto no_game
rem A line `game = '<folder>'`, split at its single quotes. A folder may hold spaces and parentheses.
for /f "usebackq tokens=1,2 delims='" %%A in ("%LOCAL%") do (
    if "%%A"=="game = " set "GAME=%%B"
    if "%%A"=="game=" set "GAME=%%B"
)
if not defined GAME goto no_game
rem A mistyped folder is refused, so the mirror below never makes a stray one.
if not exist "%GAME%\arma3_x64.exe" goto no_game
set "DEST=%GAME%\z\agh\addons"

rem Windows' own tasklist and find by full path, since a PATH that holds another `find` (Git's) comes first.
set "TASKLIST=%SystemRoot%\System32\tasklist.exe"
set "FIND=%SystemRoot%\System32\find.exe"
set "RUNNING=0"
"%TASKLIST%" /NH /FI "IMAGENAME eq arma3_x64.exe" | "%FIND%" /I "arma3_x64.exe" >nul && set "RUNNING=1"
"%TASKLIST%" /NH /FI "IMAGENAME eq arma3server_x64.exe" | "%FIND%" /I "arma3server_x64.exe" >nul && set "RUNNING=1"
echo rebuild: a game process runs: %RUNNING%

if "%RUNNING%"=="0" (
    pushd "%ROOT%"
    hemtt build
    if errorlevel 1 (
        popd
        echo rebuild: hemtt build failed.
        exit /b 1
    )
    popd
)

rem robocopy copies only the files whose size or time differ, and removes from the copy what addons\ no
rem longer holds. Its exit codes below 8 are success.
robocopy "%ROOT%\addons" "%DEST%" /MIR /XF *.p3d *.rtm *.blend model.cfg /XD source /R:2 /W:1 /NP /NJH /NJS /NDL
if errorlevel 8 (
    echo rebuild: robocopy failed to mirror addons into "%DEST%".
    exit /b 1
)
if exist "%DEST%" (
    for /R "%DEST%" %%F in (*.p3d *.rtm *.blend model*.cfg) do del /F /Q "%%F"
)
exit /b 0

:no_game
echo rebuild: shakedown.local.toml at the root of this checkout must name the game folder, the one that
echo rebuild: holds arma3_x64.exe, in single quotes: game = 'C:\...\steamapps\common\Arma 3'
exit /b 2
