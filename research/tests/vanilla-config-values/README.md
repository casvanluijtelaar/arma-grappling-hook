---
type: Research
title: "Engine test: vanilla config values for loudness, throwing and ground holders"
description: "Dumps from the running game the vanilla config values the research could only read in community copies: audibleFire of 40mm HE, 6.5 mm and 5.56 mm rounds and hand grenades, the suppressors' AmmoCoef, the Throw weapon, the UGL magazine well and the ground weapon holders."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
---

# Engine test: vanilla config values for loudness, throwing and ground holders

Settles the values in `research/08-engine-projectiles-and-sound.md`[^r08] marked `(unconfirmed)` because they come from community mod configs, not from the game: `audibleFire` of `G_40mm_HE`, `B_65x39_Caseless`, `B_556x45_Ball` and `GrenadeHand`; the `AmmoCoef` of the vanilla suppressors; the `Throw` weapon and its `ThrowMuzzle`; the throw speed (`initSpeed`) and `mass` of `HandGrenade`; the `UGL_40x36` magazine well; the ground weapon holder classes; and whether `scope = 2` items show in the Virtual Arsenal and in Eden's crate inventory.

## Record

- Game version (`productVersion`), branch, date, and every DLC the install has (the values can differ per loaded data, not per owned DLC).
- Mods: none, then `@aght_t08` (from `../hook-projectile/addons`) to also dump the test classes. Optionally a second run with CBA_A3 and ACE3 loaded, to see which values ACE changes.

## Setup

Any mission with the debug console enabled, singleplayer, for example an empty VR scenario from Eden.

## Steps

1. Start the mission. Open the debug console and run `[] execVM "dump.sqf";` with `dump.sqf` copied into the mission folder, or paste its contents and press Local Exec.
2. The script writes lines starting `AGHT_CFG` to the RPT and puts them on the clipboard.
3. Save the RPT lines next to this README as `result-<version>.txt` and fill in the table.
4. With `@aght_t08` loaded: open the Virtual Arsenal (Eden: Tools, or `["Open", true] spawn BIS_fnc_arsenal;`). Note whether the two `AGHT test hook` throwables show under Throwables, `AGHT_gun_A` and `AGHT_gun_B` under Handguns, and the `AGHT test 40mm hook` magazines in the magazine list of the MX 3GL. In Eden, place an ammo box, open Edit Inventory (the "Equipment Storage" attribute) and note whether the same items can be added.

## Expected

Every class is found (`MISSING` lines only for classes that do not exist in this version; the CBA magazine wells exist only with CBA loaded).

## Result

(blank until run)

| Field | Value |
|---|---|
| Date | |
| Game version | |
| Mods | |
| G_40mm_HE audibleFire / visibleFire / simulation | |
| B_65x39_Caseless audibleFire | |
| B_556x45_Ball audibleFire | |
| GrenadeHand audibleFire / simulation / explosionTime | |
| muzzle_snds_H AmmoCoef audibleFire / audibleFireTime | |
| muzzle_snds_M AmmoCoef audibleFire | |
| HandGrenade initSpeed / mass | |
| Throw >> ThrowMuzzle reloadTime / magazineReloadTime / autoReload | |
| UGL_40x36 entries | |
| Holder classes present / scope / forceSupply | |
| Arsenal: throwables / handguns / 40mm listed | |
| Eden crate inventory: items listed | |
| Notes | |

[^r08]: research/08-engine-projectiles-and-sound.md
