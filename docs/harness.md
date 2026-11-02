---
type: Documentation
title: The harness and the gates
description: "How harness/run.ps1 runs a test mission in singleplayer or on a local dedicated server with clients, headless clients and late joiners, what a mission can call and log, how result.txt reads, and how harness/gates.ps1 runs gates G1 to G5."
---

# The harness and the gates

The harness is `harness/run.ps1`, the PowerShell runner of `spec/07-tech-stack.md`, section 6.7. It serves the backend tests in `tests/`, the acceptance suite in `acceptance/` and the research tests in `research/tests/`. It runs in Windows PowerShell 5.1 on the test machine, with nobody at the keyboard; Steam must be running and logged in. Commands below run from the repository root in a PowerShell started with `powershell -ExecutionPolicy Bypass`.

## Running a mission

```powershell
.\harness\run.ps1 -Mission tests\m00-placed-rope -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\m00-placed-rope -Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1 -Mods cba,ace
```

| Parameter | Meaning |
|---|---|
| `-Mission <folder>` | The mission folder, relative to the repository root or absolute. Its `mission\` subfolder is the mission if it has one; otherwise its own files are, but `README.md`, `*.ps1`, `*.txt` and `addons\`. |
| `-Setup sp` | Singleplayer, through the game's `-autotest`: the mission ends with `END1` on pass and `LOSER` on fail. |
| `-Setup dedicated` | A local dedicated server with `loopback`, `kickDuplicate = 0`, BattlEye off, `verifySignatures = 0`, `persistent = 1` and a per-run `serverCommandPassword`, the headless clients, and the game clients. |
| `-Clients n` | Game clients `p1`..`pn`, started at once (default 2). |
| `-LateClients n` | Game clients `p(n+1)`.., started only when the server logs `AGH_TEST|START|<name>`. |
| `-HeadlessClients n` | Headless clients `hc1`..`hcn`. |
| `-Mods cba` or `cba,ace` | The mods loaded beside the mod, which is always loaded; CBA is always loaded. `agt` and a research test addon as `<folder>/<addon>` also work. |
| `-Define NAME` | A `#define` put in front of the mission's `description.ext`. |
| `-CeilingSec n` | The run's ceiling (default 600 s). |
| `-NoAutoInit` | The server waits in the lobby, so the first clients are in before the mission starts; by default (`-autoInit`) every client joins in progress. |
| `-Manual` | The user's in-game checks: sound on, the debug console, no ceiling unless one is given; the run ends when the game, the server or every game client exits, or at `-Stop`. |
| `-NoBuild` | Uses the last build in `.hemttout\build` instead of building the mod first. |
| `-Stop` | Ends a manual run: `.\harness\run.ps1 -Stop`. |

Without `-NoBuild` the harness first builds the mod (`docs/building.md`). It then builds the mission in `%TEMP%\agh-<folder>-<setup>-<time>\aghtest_<folder>.VR`: the folder's files, a generated `mission.sqm` with playable riflemen `p1`..`pN` and headless-client slots `hc1`..`hcN`, and `skipLobby = 1`, a `Header` unless the mission has one, and any `-Define` in front of `description.ext`. A game client's profile name is `p1`, `p2` and so on, and it takes the first free slot, so a client's name and its unit's variable name can differ: a mission finds a client's unit by `name`.

## What a mission can call

| File | Use |
|---|---|
| `agh_run.sqf` | `call compile preprocessFileLineNumbers "agh_run.sqf"` returns a hashmap: `mission`, `setup`, `clients`, `lateClients`, `hcs`, `manual`. |
| `agh_done.sqf` | `[ok] call compile preprocessFileLineNumbers "agh_done.sqf"` logs `AGH_TEST|DONE|ok=<ok>` and ends the run: `endMission` in singleplayer; on a dedicated server, the harness stops every client and headless client, and the server shuts down with `#shutdown` once nobody is connected (at most 40 s later). In manual mode it only logs. |
| `agh_manual.sqf` | In manual mode, `["Title", {code}, args] call AGH_fnc_manualAction` adds a scroll action that logs `AGH_MANUAL|<player>|<title>` and spawns the code. |
| `aght_run.sqf`, `aght_done.sqf`, `aght_manual.sqf` | The same, with `AGHT_` lines, for the research tests. |

A mission writes its results with `diag_log`: `AGH_CHECK|<check id>|PASS|<detail>` or `AGH_CHECK|<check id>|FAIL|<detail>`. On a dedicated server the server logs `AGH_TEST|START|<name>` to start (or restart) the game client `<name>`, and `AGH_TEST|KILL|<name>` to end its process, which the server sees as a crash. Every machine logs `AGH_RUN|versions|game=...|agh=...|cba=...|ace=...|machine=...` when the mission starts, and the server logs `AGH_TEST|SERVER_UP`.

## The result

The run ends at `AGH_TEST|DONE`, when the game (singleplayer) or the server exits, or at the ceiling, and stops every process it started, pass or fail. `result.txt` in the run folder starts with the run's settings and a verdict line, followed by, for each machine's log, every `AGH_` and `AGHT_` line, every `AGH|` line of the mod, every `Warning Message` line, and every script error:

```
mission=m00-placed-rope setup=dedicated clients=2 lateClients=1 hcs=1 mods=cba define= autoInit=True outcome=DONE seconds=138
verdict=PASS
--- server arma3server_x64_2026-11-02_11-17-32.rpt
11:17:46 AGH_RUN|versions|game=222.154089 Stable|agh=0.1.0|cba=3.19.0.260808|ace=-|machine=server
11:18:12 AGH_CHECK|players-in|PASS|["p1","p2"]
```

The verdict is `PASS` when the run ended with `AGH_TEST|DONE|ok=true` (or the research `AGHT_TEST|DONE|ok=true`), no check logged `FAIL`, and no machine logged a script error; otherwise `FAIL`, with the reasons in brackets. A manual run's verdict is `MANUAL`. `run.ps1` exits 0 on `PASS` and 1 otherwise, and prints the path of `result.txt` last, as `result: <path>`.

## The gates

`harness/gates.ps1` runs gates G1 to G5 of `spec/07-tech-stack.md`, section 5, and prints a table of what passed:

```powershell
.\harness\gates.ps1                                   # G1 to G5 on every mission in tests\ but the spikes
.\harness\gates.ps1 -Gate G3,G4 -Mission tests\m00-placed-rope
```

| Gate | What it runs |
|---|---|
| G1 | `hemtt check` and `hemtt build --no-bin`; any warning or error fails it. |
| G2 | `harness/check-names.ps1`: every file and folder under `addons/` is lower case (but HEMTT's `$PBOPREFIX$` file, which does not ship in the PBO), and every `#include`, every `\z\agh\addons\...` path and every `CfgFunctions` entry's file matches a file in case. |
| G3 | Each mission with `-Setup sp`, with `-Mods cba` and with `-Mods cba,ace`. |
| G4 | Each mission with `-Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1`, with both mod sets. The player-hosted setup joins G4 in M03 (SPK-04). |
| G5 | `tests/g5-start` on a dedicated server with one game client, started as a player starts the game, with both mod sets. It fails on a `Warning Message` line in a game client's log (the text of a warning box), or on any warning or error line in any log that names the mod. |

The mod is built once, first; every mission run uses that build. The default missions are every folder in `tests/` but the spikes (`spk-*`) and `g5-start`.
