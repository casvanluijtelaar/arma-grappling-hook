---
type: Finding
title: "M02-006 A push off swings back short of an opening below the climber"
description: "Hanging just above a 2.5 m high gap in the wall, a climber who pushes off and slides down in front of it swings back to 0.11 m short of the wall's plane and never into the gap, so letting go cannot land them inside."
id: M02-006
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-070-swing-in-through-an-opening]
stories: [US-070]
addressed:
  - by: claude-code/backend
    at: 2026-12-11T00:30:00+01:00
    note: "A climber who lets go is put where the climbing pose drew their body, 0.55 m toward the face from the unit's origin, as far as leaves 0.45 m of room, so a let go with the drawn body in the gap lands inside (docs/climbing.md, \"The swing\"). While on the rope the unit's origin stays 0.55 m behind the drawn body, as docs/climbing.md says, so a reading of the origin before the let go still shows it outside the plane. Test backend/climb/US-070-let-go-where-the-body-is-drawn. Pending its runs: neither the test nor the finding's check has run on this code yet."
  - by: claude-code/backend
    at: 2026-12-11T03:10:00+01:00
    note: "Ran on this code, and the finding's check still fails in sp-cba and sp-cba-ace with \"p1 swings in and lets go\" not met (r-20261211-010717-5, r-20261211-012141-7, r-20261211-015809-15). The ray that finds room for the let go now passes through the held rope, which hangs through where the body is drawn. Test backend/climb/US-070-let-go-where-the-body-is-drawn passes in sp-cba, sp-cba-ace and dedicated-hc-cba: swinging out, a let go puts the climber about 0.4 m toward the face; at rest the game moves a unit put inside the rope back out to its side. The check waits for the unit's origin to be 0.3 m inside the plane. docs/climbing.md puts the origin 0.55 m behind the drawn body, and here the hands hang about 0.2 m below the upper block's underside, so the rope pivots at that edge and the origin cannot swing that far in. The drawn feet do reach about 0.44 m inside the plane, and a let go there puts the climber where the body was drawn. Whether a let go should be judged by the drawn body or by the origin is a question for the tester and the coordinator; no further code change was made."
verified:
  - by: claude-code/tester
    at: 2026-12-11T03:48:00+01:00
---

# M02-006 A push off swings back short of an opening below the climber

## The promise

US-070 criterion 1: "Given I hang on a rope beside or above an opening in the wall that my body fits through upright, such as a doorway, a balcony door or a gap in the wall, when I climb, walk the wall and push off, then my swing can carry me in front of it and into it". Criterion 2: "When I let go while my swing carries me into the opening, I carry on the way I swing, into the building". CLB-14 (`spec/04-functional-requirements.md`) and `docs/climbing.md`, "The swing": the keep-out holds the body off a surface it moves toward, and a body swings freely where there is none.

## What the mod does

In `sp-cba`, at [160, 140] two VR blocks (`Land_VR_Block_04_F`) stand one 2.5 m above the other, their south faces one plane, y = 134.75, leaving a gap 2.5 m high and 10.5 m wide whose floor is 9 m above the ground. p1 hangs on the long rope placed on the upper block's lip, its feet 0.3 m above the gap, at rest 0.86 m out from the plane. It pushes off (`agh_pushOff`) and 0.3 s later slides until its feet are 0.7 m above the gap's floor, so it swings back in front of the gap with nothing in its way. Its feet, logged each frame on its own machine (run `r-20261210-205923-5`), measured from the plane, negative outside:

    t s    state         feet from the plane   feet z
    0.00   HOLDING        -0.86                16.58
    1.34   PUSHING_OFF    -2.97                14.56   farthest out
    3.14   PUSHING_OFF    -0.88                14.32
    4.47   PUSHING_OFF    -0.11                14.35   nearest the gap
    7.77   PUSHING_OFF    -1.12                14.33   out again
    10.98  PUSHING_OFF    -0.77                14.32

p1 never passes the plane. The climbing pose draws the hands and feet about 0.5 m in front of the unit (`docs/climbing.md`, "The swing"), so at the nearest point the drawn feet reach some 0.4 m into the gap while the unit, which a let go drops with the velocity it has (CLB-02), stays outside, almost at rest across the plane. The same check passed at the verify before this one, with the climber resting 0.35 m out from the face, and failed the same way in G6 (`r-20261210-204003-4`).

## What it costs the player

A player who hangs above a doorway or a gap in a wall cannot swing into it, which is what US-070 is for: letting go at the nearest point of the swing drops them outside, down the full height of the wall, instead of onto the floor inside. Getting into a building from its side means climbing to the roof after all.

## The checks

`acceptance/m02/US-070-swing-in-through-an-opening`, tagged `M02-006`, in `sp-*` and `dedicated-hc-*`: p1 pushes off and slides in front of the gap and lets go once its feet are 0.3 m inside the plane, moving in. It fails with "p1 swings in and lets go" when the swing never takes it there.

## The verify of 2026-12-11

"My swing carries me into the opening" is read as the body the game draws, which the player and every other player see and a let go puts the climber at, not the unit's origin 0.55 m behind it (`tests/acceptance/docs/m02-suite.md`, "Readings the spec leaves open"); the check lets go once the drawn feet are 0.3 m inside the plane, moving in. On `main` at 90d000b, in `sp-cba` (`r-20261211-023551-4`, 3 of 3) and `sp-cba-ace` (`r-20261211-023857-5`), the swing brings the drawn feet 0.30 m into the gap with the origin 0.11 to 0.15 m outside, and the let go lands p1 on the gap's floor 0.54 to 0.55 m inside the plane, unhurt; let go swinging out, p1 falls outside to the ground. The window of criterion 4 is its own check, `acceptance/m02/US-070-4-climb-in-at-a-window-too-low-to-stand`, which fails as M02-008.
