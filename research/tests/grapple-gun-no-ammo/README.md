---
type: Research
title: "Engine test: a grapple gun that uses no ammunition"
description: "Compares a one-round magazine refilled by setAmmo with a magazine-less weapon fired by script, for a gun that holds one hook and cannot fire while it is out."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
---

# Engine test: a grapple gun that uses no ammunition

Settles the claims in `research/08-engine-projectiles-and-sound.md`[^r08] marked `(unconfirmed)` for ITM-04, GUN-01, GUN-04 and US-028.

## What it checks

Approach A, `AGHT_gun_A`: a magazine `AGHT_mag_gunhook` of one round, `deleteIfEmpty = 0`, weapon `autoReload = 0`. The engine fires the round; script sets the ammo back to 1 with `setAmmo` when the hook is back.

1. After the shot the empty magazine stays in the gun (`handgunMagazine` still lists it, `weaponState` ammo 0).
2. Pulling the trigger while empty fires nothing and plays only the dry click.
3. The reload key does nothing (no other magazine), and no `Reloaded` event fires.
4. `setAmmo` back to 1 makes the gun fire again, with no reload animation.
5. Whether the player can drag the empty magazine out in the inventory screen, drop it, or put it in a crate; what `Put` and `Take` report.
6. Whether a second `AGHT_mag_gunhook` in the vest is loaded by the reload key while the hook is out (it would let the gun fire twice).

Approach B, `AGHT_gun_B`: the weapon lists no magazine. A `defaultAction` user action handler creates the hook projectile by script.

7. The player can raise and aim a weapon with no magazine.
8. `addUserActionEventHandler ["defaultAction", "Activate", ...]` fires when the trigger is pulled on an empty weapon.
9. A projectile made with `createVehicle` from the ammo class flies with `setVelocity`, keeps gravity, and raises `HitPart`. What `getShotParents` and `getShotInfo` say about it.
10. On a dedicated server, whether a second client sees the scripted hook fly.

## Record

- Game version (`productVersion`), branch, date.
- Mods: `@aght_t08` (from `../hook-projectile/addons`). Repeat once with CBA_A3 and ACE3 (versions).
- Setup: singleplayer for 1 to 9; dedicated server with two clients for 10.

## Setup

1. Pack and load `@aght_t08` as `../hook-projectile/README.md` describes.
2. In Eden on VR, place a playable BLUFOR rifleman with a vest, and a second playable rifleman 10 m away. Save as `aght_gun_noammo.VR` and copy `mission/` into the mission folder.

## Steps

1. Start as the first rifleman. The mission gives `AGHT_gun_A` loaded. Fire once at a wall. Within the 5 s the hook is out, pull the trigger twice and press reload once.
2. After the `refilledA` line, fire again.
3. Fire once more, then open the inventory and try to drag the magazine out of the gun, drop it on the ground, and put it back.
4. In the debug console run `player addMagazine "AGHT_mag_gunhook";`, fire, and press reload while the hook is out.
5. Run `[] call AGHT_fnc_equipB;`. Raise the weapon, fire at a wall, pull the trigger again within 5 s, then fire after `B hook back`.
6. Dedicated server: repeat step 5 while the second client watches.
7. Read RPT lines starting `AGHT_GUN`.

## Expected

- A: 1 to 4 hold; 5 shows the magazine can be taken out (a weakness to note); 6 shows the second magazine is loaded (a weakness to note).
- B: 7 and 8 hold; 9 shows `HitPart`; `getShotParents` is `[objNull, objNull]` unless set with `setShotParents` on the server; 10 is the open point.

## Result

(blank until run)

| Field | Value |
|---|---|
| Date | |
| Game version | |
| Mods | |
| A1 empty magazine stays | |
| A2 dry click only | |
| A3 reload key with no spare | |
| A4 setAmmo refill fires again | |
| A5 magazine can be removed / dropped / stored | |
| A6 spare magazine loads while hook out | |
| B7 empty weapon raised and aimed | |
| B8 defaultAction fires on empty weapon | |
| B9 scripted projectile flies, HitPart, parents, info | |
| B10 remote client sees scripted hook | |
| With ACE: differences | |
| Notes | |

[^r08]: research/08-engine-projectiles-and-sound.md
