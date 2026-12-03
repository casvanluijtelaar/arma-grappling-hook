---
type: Research
title: "Engine test: the server tells Zeus from a player"
description: "Checks on a dedicated server that getAssignedCuratorLogic and allCurators identify the Zeus player's unit for a remote request, where curator event handlers fire, and that a non-Zeus client's Zeus request is refused."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: the server tells Zeus from a player

The wiki says curator event handlers run only where the curator is local, that `getAssignedCuratorLogic` takes a global argument, and that it and `getAssignedCuratorUnit` return null for a moment after assignment. It does not say that the server sees the assignment of a remote player, nor where the curator logic is local when a player is Zeus. `research/06-engine-multiplayer.md`[^mp06] proposes that the server accepts a Zeus request only when `owner _unit == remoteExecutedOwner` and `!isNull getAssignedCuratorLogic _unit`. This test checks both halves, for MSN-02 and US-045.

## Record

- Game version, date. Mods: CBA_A3 (version); repeat with ZEN (Zeus Enhanced, version) if the mod will support it.
- Setup: **dedicated** server, two clients: one Zeus, one player. Repeat on **player-hosted** with the host as Zeus.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14], which builds the mission with playable riflemen `p1` and `p2`. Once both players are in, the server creates a `ModuleCurator_F` and assigns it with `assignCurator` to the player named `p1`, in place of a Game Master module placed in Eden, and publishes that unit as `AGHT_zeusUnit`. It adds a `CuratorObjectPlaced` handler to the curator on the server; the Zeus client adds one where its logic is local.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test mp-zeus-identity -Setup dedicated -Clients 2 -Mods cba
```

1. The server logs `AGHT_ZEUS curators` and `AGHT_ZEUS player` lines once it sees the assignment, and again at the end.
2. Placing an object through the Zeus interface needs a person: no script stands in for a placement in the interface. To check where `CuratorObjectPlaced` fires, start the same mission, open Zeus on `p1` and place any object, then read `AGHT_ZEUS placed` lines in both client RPTs and the server RPT. A manual run (the same command with `-Manual`) keeps the mission up for it. With the `aght_eden` addon of `eden-edge-warning` loaded (`-Mods cba,eden-edge-warning/aght_eden`), the server lets Zeus place that test's rope helper and the Zeus client attaches its refusal handler; that test's README has the result.
3. The Zeus client sends `[player, "place"]` to `AGHT_fnc_zeusRequest`.
4. The other client sends `[player, "place"]`.
5. The other client sends `[AGHT_zeusUnit, "place"]`, naming the Zeus unit (forged).

The server ends the run when the three requests have arrived. The player-hosted repeat was not run; SPK-04 adds that setup to Shakedown before M16.

## Expected

- Server lists one curator logic with assigned unit `p1`; `local` on the server is recorded.
- `CuratorObjectPlaced` fires on `p1`'s machine; whether it also fires on the server is recorded.
- Step 3 `accepted=true`; step 4 `accepted=false` (not Zeus); step 5 `accepted=false` (owner mismatch).

## Result

| Check | Dedicated | Hosted |
|---|---|---|
| Server sees curator logic and assigned unit | yes: `allCurators` lists the logic with assigned unit `p1`; `getAssignedCuratorLogic` on the server returns it for `p1` within 0.25 s of `assignCurator`, and null for `p2` | not run |
| Curator logic local to (server / Zeus client) | the Zeus client: `local` false on the server, `owner` 4 (the Zeus client's machine), `local` true on the Zeus client | not run |
| CuratorObjectPlaced fires on | the Zeus client only, see the manual run below | not run |
| Step 3 accepted | `accepted=true` (`ownerOk` and `isZeus`) | not run |
| Step 4 accepted | `accepted=false` (`isZeus=false`) | not run |
| Step 5 accepted | `accepted=false` (`ownerOk=false`: sender 5, owner of the Zeus unit 4) | not run |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997) · Date: 2026-10-31

Notes:

- The curator logic was created on the server; after `assignCurator` it is local to the Zeus player's machine. A server-side `CuratorObjectPlaced` handler added before or at assignment is therefore on a logic the server does not own.
- The curator was assigned by script, not by an Eden Game Master module; a module's own initialisation is not covered.
- With `-autoInit` both clients joined in progress; the gate does not depend on that.


### Manual run: a placement in the Zeus interface

Observed by human:casvanluijtelaar at the screen, with `run-test.ps1 -Test mp-zeus-identity -Setup dedicated -Clients 2 -Mods cba -Manual`. The server made the client named p1 Zeus. The user opened Zeus in p1's window and placed a crate stack; Zeus opened and the object appeared where it was placed. The run's log lines are in [manual-2026-11-01.txt](manual-2026-11-01.txt).

| Machine | `CuratorObjectPlaced` |
|---|---|
| Zeus client (p1, where the curator logic is local) | fired: `entity` `Land_WoodenCrate_01_stack_x5_F`, `localEntity=true` |
| Server (handler added on the curator logic there) | did not fire |
| Other client (p2) | did not fire |

Game version: 2.22.154089 Stable, Windows x64 · Mods: CBA_A3 (Workshop 450814997) · Date: 2026-11-01 · Setup: dedicated server, two clients.

[^mp06]: research/06-engine-multiplayer.md
[^r14]: research/14-test-automation.md
