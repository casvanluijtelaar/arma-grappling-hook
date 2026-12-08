---
type: Documentation
title: Testing with Shakedown
description: "How the one Shakedown project is set up, its mods, pins, setups and reload, how a turn starts, keeps and stops a session, how the tests and the gates run, and the agent tools."
---

# Testing with Shakedown

Every check and every gate from G3 to G7 runs on Shakedown 0.2.1 (`spec/07-tech-stack.md`, sections 5 and 6.7). G1 is HEMTT's build (`docs/building.md`).

## Installing Shakedown

Install the release `v0.2.1` with its installer, in PowerShell:

```
$env:SHAKEDOWN_VERSION = '0.2.1'
irm https://github.com/casvanluijtelaar/shakedown/releases/download/v0.2.1/install.ps1 | iex
```

It installs into `%LOCALAPPDATA%\Programs\Shakedown` and adds that folder to the user's `PATH`; a terminal opened afterwards runs `shakedown version`, which prints `shakedown 0.2.1`.

## The project

`shakedown.toml` at the repository root is the one project of both roles. Every command finds it from the folder it runs in, or takes `--project <folder>`, which a worktree's round gives as its own worktree.

| Key | Value |
|---|---|
| `game` | `C:\SteamLibrary\steamapps\common\Arma 3`, the game folder on the machine |
| `tests`, `lib` | `tests`, `tests/_lib` |
| `slow_step` | 10 |
| `mods.cba` | the Workshop folder of item 450814997, `patch = "cba_main"`, `version = "3.20.0.261124"` |
| `mods.ace` | the Workshop folder of item 463939057, `patch = "ace_main"`, `version = "3.21.4.117"` |
| `mods.agh` | `.hemttout\build`, `patch = "agh_main"`, `source = 'addons'`, `prefix = 'z\agh\addons'`, `rebuild` below |
| `setups.sp-cba`, `setups.sp-cba-ace` | singleplayer on `VR`, `p1`; mods `cba`, `agh` and `cba`, `ace`, `agh` |
| `setups.dedicated-cba`, `setups.dedicated-cba-ace` | dedicated on `VR`, `server`, `p1`, `p2`, `hc1`, and `p3`, which a check joins late; the same mods |

The pins are the `versionStr` every machine loaded in run `r-20261208-183234-2`. A Workshop update makes every start fail before any check runs, naming the version found; the pins, `include/` and `spec/07-tech-stack.md`, section 2, then move together.

The library folder `tests/_lib/` holds the helpers of both roles, `backend_<name>.sqf` and `acceptance_<name>.sqf`. While it holds no file it is an empty library, which Shakedown takes as it takes a folder that is not there.

## The rebuild and the loose copy

The game loads the build `.hemttout\build` and, through file patching, reads the loose files below `z\agh\addons` in the game folder first. `tests\backend\rebuild.cmd <game folder>` serves both:

- When no `arma3_x64.exe` or `arma3server_x64.exe` runs, as at a game restart, it runs `hemtt build --no-bin`.
- Then it mirrors `addons\` into `<game>\z\agh\addons` with `robocopy /MIR`, which copies only the files whose size or time changed and removes what `addons\` no longer holds. It writes nothing the game holds, since a reload runs it once the game has let go of the changed files.

`shakedown reload` runs it and writes its output to `rebuild-agh.log` in the session folder. A turn runs it by hand before its first `session start`, so the loose copy is its own worktree's:

```
cmd /C tests\backend\rebuild.cmd "C:\SteamLibrary\steamapps\common\Arma 3"
```

| Change | Reload level | Seen on 2026-12-08, `sp-cba` |
|---|---|---|
| A check or a library file | `none` | — |
| A changed `.sqf` of `addons\` | `mission-restart` | `rl-20261208-183847-3`, 12.6 s; `p1` ran the new function; the rebuild copied the one file |
| `config.cpp`, any `.hpp`, a string table, a new or deleted file | `game-restart` | `rl-20261208-183923-4`, 37.3 s; `p1` read the new config; HEMTT built and the rebuild copied the two changed files |

## A turn

1. `shakedown status` shows no session. A session whose id has no folder in the worktree's `.shakedown\sessions\` is another round's (CLAUDE.md, "One Shakedown session at a time").
2. Steam runs and is logged in, the drives hold 10 GB free, and the display stays awake.
3. Mirror `addons\` with the rebuild above.
4. `shakedown session start --setup sp-cba`, or the setup the work needs (SPD-02).
5. `shakedown run <id>...` or `shakedown run --tag <tag>` against it; change, `shakedown reload`, run again (SPD-01, SPD-03).
6. `shakedown session stop`, then `shakedown status` shows no session.

`shakedown list` shows the checks a selection takes without the game.

## The gates

| Gate | Command |
|---|---|
| G3 | `shakedown run --each-setup --tag backend-<area>` over the singleplayer checks |
| G4 | the same over the dedicated checks |
| G5 | `shakedown run --each-setup --tag G5`, which runs `backend/start/G5-start` in `dedicated-cba` and `dedicated-cba-ace`; then, in a session of each, `shakedown logs --machine <m> --grep "(?i)warning message\|(warning\|error).*agh"` for `server`, `p1`, `p2` and `hc1`, with no `--run`, which reads each machine's log from its game start |
| G6 | the test developer's `shakedown run --each-setup --tag acceptance-<milestone>` |
| G7 | `shakedown run --setup <setup> <id>` for each `G7` check, with the user at the machine |

`backend/start/G5-start` holds that every machine loads `agh_main`, that every machine reads one `versionStr` of it, and that the mod's functions are compiled on every machine. A run's logs hold only the lines from its start marker on, after the game started, so the start line and a warning box are read from the session's whole log, while the session runs.

## Agent tools

`.mcp.json` at the root declares `shakedown mcp` as the server `shakedown`. A Claude Code session started at the root has every tool as `mcp__shakedown__<tool>`; the server finds the project from the folder it starts in. All 17 tools answered on 2026-12-08: `status`, `session_start`, `session_stop`, `list_checks`, `run_start`, `run_status`, `run_result`, `run_stop`, `reset`, `reload`, `exec`, `wait_until`, `expect`, `inspect`, `logs`, `errors` and `guide`.
