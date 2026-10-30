---
type: Research
title: "Engine test: does a rope reach every client, and does it drift"
description: "Checks on a dedicated server that a server-made rope shows on every client and on a player who joins in progress, who owns it, and whether it drifts between machines."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng04, resource: "research/04-engine-ropes.md", read: 2026-10-31 }
---

# Engine test: does a rope reach every client, and does it drift

Settles open claims in `research/04-engine-ropes.md`[^eng04]: a rope made on the server shows on every client (the wiki gives `ropeCreate` a global effect), shows for a player who joins in progress, which machine owns it, and whether its free end sits in the same place on every machine or drifts apart. ROPE-05 and MP-01 depend on it.

## Record

- Game version (logged by the server script), date.
- Mods: none.
- Setup: **dedicated** server, client 1 present from the start, client 2 joining in progress.

## Setup

1. In Eden, VR map, two playable riflemen, debug console enabled for admins or everyone. Save as `aght_rope_sync.VR`, export to multiplayer, and copy `rope-sync-server.sqf` and `rope-sync-log.sqf` into the mission folder before packing (the files must be inside the mission PBO).
2. Start the dedicated server with the mission. Join with client 1.

## Steps

1. Client 1 (logged in as admin) runs `[] execVM "rope-sync-server.sqf";` with **Server Exec**. A 30 m rope appears 10 m ahead of client 1, hanging from a quad bike 12 m up.
2. Client 1 walks into the rope's free end and pushes it, if the rope collides with players (see the rope-hang-and-rest test), to make it swing.
3. After about 60 s, client 2 joins. Client 2 looks at the rope and runs `[] execVM "rope-sync-log.sqf";` with **Local Exec**.
4. Collect the `AGHT_SYNC` lines from the server RPT and both client RPTs, next to this README as `result-<version>-<machine>.txt`.
5. Compare `ends` and `segLast` of lines with about the same `serverTime` across the three machines.

## Expected

- Client 1 sees the rope (`ropeNull=false`, segment count same as server).
- Unknown, the reason for the test: whether client 2 (JIP) gets the rope and its segments, which machine `local` is true on, and how far the free end differs between machines while still and after being pushed.

## Result

(blank until run)

| Check | Observed |
|---|---|
| Rope on client 1 | |
| Rope on JIP client 2 | |
| Rope local to (server / client) | |
| Free-end difference when still (m) | |
| Free-end difference after a push (m) | |
| Segment count equal on all machines | |

Game version: · Mods: · Date:

[^eng04]: research/04-engine-ropes.md
