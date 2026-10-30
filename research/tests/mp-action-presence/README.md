---
type: Research
title: "Engine test: a player action survives respawn, join in progress and a locked-down server"
description: "Compares an action added once to the player at client postInit with actions re-added on respawn and on a rope object, across singleplayer, hosted, dedicated, join in progress, respawn and a CfgRemoteExec whitelist."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
---

# Engine test: a player action survives respawn, join in progress and a locked-down server

The wiki says `addAction` has local effect and is ignored on a dedicated server, and a community note says an action added to the player stays on the corpse after death. `research/06-engine-multiplayer.md`[^mp06] infers from this why Advanced Grappling's climb action went missing in multiplayer (CTL-03, US-046). This test checks the three candidate causes: respawn, join in progress, and a server whose `CfgRemoteExec` blocks a remote-executed install.

## Record

- Game version, date. Mods: CBA_A3 (version).
- Setups: **singleplayer**, **player-hosted** (host and client), **dedicated** (client from the start, and a JIP client).

## Setup

1. In Eden on VR: two playable riflemen `p1`, `p2`; one `Land_Can_V3_F` named `rope1` 5 m in front of `p1`. Mission attributes: respawn "Respawn on custom position" with a `respawn_west` marker, or set in `description.ext` (provided).
2. Save as `aght_action_presence.VR`, copy this folder's files except `README.md`.

## The three variants

- **A — once on player**: `player addAction ["A: once on player", …]` at client init, nothing else. This is the pattern Advanced Grappling used.
- **B — on player, re-added on respawn**: same, plus a `Respawn` event handler that adds it to the new unit.
- **C — on the rope object**: `rope1 addAction ["C: on rope", …]` on every machine with an interface, with a condition on distance.
- **D — remote-executed install**: the server sends `AGHT_fnc_installD` with `remoteExecCall [..., -2, true]`, as Advanced Urban Rappelling does. Run twice: with `CfgRemoteExec` allowing it, and with it removed from the whitelist (edit `description.ext`, flag `AGHT_BLOCK_D`).

## Steps

For each setup:

1. Start; look at `rope1`; note which of A, B, C, D show in the action menu.
2. Kill yourself (debug console: `player setDamage 1`), respawn, look at `rope1`; note which show.
3. Dedicated only: join a second client in progress; note which show for it before and after a respawn.
4. Rebuild with `AGHT_BLOCK_D` defined; repeat step 1 on dedicated.

## Expected

- A disappears after respawn in every setup (action stays on the corpse).
- B and C are present in every case.
- D is present for clients, including JIP, when whitelisted. When blocked, the outcome is open: the wiki says the rules "only apply to clients" and the server "is not subject to any limitations", which reads as a server-issued install going through anyway; the test settles it. If BattlEye is on, its `remoteexec.txt` filter is a further way D can be dropped; note whether BattlEye was on.

## Result

(blank until run)

| Setup / moment | A | B | C | D allowed | D blocked |
|---|---|---|---|---|---|
| SP start | | | | | |
| SP after respawn | | | | | |
| Hosted host start / after respawn | | | | | |
| Hosted client start / after respawn | | | | | |
| Dedicated client start / after respawn | | | | | |
| Dedicated JIP client start / after respawn | | | | | |

Game version: · Mods: · Date:

[^mp06]: research/06-engine-multiplayer.md
