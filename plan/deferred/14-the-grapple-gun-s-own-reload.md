---
type: Deferred
title: The grapple gun's own reload
description: "Making the grapple gun's reload an animation of the mod's own, the player sticking the grappling hook into the gun's barrel (GUN-08), in place of the pistol's magazine reload it plays, and giving the gun hook a look of its own in the world."
id: DEF-14
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-12-19T18:00:00+01:00 }
---

# The grapple gun's own reload

## Summary

GUN-08 promises that the gun's reload looks like the player sticking the grappling hook into the gun's barrel. It is the user's wish of 2026-12-19 (`human:casvanluijtelaar`), from their look at US-076, where the reload played the pistol's magazine change. It is not built in M17's G7 fix round: it is an animation to make and to show the user, not a fix of what is built. With it goes the gun hook's own look where it lies in the world: by the user's decision of 2026-12-20 (`human:casvanluijtelaar`, ITM-04) a gun hook looks like the thrown hook for now, the coiled `hook.p3d`, and its inventory picture is its own.

## Current behaviour

`agh_gun` is a child of the P07 pistol and takes its `reloadAction`, `GestureReloadPistol`: the left hand takes a magazine from the belt and pushes it up into the grip. The gun's magazines are the gun hooks, pistol magazines, so the game's own reload loads the next gun hook and plays the weapon's `reloadAction`, as it does for a gun hook dragged onto the gun in the inventory and for `agh_fnc_gunReload`, the reload by script (ITM-04). A gun hook on the ground or in a box shows the thrown hook's coiled model.

## The gap

No reload of the game's own shows a hand putting something into the front of a pistol's barrel. The mod makes its own animation files with Blender and the Arma 3 tools on the machine that builds it (`tools/make_anims.py`, `tools/anim_poses.py`, DEF-09), for the rope states; none is a gesture of the hands over a handgun.

## Options

1. **A gesture of the mod's own.** A new pose sequence in `tools/anim_poses.py`: the left hand comes from the hip with the hook, carries it up to the muzzle, pushes it in and goes back, the right hand holding the gun as the P07's reload holds it, about the length of the pistol's reload. Made into an `.rtm` by `tools/make_anims.py`, a gesture state of the mod's own in `CfgGesturesMale` with the masks of the game's reload gestures, and `reloadAction` on `agh_gun` set to it. The user looks at it in a G7 step of US-076.
2. **A game gesture that is nearer.** The underbarrel grenade launchers' reloads put a round into a barrel, but in a rifle's pose; on a pistol the hands would not meet the gun. Kept only as a stand-in if option 1 waits long.

## Recommendation

Option 1, as a round of its own after M17, for the gun hooks, the gun's own magazines (ITM-04), with a look of the gun hook's own in the world and in the muzzle, which the user's decision of 2026-12-20 leaves the thrown hook's for now.

## Acceptance criteria

- Loading either gun hook into the gun, by the reload key or by the inventory, plays the mod's own reload gesture on the player's machine and on every machine that sees them, and the gun is loaded at its end, as ITM-04 says.
- `backend/gun/ITM-04-the-gun-loads-as-any-magazine-and-fires-at-its-speed` passes, and a backend test reads the gesture played by a reload of the gun.
- The user looks at it in G7 and accepts it as sticking the hook into the barrel.
- A gun hook lying in the world, on the ground or in a box, shows a model of its own that the user tells apart from the thrown hook, and the user accepts it in G7.
