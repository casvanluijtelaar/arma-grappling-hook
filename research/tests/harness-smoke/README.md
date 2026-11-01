---
type: Research
title: "Harness test: a dedicated server, a headless client and a game client with no person"
description: "Starts a local dedicated server with CBA, a headless client and a game client from one PowerShell script, checks that both join past the lobby, report to the server and that the server shuts itself down, and that the script stops every process it started."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T06:20:00-07:00 }
sources:
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Harness test: a dedicated server, a headless client and a game client with no person

Settles the claims in `research/14-test-automation.md`[^r14] about starting a multiplayer test unattended: that `-autoInit` loads the mission on a dedicated server, that `skipLobby = 1` places a game client and a headless client without a person, that `serverCommand` with the `serverCommandPassword` shuts the server down from the mission, and that a script can wait for the result in the RPT with a ceiling and leave nothing running.

## What it checks

1. The server loads `aght_smoke.VR` with `-autoInit` and logs `AGHT_SMOKE|server|init` with the game version and whether CBA is loaded.
2. A headless client (`arma3server_x64.exe -client`) and a game client (`arma3_x64.exe -connect`) join and each sends the server one report by `remoteExecCall`, with its `clientOwner`, `hasInterface` and unit type. The server logs each report with `remoteExecutedOwner`.
3. The server logs `AGHT_SMOKE|server|DONE`, sends `#shutdown` with its `serverCommandPassword` and exits.
4. The script stops every process still running and removes the mission it copied into `<Arma 3>\MPMissions`.

## Record

Game version, mods, how long each stage took, which processes exited by themselves.

## Setup

Arma 3 installed by Steam at `C:\Program Files (x86)\Steam\steamapps\common\Arma 3`, CBA_A3 subscribed on the Workshop, Steam running and logged in. The mission folder `aght_smoke.VR` is written by hand (`mission.sqm` with two playable riflemen and one `HeadlessClient_F` slot) and needs no Eden.

## Steps

1. Run `powershell -File research/tests/harness-smoke/run-smoke.ps1`. `-NoClient` leaves out the game client; `-CeilingSec` sets the ceiling (default 360).
2. The script prints the result, the run folder under `%TEMP%`, and the `AGHT_SMOKE` lines from each RPT.

## Expected

`result=DONE`, two server `report` lines (one `role=hc`, one `role=player`), `shutdown-sent|true`, the server process exited, and no `arma3*` process running afterwards.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods | CBA_A3 (Workshop 450814997) |
| Setup | dedicated server, one headless client, one game client, one machine, while a remote session was connected |
| Server mission up | 16 s after start |
| Headless client report | 17 s after clients started; `clientOwner=4`, `hasInterface=false`, unit `HeadlessClient_F` |
| Game client report | 23 s after clients started; `clientOwner=5`, `hasInterface=true`, unit `B_Soldier_F` |
| Shutdown | `serverCommand` returned `true`; the server exited by itself |
| Clients after shutdown | neither exited by itself; the script stopped both. The headless client logged undefined `BIS_fnc_camera_ppColor` errors after the server went |
| Whole run | 60 s, `result=DONE`; no `arma3*` process and no copied mission left |
| Notes | The server logged `remoteExecutedOwner=0` for the headless client's `remoteExecCall` and `5` for the game client's. One run only; `mp-remote-owner` is the test that settles what `remoteExecutedOwner` returns. |

[^r14]: research/14-test-automation.md
