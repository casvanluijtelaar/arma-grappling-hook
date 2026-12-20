---
type: Deferred
title: The gun's hook as a throwable
description: "Keeping the grapple gun from playing the hand grenade throw when it fires, and the throw's hook count from listing the hook loaded in the gun, both of which come from the gun's magazines being the throwables agh_hook_short and agh_hook_long."
id: DEF-13
state: done
milestone: M17
generated: { by: "claude-code/backend", at: 2026-12-19T18:00:00+01:00 }
---

# The gun's hook as a throwable

## Summary

GUN-01 promises that the gun fires its hook with the engine's firing animation and recoil, and GUN-08 that firing never plays a throw. ITM-04 promises that the gun loads the thrown hooks as magazines. In the user's look at US-076 on 2026-12-19 (`human:casvanluijtelaar`) firing the gun played a throwing animation, and with one short hook in the backpack and one loaded in the gun, cycling the throwables showed "hook 15m" twice, once as 1x and once as 2x. Both come from one cause: the gun's magazines are `agh_hook_short` and `agh_hook_long`, children of the vanilla hand grenade and magazines of the game's `Throw` (`spec/07-tech-stack.md`, section 5).

## Current behaviour

Read in `sp-cba` on 2026-12-19, session `s-20261219-170330` and after:

- Fired with `forceWeaponFire ["agh_gun", "agh_single"]`, p1 plays the gesture `gesturethrowgrenadepistol` from the frame of the trigger, and the shot leaves 33 frames, about 0.55 s, later (`FiredMan` on frame 33 of the log), as a throw leaves the hand at the end of the throw. The gun itself has no key of a throw: it is a child of `hgun_P07_F` with `reloadAction` `GestureReloadPistol`.
- `maxThrowHoldTime = 0` on the hooks: the gesture and the 33 frames are the same.
- `type = 16` on the hooks, the type of a pistol magazine (the hand grenade's is 256): the gesture and the 33 frames are the same, and the hooks no longer throw from the `Throw` muzzles (no `FiredMan` from `agh_muzzle_hook_short`). So the type does not choose the gesture, and the hooks need theirs to be thrown.
- Cutting the gesture in the frame it starts (`switchGesture ["<none>"]` while `currentWeapon` is `agh_gun`): no shot leaves at all, and the gun stays loaded. The shot is the throw's release.
- With two short hooks, one loaded into the gun by the game's reload (`agh_fnc_gunReload`): `magazinesAmmoFull` lists one in the backpack and one loaded in `agh_gun`; the game also counts a hook "loaded" in `agh_muzzle_hook_short` whenever the inventory holds one, and its weapon info lists `agh_hook_short` under `agh_muzzle_hook_short` alone. The game's `Reloaded` event fires for `Throw`/`agh_muzzle_hook_short` and for `agh_gun` when the gun loads. Removing the gun's hook and adding it back with `addHandgunItem` gives the same count. Which of these the throwables' list on screen reads to show 1x and 2x is not readable by script; the user saw it.
- On the build of that look a short hook in the gun was stopped at 15 m, the end of its rope: fired up at 45°, about 10.6 m up and 10.6 m out, which is what the user saw as an invisible wall at 10 m (observation 8 of their look); the long hook flew on past 30 m level (unsteered, from [100, 100] along +y). By the user's decision of 2026-12-20 the rope stops no hook in flight (ROPE-11, GUN-06).

## The gap

Firing plays a throw where GUN-01 and GUN-08 promise the pistol's firing animation; the shot leaves about half a second after the trigger; and the throwables' list on screen counts the hook in the gun with those in the inventory.

## Options

1. **Hidden twins in the gun.** Two magazines of the gun's own, `agh_hook_short_gun` and `agh_hook_long_gun`, children of a pistol magazine, not throwables, with the hooks' names, pictures and `agh_version`, `scope` 1. The gun lists them beside the hooks. When the gun loads a hook, by the reload key or by the inventory, the player's machine swaps the loaded hook for its twin (`Reloaded`, or CBA's `loadout` player event); when a twin is in the inventory, unloaded from the gun, it swaps it back for the hook. The gun then fires a magazine the game does not know as a throwable, and the throwables list only the inventory's hooks. It changes the contract: `handgunMagazine` names the twin while the gun is loaded (`spec/07-tech-stack.md`, section 6, "Whether the grapple gun is loaded"), so the checks that read it need the new class, by a finding to the test developer.
2. **A gun that is not a pistol.** Firing from the launcher slot or a rifle class does not change what the game makes of a throwable magazine; not tried.
3. **Keep the throw.** Write into GUN-01 that the gun plays a throw and fires at its end. It answers neither the throw the user saw nor the double count.

## Recommendation

The user decided on 2026-12-20 (`human:casvanluijtelaar`, `spec/client-requirements.md`, ITM-04), in place of option 1: the gun has ammunition of its own, the gun hooks `agh_gunhook_short` and `agh_gunhook_long`, pistol magazines with names and pictures of their own that the gun alone takes; the thrown hooks do not load into the gun and a gun hook is not thrown; a retrieved rope or a picked-up missed hook gives back the item that put it up; a gun hook looks like the thrown hook in the world for now, and a look of its own is DEF-14's. Built in M17 (`docs/milestones/m17.md`, "The gun's own ammunition, 2026-12-20"): fired with either gun hook, no gesture plays and the shot leaves in the frame after the trigger, run `r-20261220-152215-2` of `backend/gun/GUN-01-firing-plays-no-throw-and-the-hook-leaves-at-the-trigger`; the contract change is finding M17-010 for the test developer.

## Acceptance criteria

Read under the decision of 2026-12-20, each met in `sp-cba` on 2026-12-20:

- Firing the gun, loaded with either hook, plays no `gesturethrow*` gesture, and the shot leaves in the frame of the trigger or the next.
- With one hook in the inventory and one in the gun, the throwables show one hook of that version; with none in the inventory, none. Under the decision the throwables list only thrown hooks: with a gun hook loaded and one carried, `currentThrowable` is none of them and `magazinesAmmoFull` lists no gun hook loaded but in the gun (GUN-01's test, step 4); which the list on screen shows is the user's look in M17's G7.
- The hook fired is the hook loaded: a short hook catches no further than 15 m and a long one no further than 30 m (GUN-06), and picked up it is the thrown hook again (GUN-04), which loads the gun again and is thrown. Under the decision: a gun hook that misses lies where it comes down, flying on past its rope (the user's decision of 2026-12-20, ROPE-11), and, retrieved or picked up, is the gun hook again, which loads the gun (`backend/gun/GUN-06-a-hook-fired-at-nothing-flies-on-past-its-rope`, `backend/gun/US-078-the-guns-rope-stays-and-gives-its-hook-back`, `backend/gun/ITM-04-the-gun-loads-as-any-magazine-and-fires-at-its-speed`).
- `backend/gun/ITM-04-the-gun-loads-as-any-magazine-and-fires-at-its-speed` and the acceptance checks of M17 pass, the latter after the test developer's change for the gun hooks (M17-010).
