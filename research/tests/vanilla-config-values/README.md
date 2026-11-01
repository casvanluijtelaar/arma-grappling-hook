---
type: Research
title: "Engine test: vanilla config values for loudness, throwing and ground holders"
description: "Dumps from the running game the vanilla config values the research could only read in community copies: audibleFire of 40mm HE, 6.5 mm and 5.56 mm rounds and hand grenades, the suppressors' AmmoCoef, the Throw weapon, the UGL magazine well and the ground weapon holders."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: vanilla config values for loudness, throwing and ground holders

Settles the values in `research/08-engine-projectiles-and-sound.md`[^r08] marked `(unconfirmed)` because they come from community mod configs, not from the game: `audibleFire` of `G_40mm_HE`, `B_65x39_Caseless`, `B_556x45_Ball` and `GrenadeHand`; the `AmmoCoef` of the vanilla suppressors; the `Throw` weapon and its `ThrowMuzzle`; the throw speed (`initSpeed`) and `mass` of `HandGrenade`; the `UGL_40x36` magazine well; the ground weapon holder classes; and whether `scope = 2` items show in the Virtual Arsenal and in Eden's crate inventory.

## Record

- Game version (`productVersion`), branch, date, and every DLC the install has (the values can differ per loaded data, not per owned DLC).
- Mods: none, then `@aght_t08` (from `../hook-projectile/addons`) to also dump the test classes. Optionally a second run with CBA_A3 and ACE3 loaded, to see which values ACE changes.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer; its `init.sqf` runs `dump.sqf` at mission start and ends the run. The Arsenal and Eden crate checks need the `@aght_t08` test addon built from `../hook-projectile/addons` and a person looking at the screen.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test vanilla-config-values -Setup sp -Mods @()
powershell -File research/tests/run-test.ps1 -Test vanilla-config-values -Setup sp -Mods cba,ace
```

The `AGHT_CFG` lines (about 10,500 without mods, 14,900 with CBA and ACE) are in `result.txt` in the run folder under `%TEMP%`.

With `@aght_t08` loaded, by hand: open the Virtual Arsenal (Eden: Tools, or `["Open", true] spawn BIS_fnc_arsenal;`). Note whether the two `AGHT test hook` throwables show under Throwables, `AGHT_gun_A` and `AGHT_gun_B` under Handguns, and the `AGHT test 40mm hook` magazines in the magazine list of the MX 3GL. In Eden, place an ammo box, open Edit Inventory (the "Equipment Storage" attribute) and note whether the same items can be added.

## Expected

Every class is found (`MISSING` lines only for classes that do not exist in this version; the CBA magazine wells exist only with CBA loaded).

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64. Data loaded: Apex, Art of War, Contact, Helicopters, Jets, Karts, Laws of War, Malden, Marksmen, Tac-Ops, Tanks, Zeus; creator DLC Global Mobilization and S.O.G. Prairie Fire installed |
| Mods | none; then CBA_A3 (450814997) and ACE3 (463939057). `@aght_t08` not loaded |
| G_40mm_HE audibleFire / visibleFire / simulation | 30 / 1 / `shotShell` |
| B_65x39_Caseless audibleFire | 40 |
| B_556x45_Ball audibleFire | 35 |
| GrenadeHand audibleFire / simulation / explosionTime | 0.05 / `shotGrenade` / 5 |
| muzzle_snds_H AmmoCoef audibleFire / audibleFireTime | 0.04 / 0.5 (ACE: audibleFire 0.1) |
| muzzle_snds_M AmmoCoef audibleFire | 0.04 (ACE: 0.1). `muzzle_snds_L` 0.03, `muzzle_snds_B` 0.04 (ACE: both 0.1) |
| HandGrenade initSpeed / mass | 18 / 10 |
| Throw >> ThrowMuzzle reloadTime / magazineReloadTime / autoReload | 0 / 2.5 / 1 |
| UGL_40x36 entries | `BI_Magazines`: `1Rnd_HE_Grenade_shell`, the white, green, red, yellow and CIR `UGL_Flare*_F` rounds, the white, green, red and yellow `UGL_Flare*_Illumination_F` rounds, and the seven `1Rnd_Smoke*_Grenade_shell` rounds. ACE adds `ace_grenades` (four `ACE_40mm_Flare_*`) and `ace_huntir` (`ACE_HuntIR_M203`) |
| Holder classes present / scope / forceSupply | all four present, `scope` 1; `forceSupply` 1 on `GroundWeaponHolder` and `WeaponHolderSimulated`, 0 on their `_Scripted` forms |
| Arsenal: throwables / handguns / 40mm listed | yes: see the manual run below |
| Eden crate inventory: items listed | yes: see the manual run below |
| Notes | `CBA_40mm_M203` and `CBA_40mm_EGLM` exist only with CBA loaded; with ACE, `CBA_40mm_M203` holds `BI_grenades` (the vanilla HE and smoke rounds), `ace_grenades` and `ace_huntir`, and `CBA_40mm_EGLM` holds `ace_missile_clgp` (`ACE_40mm_Pike`). Of the values in this table, ACE changes only the suppressors' `AmmoCoef >> audibleFire`. |


### Manual run: the Arsenal

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC, with `run-test.ps1 -Test vanilla-config-values -Setup sp -Mods hook-projectile/aght_t08 -Manual`, which gives the scroll action "Open the Virtual Arsenal" instead of running `dump.sqf`. The user looked for the two test hooks among the throwables, `AGHT_gun_A` and `AGHT_gun_B` among the handguns, and the test 40mm hooks among the MX 3GL's magazines: "everything is there, ammos, grenades, guns". The throwables and magazines are in the boxes on the right of the Arsenal screen.

Game version: 2.22.154089 Stable, Windows x64 · Mods: `@aght_t08` built by HEMTT · Date: 2026-11-01 · Setup: singleplayer.

In Eden (the game started by hand with `@aght_t08`, VR), the user placed an ammo box and opened its Equipment Storage attribute: the two test hooks, `AGHT_gun_A`, `AGHT_gun_B` and the test 40mm hooks are "listed and can be added". Observed by human:casvanluijtelaar, 2026-11-01.

[^r08]: research/08-engine-projectiles-and-sound.md
[^r14]: research/14-test-automation.md
