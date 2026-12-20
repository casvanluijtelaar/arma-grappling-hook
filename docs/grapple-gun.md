---
type: Documentation
title: The grapple gun
description: "How the grapple gun is loaded with its own gun hooks and fires them, how a catch ties its shooter to the rope on foot and how a holder on foot is held back and caught, how its motor climbs any rope, how loud it is, and which state, functions and events show it."
---

# The grapple gun

The grapple gun is a hook thrower. Its magazines are its own gun hooks, `agh_gunhook_short` and `agh_gunhook_long`, and a hook it fires is a thrown hook's projectile from the moment it leaves the muzzle: found, followed and decided by the code of the thrown hook (`docs/thrown-hook.md`), at the rope length of its version, and its rope, once it catches, is a rope as every other (`docs/placed-rope.md`), with source `gun`. What the gun adds is where the hook goes, the shooter tied to the rope on foot at a catch, and its motor (GUN-01 to GUN-07, ITM-04, C9).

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

The gun fires a gun hook as the P07 fires: the pistol's firing animation and recoil, no throw, and the hook leaves in the frame of the trigger or the next (GUN-01; `backend/gun/GUN-01-firing-plays-no-throw-and-the-hook-leaves-at-the-trigger`). `agh_fnc_thrown`, on the shooter's machine, then sets the hook out itself, so it goes where the crosshair is whatever way the gun's model points in that frame: along where the player looks, the crosshair at the centre of their view (`positionCameraToWorld`), or where an AI unit's eyes look, from 0.8 m before the eyes, at the gun's speed, 80 m/s (`AGH_GUN_SPEED`), whichever hook. From there it is a thrown hook: the server notes the shot with the source `gun` (AUTH-03), the shooter's machine follows the hook to its first contact and reports it (`agh_fnc_hookContact`), and every machine with a player that sees it leave draws the bare hook and its loose rope behind it (ROPE-11, `docs/thrown-hook.md`, "The loose rope").

A hook that goes further from where it left than its rope is long without touching anything has run out of rope: its shooter's machine reports it 0.1 m past the rope's length along the way it went, the server finds that beyond reach, a miss with `outOfReach`, and the hook falls from there and lies with its rope (GUN-04, GUN-06).

## A catch: tied on foot

The server decides the gun's hook as a thrown hook's (PR-04, `agh_fnc_landingDecide`). On a catch it puts the rope up with source `gun`, plays the catch sound, and in the same step makes the shooter the rope's holder on foot, tied at the rope's whole length, its loose end clipped to the hip (`spec/04-functional-requirements.md`, section 1, "The length on foot"), if the shooter is alive, awake, on foot and not on a rope; otherwise the rope stays up free. It answers the shooter's machine `onFoot`, which starts the hold on foot (`agh_fnc_footStart`). The rope stays up until it is retrieved, as every rope does.

## On foot

A holder on foot is `ON_FOOT` (`agh_climbState`), and the public `agh_onFoot` on the anchor says the rope's holder holds it on foot, so other machines draw the rope to their hip and offer nobody the rope (GUN-05, PR-06). The game's own movement moves them, the gun in hand or any other weapon; one EachFrame handler on their machine (`agh_fnc_footFrame`) watches the distance from the rope's top to their hip (C19):

- **Held back.** Where the distance reaches the length on foot the rope is taut: the part of their movement that would take the hip further out is taken away, and they are put back onto the length in the same frame, so they stop as at a wall, within 0.1 m, and do not bounce. Movement across the ground goes on, and none is turned upward.
- **A fall caught.** They are off the ground when no surface lies within 0.3 m below their feet but the rope itself, the ray looking past up to 16 of the rope's segments, which run down the same line (M17-003). With the rope taut, one off the ground who falls faster than 2 m/s (`AGH_CATCH_SPEED`), or who stays off the ground for 0.25 s (`AGH_CATCH_AIR`), held up by the rope, is caught: their machine asks the server (`agh_fnc_srvCaught`), and they hang on the rope at that length, `AT_END`, with the speed they fell at, unhurt (section 1 of `spec/04-functional-requirements.md`, "A fall caught on foot"). A step off a balcony is caught within 0.2 s of leaving it.
- **At the wall** (`agh_fnc_footAtWall`): in reach of the rope, facing the face it hangs down, at the foot of a wall or at the edge of a balcony or a ledge. There climb up, and at an edge climb down too, and "Get on rope" take them onto the rope at the length above their hip.
- **Freed.** A vehicle, unconsciousness, death, a disconnect and letting go end the hold, and the server frees the rope, which stays up (PR-09, MP-02).

The server keeps the length on foot, which it set, on the anchor in its own `agh_foot_len`, not shared, and checks a caught fall against it: the shared height of the rope (`agh_rope_above`) is the holder's to write, so a length any client sends is held to what the server gave (AUTH-03, AUTH-06).

A climber whose feet come down on solid ground goes on foot the same way, on every rope (CLB-16, `docs/climbing.md`, "Ground under the feet").

## The motor

With the gun in hand, loaded or empty, climbing up and down any rope goes at the motor speed, `agh_speedMotor`, 1.0 m/s by default, with no load factor, and costs no stamina, by the climb's own states whose `stamina` value is 0 (GUN-07, `docs/climbing.md`, "Stamina and load", `docs/animations.md`). A climber too tired to climb by hand climbs up by motor. With another weapon in hand the climb is as CLB-04 says. The motor starts and stops as the gun comes into and leaves the hand.

## Sound

The shot plays `agh_snd_gun`, whose shader carries 50 m, and the catch and the miss play `agh_snd_catch` and `agh_snd_miss` at 50 m by script (SIG-01). AI hear a shot by its ammunition's `audibleFire` scaled by the muzzle device, and scripted sounds not at all (`research/tests/ai-hearing`): the hook's `audibleFire` 1 is below the 6.5 mm round's under the vanilla suppressor, 40 × 0.04 = 1.6, and 4 with ACE's suppressors; the gun fits no muzzle device. The hook does no harm and its landing makes no AI take cover (`dangerRadiusHit` -1).

## State, functions and events

- On the anchor: `agh_source` `gun`, and the rope's state as every rope's (`docs/placed-rope.md`); `agh_onFoot`, public, while its holder holds it on foot; `agh_foot_len` on the server alone.
- On the holder: `agh_onRope` names the anchor, `agh_climbState` `ON_FOOT`.
- `agh_decided` on the server for every catch and miss, with the hook's item, `agh_gunhook_short` or `agh_gunhook_long`; `agh_item` on the gun's anchor and the missed hook's ground holder hold the gun hook fired, which a retrieval and a pick-up give back (GUN-03, GUN-04, RET-01); `agh_soundPlayed` for the sounds; `agh_holderChanged` as for any rope; `agh_onFootEnd` on the holder's machine, `[unit, anchor, reason]`, when the hold on foot ends.
- The client-to-server `agh_fnc_srvCaught` and `agh_fnc_srvOnFoot` (`addons/main/cfgremoteexec.hpp`).

## Not built yet

- The admin's switch for the gun and the `DISABLED` state with its hint: M08.
- The reload is the P07's magazine change, `GestureReloadPistol`; GUN-08's own reload, sticking the hook into the barrel, and a look of the gun hook's own in the world, are DEF-14.
