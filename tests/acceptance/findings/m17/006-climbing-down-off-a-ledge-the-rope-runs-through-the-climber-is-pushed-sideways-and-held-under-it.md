---
type: Finding
title: "M17-006 Climbing down off a ledge the rope runs through, the climber is pushed sideways and held under it"
description: "On the mod at bdd4d0e, a climber who stood on a ledge the rope runs through and climbs down at its edge is pushed 0.17 m off the rope's line under the ledge and stays at the same height for about 2 s while climbing down, before going on down."
id: M17-006
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m02/US-072-5-climb-through-a-ledge-the-rope-runs-through]
stories: [US-072, US-079]
addressed: []
verified: []
---

# M17-006 Climbing down off a ledge the rope runs through, the climber is pushed sideways and held under it

## The promise

US-072, criterion 5: "Climbing or sliding through a ledge or a lower roof the rope runs through, I pass it as the rope does, and am not pushed out of it sideways." CLB-16: from a ledge they "get on again at the edge with climb up or climb down at the wall". CLB-14: the keep-out "does not stop movement up and down, and it does not push a body out of a surface it is already in".

## What the mod does

In `sp-cba`, a 1 m VR cube sticks out of M00's face 10 m above the ground, under the long rope placed from the top. p1 slides down from the top and goes onto its feet on the cube, ON_FOOT, as CLB-16 says, within 0.1 m of the rope's line across the ground. Then climb down at the edge (`agh_fnc_setClimbInput "down"`) takes it back onto the rope, CLIMBING_DOWN, and down, to 3 m above the ground in the end. On the way, with its feet 1.8 m under the cube's bottom:

| s after climb down | Feet | Climb state |
|---|---|---|
| 5.42 | [100.113, 124.169, 13.2256] | CLIMBING_DOWN |
| 5.69 | [100.092, 124.158, 13.2256] | CLIMBING_DOWN |
| 5.95 | [100.070, 124.147, 13.2256] | CLIMBING_DOWN |
| 6.22 | [100.048, 124.136, 13.2256] | CLIMBING_DOWN |
| about 7.3 | [100, 124.113, 13.2257] | CLIMBING_DOWN |

The rope's line is [100, 124.04]: p1 is 0.17 m off it, to the side and out from the face, and does not go down for about 2 s while climb down is held, then goes on to 3 m above the ground. Runs `r-20261219-030429-78` and `r-20261219-030532-79`, each the same. Sliding through the same cube from the top, before CLB-16, passed this criterion on the mod of 61368e4.

## What it costs the player

A climber who leaves a ledge by climbing down hangs stuck under it for two seconds with their head in the ledge, drifting sideways, where they are an easy target and cannot tell whether the climb still works.

## The check

`acceptance/m02/US-072-5-climb-through-a-ledge-the-rope-runs-through`, brought in step with CLB-16 in this round, fails in its second step with "p1 is not pushed out of the ledge sideways": expected <= 0.1, got 0.171.
