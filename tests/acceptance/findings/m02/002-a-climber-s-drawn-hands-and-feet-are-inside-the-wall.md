---
type: Finding
title: "M02-002 A climber's drawn hands and feet are inside the wall"
description: "On a rope against a face, at rest and through a push off or a walk, the game draws the climber's hands up to 0.21 m inside the wall, and the feet inside it too, though the unit's own position keeps 0.3 m off."
id: M02-002
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/US-072-1-swing-back-into-the-wall]
stories: [US-072]
addressed:
  - by: claude-code/backend
    at: 2026-12-10T20:10:00+01:00
    note: "The keep-out takes the front of the body at the hands' line, 0.55 m in front of the unit (AGH_ROPE_HANDS_OUT), where the pose draws the hands and feet, and the swing point sits 1 cm beyond the keep-out, so every drawn part rests about 0.3 m off the face, at rest, through a push off and through a walk (docs/climbing.md, \"The swing\"). Test backend/climb/US-072-drawn-body-off-the-face; the finding's checks pass in sp-cba (run r-20261210-185916-2) and sp-cba-ace (run r-20261210-190451-3)."
verified:
  - by: claude-code/tester
    at: 2026-12-10T22:33:00+01:00
---

# M02-002 A climber's drawn hands and feet are inside the wall

## The promise

US-072 criterion 1: "then I stop against it, 0.3 m off it, with no part of me from my feet to my hands through it". CLB-14 and the keep-out of `spec/04-functional-requirements.md`, section 1: "The climber's body, from their feet to their hands, stays 0.3 m off any surface it moves toward across the ground." `docs/climbing.md`: at rest "the keep-out holds the hands 0.3 m and the feet 0.45 m off it".

## What the mod does

In `sp-cba`, p1 hangs on M00's face (the plane y = 124.75) with 6 m of rope above its hands. The check reads each frame where the game draws p1's hands, feet, head, pelvis and chest (`selectionPosition` of `lefthand`, `righthand`, `leftfoot`, `rightfoot`, `head`, `pelvis`, `spine3`, through `modelToWorldVisualWorld`), and the unit's own position (run `r-20261210-154728-28`):

| | the unit's feet, nearest to the face | the drawn part deepest in the face |
|---|---|---|
| at rest, 2 s | 0.35 m out | `righthand` 0.16 m inside |
| a push off and its swing back | 0.30 m out | `righthand` 0.21 m inside |
| a walk 3.2 m along the wall and the swing back | 0.34 m out | `righthand` 0.17 m inside |

An earlier reading at rest in the same session had both drawn feet and both hands 0.13 to 0.15 m inside the face, while the drawn rope runs through the hands' point 0.2 m out from it. The unit's position keeps the keep-out, and its feet rest 0.35 m out where the docs say 0.45 m; the body the game draws round that position reaches through the wall.

## What it costs the player

Every player looking at a climber sees their arms and legs sunk into the wall, and the climber sees their own hands in it. It reads as clipping on every climb, which US-072 exists to rule out, and the rope seems to hang in front of hands it should be held in.

## The checks

`acceptance/m02/US-072-1-swing-back-into-the-wall`, tagged `M02-002`, in `sp-*` and `dedicated-hc-*`, reads the drawn parts at rest, through a push off and through a walk and its swing back, and fails with "no drawn part of p1 from its feet to its hands is through the face" while any part lies inside the face. Its other assertions, the unit's feet 0.3 m off, no bounce and staying on the rope, pass. How the climber looks on the wall is also the user's in M02's G7.

## The verify, 2026-12-10

At `858415c`. `sp-cba`, run `r-20261210-202815-2`, `--repeat 3`: 3 passed. The drawn part nearest the face is `righthand` each time: 0.352 m off it at rest, 0.342 m through a push off and its swing back, 0.350 m through a walk and its swing back; the unit's feet rest 0.86 m out. `sp-cba-ace`, G6 run `r-20261210-211716-11`: passed. Closed.
