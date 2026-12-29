---
type: Deferred
title: Rough rounded rocks
description: "Making a hook catch at rock lips whose top rounds over in rough steps or whose face leans out below the lip, which ROPE-03 does not hold to its bar and the edge finder catches about half the time."
id: DEF-06
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-12-09T21:40:00+01:00 }
---

# Rough rounded rocks

## Summary

ROPE-03 holds the rock cliff to its bar, 95% of landings and 85% of placements decided right, at its real lips only: a face that meets a level top the top-depth setting deep at a corner and drops sheer below it, with nothing within the drop setting below the lip 0.3 m out. A rock lip whose top rounds over to it, whose face turns up into the top through a curve, or whose face leans out below it is a rough rounded rock. The user chose on 2026-12-09 (`human:casvanluijtelaar`) to hold the rock cliff to its real lips and defer the rough ones, when the rounded top of ROPE-03 part 1, widened to 1.2 m, still left half the throws at them missing (`docs/milestones/m01.md`, "The user's answer to SPK-03").

## Current behaviour

The edge finder decides a rough rock lip by ROPE-03 parts 1 to 3 as any lip, the rounded top within 1.2 m and the drop measured down the face included, and decides about four in five of the backend test's landings at them right (below). Every miss target still misses: no rough rock lip makes the finder catch where it must not.

The readings, in `sp-cba`, on the vanilla rocks of ROPE-03, 2026-12-09:

| Build | Backend test, rock lips | Acceptance check of the rock cliff, US-025 (in git at `3ae8235`) |
|---|---|---|
| Before the rounded top and the longer walk; the oracle counting only lips with a level top at the corner and a sheer drop | run `r-20261209-184741-1`: 1,483 of 1,521 landings, 97.5%; 27 of 27 placements | run `r-20261209-185152-1`: 25 of 50 throws; run `r-20261209-191942-1`: 24 of 50 |
| The rounded top within 0.6 m; the oracle counting rounded tops and the drop down the face | run `r-20261209-194842-12`: 1,771 of 2,374, 74.6%; 61 of 111, 55.0% | run `r-20261209-195051-13`: 28 of 50 |
| The rounded top within 1.2 m | run `r-20261209-204005-10`: 1,850 of 2,411, 76.7%; 61 of 111, 55.0% | run `r-20261209-202828-9`: 27 of 50 |
| The same build, real and rough lips counted apart | run `r-20261209-212056-3`: real lips 1,455 of 1,481, 98.2%, and 21 of 21; rough lips 395 of 930, 42.5%, and 40 of 90, 44.4% | not split: the check does not tell real lips from rough ones |
| The finder of 2026-12-10: the touched surface found on the geometry LOD up to 1 m past a touch reported off it, gaps under 0.1 m bridged, a level top that turns down into a face judged as a lip | run `r-20261210-030028-7`: real lips 1,473 of 1,481, 99.5%, and 21 of 21; rough lips 726 of 930, 78.1%, and 87 of 90, 96.7% | the check throws at real lips only (finding M01-004) |

The acceptance throws per rock class on the last two builds: `Land_StoneSharp_small` 4 of 8 both times, `Land_StoneSharp_wall` 5 of 11, `Land_BluntRock_spike` 10 of 10, `Land_BluntRock_wallH` 8 of 11, `Land_SharpRock_monolith` 0 of 4, `Land_SharpRock_spike` 1 of 6.

The rough lips of the backend test, run `r-20261209-212056-3`, landings and placements decided right: `Land_StoneSharp_small` 6 of 38 and 4 of 6, all its lips; `Land_StoneSharp_wall` 56 of 102 and 8 of 15; `Land_BluntRock_spike` 103 of 225 and 8 of 15; `Land_BluntRock_wallH` 99 of 224 and 6 of 18; `Land_SharpRock_monolith` 54 of 118 and 6 of 12; `Land_SharpRock_spike` 77 of 223 and 8 of 24.

**The laid rope's landing** (M14) shows the same on the east lip of `Land_SharpRock_monolith`, read on 2026-12-29. The rock's shoulder there rises about 0.3 m above the lip, and the game's throw at the lip lands on it. In a strip 0.1 m wide across the shoulder, where the geometry LOD has a slope of about 56° with a top 0.1 m below its foot, a hook does not hold: it falls over the edge and leaves its rope from where it lies. On either side of the strip it holds. Two of nine such throws met the strip (`r-20261229-001310-1` in `sp-cba`, `r-20261229-012928-56` in `dedicated-hc-cba`). ROPE-03 takes a touch within 0.05 m above a top at its foot for a touch on that top, and the slope is higher than that. `backend/throw/ROPE-03-touch-reported-off-the-geometry` therefore takes a catch or a rope from where the hook lies for right where the hook met such a slope.

## The gap

A hook thrown at a rough rock lip, which a player reads as a lip, misses on about one landing in five of the backend test (the readings above), where US-025 promises a cliff edge catches. The finder's reasons are "no top of the depth" for the most part, then "no lip within reach", "drop too short" and "lip closed"; and a throw at a face sometimes touches an underside, which ROPE-03 calls no edge.

The leading reading of the gap, not a proven one: the rock tops round over in slopes of 50° to 70° and in rough steps. Where the surface rises more than the walk's fall, 0.3 m in a 0.1 m step, the rounded top ends there by part 1; the finder's walk, in 0.1 m steps and judging at most three falls, stops on those steps before the lip, while an oracle reading part 1 every 0.04 m finds a level top within 1.2 m behind it. On `Land_StoneSharp_small` the rounded slope ends 0.7 m above the ground, which is within the drop setting, so it has no lip by part 2. Widening the rounded top from 0.6 m to 1.2 m moved the backend test's rock landings by two points and the acceptance throws not at all, so a wider top alone does not reach these lips.

A hook that finds no edge leaves its rope from where it stops (THR-03, M14), so a throw at a rough lip that does not catch still leaves a rope, laid over the rock from wherever the hook came to rest. What the gap costs then is a rope that starts lower or further back than the lip the player aimed at.

## Options

1. **Prove the reading first.** Profile each rough-lip miss of the backend test along the pull, every 0.02 m, and sort them by where the walk stopped: a rough step, the judge's limit of three falls, the drop, or an underside. Costs one round and changes nothing the player sees; it says which of the next options would pay.
2. **A finer walk near a fall.** Where the walk meets a fall on a surface steeper than the top normal, step back and walk it again in 0.04 m steps, and judge up to the catch height of falls rather than three. Reaches the lips the oracle finds; costs rays on every rough top, to be held within PERF-06's mean of 1 ms a landing.
3. **A rock top.** Let a top on a rock be as steep as some lower top normal, so the rounded shoulder itself is the top. A change of ROPE-03 part 1 for one kind of host, which ROPE-03 does not yet name, and which catches on the rounded sides of boulders a player would not call a lip.
4. **Leave them as they are.** Rough rock lips catch about half the time, and the player learns to aim at a real lip.
5. **Measure where players meet them.** Run the finder on a map's own rock cliffs and terrain cliffs, which the VR setups lack, before choosing.

## Recommendation

Option 4 until M14 is built and players have thrown at rocks with it, since a rope that lies from where the hook stops may be all they need. If it is not: option 1, then option 2 if the profiles bear out the rough-step reading and the cost stays within PERF-06; option 5 alongside, since a terrain cliff still waits for a run on a map with one (ROPE-03). Option 3 only if the profiles show the misses are shoulders no walk can cross.

## Acceptance criteria

1. The backend tests `backend/spk/SPK-07-ropes` and `backend/rope/PLC-01-a-placed-hook-finds-the-lip-of-every-target` hold the rough rock lips to ROPE-03's bar: at least 95% of their landings and 85% of their placements decided right, per kind of target.
2. The rock cliff's real lips and every other kind of target decide no fewer right than in run `r-20261209-212056-3`, and no miss target catches.
3. A landing decision costs a mean under 1 ms and a placement under 5 ms in the same run (PERF-06).
4. ROPE-03 and US-025 criterion 3 hold the rock cliff at every lip, and an acceptance check that throws at it catches at least 95 of 100 judged throws.
