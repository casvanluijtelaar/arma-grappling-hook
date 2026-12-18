---
type: Deferred
title: A rope that sways
description: "Drawing the rope as a dynamic rope that hangs, swings and sways with the climber and lies over every lip below its anchor, alike on every machine within the 1 m bar of MP-01, at a cost every machine can carry; planned as M17, with the held rope over the lips below its anchor in M14."
id: DEF-03
state: planned
milestone: M17
generated: { by: "claude-code/backend", at: 2026-11-04T00:30:00+01:00 }
---

# A rope that sways

## Summary

The user prefers a dynamic rope that moves over a fixed one (2026-11-03). The rope is drawn by every machine with a player, posed from the rope's state: straight down the face, its spare length a fixed coil at the bottom, and through the climber's hip (ROPE-01, C4). It moves with the climber but does not sway or swing. It also runs straight through anything that sticks out below the lip, such as a lower roof or a balcony. On 2026-11-04, after M00's in-game check, the user decided that the posed rope is not the rope to keep and that a dynamic rope milestone comes at the end, and that a rope must hang over each edge it meets below its anchor, which they expect rope physics to give ("this is where I would expect dynamic rope physics to automatically handle that"). On 2026-12-18, when SPK-09 passed, the user asked to bring the prototype in now (`human:casvanluijtelaar`): the work is planned as M17 (`plan/milestones/m17.md`), after SPK-10 (`plan/implementation-plan.md`, section 4), with ROPE-09, and ROPE-10 for a rope nobody is on, as its requirements; a held rope over the lips below its anchor, with CLB-13, stays in M14 after SPK-07 (`plan/milestones/m14.md`).

## Current behaviour

- Every machine with a player draws each rope as local simple objects of the game's rope segment model, `\A3\Data_F\proxies\Rope\rope.p3d`, one for every 0.3 m, from the points of `agh_fnc_ropePose` (`docs/placed-rope.md`).
- A free rope is still and costs no per-frame script. A held rope is posed again through the holder's hip once it has moved 2 cm, in any frame near the player's view and at most 20 times a second further off.
- In SPK-01's follow-up the posed rope stayed within 0.061 m of the server's on every client, the late joiner and a client joining while the rope moved included, with no point at the map origin (`docs/milestones/m00.md`).

## The gap

The rope does not hang as gravity pulls it beyond its pose, does not swing when the climber moves or stops, and its coil is the same coil whatever happens to the rope. Where something sticks out below the anchor, the rope runs through it instead of lying over its lip; an engine rope would not help there, since it collides with terrain and not with buildings (`research/04-engine-ropes.md`, section 3). A rope that swings has to do so the same way on every machine, which no tried approach does at a cost every machine can carry.

## Options, with the readings that ruled each out

Readings are from SPK-01 (2026-11-02) and its follow-up (2026-11-03), game 2.22.154089, on a local dedicated server with two clients and a late joiner; its test mission, `tests/spk-01-rope-both-ends/`, is in git at `0709033`.

1. **An engine rope the server makes, held at both ends** (SPK-01). Clients drew a 15 m rope as a straight line from the lip to the foot, 3.8 m off the server's, which hung it down the face with its spare length on the ground; a late joiner drew every rope of an attached anchor at the map origin for the whole run; a rope from a free anchor came 0.9 m to 11.7 m off. Moving the drawn point with `ropeUnwind` changed segment counts and put segments at the map origin on the server itself.
2. **An engine rope every machine makes for itself from local helpers** (follow-up, run 1). `ropeCreate` from objects made with `createVehicleLocal` is still global: each player added a copy of all 8 ropes to every machine, 32 on the server after p3 joined twice. No client simulated its own rope as the server did: every client rope stayed a straight line while the server's 30-segment rope hung and laid 21 segments on the ground, 2.2 m to 2.6 m off. A rope unwound after it was made, and the split ropes that followed a moving point with `ropeUnwind`, put points at the map origin on the server and the clients, up to 1,480 m off.
3. **A scripted chain that swings: a Verlet chain every machine steps** (follow-up, run 3). Points 0.3 m apart from the posed rope, stepped at a fixed 50 Hz with gravity, three passes of the length constraints, pins at the top and at the hands, a floor with friction. Within the bar: 0.833 m and 0.795 m worst for 15 m and 30 m ropes while the hands moved at 0.5 m/s, worst just after a client joined while they moved, spare length within 0.054 m. Ruled out by its margin and its cost: 17 cm of margin with a scripted marker, where a real climber's hands as each machine sees them, and the 3 m/s slide of M02, differ more; and 2.0 ms a frame for each held rope on every machine with a player that draws it, which two climbers make about a quarter of a frame at 60 frames a second, against P4 and PERF-05's 15 %.
4. **The Verlet chain made cheaper**, not run: fewer points (1 m apart, drawn with the game's `rope_1m.p3d`), stepping only while held and within some distance of the player's camera, and stepping at 20 Hz. Cuts the cost to an estimated 0.3 ms to 0.6 ms a frame, at the price of a coarser coil and a chain that may jitter at the larger step; the margin on the bar is untested.
5. **The posed rope with a scripted swing**, not run: the posed rope's hanging part below the hands swung as a damped pendulum driven by the hands' movement, which every machine computes from the same inputs. Cheap and the same everywhere if the inputs are; it swings but does not sag or settle.

## Recommendation

Option 4, at the settings SPK-09 passed, with collision against the surfaces below the anchor found once per rope, in SPK-10 before M17, and option 5 only as SPK-10's fallback for a held rope that costs too much, with the follow-up's mission as the measure: the 1 m bar of MP-01, still and moving, the late client joining once the rope is up and joining again while the rope moves, no point at the map origin, plus the cost on a client with two held ropes against PERF-05. SPK-07 also asks for half the bar as margin, a real climber's hands and the rope lying over the lips below the anchor. SPK-10 holds the client's rope to half the bar of the server's on a dedicated server; the watcher and the late client on other machines wait on DEF-07.

The physics of option 4 is tried first in the browser, in SPK-09 (`prototypes/rope/`; `plan/implementation-plan.md`, section 4), where its feel is tuned without starting the game. Its chain solves the pulls of all its lengths at once, so it carries a climber of 85 kg with two passes; the Verlet chain of option 3 was pinned at the hands and carried nobody. SPK-09 passed on 2026-12-18 at the user's settings, kept in `prototypes/rope/rope-settings.json`: points 1.5 a metre, 30 steps a second, two passes, and feet that grip at 2.8 times what presses them to the wall. A step costs more for each point than the Verlet chain's: at those settings the prototype's count of commands, good to a factor of two, puts a held 15 m rope at 1.3 ms to 1.5 ms a frame, and a hook in flight at about 2.0 ms. The user allows 1.30 ms a frame for each held rope, the budget PERF-02 and SPK-10 hold option 4 to.

## Acceptance criteria

- On a dedicated server, on a client that watches the climber and on a late joiner, each in the setup of its shape (`spec/07-tech-stack.md`, section 6.7, "Three games at most"), every point of the rope on every client lies within 1 m of the server's rope, it hangs the same way, over the same lips below its anchor, still and while a climber moves on it and slides down it at 3 m/s, the late joiner included, and no point is ever at the map origin (MP-01).
- The rope visibly swings when the climber moves and settles when they stop, and lies over a lower roof, a balcony and a ledge below its anchor instead of running through them (ROPE-09, ROPE-10); the user signs the look off in G7.
- With 20 ropes up and two players climbing, the frame rate of the server and of a client stays within 15 % of the same mission with no ropes (PERF-05); a rope nobody is on costs no per-frame script (PERF-01).
