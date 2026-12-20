---
type: Deferred
title: The rope's physics
description: "A rope with physics of the mod's own, SPK-09's, that swings and settles, lies over every lip below its anchor and flies as a thrown rope behind its hook, alike on every machine within the 1 m bar of MP-01, at a cost every machine can carry; SPK-10 found it 4 to 13 times over PERF-02's budget in SQF, so release 0.1.0 ships the posed rope and the user discusses the physics before it is planned."
id: DEF-03
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-11-04T00:30:00+01:00 }
---

# The rope's physics

## Summary

The user prefers a dynamic rope that moves over a fixed one (2026-11-03), decided after M00's in-game check that the posed rope is not the rope to keep and that a rope must hang over each edge it meets below its anchor, which they expect rope physics to give ("this is where I would expect dynamic rope physics to automatically handle that", 2026-11-04). SPK-09 tried a rope with physics of the mod's own in the browser (`prototypes/rope/`), and the user passed it on 2026-12-18: "the rope physics from the 3js animation is actually really good, both throwing and climbing", allowing 1.30 ms a frame for a held rope and about 2 ms for a rope in flight, and asked to "bring prototype in now" (`human:casvanluijtelaar`). SPK-10 ported it to SQF before M17 and found it several times over that budget (`docs/milestones/m17.md`). On 2026-12-18 the user (`human:casvanluijtelaar`) took option 1 of SPK-10's "Options for the user" for release 0.1.0: M17 is built on the posed rope, and the rope's physics comes after 0.1.0 as work of its own, which the user discusses before it is planned. This deferral holds that work: ROPE-09 and US-068, ROPE-10 for a rope nobody is on, and a loose rope (ROPE-11) that lies over a roof and not through it. M14, a held rope over the lips below its anchor with CLB-13, builds on it after SPK-07 (`plan/milestones/m14.md`), and the question of the prototype's climber is answered with it (OQ-01).

## Current behaviour

- Every machine with a player draws each rope as local simple objects of the game's rope segment model, `\A3\Data_F\proxies\Rope\rope.p3d`, one for every 0.3 m, posed from the rope's state: straight down the face from the lip, its spare length a fixed coil at the bottom, and through the holder's hip (ROPE-01, C4; `docs/placed-rope.md`). It moves with the climber but does not sway or swing, and runs straight through anything that sticks out below the lip, such as a lower roof or a balcony. A climber on it does not go through such a thing: by the user's decision of 2026-12-20 at their look at US-003, "of course I should not be able to climb through solid objects" (`human:casvanluijtelaar`), the climb stops with the head below a surface over it and the feet on a surface under it, and solid ground under the feet takes the climber off the rope (CLB-14, CLB-16). The rope itself stays straight through the balcony: laying it over the balcony's lip is ROPE-10, the collision of this deferral and M14, and a stop of the climber is what keeps a player out of the solid in the meantime, at the cost of two rays a frame (C19).
- A free rope is still and costs no per-frame script. A held rope is posed again through the holder's hip once it has moved 2 cm, in any frame near the player's view and at most 20 times a second further off; posing a held 30 m rope again costs 0.96 ms (`docs/milestones/m05.md`).
- In SPK-01's follow-up the posed rope stayed within 0.061 m of the server's on every client, the late joiner and a client joining while the rope moved included, with no point at the map origin (`docs/milestones/m00.md`).
- M17's loose rope is the game's own rope, the user's decision of 2026-12-20 (`human:casvanluijtelaar`): it trails, swings and falls by the engine's physics, and lies with its missed hook, but it meets the ground and not buildings, so where it falls across a roof it hangs through it (ROPE-11; `docs/thrown-hook.md`; `research/04-engine-ropes.md`, section 3).
- SPK-10's port of the physics, `fn_phys*.sqf` and `fn_sim*.sqf` of `addons/rope` behind the variable `agh_physLive`, with its checks `tests/backend/spk/SPK-10-port`, `-loose`, `-held` and the look `tests/backend/g7/SPK-10-rope-physics`, is kept in git at commit `0da0f37` and is not in the build. Taken back from there, the port passes its check against the prototype as it did.

## The gap

The rope does not hang as gravity pulls it beyond its pose, does not swing when the climber moves or stops, and its coil is the same coil whatever happens to the rope. Where something sticks out below the anchor, the rope runs through it instead of lying over its lip; an engine rope would not help there, since it collides with terrain and not with buildings (`research/04-engine-ropes.md`, section 3). A thrown hook's rope falls behind it but does not fly as a rope does. A rope that swings has to do so the same way on every machine, which no tried approach does at a cost every machine can carry.

## What SPK-10 read

Run on 2026-12-18 in `sp-cba` and once in `dedicated-hc-cba`, Shakedown 0.2.1, at the user's settings of SPK-09: 1.5 points a metre, 30 steps a second, two passes (`docs/milestones/m17.md` has every run id):

- **The port** held every point within 0.085 mm to 0.18 mm of the prototype's over 10 s, against a bar of 5 cm.
- **A step costs about 0.2 ms a point in SQF**, four times the prototype's count: 4.97 ms for 24 points in an empty world, 9.6 ms for 46, 12.0 ms for 46 with the game's world to collide with.
- **A held rope** costs the climber's machine 4.4 ms to 4.7 ms a frame for 15 m and 12.3 ms to 13.6 ms for 30 m, and the server 4.1 ms to 12.5 ms, against 1.30 ms; it never rests while the climber holds still, and is still 3 s to 4 s after they let go.
- **A rope in flight** costs 5.2 ms to 7.0 ms a frame for 15 m thrown and 22 ms to 52 ms for 30 m, and fired from the gun at 80 m/s up to 137 ms, under 10 frames a second, against 2.0 ms.
- **The world in 0.1 m columns**, found by rays, missed walls thinner than a column and read window openings as solid: the loose rope passed through the shop's walls at its door and hung off its roof.
- **On the dedicated server** the client's held rope lay 9.1 m (15 m) and 18.6 m (30 m) from the server's, against 0.5 m, the server knowing the hip only from the shared height.
- **The held rope's fallback**, 1 point a metre at 20 steps a second, cost 2.5 ms to 2.9 ms (15 m) and 5.3 ms to 6.1 ms (30 m), still over the bar.
- **The gun's magazines** passed, and are in the build (C9).

## Options

Those of SPK-10's report, with what each costs (`docs/milestones/m17.md`, "Options for the user"):

1. **Keep the posed rope, and look for a rope that moves in another way.** What the user chose for release 0.1.0. A rope that swings could be the posed rope's hanging part below the hip swung as a damped pendulum every machine computes from the same inputs: cheap and alike everywhere, but it does not sag, settle or lie over a lip.
2. **Lower the cost bar.** At the user's settings a held 15 m rope costs about 4.5 ms a frame on the machine that holds it and on the server, 30 m about 12 ms, and a 15 m hook in flight about 6 ms; with two climbers that breaks PERF-05's 15 %.
3. **Fewer points and steps than the fallbacks,** such as 0.5 points a metre at 15 steps a second: about a sixth of the readings, and coarser than the prototype the user passed.
4. **Run the physics on the holder's machine alone** and share the rope's points at PERF-03's rate, so the server and the other machines draw it: one machine pays, and MP-01 holds by sharing rather than by stepping alike.
5. **The engine's own ropes** (`ropeCreate`), PhysX in the engine at no SQF cost, which SPK-01 found apart on each machine and hanging through roofs; with a shared state they may hold MP-01's bar.

Whichever is taken, the world found in columns needs a finer or a different collision before a rope lies on real buildings.

## Recommendation

None yet: the user discusses the rope's physics before it is planned, which is their decision of 2026-12-18 (`human:casvanluijtelaar`). The readings point at option 4 or 3, or both, as the first to try, each in a spike with SPK-10's checks as its measure, since option 2 cannot fit two climbers in PERF-05 and option 5 failed MP-01 once already. The plan takes the work up as a milestone once the user has chosen.

## Acceptance criteria

- On a dedicated server, on a client that watches the climber and on a late joiner, each in the setup of its shape (`spec/07-tech-stack.md`, section 6.7, "Three games at most"), every point of the rope on every client lies within 1 m of the server's rope, it hangs the same way, over the same lips below its anchor, still and while a climber moves on it and slides down it at 3 m/s, the late joiner included, and no point is ever at the map origin (MP-01).
- The rope visibly swings when the climber moves and settles within 5 s when they stop, and a rope nobody is on lies over a lower roof, a balcony and a ledge below its anchor instead of running through them (ROPE-09, ROPE-10, US-068); a thrown hook's rope flies as a rope does and lies on what it falls on without passing through it (ROPE-11, US-076); the user signs the look off in G7 against the prototype.
- A held rope costs each machine under 1.30 ms a frame and a rope in flight under 2.0 ms, or the budgets the user sets when they choose an option (PERF-02); with 20 ropes up and two players climbing, the frame rate of the server and of a client stays within 15 % of the same mission with no ropes (PERF-05); a rope nobody is on costs no per-frame script once at rest (PERF-01).
