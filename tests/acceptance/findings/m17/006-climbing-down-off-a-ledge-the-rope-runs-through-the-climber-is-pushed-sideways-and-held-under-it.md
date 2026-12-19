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
addressed:
  - { by: "claude-code/backend", at: 2026-12-19T06:20:00+01:00, note: "The hold put the climber on the rope's line all the way down; it was the game's own collision that pushed the soldier's body out of the ledge it was in, down and to the side, and held it there until the overlap ended. The climber now passes through the static objects their body is in while on the rope, as the rope does: their collision with each is off for the hold and on again as it ends (docs/climbing.md, 'Ground under the feet'; US-072 criterion 5, CLB-14). The check passes in sp-cba, run r-20261219-053943-21, with backend/climb/CLB-16-a-ledge-the-rope-runs-through, which climbs down off a ledge through it and back up." }
verified:
  - { by: "claude-code/tester", at: 2026-12-19T08:51:00+01:00 }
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

### Where the ledge sits

The scene is M00's face as M02's checks build it: the ground at 5.00 m ASL, the face at y 124.75 facing south, the long rope placed from the top, p1 on it from the top with its feet at [100, 124.04, 21.2], so the rope's line runs 0.71 m out from the face. The ledge is one `Land_VR_Shape_01_cube_1m_F`, dir 0, its centre at [100, 124.25, 15.5] (`getPosASL` 15.0, `boundingBoxReal` ±0.5 m): x 99.5 to 100.5, y 123.75 to 124.75, z 15.0 to 16.0. So it is centred on the rope across the face, 0.5 m to each side, stands 1 m out from the face, and the rope runs down through it 0.29 m in from its outer edge; its top is 11 m and its bottom 10 m above the ground. p1 stands on it at [100, 123.944, 16.00], 0.096 m out from the line.

On the mod at 66e218d (`r-20261219-050303-4`) the same shows: 5.45 s after climb down the feet are at [100.111, 124.168, 13.2256], CLIMBING_DOWN, and stay at 13.2256 to 6.25 s while they drift back to [100.045, 124.135]; the most off the line is 0.169 m. With the feet 1.77 m under the cube's bottom, the climber's head is at about the cube's bottom face when it stalls: the push is 0.11 m east and 0.13 m toward the face, still under the cube. The backend's own test of a slide through a ledge passed in the same run.

## What it costs the player

A climber who leaves a ledge by climbing down hangs stuck under it for two seconds with their head in the ledge, drifting sideways, where they are an easy target and cannot tell whether the climb still works.

## The check

`acceptance/m02/US-072-5-climb-through-a-ledge-the-rope-runs-through`, brought in step with CLB-16 in this round, fails in its second step with "p1 is not pushed out of the ledge sideways": expected <= 0.1, got 0.171.

## The verify of 2026-12-19, on the mod at 8349dd2

The backend's answer reads US-072 criterion 5 and CLB-14 as they stand: on the rope the climber passes a ledge the rope runs through as the rope does (`docs/climbing.md`, "Ground under the feet"). `acceptance/m02/US-072-5` passed in `sp-cba`, run `r-20261219-073637-2`, the climb down off the cube and the climb back up through it each in about 27 s.
