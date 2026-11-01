---
type: Research
title: "Harness test: singleplayer test missions through -autotest"
description: "Runs a passing and a failing singleplayer mission with CBA and ACE through the game's -autotest parameter and records whether the game closes by itself, the exit code it returns and what it writes to the RPT."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T06:30:00-07:00 }
sources:
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Harness test: singleplayer test missions through -autotest

Settles the open question in `research/14-test-automation.md`[^r14] on `-autotest`: does the game close by itself after the last mission, which exit code does it return, and does a mission run there with CBA and ACE loaded as in a normal start.

## What it checks

1. `aght_auto_pass.VR` logs its start, whether CBA and ACE are loaded and whether it is multiplayer, then ends with `endMission "END1"`.
2. `aght_auto_fail.VR` does the same and ends with `endMission "LOSER"`.
3. With both missions listed, the game logs a failure block for the second and returns a non-zero exit code. With only the first listed (`-PassOnly`), it returns `0`.
4. In both cases the game exits by itself, before the script's ceiling.

## Record

Game version, mods, exit code, whether the game exited by itself, how long the run took, what the RPT holds for each mission.

## Setup

Arma 3 installed by Steam at `C:\Program Files (x86)\Steam\steamapps\common\Arma 3`, CBA_A3 and ACE3 subscribed on the Workshop, Steam running and logged in. The missions are a hand-written `mission.sqm` with one player rifleman on VR and an `init.sqf`; the `autotest.cfg` lists them by absolute path.

## Steps

1. Run `powershell -File research/tests/autotest-smoke/run-autotest.ps1`, then again with `-PassOnly`. `-CeilingSec` sets the ceiling (default 600).
2. The script prints whether the game exited by itself, its exit code, the run folder under `%TEMP%`, and the matching RPT lines.

## Expected

Both missions: `exitedBySelf=True`, `exitCode` not `0`, one `<AutoTest result="FAILED">` block naming `aght_auto_fail.VR` with `EndMode = LOSER`. Pass only: `exitedBySelf=True`, `exitCode=0`, no `<AutoTest` block.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods | CBA_A3 (Workshop 450814997), ACE3 (Workshop 463939057) |
| Setup | singleplayer, `arma3_x64.exe -autotest`, windowed, while a remote session was connected |
| Both missions | exited by itself after 31 s, exit code `1`. RPT: `<AutoTest result="FAILED">`, `EndMode = LOSER`, `Mission = <absolute path of aght_auto_fail.VR>`, `</AutoTest>` |
| Pass only | exited by itself after 24 s, exit code `0`; no `<AutoTest` block |
| Missions | each loaded from its folder in the repository by absolute path; each logged `cba=true`, `ace=true`, `isMultiplayer=false`, `player=B_Soldier_F`; CBA's PostInit ran as in a normal start |
| Notes | A mission passing writes nothing to the RPT about the pass; only the mission's own lines show it ran. The second mission started 0 s after the first ended. |

[^r14]: research/14-test-automation.md
