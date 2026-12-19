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
addressed: []
verified: []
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
