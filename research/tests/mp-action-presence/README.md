---
type: Research
title: "Engine test: a player action survives respawn, join in progress and a locked-down server"
description: "Compares an action added once to the player at client postInit with actions re-added on respawn and on a rope object, across singleplayer, hosted, dedicated, join in progress, respawn and a CfgRemoteExec whitelist."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: a player action survives respawn, join in progress and a locked-down server

The wiki says `addAction` has local effect and is ignored on a dedicated server, and a community note says an action added to the player stays on the corpse after death. `research/06-engine-multiplayer.md`[^mp06] infers from this why Advanced Grappling's climb action went missing in multiplayer (CTL-03, US-046). This test checks the three candidate causes: respawn, join in progress, and a server whose `CfgRemoteExec` blocks a remote-executed install.

## Record

- Game version, date. Mods: CBA_A3 (version).
- Setups: **singleplayer**, **player-hosted** (host and client), **dedicated** (client from the start, and a JIP client).

## Setup

The test runs through `research/tests/run-test.ps1`[^r14], which builds the mission with playable riflemen `p1` and `p2`. The server creates `rope1` (a `Land_Can_V3_F`) and the `respawn_west` marker on it; `description.ext` sets base respawn. On a dedicated server the run leaves out `-autoInit`, so `p1` is in from the start and `p2` joins in progress when `p1` is done.

Each client lists the action titles on its player and on `rope1` (`actionIDs` and `actionParams`), which is what the action menu draws from. Whether a listed action shows in the menu at a given distance is the user's in-game check, done in a manual run (the dedicated command with `-Manual`; see the result).

## The three variants

- **A — once on player**: `player addAction ["A: once on player", …]` at client init, nothing else. This is the pattern Advanced Grappling used.
- **B — on player, re-added on respawn**: same, plus a `Respawn` event handler that adds it to the new unit.
- **C — on the rope object**: `rope1 addAction ["C: on rope", …]` on every machine with an interface, with a condition on distance.
- **D — remote-executed install**: the server sends `AGHT_fnc_installD` with `remoteExecCall [..., -2, true]`, as Advanced Urban Rappelling does. Run twice: with `CfgRemoteExec` allowing it, and with it removed from the whitelist (`run-test.ps1 -Define AGHT_BLOCK_D`).

## Steps

```
powershell -File research/tests/run-test.ps1 -Test mp-action-presence -Setup sp -Mods cba
powershell -File research/tests/run-test.ps1 -Test mp-action-presence -Setup dedicated -Clients 1 -LateClients 1 -Mods cba -NoAutoInit
powershell -File research/tests/run-test.ps1 -Test mp-action-presence -Setup dedicated -Clients 1 -LateClients 1 -Mods cba -NoAutoInit -Define AGHT_BLOCK_D
```

On each client the mission:

1. waits up to 15 s for D, then logs the actions (`AGHT_ACT start`);
2. in multiplayer, kills the player with `setDamage 1`, waits for the respawned unit, and logs again (`AGHT_ACT respawned`); singleplayer has no respawn;
3. tells the server it is done; the server then starts the late client, which does the same.

The player-hosted setup has no unattended start yet.

## Expected

- A disappears after respawn in every setup (action stays on the corpse).
- B and C are present in every case.
- D is present for clients, including JIP, when whitelisted. When blocked, the outcome is open: the wiki says the rules "only apply to clients" and the server "is not subject to any limitations", which reads as a server-issued install going through anyway; the test settles it. If BattlEye is on, its `remoteexec.txt` filter is a further way D can be dropped; note whether BattlEye was on.

## Result

| Setup / moment | A | B | C | D allowed | D blocked |
|---|---|---|---|---|---|
| SP start | yes | yes | yes | yes (installed locally) | not run |
| SP after respawn | no respawn in singleplayer | | | | |
| Hosted host start / after respawn | not run | | | | |
| Hosted client start / after respawn | not run | | | | |
| Dedicated client start / after respawn | yes / **no** | yes / yes | yes / yes | yes / yes | yes / yes |
| Dedicated JIP client start / after respawn | yes / **no** | yes / yes | yes / yes | yes / yes | yes / yes |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997) · BattlEye: off · Date: 2026-10-31

Notes:

- A is gone from the respawned unit on the client from the start and on the JIP client: an action added once to the player does not survive respawn.
- With `AGHT_BLOCK_D` defined (checked in the built `description.ext`), `AGHT_fnc_installD` is absent from the mission's `CfgRemoteExec` (`mode = 1`), and the server's `remoteExecCall [..., -2, true]` still installed D on both clients, the JIP one included. A server-issued remote execution is not held back by the mission's whitelist.
- An earlier pair of runs with `-autoInit`, where both clients joined in progress, gave the same table.


### Manual run: what the scroll menu shows

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC, with `run-test.ps1 -Test mp-action-presence -Setup dedicated -Clients 1 -LateClients 1 -Mods cba -NoAutoInit -Manual`. The quotes are theirs. The run's log lines are in [manual-2026-11-01.txt](manual-2026-11-01.txt).

| Client | Observed in the scroll menu | Logged after respawn |
|---|---|---|
| p1, in from the start, after respawn | "B is always visible in the menu"; C and D show only with the crosshair on `rope1` (a can), and "they disappear at the same time" at about 4 m, judged by eye. A does not show | player: B; `rope1`: C, D |
| p2, joined in progress, after respawn | "D, B, C show up", looking at the can from 1–2 m | player: B; `rope1`: C, D |

The 4 m is C's and D's own condition (`_this distance _target < 4`). The debug console's Local Exec ran nothing in this mission, so the distance could not be measured: no line reached either client's RPT, with no error. The mission's `CfgRemoteExec` whitelist (`mode = 1`) is the likely cause `(inference)`.

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997) · Date: 2026-11-01 · Setup: dedicated server, p1 from the start, p2 joining in progress, with D allowed.

[^mp06]: research/06-engine-multiplayer.md
[^r14]: research/14-test-automation.md
