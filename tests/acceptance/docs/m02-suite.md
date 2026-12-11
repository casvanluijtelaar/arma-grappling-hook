---
type: Documentation
title: The acceptance suite of M02
description: "How the test developer's checks of M02 climb, walk the wall, push off and read a swing as the player, build the scenes they swing in, forge the climb's requests, what goes to G7, and what building them learned."
---

# The acceptance suite of M02

The checks in `tests/acceptance/m02/` hold M02's stories US-005, US-006, US-007, US-014, US-020, US-022, US-023, US-024, US-027, US-032, US-059, US-066, US-067, US-070 to US-074 and its requirements (`plan/milestones/m02.md`). They are written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/climbing.md`, `docs/placed-rope.md`, the stories and `spec/04-functional-requirements.md`. The helpers are the test developer's library file `tests/_lib/acceptance_m02.sqf`, `call skd_lib_acceptance_m02`, a map of helpers by name. The checks call M00's helpers (`skd_lib_acceptance_m00`: the scene, putting the rope up, getting on, the cleanup, reading a fall's damage) directly; the M00 and M01 suites are unchanged.

Every check is tagged `acceptance`, `acceptance-m02`, the IDs it holds the mod to and the finding it shows, so `shakedown run --tag acceptance-m02` runs the milestone and `--tag M02-002` a finding's checks. The one exception is a promise deferred after its finding's fix rounds: `acceptance/m02/US-074-a-long-frame-does-not-fling-me`, US-074 criterion 3 as the server and the headless client draw a hitched swing, waits on DEF-08 and carries `DEF-08` instead of `acceptance-m02`, so G6 leaves it out and `--tag DEF-08` runs it (`spec/07-tech-stack.md`, section 6.7, "The filter"); US-074's criteria 1 and 2 are `acceptance/m02/US-074-1-2-a-long-frame-moves-me-no-further`.

## Setups

- Every climb, swing and refusal: `sp-*` and `dedicated-hc-*`. On a dedicated server the server and the headless client also watch the swing (`watch`), the server's rope is read against p1's (MP-01), and the server decides each step off and refusal.
- A check that only reads p1's own swing with nothing for another machine to show (US-067-2, -3, -7, US-066-4, CLB-04): `sp-*`.
- A second player and a late joiner (MP-06, US-071-3): `dedicated-two-*` and `dedicated-late-*`, waiting on DEF-07.

## The scenes

M00's face, two VR blocks stacked 18 m high at [100, 130] whose south face is the plane y = 124.75, holds most checks: the long rope placed on its lip hangs down the face, and a climber faces north, their right east. Others are built for the check with `make` (made on the server with `skd_fnc_create`, which takes the base's height, and waited for on p1):

- the free hang (`freeHang`): at [130, 140] a block with another 3 m further south on top, so the rope's lower 9 m hang 3.4 m out from the lower face, with no wall within reach;
- a column, a ledge and an overhang of 1 m VR cubes sticking out of M00's face (US-071, US-072-3, US-072-5);
- an MRAP parked against the face, its simulation off so the face does not shove it, and found by a ray along p1's line rather than by its bounding box, which runs wider than the hull;
- an opening and a window at [160, 140] and [190, 140]: two blocks 2.5 m or 1.4 m apart, one above the other, their south faces one plane (US-070).

`agh_ropeCount` is not reset by a reset of the session, and an anchor a reset deletes does not lower it, so every check retrieves its ropes in its cleanup (M00's from the foot of the face, `cleanupAt` from where the rope can be reached, retried until they are down).

## Climbing and reading a swing

The keys are pressed by their CBA names with `skd_fnc_pressKey`, held with `down` and `up`; the scroll-menu actions are chosen with `skd_fnc_useAction`. To climb to a height, `feetTo` sets the climb input with `agh_fnc_setClimbInput`, the function the keys call, and an `EachFrame` handler sets it to none in the frame the feet pass the height, so the climber stops where the check needs it; `holdAt` then waits until p1 is at rest.

`log` records p1 every frame on its own machine: the tick, `agh_climbState`, the feet (`getPosASL`), stamina, the frame and whether `agh_onRope` is set. Rest is CLB-14's: under 0.05 m/s for 1 s (`still`). Both speed and rest are read in the swing's time, in which a frame longer than 0.05 s counts as 0.05 s (`spec/04-functional-requirements.md`, section 1, "The climber's swing"): a stutter of p1's machine of half a second moves the swing 0.05 s, so read by the wall clock it looks like a slow walk or, near a turn of the swing, like rest. A wall walk read by the wall clock came out 12.8 % slow after a stutter. `log` keeps every frame longer than 0.05 s in `acc_m02_longs`, which US-066-1 gives as evidence. Held by the walk's push against something in its way, a climber shifts 1 to 4 mm a frame without going anywhere, so a walk into a column or a vehicle has stopped once the feet stay within 0.02 m over 1 s, rather than at `still`. The geometry of the swing is `docs/climbing.md`'s: the rope's top 0.31 m out over the drop from the anchor, the hands 1.6 m above the unit's feet and 0.55 m nearer the face, which is where the rope's length is measured from. `swing` reads a push off from the log against M00's face: how far out the feet were at the start, the farthest beyond that, when, when they were back within 0.05 m, the nearest to the face, the most along it, and the fastest away from the face over 0.2 s after they were back (a bounce). Where two push offs are held to each other in time (US-074, criterion 2), each is read from the frame p1 starts `PUSHING_OFF`, not from the check's press, which on a dedicated server reaches p1's machine after as long as the session's traffic takes; the time from the press to the push off is kept as evidence. A watcher's view (`watch`) logs `getPosASLVisual` of p1's unit each frame on that machine and reads the largest change of a frame's step while it moves faster than 0.3 m/s, SPK-08's reading of "no jump". `limbs` logs where the game draws the hands, feet, head, pelvis and chest (`selectionPosition` through `modelToWorldVisualWorld`), which is what every player sees of the body.

## Readings the spec leaves open

- "About" in the push off's numbers is SPK-08's bar: within 15 % of the distance and 0.5 s of the time; "about 30°" of the wall walk is within 3°, "about half" within 15 %. Written into `spec/04-functional-requirements.md`, section 1.
- "At up to the sideways speed" (US-066): the walk's speed along the face, from its start to 80 % of the way, within 10 % of the sideways speed slowed by load, and over any 1 s no more than that and half a frame of the wall-walk push, 4.9 m/s² times the frame time, because CLB-11 pushes while the speed is below the sideways speed, so a frame's push carries past it. The "within 10 %" on average is CLB-11's "on a straight face they walk at the sideways speed until the two match"; "up to" bounds it from above. A walk 45 % over its speed with a heavy load was M02-004, closed; a walk 24 % under it with the default load is M02-005.
- "My swing carries me into the opening" (US-070): "me" is the body the game draws, read as the middle of the drawn feet (`selectionPosition` of `leftfoot` and `rightfoot` through `modelToWorldVisualWorld`), not the unit's origin. The player and every other player see the drawn body, the opening is judged by whether that body fits and goes through it, and a let go puts the climber where the body is drawn (`docs/climbing.md`, "The swing"); the origin hangs 0.55 m behind it, an engine point nobody sees. So the check lets go once the drawn feet are 0.3 m inside the plane, moving in, and holds the outcome where the player ends up: standing on the opening's floor, at its height within 0.3 m, past the plane. Swinging out it lets go once the drawn feet are 0.5 m outside the plane and holds that p1 lands on the ground outside. A swing that brings the drawn body into the opening but leaves the player outside after the let go is M02-006.
- Stamina: on a rope the climber's machine keeps the stamina itself, so a `setStamina` there is undone. The checks run p1 out of breath the way a player does, climbing up until the refusal, and give a rested soldier's stamina only before getting on (`rested`). Climbing down drains as climbing up does, so it keeps p1 out of breath between two refusals.
- Hints cannot be read from SQF: the game's hint draws on no display a script finds. The checks hold each refusal by its `agh_refused` reason; the hint's text and the key hint are the user's in G7.

## Forging the climb

A modified client is p1's own machine running code the mod would not: an `EachFrame` handler that detaches p1's unit from the mod's helper and puts it 15 m out, every frame for 3 s, and remote calls of the server functions of `spec/07-tech-stack.md`, section 6.5, with forged or malformed arguments (`remoteExecCall [..., 2]`). The mod puts the unit back on its helper each frame, so the server sees it out by about as far as the forging frame left it; the forged place above the rope's top did not reach the server in the runs, and the check holds the range across, not above. A soldier the server makes stands in for a unit that is not the holder. A height outside the rope, from its lowest point to its top, is dropped and logged once (AUTH-03), so after each forged or malformed `agh_fnc_srvHeight` the check holds the server's `agh_rope_above` within its 0.25 m share step of where p1 hangs at rest; a height clamped to the rope's top or bottom moves it by metres. The log line, `AGH|refused|agh_fnc_srvHeight|<sender>`, is read with `shakedown logs` from the server's log of the check and written in the coverage.

## What goes to G7

The look of the climb and the swing, the hints' text (FB-03) and the key hint (FB-04, US-067-8), push off's default key, which the user chooses there (CLB-12), rebinding the keys in the addon controls and the binding surviving a restart (US-014, US-059), 60 frames a second where this machine does not reach it (US-074), a rock and a tree in the way of a swing (US-072-3), the swing round an outside corner (US-072-2), which the checks cannot lead the swing into reliably, and DOC-02's in-game documentation, which is read in `docs/climbing.md`.

## What building it learned

- A busy wait in unscheduled code needs a `for` loop: `waitUntil` may not suspend there and `while` stops at 10 000 rounds.
- A knocked-out climber's ragdoll left the face fast (M02-001) and the drawn hands lay inside the face while the unit kept the keep-out (M02-002); both are closed. The unit's feet rest 0.86 m from the face, with the drawn hands and feet about 0.35 m off it.
- Shakedown's reset restores the player but does not wake one left unconscious, so a check that knocks p1 out registers a cleanup that wakes it; without it, a check that ended early handed every later check an unconscious p1.
- Walking the wall to the end of M00's face leaves the climber at the face's end, switching between `MOVING_SIDEWAYS` and `HOLDING` every frame or two with the key held, so "still" never holds there; a check walks into something before the end.
- Pushes and swings are repeatable to a few centimetres run to run in one session, so a check reads one push and repeats the check, not the push.
