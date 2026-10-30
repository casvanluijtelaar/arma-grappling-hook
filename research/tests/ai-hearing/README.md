---
type: Research
title: "Engine test: what AI hear from scripted sounds, quiet shots and hook impacts"
description: "Measures whether say3D and playSound3D alert AI at all, and how AI at 10 to 80 m react to a hook fired with audibleFire 0.5, 2 and 8, to suppressed and unsuppressed 6.5 mm shots, and to a hook impact with dangerRadiusHit."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
---

# Engine test: what AI hear from scripted sounds, quiet shots and hook impacts

Settles the claims in `research/08-engine-projectiles-and-sound.md`[^r08] marked `(unconfirmed)` for SIG-01, FB-02 and US-013:

1. `say3D` and `playSound3D` are heard by players but do not raise an AI's `knowsAbout` or change its behaviour.
2. AI hear a shot by the ammo's `audibleFire`, scaled by the suppressor's `AmmoCoef`, not by the sound file.
3. A hook with `audibleFire` below a suppressed rifle's effective value is noticed at a shorter distance than the suppressed rifle.
4. A hook landing near AI alerts them through `dangerRadiusHit`; with `dangerRadiusHit = -1` and `hit = 0`, the derived radius is near zero.
5. `FiredNear` fires on AI within about 69 m, the limit the wiki gives.

## Record

- Game version (`productVersion`), branch, date, AI skill setting of the profile (or `skill` of the spawned units, default).
- Mods: `@aght_t08` (from `../hook-projectile/addons`). Repeat once with ACE3 and once with an AI mod in common use (LAMBS Danger, version), since both change AI reactions.
- Setup: singleplayer (the AI are local to the player's machine).

## Setup

1. Pack and load `@aght_t08` as `../hook-projectile/README.md` describes.
2. In Eden on VR, place a playable BLUFOR rifleman facing north. Place a solid wall 3 m north of him that blocks line of sight, for example three stacked rows of `Land_VR_Block_04_F` or a row of `Land_Mil_WallBig_4m_F` two high, at least 20 m wide. Save as `aght_ai_hearing.VR`, copy `mission/` into the mission folder.
3. The mission spawns four OPFOR riflemen 10, 20, 40 and 80 m north of the player, beyond the wall, facing north (away), held in place but free to turn.

## Steps

Before each stimulus run `[] call AGHT_fnc_reset;` in the debug console and wait until every sample line shows `SAFE`. Crouch behind the wall for every stimulus.

1. `["say3D"] call AGHT_fnc_stim;`
2. `["say3DObject"] call AGHT_fnc_stim;`
3. `["playSound3D"] call AGHT_fnc_stim;`
4. Fire one `AGHT test 40mm hook (af 0.5)` straight up from the 3GL. Then `(af 2)`, then `(af 8)`, each after a reset.
5. Fire one 6.5 mm round into the ground at your feet with the suppressor on. Reset, remove the suppressor (`player removePrimaryWeaponItem "muzzle_snds_H";`), fire one round.
6. Put the suppressor back. Lob one `AGHT test 40mm hook (af 0.5)` so it lands about 5 m behind the 20 m rifleman, then one `(danger 10)` the same way.
7. Read RPT lines starting `AGHT_HEAR`.

## Expected

- 1 to 3: `knowsAbout` stays 0 and behaviour stays `SAFE` at every distance.
- 4: the distance at which behaviour changes grows with `audibleFire`.
- 5: the suppressed shot alerts fewer of the four than the unsuppressed one.
- 6: the `danger 10` hook alerts the 20 m rifleman, the `af 0.5` hook with `dangerRadiusHit = -1` does not.
- `FIREDNEAR` lines appear for the 10, 20 and 40 m riflemen and not for the 80 m one.

## Result

(blank until run)

| Field | Value |
|---|---|
| Date | |
| Game version | |
| Mods | |
| say3D (unit): knowsAbout / behaviour per distance | |
| say3D (object): per distance | |
| playSound3D: per distance | |
| Hook af 0.5 / 2 / 8: per distance | |
| 6.5 mm suppressed / unsuppressed: per distance | |
| Impact near AI, danger -1 / danger 10 | |
| FiredNear distances seen | |
| With ACE / LAMBS: differences | |
| Notes | |

[^r08]: research/08-engine-projectiles-and-sound.md
