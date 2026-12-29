---
type: Documentation
title: The acceptance suite of M02
description: "How the checks climb, walk the wall, push off and read a swing as the player, build the scenes they swing in, and read what the spec leaves open."
---

# The acceptance suite of M02

What the checks are and what each holds is in `suite.md`. This is how M02's helpers, `tests/_lib/acceptance_m02.sqf`, move the climber and read it.

Two checks wait on DEF-08 and carry `DEF-08` instead of `acceptance-m02`, so G6 leaves them out and `shakedown run --tag DEF-08` runs them: `acceptance/m02/US-074-a-long-frame-does-not-fling-me` (M02-007) and `acceptance/m02/US-070-swing-in-through-an-opening` (M02-011, M02-012). Both hold what the server and the headless client draw of a swing.

## The scenes

M00's face holds most checks: a climber faces north, their right east. Others are built with `make`, on the server with `skd_fnc_create`, and waited for on p1:

- the free hang (`freeHang`): at [130, 140] a block with another 3 m further south on top, so the rope's lower 9 m hang 3.4 m out from the lower face, with no wall within reach;
- an opening at [160, 140] (`opening`): two blocks 2.5 m apart, one above the other, their south faces one plane. `swingIn` swings into it.

`agh_ropeCount` is not reset by a reset of the session, and an anchor a reset deletes does not lower it, so every check retrieves its ropes in its cleanup.

## Climbing and reading a swing

The keys are pressed by their CBA names with `skd_fnc_pressKey`; the scroll-menu actions are chosen with `skd_fnc_useAction`. `getOnAt` waits 0.5 s at the rope before it chooses "Get on rope", because the menu works out the rope in reach at most five times a second. `feetTo` sets the climb input with `agh_fnc_setClimbInput`, the function the keys call, and sets it to none in the frame the feet pass the height; `holdAt` then waits until p1 is at rest.

`log` records p1 every frame on its own machine. Rest is CLB-14's: under 0.05 m/s for 1 s (`still`). Speed and rest are read in the swing's time, in which a frame longer than 0.05 s counts as 0.05 s (`spec/04-functional-requirements.md`, section 1, "The climber's swing"): read by the wall clock, a stutter looks like a slow walk or like rest. A climber at rest with N m of rope above the hip has the origin N + 1.0 m below the top, 0.71 m off the face. `push` presses push off and `swing` reads the swing from the log: how far out, when, when back, and the bounce.

Hints cannot be read from SQF: each refusal is held by its `agh_refused` reason.

## Readings the spec leaves open

- "About" in the push off's numbers is within 15 % of the distance and 0.5 s of the time; "about 30 degrees" of the wall walk is within 3 degrees.
- "My swing carries me into the opening" (US-070): "me" is the unit's origin, straight below the hip. A let go leaves the unit where it is, so the origin decides whether the player lands inside.
- Stamina is the game's own (CLB-04), and a `setStamina` on the climber's machine holds. The game gives back more or less a second by the soldier's load, so holding on is held to standing still with the same load.
- "Wherever they fell" (CLB-05) is within 1 m across the ground of where the climber hung, in every frame from the knock out until they wake: the bar of M02-010 and M02-013.
- A slide pays out rope faster than the climber follows at first, so its speed is read from 1 s after the press.

## What a check leaves to the user

A script cannot press the game's jump key (CLB-12), cannot lead a swing round an outside corner reliably (US-072 criterion 2), and cannot read a hint's text (FB-03, FB-04, US-059).

## What building it learned

- A ledge for a step off hangs p1 by its feet's height above the ledge: within 0.5 m below to 1.0 m above the lip, and with any other top, an overhang's own included, out of that reach, or climb over takes that one. The ledge lies 6 m or more under the rope's top: near the top a walk to the side swings the feet up out of reach.
- The geometry of a block just made takes some frames to be there for a ray, so a check polls for it. A vehicle parked against the face has its simulation off, and is found by a ray along p1's line rather than by its bounding box.
- A busy wait in unscheduled code needs a `for` loop: `while` stops at 10 000 rounds.
- Where the unit is does not say where the body is drawn: the drawn hands once lay inside the face while the unit kept the keep-out (M02-002). `joints` of M14's helpers reads the drawn joints. A joint lies inside the boot, so `boots` casts rays just inside the face against p1's own fire geometry; a boot's tip 1 to 2 cm in the wall may still pass it (M05-002).
