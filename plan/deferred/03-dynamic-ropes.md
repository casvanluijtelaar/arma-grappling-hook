---
type: Deferred
title: A rope that sways
description: "A rope that swings below the climber as they move and settles when they stop, close to alike on every machine and at a cost every machine can carry; a rope simulated in SQF, SPK-10's, cost 4 to 13 times PERF-02's budget, so the rope of M14 lies over what is under it and stays still."
id: DEF-03
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-12-22T19:00:00+01:00 }
---

# A rope that sways

## Summary

The user prefers a rope that moves over a fixed one (2026-11-03) and passed the browser prototype of a simulated rope, SPK-09, on 2026-12-18. SPK-10 ported it to SQF and found it several times over its budget. On 2026-12-22 the user (`human:casvanluijtelaar`) chose a rope whose shape is traced once and not simulated, which M14 builds, and left the swaying deferred. This item holds what is left: ROPE-09 and US-068, and with them OQ-01, whether the prototype's climber replaces the swing of CLB-14.

## Current behaviour

- Every machine with a player draws each rope from its state as local simple objects, straight from the lip through the holder's hip and straight down from there (ROPE-01, C4; `docs/placed-rope.md`). It follows the climber and does not swing.
- A free rope costs no per-frame script. Posing a held 30 m rope again costs 0.96 ms (`docs/milestones/m05.md`).
- The rope behind a hook in flight is the game's own and moves by the game's physics (ROPE-11).
- SPK-10's port, `fn_phys*.sqf` and `fn_sim*.sqf` of `addons/rope` with its checks, is kept in git at `0da0f37` and is not in the build.

## The gap

The rope below a climber hangs like a rod: it does not swing as they climb, bound or stop.

## What SPK-10 read

On 2026-12-18 at 1.5 points a metre, 30 steps a second and two passes (`docs/milestones/m17.md` has every run):

- The port held within 0.18 mm of the prototype over 10 s.
- A step cost about 0.2 ms a point. A held rope cost the climber's machine 4.4 ms to 4.7 ms a frame for 15 m and 12.3 ms to 13.6 ms for 30 m, against 1.30 ms, and the server 4.1 ms to 12.5 ms.
- At 1 point a metre and 20 steps a second it still cost 2.5 ms to 6.1 ms.
- On the dedicated server the client's rope lay 9.1 m (15 m) and 18.6 m (30 m) from the server's.

## What the user has said it must hold to

All on 2026-12-18, `human:casvanluijtelaar`.

- Every player sees close to the same thing, without the server doing work a player's machine can do. A loose end to the floor may differ between players; a rope through a building may not.
- Where the rope below a climber hangs free to the ground, simple physics or the game's own rope is fine. Where it lies over an edge below them, it stays as it lies.
- The cost is as low as it can be. Detail by distance comes in only if a measurement asks for it.

## Options

M14 leaves little to move: only the free part below the climber's hip, on the upright part they are on.

1. **A pendulum below the hip,** one or two weights every machine computes from the hip it sees. Cheap and close to alike; it does not sag.
2. **The game's own rope below the hip,** no SQF cost for its physics. It hangs apart on each machine and passes through buildings (SPK-01, `research/04-engine-ropes.md`, section 3), so it fits only a part that hangs clear.
3. **SPK-10's chain for that part alone,** at a fixed small number of points. Its cost a point is known.

## Recommendation

Option 1, in a spike of its own, when the user asks for it: M14 is in and they have climbed its rope. It is the cheapest, and it needs no collision, since the part it moves hangs clear.

## Acceptance criteria

- The rope below a climber visibly swings when they climb, slide, walk the wall or push off, and is still within 5 s of their stopping or leaving it (ROPE-09, US-068).
- It passes through no roof, floor, wall or rock, and the parts that lie over something stay as M14 laid them.
- Every point of the rope lies within 1 m of the server's on every machine (MP-01), or the bar the user sets for a loose end.
- A held rope costs each machine under 1.30 ms a frame, its drawing included (PERF-02); a rope nobody is on costs no per-frame script once still (PERF-01).
- The user signs the look off in G7.
