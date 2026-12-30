---
type: Documentation
title: The grapple gun
description: "How the grapple gun is loaded with its own round and fires it as a throw from the gun, how its motor climbs any rope in a pose of its own, how loud it is, and which state, functions and events show it."
---

# The grapple gun

The grapple gun is a hook thrower. Its magazine is its own round, `agh_gunhook_long`, and the hook it fires is a thrown hook's projectile from the moment it leaves the muzzle: found, followed and decided by the code of the thrown hook (`docs/thrown-hook.md`), with a rope of `agh_ropeLengthRound`, 100 m, and its rope is a rope as every other (`docs/placed-rope.md`), with source `gun`. What the gun adds is where the hook goes and its motor (GUN-01 to GUN-07, ITM-04, C9).

## The items

| Class | What it is |
|---|---|
| `agh_gun` | The gun, a weapon of the handgun slot, a child of the vanilla P07 pistol whose hand pose, firing animation and recoil it takes, with the mod's own model, `data/gun.p3d`, and picture, `data/ui/gear_gun_x_ca.paa` (`docs/assets.md`). One fire mode, `agh_single`, whose shot plays the sound set `agh_snd_gun`. Its magazine is `agh_gunhook_long`, which the Arsenal lists among its magazines, with release 0.1.0's hidden `agh_gunhook_short`, and no other; it never reloads by itself (`autoReload` 0), fits no muzzle device, and weighs 5 kg (mass 110). Display name "Grapple gun". |
| `agh_gunhook_long` | The gun's round (ITM-04), in `addons/items`: a magazine of one round, a child of the P07's pistol magazine, so the gun fires it as a pistol fires, with no throw, and the game's throwables never list it. It fires `agh_ammo_hook`, the thrown hook's projectile, has a rope of `agh_ropeLengthRound`, weighs 3 kg (mass 66), and shows the thrown hook's coiled model, `hook.p3d`, where it lies in the world. Display name "Grapple Gun Round (100 m)", short "Grapple 100 m"; picture `data/ui/gear_gunhook_long_ca.paa`, the bare hook with a tail of rope (`docs/assets.md`). `agh_gunhook_short` is the same round under the name release 0.1.0 gave it, hidden: it loads, fires and gives back `agh_gunhook_long` (`docs/placed-rope.md`, "The items and the actions"). |
| `agh_snd_gun` | The shot's sound set, a vanilla sample, heard to 50 m (SIG-01). |

The gun has no projectile, anchor or state of its own: the hook in flight is `agh_ammo_hook`, the thrown hook's projectile, and the rope a catch puts up is an `agh_anchor`. A grappling hook does not load into the gun, and the gun's round is not thrown or placed: the gun lists no grappling hook among its magazines, and no muzzle of the game's `Throw` lists the round.

## Loading

The gun is loaded by the game alone, and the mod has no part in it (ITM-04): in the inventory the player drags a round onto the gun, or onto its magazine slot, and the game loads it; or they press the game's reload key, and the game's own reload loads the next one, as for any handgun. A loaded round comes out of the gun into the inventory as any magazine does, a round again. Fired, the gun is empty until the player loads another round, and the trigger plays the gun's dry click. The model hides the grapnel in its muzzle while the gun is empty (`addons/gun/data/model.cfg`, source `isEmpty`).

## Firing

The gun fires its round as the P07 fires: the pistol's firing animation and recoil, no throw, and the hook leaves in the frame of the trigger or the next (GUN-01). `agh_fnc_thrown`, on the shooter's machine, then sets the hook out itself, so it goes where the crosshair is whatever way the gun's model points in that frame: along where the player looks, the crosshair at the centre of their view (`positionCameraToWorld`), or where an AI unit's eyes look, from 0.8 m before the eyes, at the launch speed setting `agh_gunSpeed`, 31.3 m/s by default (GUN-06). The hook flies with no air friction, so the setting decides how far it flies: at the default a shot at 45° comes down about 100 m away over flat ground, at 20 m/s about 42 m. The gun's `initSpeed` and the round's are the setting's default (`AGH_GUN_SPEED`), the speed the engine gives the hook in the frame before the mod sets it out. It must stay at 30 m/s or more: a magazine with less the game throws by hand and does not fire (`docs/grapple-round.md`, "Fired and not thrown"). Its rope reaches its length back from where it holds or lies, however far it flew (ROPE-02). It is decided as a thrown hook: the server notes the shot with the source `gun` (AUTH-03), the shooter's machine follows the hook to its first contact and reports it (`agh_fnc_hookContact`), and every machine with a player that sees it leave draws the bare hook, and the shooter's machine makes the game's rope behind it (ROPE-11, `docs/thrown-hook.md`, "The loose rope").

Its rope does not stop a hook in flight: the user's decision of 2026-12-20 (`human:casvanluijtelaar`, ROPE-11). A hook fired at nothing flies on as the shot takes it until it touches something, and its shooter's machine reports that contact as any other; one further from where it left than its rope is long holds or lies where it came down all the same, and its rope is laid from it back as far as it reaches, nothing of it left at the shooter (GUN-04, GUN-06). A hook that goes without touching anything, into water, out of the world, or at the end of its ammunition's 60 s, lands where it was last seen.

## The landing

The server decides the gun's hook as a thrown hook's, by the same code (PR-04, `docs/thrown-hook.md`, "The server's decision"). It puts the rope up with source `gun`, from the edge the hook holds on or from where it lies; the rope ties nobody, and the shooter walks to it and gets on as on any rope (GUN-02, PR-06). The rope stays up until it is retrieved, as every rope does.

## The motor

With the gun in hand, loaded or empty, climbing up and down any rope goes at the motor speed, `agh_speedMotor`, 1.0 m/s by default, with no load factor, and costs no stamina (GUN-07). It is not a faster climb hand over hand: the climber is in the motor's own pose, `agh_rope_motor`, the gun up in both hands, sat in the harness as a powered ascender's rider sits (`research/15-real-rope-positions.md`), the knees bent and the feet together either side of the rope below the seat, off the face, taking no step while the motor hauls them, and `agh_rope_swing_climb_gun`, the same pose, with no wall at the feet; both have a `stamina` value of 0 (`docs/climbing.md`, "Stamina and load", `docs/animations.md`). A climber too tired to climb by hand climbs up by motor. Drawing the main weapon, or any weapon other than the gun, goes back to the hand climb of CLB-04 in the next frame, and drawing the gun again gives the motor back. Released, the climber stops where they are and does not bob (M17-011).

## Sound

The shot plays `agh_snd_gun`, whose shader carries 50 m, and the hook's hit plays `agh_snd_cling` at 50 m by script (SIG-01). AI hear a shot by its ammunition's `audibleFire` scaled by the muzzle device, and scripted sounds not at all (`research/tests/ai-hearing`): the hook's `audibleFire` 1 is below the 6.5 mm round's under the vanilla suppressor, 40 × 0.04 = 1.6, and 4 with ACE's suppressors; the gun fits no muzzle device. The hook does no harm and its landing makes no AI take cover (`dangerRadiusHit` -1).

## State, functions and events

- On the anchor: `agh_source` `gun`, and the rope's state as every rope's (`docs/placed-rope.md`).
- `agh_decided` on the server for every landing, with the item `agh_gunhook_long`; `agh_item` on the gun's anchor and the missed hook's ground holder hold the round, which a retrieval and a pick-up give back (GUN-03, GUN-04, RET-01); `agh_soundPlayed` for the sounds; `agh_holderChanged` as for any rope.

## Not built yet

- The admin's switch for the gun and the `DISABLED` state with its hint: M08.
- The reload is the P07's magazine change, `GestureReloadPistol`; GUN-08's own reload, sticking the hook into the barrel, and a look of the round's own in the world, are DEF-14.
