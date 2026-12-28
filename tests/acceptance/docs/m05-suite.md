---
type: Documentation
title: The acceptance suite of M05
description: "How the checks use the climber's rifle and sidearm on the rope as the player, and which engine commands stand in for the weapon keys and the mouse."
---

# The acceptance suite of M05

What the checks are and what each holds is in `suite.md`. This is how M05's helpers, `tests/_lib/acceptance_m05.sqf`, use weapons on the rope.

p1 is armed with the MX and the P07, each loaded, with spare magazines (`arm`), since M00's kit takes the spare rifle magazines away.

## The states

At rest with the feet on the wall the weapon is up in `agh_rope_rfl` or `agh_rope_pst`; with no wall at the feet in `agh_rope_swing_rfl` or `agh_rope_swing_pst`; in a move, in the move's state of that weapon, `agh_rope_<move>_<weapon>` with its pace (`docs/climbing.md`, `docs/animations.md`). `fire` returns the climb state and the animation each round left in, so a round that left after the move ended does not count.

## The weapon keys and the mouse

A script cannot press a key of the game or move its mouse. Each check uses the engine's command that does what the key does:

| The player's | The check's stand-in | What it does in the game |
|---|---|---|
| primary-weapon and handgun keys | `agh_fnc_weaponKey [unit, "primary" \| "handgun"]` | the press the hold reads itself on the rope (`docs/climbing.md`, "Weapons on the rope"); a `selectWeapon` would pass where the player's key does not (M17-013) |
| sights key | `switchCamera "GUNNER"` | the view goes to the sights only where the state lets it; `cameraView` reads it |
| trigger | `forceWeaponFire` on the weapon's first fire mode, asked again until the round leaves | a `Fired` event gives the round's heading |
| reload key | the game's `LoadMagazine` action with a spare magazine | the game's reload gesture of the weapon in hand. The engine's `reload` would reload every weapon that is not full |
| mouse, turning | `agh_fnc_ropeTurn [unit, degrees]` | turns the climber about the rope, as a mouse turn does, and returns where the climber ends |

`takeOff` waits until no gesture named for a move plays, so p1 never gets on in the middle of a switch the reset left playing.

"As standing still allows" is read against standing: a reload on the rope may take at most 1 s longer than on the top. A round leaves within 15 degrees of the way p1 faces.

## The feet in a turn

`US-008-2-5` turns p1 a little in each frame, as the mouse does, at 90, 180 and 360 degrees a second, and reads each foot's drawn joint: within 0.3 m out from the face and no more than 0.02 m in it. In singleplayer every frame is held. In a multiplayer game the feet may leave the wall in a fast turn and are on it again within 0.15 s of its end (`spec/04-functional-requirements.md`, section 1, "The feet while the climber turns").

## What a check leaves to the user

How each state looks from the climber's seat and to a watcher, the sights' picture, the reload's look, how thick the rope looks, the models and pictures, and the hook out of the gun's muzzle while it is out.
