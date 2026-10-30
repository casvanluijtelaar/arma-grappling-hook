---
type: Research
title: "Engine test: the server tells Zeus from a player"
description: "Checks on a dedicated server that getAssignedCuratorLogic and allCurators identify the Zeus player's unit for a remote request, where curator event handlers fire, and that a non-Zeus client's Zeus request is refused."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: mp06, resource: "research/06-engine-multiplayer.md", read: 2026-10-30 }
---

# Engine test: the server tells Zeus from a player

The wiki says curator event handlers run only where the curator is local, that `getAssignedCuratorLogic` takes a global argument, and that it and `getAssignedCuratorUnit` return null for a moment after assignment. It does not say that the server sees the assignment of a remote player, nor where the curator logic is local when a player is Zeus. `research/06-engine-multiplayer.md`[^mp06] proposes that the server accepts a Zeus request only when `owner _unit == remoteExecutedOwner` and `!isNull getAssignedCuratorLogic _unit`. This test checks both halves, for MSN-02 and US-045.

## Record

- Game version, date. Mods: CBA_A3 (version); repeat with ZEN (Zeus Enhanced, version) if the mod will support it.
- Setup: **dedicated** server, two clients: one Zeus, one player. Repeat on **player-hosted** with the host as Zeus.

## Setup

1. In Eden on VR: two playable riflemen `p1` (Zeus) and `p2` (player). Place a "Game Master" module, owner = `p1` (variable name of the unit). Save as `aght_zeus_identity.VR`, copy this folder's files except `README.md`.

## Steps

1. Join with both clients. On the server RPT, read `AGHT_ZEUS curators` lines (logged every 5 s for 30 s).
2. On `p1` (Zeus), open the Zeus interface and place any object. Read `AGHT_ZEUS placed` lines in both client RPTs and the server RPT.
3. On `p1` (local exec): `[player, "place"] remoteExecCall ["AGHT_fnc_zeusRequest", 2];`
4. On `p2` (local exec): `[player, "place"] remoteExecCall ["AGHT_fnc_zeusRequest", 2];`
5. On `p2` (local exec), forging: `[p1, "place"] remoteExecCall ["AGHT_fnc_zeusRequest", 2];`

## Expected

- Server lists one curator logic with assigned unit `p1`; `local` on the server is recorded.
- `CuratorObjectPlaced` fires on `p1`'s machine; whether it also fires on the server is recorded.
- Step 3 `accepted=true`; step 4 `accepted=false` (not Zeus); step 5 `accepted=false` (owner mismatch).

## Result

(blank until run)

| Check | Dedicated | Hosted |
|---|---|---|
| Server sees curator logic and assigned unit | | |
| Curator logic local to (server / Zeus client) | | |
| CuratorObjectPlaced fires on | | |
| Step 3 accepted | | |
| Step 4 accepted | | |
| Step 5 accepted | | |

Game version: · Mods: · Date:

[^mp06]: research/06-engine-multiplayer.md
