---
type: Finding
title: "M02-014 Sliding through a ledge the rope runs through pushes the climber out of it"
description: "On the mod of main at 7ac71ac, a climber sliding down a rope that runs through a 1 m ledge is pushed 0.3 m out from the face, to the ledge's front, while they pass it, where the spec has the keep-out push no body out of a surface it is already in."
id: M02-014
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-072-5-climb-through-a-ledge-the-rope-runs-through]
stories: [US-072]
addressed:
  - by: claude-code/backend
    at: 2026-12-18T12:57:00+01:00
    note: "With the feet on the wall a climber is drawn out from the face as far as their soles need, up to 0.3 m; the ledge's front, 0.2 m before the hip, read as that face, so the climber was drawn the whole 0.3 m out to stand on it. A face nearer the hip than the keep-out holds it (0.7 m) by more than 0.1 m is one the body is already in, and the climber is no longer drawn out of it (CLB-14). Backend test backend/climb/US-072-slide-through-a-ledge now holds the feet within 0.1 m across the ground of where they were, sliding down and climbing back up through the cube: it failed at 0.29 m without the change (r-20261218-110335-2) and passes with it. This finding's check, sp-cba, passed (r-20261218-111329-15), the climb back up through the ledge included. G1, G2 and G3 of the climb area pass (r-20261218-113311-20). docs/climbing.md, 'The feet on the wall'; docs/milestones/m05.md, 'Findings M02-013, M02-014 and M01-007'."
verified:
  - by: claude-code/tester
    at: 2026-12-18T15:25:00+01:00
---

# M02-014 Sliding through a ledge the rope runs through pushes the climber out of it

## The promise

US-072 criterion 5: "Climbing or sliding through a ledge or a lower roof the rope runs through, I pass it as the rope does, and am not pushed out of it sideways." CLB-14 (`spec/04-functional-requirements.md`): the keep-out "does not stop movement up and down, and it does not push a body out of a surface it is already in, so a player climbs and slides through a ledge or a lower roof that the posed rope runs through, as the rope does (CLB-10, ROPE-01), until M14 lays the rope over it (CLB-13)". `docs/climbing.md`: "Movement up and down is never stopped, and a body already closer is not pushed out, so a climber passes through a ledge the posed rope runs through".

## What the mod does

In `sp-cba`, on the mod of `main` at `7ac71ac`, a 1 m VR cube sticks out of M00's face 10 m above the ground, its front at y = 123.75, 1 m out from the face (y = 124.75); the rope from the anchor runs straight down through it. p1 gets on at the top and slides to 3 m above the ground. Its feet start and end at [100, 124.04], below the rope, 0.71 m out from the face. Passing the cube they are moved out to its front and back (`r-20261218-103423-16`, from the slide's start):

    t s    feet ASL [x, y, z]       climb state
    1.96   [100, 123.92, 15.45]     SLIDING
    2.14   [100, 123.74, 14.90]     SLIDING   farthest: 0.30 m off the rope's line
    2.22   [100, 123.74, 14.65]     SLIDING
    2.49   [100, 123.91, 13.85]     SLIDING

So, from about 0.5 m above the cube, p1 is pushed out from the face to y = 123.74, 1 cm in front of the cube's front, for about half a second, and then drawn back under the rope. It stays on the rope and gets where it was going. The same 0.300 m came in four runs of four: `r-20261218-091350-3`, `r-20261218-101842-4`, `r-20261218-103423-16`, `r-20261218-104111-21`. The climb back up through the ledge was not reached in them, since the check stops at the first failed step.

## What it costs the player

Sliding past a balcony or a lower roof the rope runs through, the climber jumps 0.3 m out from the wall and back in half a second, a visible hop off the line of the rope. Until M14 lays the rope over such a lip, the climber is meant to pass it as the rope does.

## The check

`acceptance/m02/US-072-5-climb-through-a-ledge-the-rope-runs-through`, tagged `M02-003`, in `sp-*` and `dedicated-hc-*`: it fails with "p1 is not pushed out of the ledge sideways" when p1's feet go more than 0.1 m off the rope's line across the ground. Its evidence holds the farthest frame and every frame more than 0.1 m off, every 0.25 s.
