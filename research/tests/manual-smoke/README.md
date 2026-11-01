---
type: Research
title: "Harness test: a manual singleplayer start on the test machine"
description: "Starts a singleplayer mission through run-test.ps1 -Manual and records whether the person at the test machine sees the game window update, can use it, hears its sound and reaches the debug console, and whether the run stops when asked."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T12:00:00-07:00 }
sources:
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Harness test: a manual singleplayer start on the test machine

Settles part of an open question in `research/14-test-automation.md`[^r14]: whether this cloud machine keeps rendering a game window over a remote session, so a person can do the in-game checks on it. It also checks the runner's `-Manual` mode: sound on, the debug console in the pause menu, the scroll actions, the run going on with no ceiling, and stopping with `run-test.ps1 -Stop`.

## Record

- Game version (logged), date.
- How the person is connected to the machine.
- Mods: none.
- Setup: singleplayer.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] with `-Manual`. Its `init.sqf` shows a hint with the mission time counting up every second, and adds three scroll actions: "Play a sound", "I can see the game and use it" and "I can hear the sound". Each action logs `AGHT_MANUAL|p1|<title>`. Unattended, it ends the run at once.

## Steps

```
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test manual-smoke -Setup sp -Mods @() -Manual"
```

1. The person says whether the game window shows the hint, and whether the mission time in it counts up.
2. They scroll the mouse wheel and use "Play a sound", then each action that holds.
3. They press Esc and say whether the pause menu shows the debug console.
4. `powershell -ExecutionPolicy Bypass -File research/tests/run-test.ps1 -Stop` ends the run; `result.txt` in the run folder under `%TEMP%` holds the `AGHT_MANUAL` lines.

## Expected

- Unknown, the reason for the test: whether the window renders and updates over the remote session, and whether sound reaches the person.
- The debug console shows in the pause menu (`enableDebugConsole = 2`), and the run ends with `outcome=STOPPED` and nothing left running.

## Result

| Check | Observed |
|---|---|
| Window shows and updates | yes: the hint showed and its mission time counted up |
| Window can be used (mouse, keys) | yes: the scroll actions worked (logged: "I can see the game and use it") |
| Sound heard | yes: the alarm was heard (logged: "Play a sound", then "I can hear the sound") |
| Debug console in the pause menu | yes |
| Run stops on `-Stop`, nothing left running | yes: `outcome=STOPPED` after 99 s, no `arma3*` process left |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-11-01 · The person was connected to the machine through Shadow PC.

Notes:

- A first start right after the machine restarted opened the Arma 3 Launcher and no game: with the Steam client not running, `arma3_x64.exe` exited after 1 s with code 53, before writing an RPT, and Steam started the game through the launcher. With Steam running and logged in, the game started directly. The runner refuses to start when no Steam process runs.

[^r14]: research/14-test-automation.md
