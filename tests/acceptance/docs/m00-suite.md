---
type: Documentation
title: The acceptance suite of M00
description: "How the checks build M00's face, drive the placed rope as the player, and read a let go and a fall against the game's own."
---

# The acceptance suite of M00

What the checks are and what each holds is in `suite.md`. This is how M00's helpers, `tests/_lib/acceptance_m00.sqf`, build the scene most checks use and read a let go and a fall.

## The scene

Two `Land_VR_Block_04_F` blocks stacked at `[100, 130]` on VR, 18 m high, the south face at y = 124.75 m. p1 is put on the top at `[100, 125.6]`, facing south, and places the long hook from the scroll menu; the rope hangs down the face to the ground. p1 gets on from the top (`AT_TOP`) or from the foot of the face (`[100, 123.5]`, `HOLDING`), and climbs with the keys, held down and let up with `skd_fnc_pressKey`.

The soldier of Shakedown's mission carries a full vest, so `kit` takes the rifle magazines, the grenades and the smoke grenades out before it hands out a hook: with them in, neither a second hook nor a short hook fits. `cleanup` lets go and retrieves any rope left. With ACE it sets ACE's fatal injuries for players to never for the check, because a fall that kills p1 makes the mission respawn it as another unit.

A session reset does not undo a respawn, and an object that lies where a unit is put pushes it off the point. So a check that kills p1 reads what it holds, deletes the body, puts the session right, and asserts last.

## Reading a let go

"Drops me at once" is `spec/04-functional-requirements.md`, section 1, "Let go at once": within 0.5 s of the press p1's own machine has it off the rope and at least 0.1 m below where it held, timed by an `EachFrame` handler on p1's own clock. The server has the rope free within 2 s.

## Reading a fall's damage

A let go's damage is held to the game's own fall from that height (section 1, "The game's own fall damage").

1. `recStart` adds a `HandleDamage` handler that records what each hit point would take and returns what p1 had. The fall is read and not dealt, so p1 lives through 15 m. With ACE, ACE's medical still wounds p1, so `recStart`, `recStop` and `heal` heal it with `ace_medical_treatment_fnc_fullHealLocal`.
2. p1 lets go and lands: on the ground and slower than 0.05 m/s.
3. Three times p1 is put back at the very point it let go from, at rest and on no rope, and falls the game's own way. The reference is the first of the three the let go matches, or else the middle of the three. Three of the game's own falls from 3.03 m struck the legs with 0.059, 0.092 and 0.092, so a single reference fails on the game's spread.
4. `compareHits` holds the whole body, `hitlegs`, `hitpelvis`, `hitbody` and `incapacitated` within 15 % or 0.02, and `fallPair` that both land as fast within 0.4 m/s. The arms, hands, abdomen, diaphragm, chest and head spread by up to 40 % between the game's own falls from one point, so they are evidence only.

A fall from rest of 2.5 m or less deals no damage. From 3 m on the legs take some, 0.075 at 3 m, 0.35 at 5 m and 1.19 at 15 m.

## What building it learned

- From a worktree `shakedown reload` needs a library's absolute path.
- `shakedown exec --file` compiles the file as it is, so a probe file holds no `//` comment.
- An event's arguments that name an object are read while the object stands: the result file encodes evidence at the check's end.
- The scroll menu works out the rope in reach a few times a second, so a check waits for an action to be offered and does not read it once.
