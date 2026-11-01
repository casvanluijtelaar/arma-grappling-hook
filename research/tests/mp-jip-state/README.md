---
type: Research
title: "Engine test: rope state reaching a player who joins in progress"
description: "Compares three ways a server hands rope state to a join-in-progress client (public setVariable on the rope object, a JIP queue entry tied to the object, and a server push on connect) for arrival, timing against postInit, order, and cleanup when the object is deleted."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: rope state reaching a player who joins in progress

The wiki states that public `setVariable` values and JIP-flagged `remoteExec` statements reach a JIP client, that persistent functions run before postInit functions, that a JIP statement tied to an object leaves the queue when the object is deleted, and that the order of JIP statements is not guaranteed. It does not say whether an object's public variables are readable when a JIP-queued statement about that object runs, or when they are readable relative to CBA's postInit. `research/06-engine-multiplayer.md`[^mp06] proposes object variables as the state and one JIP statement per rope as the trigger; this test checks that.

## Record

- Game version, date. Mods: CBA_A3 (version) — the mod requires CBA.
- Setup: **dedicated** server, one client present from the start, one client joining in progress. Repeat once with the JIP client on a slow link if possible (`-limitFPS` on the server is not a substitute; note what was used).

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] without `-autoInit`, so the first client is in before the mission starts and only the second joins in progress. The runner builds the mission with playable riflemen `p1` and `p2`. At mission start the server creates three stand-in ropes (`Land_Can_V3_F` objects), sets public variables on each, queues one JIP statement per object (`AGHT_fnc_ropeAdded`, JIP id = the object) and sets holder `p1` on rope 2. Once `p1` is in, it runs `AGHT_fnc_mutate` (deletes rope 3, sets rope 1's length to 30) and has the runner start `p2`. `p2` reports with `AGHT_fnc_jipDone` once both ropes and the connect push have arrived, or after 30 s.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test mp-jip-state -Setup dedicated -Clients 1 -LateClients 1 -Mods cba -NoAutoInit
```

The `AGHT_JIP` lines of every machine are in `result.txt` in the run folder under `%TEMP%`. The slow-link repeat is not run.

## Expected

- Client 2 logs `ropeAdded` for ropes 1 and 2, not rope 3 (deleted object removes its queue entry).
- In each `ropeAdded` call, `vars` shows the current values (rope 1 length is the mutated value; rope 2 holder is `p1`).
- `ropeAdded` lines come before the `postInit` line (persistent functions are called before postInit functions).
- `connectPush` line arrives after the server's `PlayerConnected` and shows the same values.

## Result

| Check | Observed |
|---|---|
| Ropes received by JIP client | ropes 1 and 2 |
| Rope 3 absent | yes: deleting the object removed its JIP entry |
| Variables readable inside `ropeAdded` | yes, current values: rope 1 `[1, 30, <NULL-object>]` (length after the change), rope 2 `[2, 15, p1]` |
| `ropeAdded` before or after CBA postInit | before: both `ropeAdded` calls and the connect push in frame 92, the mission's postInit function in frame 93 with CBA loaded |
| Order of the two `ropeAdded` calls | rope 1, then rope 2 (the order they were queued), in the same frame |
| `connectPush` timing | the server's `PlayerConnected` fired for `p2` (`jip=true`); `connectPush` arrived in the same frame as the JIP statements, with the same values |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997) · Date: 2026-10-31

Notes:

- `p1`, in from the start, received all three `ropeAdded` calls in frame 88 with `isRemoteExecutedJIP` false and its postInit in frame 90.
- A run with `-autoInit` makes every client join in progress, `p1` included; this run leaves it out for that reason.
- Without `-autoInit`, mission time stayed at 0 for about a minute after the mission started: `SERVER_UP` at 7:37:53, the server's `PlayerConnected` lines with `time=0` at 7:38:54, `p2`'s start at 7:38:55.
- One run; the order of JIP statements is not guaranteed by the wiki[^mp06], so the order seen here is not a promise.

[^mp06]: research/06-engine-multiplayer.md
[^r14]: research/14-test-automation.md
