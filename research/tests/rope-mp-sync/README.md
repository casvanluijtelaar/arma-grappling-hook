---
type: Research
title: "Engine test: does a rope reach every client, and does it drift"
description: "Checks on a dedicated server that a server-made rope shows on every client and on a player who joins in progress, who owns it, and whether it drifts between machines."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng04, resource: "research/04-engine-ropes.md", read: 2026-10-31 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: does a rope reach every client, and does it drift

Settles open claims in `research/04-engine-ropes.md`[^eng04]: a rope made on the server shows on every client (the wiki gives `ropeCreate` a global effect), shows for a player who joins in progress, which machine owns it, and whether its free end sits in the same place on every machine or drifts apart. ROPE-05 and MP-01 depend on it.

## Record

- Game version (logged by the server script), date.
- Mods: none.
- Setup: **dedicated** server, client 1 present from the start, client 2 joining in progress.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] on a dedicated server without `-autoInit`, so client 1 is in from the start and client 2 joins in progress. Its `initServer.sqf` runs `rope-sync-server.sqf` once client 1 is in: a 30 m rope 10 m ahead of client 1, hanging from a quad bike 12 m up with simulation off, and the logger on every machine. After 60 s the runner starts client 2, whose `initPlayerLocal.sqf` runs the logger and tells the server through `publicVariableServer` when it is done.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test rope-mp-sync -Setup dedicated -Clients 1 -LateClients 1 -Mods @() -NoAutoInit
```

Each logger samples every 2 s for 120 s. The `AGHT_SYNC` lines of the three machines are in `result.txt` in the run folder under `%TEMP%`. The push on the rope's free end is not scripted; whether each client sees the rope where the server has it is the user's in-game check.

## Expected

- Client 1 sees the rope (`ropeNull=false`, segment count same as server).
- Unknown, the reason for the test: whether client 2 (JIP) gets the rope and its segments, which machine `local` is true on, and how far the free end differs between machines while still and after being pushed.

## Result

| Check | Observed |
|---|---|
| Rope on client 1 | the rope object exists (`ropeNull=false`), 60 segments, length 30, one rope on the anchor; but `ropeEndPosition` puts it at the map origin: ends `[0, 0, 1.63]` and `[0, 0, 0.03]` within 5 mm, against `[1005, 1010, 13.6]` and `[1005, 1010, 0.22]` on the server |
| Rope on JIP client 2 | the same as client 1: present, 60 segments, length 30, ends at the map origin |
| Rope local to (server / client) | the server (`local` true there, false on both clients). `owner` of the rope on the server is 0; of the anchor, 2 |
| Free-end difference when still (m) | over 1,000 m on both clients, because their ends are at the origin; no machine's end moved during the 2 minutes it logged |
| Free-end difference after a push (m) | not run |
| Segment count equal on all machines | yes, 60 |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-10-31

Notes:

- Whether the clients' rope really sits at the map origin, or only `ropeEndPosition` reads it there on a machine where the rope is not local, is not settled by the log: segment positions read `[0,0,0]` everywhere (`rope-break`). Whether a client sees the rope hanging from the quad bike decides it, and is the user's in-game check.

[^eng04]: research/04-engine-ropes.md
[^r14]: research/14-test-automation.md
