---
type: Research
title: "Engine test: does a rope reach every client, and does it drift"
description: "Checks on a dedicated server that a server-made rope shows on every client and on a player who joins in progress, who owns it, and whether it drifts between machines."
status: stable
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

Each logger samples every 2 s for 120 s. The `AGHT_SYNC` lines of the three machines are in `result.txt` in the run folder under `%TEMP%`. The push on the rope's free end is not scripted; whether each client sees the rope where the server has it is the user's in-game check, done in a manual run:

```
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test rope-mp-sync -Setup dedicated -Clients 1 -LateClients 1 -Mods @() -NoAutoInit -Manual"
```

In a manual run the server puts a red arrow (`Sign_Arrow_Large_F`) at each end of the rope where it has them, and p2 starts only when a player uses the scroll action "Start the late client p2". The other scroll actions move the anchor 3 m on the server, mark the ends again, and log the rope's ends as the machine running the action sees them.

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

- Segment positions read `[0,0,0]` everywhere (`rope-break`), so the log alone does not say where a client draws the rope; the manual run below does.

### Manual run: what the clients draw

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC, with the manual run above. The quotes are theirs. The selected log lines of the run are in [manual-2026-11-01.txt](manual-2026-11-01.txt).

| Step | Observed |
|---|---|
| p1 looks at the server's rope, anchor 12 m up with simulation off | "I see the quad bike and the arrows, I see no rope" |
| p1 at the map origin (`[4, 4, 0]`), where its `ropeEndPosition` puts the rope | no rope there either |
| p1 makes its own rope (local to p1) from a second quad bike 8 m up with simulation off | the bike shows; "no rope is rendered under the quadbike, I'm quite certain", also from 1–2 m. p1 logged that rope's ends where they belong: 9.6 m and 0.3 m under that bike |
| p1 makes a rope from a quad bike on the ground with simulation on, 6 m from 2 m above it | "a rope, sticking out of the top of the bike, hovering in the air"; "the rope is not moving"; "a little bundle of rope under the quadbike on the floor" |
| The server switches simulation on for its anchor | "quad fell down, a super long rope shot off from it, into the distance". The server then had both ends at the bike (anchor on the ground at 5.0 m ASL, free end 0.2 m from it) |
| Which way p1's long rope runs | at 45° on the compass; the map origin is at 226°, 1413 m away. "It runs the way I'm facing, 45 deg" |
| p2 joins in progress after the fall | "I see the rope, it's going in the 226 deg direction, opposite side as I saw in the first session"; "stops 25 ish meters away, it's lying on the ground". p2 logged the free end at the map origin on joining and 26 m from the bike towards 226° 40 s later |
| p1 after p2 joined | "I still only see the one rope, 45 degrees also 25 meters ish"; it does not show p2's rope towards 226° |
| Both clients log the rope (`ropeEndPosition`) | top end at the bike on all three machines. Free end: p1 25.6 m from the bike towards about 43°; p2 25.7 m towards about 226°; the server, re-marked at the same time, 2.7 m towards about 350° |
| Where the server's re-marked arrows are | "they both mark the same place about 1 meter 340 deg from the quadbike", in p1's and in p2's window |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-11-01 · Setup: dedicated server, p1 from the start, p2 joining in progress, on one machine.

What the run shows, as read from the table:

- A rope whose anchor has simulation off is not drawn on a client, whether the server or the client made it.
- With the anchor simulated, every machine draws the rope from the anchor, but each runs its own rope physics for the free end. The two clients and the server put it in three different places: the clients about 25 m out in opposite directions, the server about 1–3 m from the bike.
- Not run: a free end pushed by a player, and a moving anchor (the "move the anchor" action was not used).

[^eng04]: research/04-engine-ropes.md
[^r14]: research/14-test-automation.md
