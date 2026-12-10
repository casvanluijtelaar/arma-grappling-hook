---
type: Finding
title: "M02-003 Sliding down onto a ledge the rope runs through takes the climber off the rope"
description: "A climber sliding down a rope that runs through a ledge stops on top of the ledge and is off the rope there, standing, instead of passing through it as the rope does."
id: M02-003
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-072-5-climb-through-a-ledge-the-rope-runs-through]
stories: [US-072]
addressed:
  - by: claude-code/backend
    at: 2026-12-10T20:10:00+01:00
    note: "A rope's bottom is the lowest surface below its line within its length, so the climber slides and climbs through a ledge the posed rope runs through, as ROPE-01 has it (docs/placed-rope.md). Test backend/climb/US-072-slide-through-a-ledge; the finding's checks pass in sp-cba (run r-20261210-185916-2) and sp-cba-ace (run r-20261210-190451-3)."
verified:
  - by: claude-code/tester
    at: 2026-12-10T22:33:00+01:00
---

# M02-003 Sliding down onto a ledge the rope runs through takes the climber off the rope

## The promise

US-072 criterion 5: "Climbing or sliding through a ledge or a lower roof the rope runs through, I pass it as the rope does, and am not pushed out of it sideways." CLB-14 (`spec/04-functional-requirements.md`): the keep-out "does not push a body out of a surface it is already in, so a player climbs and slides through a ledge or a lower roof that the posed rope runs through, as the rope does (CLB-10, ROPE-01), until M14 lays the rope over it (CLB-13)". CLB-10: only let go, climb over, reaching the ground, Zeus or the engine take a player off; "Touching a surface ... leave[s] them on." `docs/climbing.md`, step 4: "a climber passes through a ledge the posed rope runs through".

## What the mod does

In `sp-cba`, a 1 m VR cube (`Land_VR_Shape_01_cube_1m_F`) sticks out of M00's face from 10 m to 11 m above the ground; the long rope placed from the top hangs straight through it (its line at y = 124.35 runs inside the cube, y 123.75 to 124.75). p1 slides from the top to go to 3 m above the ground. Its feet, logged each frame on its own machine (run `r-20261210-155042-30`):

    SLIDING [100, 124.40, 16.33]
    SLIDING [100, 124.40, 16.22]
    SLIDING [100, 124.40, 16.11]
    OFF     [100, 124.40, 16.01]   the cube's top is at 16.0
    OFF     [100, 123.94, 16.00]
    OFF     [100, 123.94, 16.00]

p1 leaves the rope on the cube's top, as on reaching the ground, and the next frame it stands 0.46 m further out. It does so in four runs of four.

## What it costs the player

A player sliding down a rope past a balcony, a ledge or a lower roof it hangs through is dropped off the rope onto it, and has to get back on to go on down. Halfway down a building in a fight that ends the descent where they least want to stop.

## The checks

`acceptance/m02/US-072-5-climb-through-a-ledge-the-rope-runs-through`, tagged `M02-003`, in `sp-*` and `dedicated-hc-*`: p1 slides from the top through the ledge to 3 m above the ground, then climbs back up through it, and the check fails with "p1 slides through the ledge to where it was going" when it stops on the ledge.

## The verify, 2026-12-10

At `858415c`. `sp-cba`, run `r-20261210-202815-2`, `--repeat 3`: 3 passed. p1 slides from 21.2 m through the ledge to 7.79 to 7.87 m and climbs back up through it to 18.01 m, on the rope in every frame and never more than 0 m across the ground from its line. `sp-cba-ace`, G6 run `r-20261210-211716-11`: passed. Closed.
