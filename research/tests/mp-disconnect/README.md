---
type: Research
title: "Engine test: a player disconnects while holding a rope"
description: "Records which server events fire, in which order and with which unit, when a client holding a rope disconnects or crashes, and what happens to objects and ropes that client created locally."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
---

# Engine test: a player disconnects while holding a rope

The wiki says `HandleDisconnect` fires only on the server with the unit the player occupied, that returning `true` keeps that unit alive as server AI, and that `PlayerDisconnected` and `OnUserDisconnected` fire on the server. It does not say in which order they fire, whether they fire when a client's game crashes or times out rather than leaving cleanly, or what becomes of objects (and ropes) the client created with `createVehicle` or `ropeCreate`. MP-02 and MP-03 depend on all three. See `research/06-engine-multiplayer.md`[^mp06].

## Record

- Game version, date. Mods: CBA_A3 (version).
- Setup: **dedicated** server with two clients; repeat the rope part on a **player-hosted** server (client leaves, host stays).

## Setup

1. In Eden on VR, two playable riflemen `p1`, `p2`, each with "Enable AI" off in the lobby (default for players). Save as `aght_disconnect.VR`, copy this folder's files except `README.md`.

## Steps

1. Join with both clients. On client 2's debug console (local exec) run `[] call AGHT_fnc_makeLocalThings;` — client 2 becomes holder of `rope1` (through the server), creates a `Land_Can_V3_F` locally and a rope between two cans it created.
2. Leave cleanly: client 2 presses Abort and leaves the server. Read the server RPT for `AGHT_DC` lines.
3. Rejoin client 2, repeat step 1, then end the client 2 process from Task Manager (crash). Wait 90 s. Read the server RPT.
4. On client 1, check whether client 2's can and rope are still there and run `[] call AGHT_fnc_report;` (local exec).

## Expected

- `HandleDisconnect` logs client 2's unit, and the holder of `rope1` is cleared by it (`holderAfter=<NULL-object>`).
- The order of `HandleDisconnect`, `PlayerDisconnected` and `OnUserDisconnected` is recorded.
- On a crash, the events fire after the server's timeout; the delay is recorded.
- Client 2's locally created can and rope: either deleted or transferred to the server; `report` shows which and the new `owner`.

## Result

(blank until run)

| Case | Events in order (with time) | Holder cleared | Client-created can | Client-created rope |
|---|---|---|---|---|
| Dedicated, clean leave | | | | |
| Dedicated, crash | | | | |
| Hosted, clean leave | | | | |

Game version: · Mods: · Date:

[^mp06]: research/06-engine-multiplayer.md
