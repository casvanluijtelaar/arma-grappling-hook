---
type: Documentation
title: The acceptance suite of M17
description: "How the checks load and fire the grapple gun as the player, read the hook and its loose rope in flight, and climb by motor."
---

# The acceptance suite of M17

What the checks are and what each holds is in `suite.md`. This is how M17's helpers, `tests/_lib/acceptance_m17.sqf`, use the gun and read a flight.

## The scenes

- **The wall** (`wall`): a VR block at [100, 130], its top 9 m above the ground, its face at y 124.75. A shot from the ground in front of it at a point 0.3 m under its top catches (`catch`).
- **M00's face** (`placed`): the two 18 m blocks with the long rope placed from the top and p1 on it from the top, the gun in hand.

p1 carries the gun, the rounds a check names and, where a check needs it, the MX with a spare magazine (`kit`).

## The player's keys and the mouse

| The player's | The check's stand-in | Why it stands in |
|---|---|---|
| trigger of the gun | `forceWeaponFire ["agh_gun", "agh_single"]`, asked again until a round leaves | the round leaves the muzzle as a trigger pull fires it |
| the aim | the round's velocity set in the first frame after it leaves, along a low arc at the target | the mod's own fired handler runs after the check's, so the check sets the heading one frame later, at the speed the mod gave |
| dragging a round onto the gun | the game's `LoadMagazine` action with the round the unit carries (`drag`) | it is the action the inventory's drag runs |
| the reload key with the gun in hand | the engine's `reload`, asked again until the gun holds a round (`load`) | `spec/07-tech-stack.md`, section 6.5, names it; every other weapon of the kit is full. |
| the primary-weapon and sidearm keys on the rope | `agh_fnc_weaponKey` | as in `m05-suite.md` |

"A round is no throwable" is read by `currentThrowable`: with rounds alone carried it is none.

The game's `LoadMagazine` action asked for by script with a magazine that does not fit can take that magazine out of the inventory, a vanilla pistol's as well. The inventory screen offers no such drag, so a check gives the unit its magazines anew after it.

## The hook and its rope in the air

`firstDrawn` and `oneWatch` log, in every frame a machine draws, where the hook is and where its loose rope is drawn to start; `oneRead` gives the farthest the two were apart. `hooksShown` counts the hooks a machine shows, in flight, on a lip and falling, so a catch that shows none or two for a frame counts. `catchWatch` reads the last frame in flight against the touch and the first frame on the lip.

The loose rope is the game's rope. No bar holds where its free part lies, over a roof or through it.

## The motor

With the gun in hand the climber goes up in the motor's own pose, `agh_rope_motor` on the wall and `agh_rope_swing_climb_gun` off it, from 0.5 s after the start; with another weapon in hand in a hand climb's (GUN-07). The checks log `animationState` with the climb state in every frame (M05's state log).

## What a check leaves to the user

Whether a throw and a shot look thrown, the bare hook in flight and on the lip, the dry click of an empty gun, the hint, the motor's pose, and how a balcony swung onto feels.
