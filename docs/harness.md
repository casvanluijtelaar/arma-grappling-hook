---
type: Documentation
title: The harness and the gates
description: "How harness/run.ps1 runs test missions in singleplayer or on a local dedicated server with clients, headless clients and late joiners, several missions to one game start, what a mission can call and log, how each mission's result.txt reads, when a run ends early, and how harness/gates.ps1 runs gates G1 to G5."
---

# The harness and the gates

This page is how the built tests and gates run until M15 is built. `spec/07-tech-stack.md`, sections 5 and 6.7, specifies them on Shakedown 0.2.0, and M15 replaces this harness and `acceptance/run.ps1` with it and this page with one on the backend's Shakedown project (`plan/milestones/m15.md`). Rounds that run before then still use the commands below.

The harness is `harness/run.ps1`, the PowerShell runner of `spec/07-tech-stack.md`, section 6.7. It serves the backend tests in `tests/`, the acceptance suite in `acceptance/` and the research tests in `research/tests/`. It runs in Windows PowerShell 5.1, with nobody at the keyboard; Steam must be running and logged in. Commands below run from the repository root in a PowerShell started with `powershell -ExecutionPolicy Bypass`.

## Running missions

```powershell
.\harness\run.ps1 -Mission tests\m00-placed-rope -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\m00-placed-rope -Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1 -Mods cba,ace
.\harness\run.ps1 -Mission tests\m00-placed-rope,tests\m00-let-go-falls -Setup sp -Mods cba   # two missions, one game start
```

| Parameter | Meaning |
|---|---|
| `-Mission <folder>[,<folder>...]` | The mission folders, relative to the repository root or absolute. A folder's `mission\` subfolder is the mission if it has one; otherwise its own files are, but `README.md`, `*.ps1`, `*.txt` and `addons\`. Several folders run one after another in one game start (below); a folder may be listed more than once. |
| `-Setup sp` | Singleplayer, through the game's `-autotest`: a mission ends with `END1` on pass and `LOSER` on fail. |
| `-Setup dedicated` | A local dedicated server with `loopback`, `kickDuplicate = 0`, BattlEye off, `verifySignatures = 0`, `persistent = 1` and a per-run `serverCommandPassword`, the headless clients, and the game clients. |
| `-Clients n` | Game clients `p1`..`pn`, started at once (default 2). |
| `-LateClients n` | Game clients `p(n+1)`.., started only when the server logs `AGH_TEST|START|<name>`. |
| `-HeadlessClients n` | Headless clients `hc1`..`hcn`. |
| `-Mods cba` or `cba,ace` | The mods loaded beside the mod, which is always loaded; CBA is always loaded. `agt` and a research test addon as `<folder>/<addon>` also work. |
| `-Define NAME` | A `#define` put in front of each mission's `description.ext`. |
| `-CeilingSec n` | Each mission's ceiling (default 600 s), counted from the start of the run for the first mission and from the end of the one before for the others. |
| `-StallSec n` | The stall detector (default 90 s; 0 turns it off): the run ends once no machine has logged a line for this long. |
| `-NoAutoInit` | The server waits in the lobby, so the first clients are in before the mission starts; by default (`-autoInit`) every client joins in progress. A dedicated run with `-NoAutoInit` takes one mission. |
| `-Manual` | The user's in-game checks: sound on, the debug console, no ceiling unless one is given, no stall detector; the run ends when the game, the server or every game client exits, or at `-Stop`. A manual run takes one mission. |
| `-NoBuild` | Uses the last build in `.hemttout\build` instead of building the mod first. |
| `-Stop` | Ends a manual run: `.\harness\run.ps1 -Stop`. |

Without `-NoBuild` the harness first builds the mod (`docs/building.md`). It then builds each mission in `%TEMP%\agh-<first folder>[-and-<n>]-<setup>-<time>\aghtest_<folder>.VR` (a folder listed again gets `_<number>`): the folder's files, a generated `mission.sqm` with playable riflemen `p1`..`pN` and headless-client slots `hc1`..`hcN`, and `skipLobby = 1`, a `Header` unless the mission has one (its `maxPlayers` counts the headless clients), and any `-Define` in front of `description.ext`. A game client's profile name is `p1`, `p2` and so on, and it takes the first free slot, so a client's name and its unit's variable name can differ: a mission finds a client's unit by `name`.

Each game window's title names its machine, `p1 - Arma 3`, `p3 - Arma 3`, `server - Arma 3`, `hc1 - Arma 3`, so the windows can be told apart in manual mode. The harness sets it a moment after the window opens, and again whenever the game sets its own.

## Several missions in one game start

A game start costs about 20 s in singleplayer and about 35 s on a dedicated server with two clients and a headless client before a mission's first line, while most checks take seconds. Listing several missions in `-Mission` runs them in that one start:

- **Singleplayer** gives the game one `-autotest` list. After a mission ends, the next one loads in about 1 s; a failing mission does not stop the list.
- **Dedicated** lists the missions as the server's mission cycle. At a mission's `AGH_TEST|DONE` the harness ends the process of every client and headless client; `agh_done.sqf` on the server sends each away (`#kick <name>`) as soon as it stops answering, logs `AGH_RUN|left|<index>|seconds=<s>` once all are gone, and loads the next mission (`#mission`). The harness starts fresh machines once that mission is up, so every client joins each mission in progress, as in the first, and late clients start again on that mission's `START`. The server starts once. The change from one mission to the next takes about 2 s; the new machines then take about 25 s to be in.

So each mission after the first saves about 20 s in singleplayer and about 13 s on a dedicated server, the server's own start; on 2026-11-03 `tests/g5-start` and `tests/m00-placed-rope` took 53 s in one singleplayer start, against 50 s for `tests/m00-placed-rope` alone, and `tests/m00-placed-rope` twice took 234 s in one server start, against 123 s for once. `server.cfg` sets `kickTimeout[]` to 0 for every kind of kick, as every game client of the run shares one Steam ID and a kick otherwise kept them all out.

The server lists a machine whose process has ended for about 15 s, and one still listed when the next mission loads keeps its slot there: the headless client that joined got no unit of its own. A machine sent away while it still runs comes back, a headless client at once, with script errors; so the server sends a machine away only once it has stopped answering. Machines kept connected through a mission change were tried and dropped: in about one change in two, the engine left a client in a mission it never loaded, or gave a headless client no role, after which it ran the mission as a server of its own. A server that waited in the lobby for its first clients (`-NoAutoInit`) went back to the first mission of its cycle once they joined, which is why such a run takes one mission.

Each mission gets its own `result.txt` (below) in a numbered folder of the run, `01-<folder>\result.txt`, `02-<folder>\result.txt` and so on; a run of one mission keeps `result.txt` in the run folder itself. The harness prints the three lines of each mission in order, and after a run of several missions one line `run: <n> missions in one game start, seconds=<s>, folder <run folder>`. It exits 0 when every mission passed.

## What a mission can call

| File | Use |
|---|---|
| `agh_run.sqf` | `call compile preprocessFileLineNumbers "agh_run.sqf"` returns a hashmap: `mission`, `setup`, `clients`, `lateClients`, `hcs`, `manual`, and `index` and `missions`, the mission's place in the run and how many it has. |
| `agh_done.sqf` | `[ok] call compile preprocessFileLineNumbers "agh_done.sqf"` logs `AGH_TEST|DONE|ok=<ok>` and ends the mission: `endMission` in singleplayer; on a dedicated server, the next mission of the run, as above; after the last, the harness stops every client and headless client and then the server. In manual mode it only logs. |
| `agh_manual.sqf` | In manual mode, `["Title", {code}, args] call AGH_fnc_manualAction` adds a scroll action that logs `AGH_MANUAL|<player>|<title>` and spawns the code. |
| `aght_run.sqf`, `aght_done.sqf`, `aght_manual.sqf` | The same, with `AGHT_` lines, for the research tests. |

A mission writes its results with `diag_log`: `AGH_CHECK|<check id>|PASS|<detail>` or `AGH_CHECK|<check id>|FAIL|<detail>`. On a dedicated server the server logs `AGH_TEST|START|<name>` to start (or restart) the game client `<name>`, and `AGH_TEST|KILL|<name>` to end its process, which the server sees as a crash. Every machine logs `AGH_RUN|mission|<folder>|<index>` and `AGH_RUN|versions|game=...|agh=...|cba=...|ace=...|machine=...` when a mission starts there, and the server logs `AGH_TEST|SERVER_UP`.

## The result

A mission ends at its `AGH_TEST|DONE`. The run ends after the last mission's, when the game (singleplayer) or the server exits, at a mission's ceiling, or at a stall, and stops every process it started, pass or fail. `result.txt` starts with the settings and a verdict line, followed by, for each machine's log, every `AGH_` and `AGHT_` line, every `AGH|` line of the mod, every `Warning Message` line, and every script error that the machine logged during that mission:

```
mission=m00-placed-rope setup=dedicated clients=2 lateClients=1 hcs=1 mods=cba define= autoInit=True outcome=DONE seconds=121 run=1/2
verdict=PASS
--- server arma3server_x64_2026-11-03_11-23-10.rpt
11:23:23 AGH_RUN|mission|m00-placed-rope|1
11:23:23 AGH_RUN|versions|game=222.154089 Stable|agh=0.1.0|cba=3.19.0.260808|ace=-|machine=server
11:23:47 AGH_CHECK|players-in|PASS|["p1","p2"]
```

A machine's log belongs to a mission from the engine's `Starting mission:` line before that mission's `AGH_RUN|mission` line, so a mission's pre-init lines and errors are its own. `seconds` is the mission's time: from the start of the run for the first mission (and for a run of one), from the end of the one before for the others. `run=<i>/<n>` shows only in a run of several missions.

`outcome` is how the mission ended: `DONE` (or `EXIT 0`, the game's exit code, for one singleplayer mission), `TIMEOUT` at the ceiling, `STALL` at the stall detector, `SERVER EXITED`, `MISSION <i> AGAIN` when the server started a mission of the run a second time, or `NOT STARTED` for a mission the run did not reach. The verdict is `PASS` when the mission ended with `DONE` or `EXIT 0`, logged `AGH_TEST|DONE|ok=true` (or the research `AGHT_TEST|DONE|ok=true`), no check logged `FAIL`, and no machine logged a script error; otherwise `FAIL`, with the reasons in brackets. A manual run's verdict is `MANUAL`. `run.ps1` exits 0 when every mission passed and 1 otherwise, and prints each mission's `result.txt` as `result: <path>`.

## The stall detector

A run whose machines have all gone quiet has hung: a client stuck at a screen, a server stuck at a start-up warning, a script waiting on something that will not come. The harness watches every machine's log and ends the run once none has logged a line for `-StallSec` seconds, as a failure: the mission's outcome is `STALL` and its verdict names the stall and each machine's last line, for example `stall: no machine logged a line for 90 s (last line: p1 11:36:43, server 11:36:45)`.

The default is 90 s. The longest silence across every machine in a passing run, over 110 runs of 2026-11-02 and 2026-11-03, was 57 s (`m00-let-go` in singleplayer); 90 s leaves room above it and still ends a hung run long before a ceiling of 600 s or 900 s. A mission that waits longer than that in silence logs a line while it waits, or the run passes a larger `-StallSec`.

## Start options

The game starts with `-skipIntro -noSplash -world=empty -noPause -noPauseAudio -window -showScriptErrors`, and `-noSound` unless the run is manual. Options said to cut load time were measured on 2026-11-03 with `tests/g5-start`, each in two runs, as the seconds from a machine's start to its first mission line. The dedicated runs had one server, one headless client and two game clients starting together; the option went to the machines named.

| Option | Singleplayer | Dedicated: server / headless client / p1 / p2 | Kept |
|---|---|---|---|
| none | 18, 19 | 13 / 18 / 24 / 24; 14 / 17 / 25 / 25 | — |
| `-enableHT` (every machine) | 19, 19 | 14 / 18 / 25 / 25; 13 / 18 / 26 / 25 | no |
| `-hugePages` | 19, 19 | | no |
| `-cpuCount=4 -exThreads=7` | 20, 18 | | no |
| `-x=640 -y=360`, a smaller window (game clients) | 18, 18 | 13 / 18 / 25 / 24; 13 / 17 / 24 / 25 | no |
| `-loadMissionToMemory` (server) | | 13 / 18 / 26 / 25; 14 / 18 / 25 / 25 | no |
| no `-filePatching` (server and clients) | | 13 / 17 / 24 / 24; 12 / 16 / 24 / 24 | no |

None moved a start by more than the one second the logs resolve, so none is used; `-filePatching` stays, as the server's `allowedFilePatching` expects it. What the time goes to is in the logs: about 7 s from the start to Steam's manager, then the addons, then the mission. The end of a dedicated run is where time could be cut: at the last `DONE` the harness stops the clients and then the server, where a server left to shut down by itself took about 18 s more, waiting for the clients it had lost.

## The gates

`harness/gates.ps1` runs gates G1 to G5 of `spec/07-tech-stack.md`, section 5, and prints a table of what passed:

```powershell
.\harness\gates.ps1                                   # G1 to G5 on every mission in tests\ but the spikes
.\harness\gates.ps1 -Gate G3,G4 -Mission tests\m00-placed-rope
.\harness\gates.ps1 -Gate G3 -Mods cba                # one mod set
```

| Gate | What it runs |
|---|---|
| G1 | `hemtt check` and `hemtt build --no-bin`; any warning or error fails it. |
| G2 | `harness/check-names.ps1`: every file and folder under `addons/` is lower case (but HEMTT's `$PBOPREFIX$` file, which does not ship in the PBO), and every `#include`, every `\z\agh\addons\...` path and every `CfgFunctions` entry's file matches a file in case. |
| G3 | The missions with `-Setup sp`, all in one game start, with `-Mods cba` and with `-Mods cba,ace`. |
| G4 | The missions with `-Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1`, all in one server start, with both mod sets. The player-hosted setup joins G4 in M03 (SPK-04). |
| G5 | `tests/g5-start` on a dedicated server with one game client, started as a player starts the game, with both mod sets. It fails on a `Warning Message` line in a game client's log (the text of a warning box), or on any warning or error line in any log that names the mod. |

`-Mods` names one mod set, as the harness takes it, and runs G3 to G5 with that set alone; without it each gate runs both. The mod is built once, first; every mission run uses that build. The default missions are every folder in `tests/` but the spikes (`spk-*`) and `g5-start`. Each mission gets its own row.
