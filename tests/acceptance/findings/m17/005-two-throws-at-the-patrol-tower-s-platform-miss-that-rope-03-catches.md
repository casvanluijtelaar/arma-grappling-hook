---
type: Finding
title: "M17-005 Two throws at the patrol tower's platform miss that ROPE-03 catches"
description: "On the mod at bdd4d0e, two of the 33 judged throws at tower platforms, both at Land_Cargo_Patrol_V1_F, miss with noEdge in each of two runs, one touching the platform's top just behind its lip and one a face 0.12 m high on its edge, so tower platforms catch 31 of 33, under US-025's 95 in 100."
id: M17-005
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m01/US-025-4-flat-roof-and-tower-platform]
stories: [US-025]
addressed:
  - { by: "claude-code/backend", at: 2026-12-19T06:40:00+01:00, note: "Grounded in ROPE-03, which has the server decide on the geometry LOD along the hook's arrival (research/tests/edge-probe). 1. The throws from the north (dir 180, straight and 45 degrees, run r-20261219-061206-24, touch [129, 132.459, 10.2857], left the hand at about 10.14 m): on the geometry LOD the north window of Land_Cargo_Patrol_V1_F is open above its sill, whose top stands at 10.265 m from y 132.42 to 132.66, 0.24 m deep, with the cabin floor 1.13 m below behind it; the engine reports the touch on the fire geometry, 0.02 m above the sill's top and 0.04 m before its back edge. A hook thrown that low arrives about level, and along its arrival the geometry LOD has no surface within 1 m: it flies on into the cabin. ROPE-03 gives no edge there, which the mod decides; ROPE-03 now says so in words (a touch reported just above a top, whose arrival runs on over it and meets nothing within 1 m, is a miss). The check's 0.12 m face and its top at 10.165 m are not on the geometry LOD. These two throws are the check's to set to ROPE-03, as M01's west window was. 2. The throw from the west onto the roof 0.09 m behind its lip (the finding's first row): the eave below the roof's lip rises toward its own lip, and the lip was judged at the height of the walk's last probe on it, lower than the eave's end, which then read as something in front of the lip. The lip is now judged at the surface's height where it ends, and the hook catches at the eave's lip (docs/thrown-hook.md; backend/throw/ROPE-03-the-patrol-tower-s-roof-eave-and-window). In run r-20261219-063336-29 on the round's build the tower platform is 32 of 34, the two misses being those of item 1, and so the check still fails until its reading is set." }
verified:
  - { by: "claude-code/tester", at: 2026-12-19T09:05:00+01:00 }
---

# M17-005 Two throws at the patrol tower's platform miss that ROPE-03 catches

## The promise

US-025, criterion 3: of throws at a flat roof or a tower platform, at least 95 in 100 catch. ROPE-03 gives an edge where the hook touches a top with a drop beyond its lip, or a face below a top no higher than the catch height (`docs/thrown-hook.md`: "the rim of `Land_Cargo_HQ_V1_F`, 1.003 m above its roof, is a parapet the hook goes over"). M17 changed the thrown hook's flight (ROPE-11) and nothing in M17 changes the edge check. On the mod of 61368e4 the same check caught 33 of 33 at tower platforms (`tests/acceptance/coverage/m01.md`, M01-007 closed).

## What the mod does

In `sp-cba`, `acceptance/m01/US-025-4` throws the short hook from M01's stand at the tower platforms of `Land_Cargo_Patrol_V1_F` and `Land_Cargo_Tower_V1_F` from three directions each and judges each touch by ROPE-03's parts. Two judged throws miss, the same two in both runs (`r-20261219-020207-75`, `r-20261219-023908-76`):

| Thrown from | Aimed at | Touch | Touch normal | Decision |
|---|---|---|---|---|
| west (dir 90), straight | the platform's top, [127.271, 129, 11.563] | [127.361, 129.004, 11.663] | up, [0, 0, 1] | miss, `noEdge` |
| north (dir 180), straight | the platform's top, [129, 132.452, 10.165] | [128.999, 132.482, 10.284] | toward the thrower, [0, 1, 0] | miss, `noEdge` |

The first touches the top 0.09 m behind the lip; the second touches a face 0.12 m above the top on its edge, far under the catch height of 1 m, with the platform behind it. The check finds the lip and the drop beyond it at both. Every other judged throw at the towers catches, and flat roofs catch 31 of 31.

The M01 checks throw with the aim set in the first frame after the hook leaves (`tests/acceptance/docs/m17-suite.md`), so the touches are not the same points as on 61368e4; the check judges each touch where it lands.

## What it costs the player

A player who throws at the edge of a patrol tower's platform, as at any tower in a base, has it fall back about one time in sixteen from points that look and are the same as those that catch, and a miss under fire costs the throw.

## The check

`acceptance/m01/US-025-4-flat-roof-and-tower-platform` fails with "of each kind's judged throws at least 95 in 100 catch": got `[["tower platform", 31, 33]]`. Its evidence lists each throw that did not catch with its aim, touch, decision and where it left the hand.

## The verify of 2026-12-19, on the mod at 8349dd2

- **The north window.** The table's aim is 0.1 m into the top, as the check aims every throw onto a top, so the top there is at 10.265 m, the sill's top on the geometry LOD, and the touch 0.02 m above it, not a face 0.12 m high. ROPE-03's sentence on a touch just above a top whose arrival meets nothing within 1 m follows from its rule as it stood: the touched surface is the geometry LOD's along the arrival, out to 1 m past the reported point, and the server decides on the geometry LOD (`research/tests/edge-probe/`); where that ray meets nothing, there is no surface and the hook flies on. It agrees with US-025, whose bar is over throws at an edge. So the check's reading was wrong, and it now lists such a throw apart as "flies on", held to miss (`tests/acceptance/docs/m01-suite.md`): a touch up to 0.2 m above a level top whose arrival, the hook's velocity at the touch, runs on 1 m and meets nothing on the geometry LOD, the loose rope's drawn pieces, the bare hook and the missed hook passed through, since they lie along the hook's own way. In run `r-20261219-075014-5` both north throws touched 0.02 m above the sill, arrived 10 degrees down ([0.55, -11.94, -2.09] m/s), flew on by that reading and missed.
- **The roof 0.09 m behind its lip.** It caught in the same run.

`acceptance/m01/US-025-4` passed in `sp-cba`, `r-20261219-075014-5`: the patrol tower 17 judged, 17 caught. In `r-20261219-073637-2`, before the check passed through the drawn rope, the same two throws failed as 31 of 33: the check's ray met something on the arrival there, which with the tower alone it does not (a probe of the bare tower in the session, arrivals level and 6 degrees down: "flies on"), so the check now passes through the mod's drawn pieces that trail the hook.
