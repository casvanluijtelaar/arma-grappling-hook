---
type: Documentation
title: The grapple gun
description: "How the grapple gun is loaded with its own gun hooks and fires them as a throw from the gun, how its motor climbs any rope in a pose of its own, how loud it is, and which state, functions and events show it."
---

# The grapple gun

The grapple gun is a hook thrower. Its magazines are its own gun hooks, `agh_gunhook_short` and `agh_gunhook_long`, and a hook it fires is a thrown hook's projectile from the moment it leaves the muzzle: found, followed and decided by the code of the thrown hook (`docs/thrown-hook.md`), at the rope length of its version, and its rope, once it catches, is a rope as every other (`docs/placed-rope.md`), with source `gun`. What the gun adds is where the hook goes and its motor (GUN-01 to GUN-07, ITM-04, C9).

## The items

| Class | What it is |
|---|---|
| `agh_gun` | The gun, a weapon of the handgun slot, a child of the vanilla P07 pistol whose hand pose, firing animation and recoil it takes, with the mod's own model, `data/gun.p3d`, and picture, `data/ui/gear_gun_x_ca.paa` (`docs/assets.md`). One fire mode, `agh_single`, whose shot plays the sound set `agh_snd_gun`. Its magazines are `agh_gunhook_short` and `agh_gunhook_long` and no other, which the Arsenal lists among its magazines; it never reloads by itself (`autoReload` 0), fits no muzzle device, and weighs 5 kg (mass 110). Display name "Grapple gun". |
| `agh_gunhook_short`, `agh_gunhook_long` | The gun hooks (ITM-04), in `addons/items`: magazines of one round, children of the P07's pistol magazine, so the gun fires them as a pistol fires, with no throw, and the game's throwables never list them. Each fires `agh_ammo_hook`, the thrown hook's projectile, carries `agh_version` `short` or `long`, which sets its rope's length, weighs as the thrown hook of its version (mass 35 and 66), and shows the thrown hook's coiled model, `hook.p3d`, where it lies in the world. Display names "Grapple gun hook (15 m)" and "Grapple gun hook (30 m)"; pictures `data/ui/gear_gunhook_short_ca.paa` and `gear_gunhook_long_ca.paa`, the bare hook with a short or a long tail of rope (`docs/assets.md`). |
| `agh_snd_gun` | The shot's sound set, a vanilla sample, heard to 50 m (SIG-01). |

The gun has no projectile, anchor or state of its own: the hook in flight is `agh_ammo_hook`, the thrown hook's projectile, and the rope a catch puts up is an `agh_anchor`. A thrown hook does not load into the gun, and a gun hook is not thrown: the gun lists no thrown hook among its magazines, and no muzzle of the game's `Throw` lists a gun hook.

## Loading

The player chooses which gun hook the gun holds as they choose any magazine, and the mod never loads it by itself (ITM-04): in the inventory they drag a gun hook onto the gun, or onto its magazine slot, and the game loads it; or they press the game's reload key, and the game's own reload loads the gun hook the game picks, as for any handgun. `agh_fnc_gunReload [unit]` is the same reload given by script: with the gun in hand and empty, it loads the next gun hook the unit carries with the load action the inventory's drag runs, the version the gun last fired where they carry one (the unit's local `agh_gunLast`), else the first in their inventory; a loaded gun, a unit in a vehicle and a unit with no gun hook are left as they are. No key of the game runs it. A loaded gun hook comes out of the gun into the inventory as any magazine does, a gun hook again. Fired, the gun is empty until the player loads another hook, and the trigger plays the gun's dry click. The model hides the grapnel in its muzzle while the gun is empty (`addons/gun/data/model.cfg`, source `isEmpty`).

## Firing

The gun fires a gun hook as the P07 fires: the pistol's firing animation and recoil, no throw, and the hook leaves in the frame of the trigger or the next (GUN-01; `backend/gun/GUN-01-firing-plays-no-throw-and-the-hook-leaves-at-the-trigger`). `agh_fnc_thrown`, on the shooter's machine, then sets the hook out itself, so it goes where the crosshair is whatever way the gun's model points in that frame: along where the player looks, the crosshair at the centre of their view (`positionCameraToWorld`), or where an AI unit's eyes look, from 0.8 m before the eyes, at the launch speed setting `agh_gunSpeed`, 31.3 m/s by default, whichever hook (GUN-06). The hook flies with no air friction, so the setting decides how far it flies: at the default a shot at 45° comes down about 100 m away over flat ground, at 20 m/s about 42 m (`backend/gun/GUN-06-the-launch-speed-sets-how-far-a-45-degree-shot-carries`). The gun's `initSpeed` and the gun hooks' are the setting's default (`AGH_GUN_SPEED`), the speed the engine gives the hook in the frame before the mod sets it out. It catches only within its rope's length (PR-04). From there it is a thrown hook: the server notes the shot with the source `gun` (AUTH-03), the shooter's machine follows the hook to its first contact and reports it (`agh_fnc_hookContact`), and every machine with a player that sees it leave draws the bare hook, and the shooter's machine makes the game's rope behind it (ROPE-11, `docs/thrown-hook.md`, "The loose rope").

Its rope does not stop a hook in flight: the user's decision of 2026-12-20 (`human:casvanluijtelaar`, ROPE-11). A hook fired at nothing flies on as the shot takes it until it touches something, and its shooter's machine reports that contact as any other; one further from where it left than its rope is long is a miss with `outOfReach`, and it lies where it came down with its loose rope, nothing of it left at the shooter (GUN-04, GUN-06; `backend/gun/GUN-06-a-hook-fired-at-nothing-flies-on-past-its-rope`). A hook that goes without touching anything, into water, out of the world, or at the end of its ammunition's 60 s, lands where it was last seen.

## A catch

The server decides the gun's hook as a thrown hook's, by the same code (PR-04, `agh_fnc_landingDecide`). On a catch it puts the rope up with source `gun`, its spare length on the ground out from the face, and plays the catch sound; the rope ties nobody, and the shooter walks to it and gets on as on any rope (GUN-02, PR-06). A miss falls and lies with its loose rope as a thrown hook's does (`docs/thrown-hook.md`, "The loose rope"). The rope stays up until it is retrieved, as every rope does.

## The motor

With the gun in hand, loaded or empty, climbing up and down any rope goes at the motor speed, `agh_speedMotor`, 1.0 m/s by default, with no load factor, and costs no stamina (GUN-07). It is not a faster climb hand over hand: the climber is in the motor's own pose, `agh_rope_motor`, the gun up in both hands, sat in the harness as a powered ascender's rider sits (`research/15-real-rope-positions.md`), the knees bent and the feet together either side of the rope below the seat, off the face, taking no step while the motor hauls them, and `agh_rope_swing_climb_gun`, the same pose, with no wall at the feet; both have a `stamina` value of 0 (`docs/climbing.md`, "Stamina and load", `docs/animations.md`). A climber too tired to climb by hand climbs up by motor. Drawing the main weapon, or any weapon other than the gun, goes back to the hand climb of CLB-04 in the next frame, and drawing the gun again gives the motor back. Released, the climber stops where they are and does not bob (M17-011).

## Sound

The shot plays `agh_snd_gun`, whose shader carries 50 m, and the catch and the miss play `agh_snd_catch` and `agh_snd_miss` at 50 m by script (SIG-01). AI hear a shot by its ammunition's `audibleFire` scaled by the muzzle device, and scripted sounds not at all (`research/tests/ai-hearing`): the hook's `audibleFire` 1 is below the 6.5 mm round's under the vanilla suppressor, 40 × 0.04 = 1.6, and 4 with ACE's suppressors; the gun fits no muzzle device. The hook does no harm and its landing makes no AI take cover (`dangerRadiusHit` -1).

## State, functions and events

- On the anchor: `agh_source` `gun`, and the rope's state as every rope's (`docs/placed-rope.md`).
- `agh_decided` on the server for every catch and miss, with the hook's item, `agh_gunhook_short` or `agh_gunhook_long`; `agh_item` on the gun's anchor and the missed hook's ground holder hold the gun hook fired, which a retrieval and a pick-up give back (GUN-03, GUN-04, RET-01); `agh_soundPlayed` for the sounds; `agh_holderChanged` as for any rope.

## Not built yet

- The admin's switch for the gun and the `DISABLED` state with its hint: M08.
- The reload is the P07's magazine change, `GestureReloadPistol`; GUN-08's own reload, sticking the hook into the barrel, and a look of the gun hook's own in the world, are DEF-14.
