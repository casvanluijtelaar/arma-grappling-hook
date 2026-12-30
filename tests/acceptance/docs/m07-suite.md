---
type: Documentation
title: The acceptance suite of M07
description: "How the checks load and fire the 40mm round, read the Arsenal's lists, and hand out equipment."
---

# The acceptance suite of M07

What the checks are and what each holds is in `suite.md`. This is how `tests/_lib/acceptance_m07.sqf` uses a grenade launcher and how the check of the items reads the Arsenal.

## The launcher

- **Which launchers.** The check asks the game: every muzzle of a public weapon that takes `1Rnd_HE_Grenade_shell` must take `agh_40mm`. One weapon is fired for each name of muzzle, `EGLM`, `GL_3GL_F` and `UGL` in Arma 3 2.x; weapons that share a muzzle's name are held by their compatible magazines alone.
- **Loading** (`load`) is the engine's `reload` with the launcher's muzzle in hand, asked again until it holds the round.
- **Firing** (`fire`) is `forceWeaponFire` with the muzzle and its own fire mode. The aim is set as for the gun (`m17-suite.md`, "The player's keys and the mouse"): along the low arc at a place, or at an elevation in degrees the way p1 faces. The speed stays the mod's.

## The equipment

- **The Arsenal** is opened as a mission opens it, `BIS_fnc_arsenal`, and its lists are read, class and name, in one frame. That a player reads the pictures right is the user's look.
- **A saved kit** is saved with `BIS_fnc_saveInventory` in the mission's own variables, which end with the mission. The player's profile, where the Arsenal keeps kits, is the user's own and is not written.
- **From a crate** p1 takes a magazine and a weapon with the game's take actions. The game has no such action for an inventory item, so of a hook to place of release 0.1.0 the check holds that a crate keeps it and that a loadout gives it.

## A rope too short

US-018 throws at the edge of a VR block sunk to 1.9 m above the ground, 19 m away: a throw at the default speed goes no further than about 20 m, and an edge needs 1.5 m of drop. Whether the rope reaches back is read as the player finds out: by whether "Retrieve rope" is offered where p1 threw from.
