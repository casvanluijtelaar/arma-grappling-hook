---
type: Documentation
title: The acceptance suite of M07
description: "How the checks load and fire the 40mm round and leave the shot as the player gets it, walk up to an edge, read the Arsenal's lists, and hand out equipment."
---

# The acceptance suite of M07

What the checks are and what each holds is in `suite.md`. This is how `tests/_lib/acceptance_m07.sqf` uses a grenade launcher and how the check of the items reads the Arsenal.

## The launcher

- **Which launchers.** The check asks the game: every muzzle of a public weapon that takes `1Rnd_HE_Grenade_shell` must take `agh_40mm`. One weapon is fired for each name of muzzle, `EGLM`, `GL_3GL_F` and `UGL` in Arma 3 2.x; weapons that share a muzzle's name are held by their compatible magazines alone.
- **Loading** (`load`) is the engine's `reload` with the launcher's muzzle in hand, asked again until it holds the round.
- **The shot as the player gets it** (`snap`, `firedNotThrown`): p1 loads and pulls the trigger in every frame from the round being in, so the shot goes in the first frame the game lets it, and the check sets nothing of it. It reads every gesture p1 plays, the speed the round leaves at, and how far off p1's view it goes. Each kind of launcher is fired so, and the grapple gun too.
- **The weapon key** no script can press. The game passes over a launcher whose magazine it counts a throwable, so the check holds that the loaded round is none of `throwables`. The press is the user's look.
- **An aimed shot** (`fire`), at an edge or at 45°, is `forceWeaponFire` with the muzzle and its own fire mode. The aim is set as for the gun (`m17-suite.md`, "The player's keys and the mouse"): along the low arc at a place, or at an elevation in degrees the way p1 faces. The speed stays the mod's. It waits for the reload to play out and sets the direction, so it shows nothing of a round that is thrown or leaves off the aim: only a story's way after the shot is held by it, and `snap` holds the shot.

## What a check may stand in for

A check drives an item as a player does: at the first moment the game allows, by the engine's own command for the key, and with what the item then does left alone. Where a check must stand in for the player, as for the aim, what it replaces is held by another shot or throw that it does not touch. A wait or a correction that a player does not have can hide the very fault.

So p1 walks up to an edge on its own feet (`walkTo`, by the walking animation) and away from it, and every frame is read for the choices the scroll menu offers. "Chosen just as p1 leaves" (US-027) is one frame in which p1 is put away from the edge and the menu's choice, still offered, is taken.

A placement elsewhere in the suite is `skd_fnc_useAction`, which waits until the choice is offered; p1 stands at an edge for it.

## The equipment

- **The Arsenal** is opened as a mission opens it, `BIS_fnc_arsenal`, and its lists are read, class and name, in one frame. That a player reads the pictures right is the user's look.
- **A saved kit** is saved with `BIS_fnc_saveInventory` in the mission's own variables, which end with the mission. The player's profile, where the Arsenal keeps kits, is the user's own and is not written.
- **From a crate** p1 takes a magazine and a weapon with the game's take actions. The game has no such action for an inventory item, so of a hook to place of release 0.1.0 the check holds that a crate keeps it and that a loadout gives it.

## A rope too short

US-018 throws at the edge of a VR block sunk to 1.9 m above the ground, 19 m away: a throw at the default speed goes no further than about 20 m, and an edge needs 1.5 m of drop. Whether the rope reaches back is read as the player finds out: by whether "Retrieve rope" is offered where p1 threw from.
