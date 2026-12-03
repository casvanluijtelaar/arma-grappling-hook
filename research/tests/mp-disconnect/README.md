---
type: Research
title: "Engine test: a player disconnects while holding a rope"
description: "Records which server events fire, in which order and with which unit, when a client holding a rope disconnects or crashes, and what happens to objects and ropes that client created locally."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: a player disconnects while holding a rope

The wiki says `HandleDisconnect` fires only on the server with the unit the player occupied, that returning `true` keeps that unit alive as server AI, and that `PlayerDisconnected` and `OnUserDisconnected` fire on the server. It does not say in which order they fire, whether they fire when a client's game crashes or times out rather than leaving cleanly, or what becomes of objects (and ropes) the client created with `createVehicle` or `ropeCreate`. MP-02 and MP-03 depend on all three. See `research/06-engine-multiplayer.md`[^mp06].

## Record

- Game version, date. Mods: CBA_A3 (version).
- Setup: **dedicated** server with two clients; repeat the rope part on a **player-hosted** server (client leaves, host stays).

## Setup

The test runs through `research/tests/run-test.ps1`[^r14], which builds the mission with playable riflemen `p1` and `p2`. The mission sets `disabledAI = 1` and base respawn: without respawn, a client that left could not join again in this test (see Notes). The server creates `rope1` (a `Land_Can_V3_F` standing in for a rope) and drives the sequence:

- Each client sends `AGHT_fnc_hello` with its name and machine ID once it has its unit and `rope1`; the server reaches each client by that ID.
- `AGHT_fnc_makeLocalThings` on `p2`: claims `rope1` through the server, creates a can, a second can 5 m above it with simulation off, and `ropeCreate` between them.
- **Leave**: `AGHT_fnc_leave` on `p2` closes the mission display, as Abort does.
- `p1` runs `AGHT_fnc_report`, which logs what it sees of `p2`'s objects and has the server log their `owner`.
- **Crash**: the runner starts `p2` again; once it is back with a new machine ID, it repeats `makeLocalThings`, and the runner ends its process. `p1` reports again.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test mp-disconnect -Setup dedicated -Clients 2 -Mods cba -CeilingSec 900
```

The `AGHT_DC` lines of every machine are in `result.txt` in the run folder under `%TEMP%`. The player-hosted repeat was not run; SPK-04 adds that setup to Shakedown before M16.

## Expected

- `HandleDisconnect` logs client 2's unit, and the holder of `rope1` is cleared by it (`holderAfter=<NULL-object>`).
- The order of `HandleDisconnect`, `PlayerDisconnected` and `OnUserDisconnected` is recorded.
- On a crash, the events fire after the server's timeout; the delay is recorded.
- Client 2's locally created can and rope: either deleted or transferred to the server; `report` shows which and the new `owner`.

## Result

| Case | Events in order (with time) | Holder cleared | Client-created can | Client-created rope |
|---|---|---|---|---|
| Dedicated, clean leave | `PlayerDisconnected` (+0.08 s), `HandleDisconnect` (+0.11 s) after the client closed its mission display; `OnUserDisconnected` only when the client's process ended, 15 s after that | yes, by `HandleDisconnect` | stays; `owner` 2 (the server); `p1` sees it, not local | `ropeCreate` returned `objNull` on the client; nothing to keep |
| Dedicated, crash | `PlayerDisconnected` and `OnUserDisconnected` together, then `HandleDisconnect` 0.02 s later, 15.6 s after the process was ended | yes, by `HandleDisconnect` | stays; `owner` 2 (the server); `p1` sees it, not local | `ropeCreate` returned `objNull` on the client |
| Hosted, clean leave | not run | | | |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997) · Date: 2026-10-31

Notes:

- Closing the mission display takes the player out of the mission but not off the server: the client stays connected, and `OnUserDisconnected` waits for the connection to end.
- Both disconnects carried the same Steam UID, because both game clients run on one Steam account.
- The whole run took 91 s. A run without respawn stalled: the restarted client never reached the mission, most likely because with `disabledAI = 1` and no respawn the slot of the deleted unit was not free for `skipLobby` `(inference)`.
- Why `ropeCreate` returned `objNull` between two client-created cans, one with simulation off, is not known from this run; `rope-hang-and-rest` covers which anchors a rope accepts.

[^mp06]: research/06-engine-multiplayer.md
[^r14]: research/14-test-automation.md
