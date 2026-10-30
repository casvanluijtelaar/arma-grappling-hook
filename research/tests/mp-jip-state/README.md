---
type: Research
title: "Engine test: rope state reaching a player who joins in progress"
description: "Compares three ways a server hands rope state to a join-in-progress client (public setVariable on the rope object, a JIP queue entry tied to the object, and a server push on connect) for arrival, timing against postInit, order, and cleanup when the object is deleted."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
---

# Engine test: rope state reaching a player who joins in progress

The wiki states that public `setVariable` values and JIP-flagged `remoteExec` statements reach a JIP client, that persistent functions run before postInit functions, that a JIP statement tied to an object leaves the queue when the object is deleted, and that the order of JIP statements is not guaranteed. It does not say whether an object's public variables are readable when a JIP-queued statement about that object runs, or when they are readable relative to CBA's postInit. `research/06-engine-multiplayer.md`[^mp06] proposes object variables as the state and one JIP statement per rope as the trigger; this test checks that.

## Record

- Game version, date. Mods: CBA_A3 (version) — the mod requires CBA.
- Setup: **dedicated** server, one client present from the start, one client joining in progress. Repeat once with the JIP client on a slow link if possible (`-limitFPS` on the server is not a substitute; note what was used).

## Setup

1. In Eden on VR, place two playable riflemen `p1`, `p2`. Save as `aght_jip_state.VR`, copy this folder's files except `README.md` into it.

## Steps

1. Start the dedicated server and join with client 1 only.
2. Wait for the hint "3 ropes created". The server has created three stand-in ropes (`Land_Can_V3_F` objects), set public variables on each, queued one JIP statement per object (`AGHT_fnc_ropeAdded`, JIP id = the object), and set holder `p1` on rope 2.
3. On the server debug console (server exec) run `[] call AGHT_fnc_mutate;` — deletes rope 3 and changes rope 1's length variable.
4. Join with client 2 (JIP).
5. Read client 2's RPT for `AGHT_JIP` lines, and the server's.

## Expected

- Client 2 logs `ropeAdded` for ropes 1 and 2, not rope 3 (deleted object removes its queue entry).
- In each `ropeAdded` call, `vars` shows the current values (rope 1 length is the mutated value; rope 2 holder is `p1`).
- `ropeAdded` lines come before the `postInit` line (persistent functions are called before postInit functions).
- `connectPush` line arrives after the server's `PlayerConnected` and shows the same values.

## Result

(blank until run)

| Check | Observed |
|---|---|
| Ropes received by JIP client | |
| Rope 3 absent | |
| Variables readable inside `ropeAdded` | |
| `ropeAdded` before or after CBA postInit | |
| Order of the two `ropeAdded` calls | |
| `connectPush` timing | |

Game version: · Mods: · Date:

[^mp06]: research/06-engine-multiplayer.md
