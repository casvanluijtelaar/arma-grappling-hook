---
type: Research
title: "Engine test: weapons while held on a rope"
description: "Checks handgun selection, holstering and firing a pistol while held on a rope, and the weapon flags of the ladder animation states."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng05, resource: "research/05-engine-player-on-rope.md", read: 2026-10-31 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: weapons while held on a rope

Settles open claims in `research/05-engine-player-on-rope.md`[^eng05] for CLB-03 and CLB-09: whether `selectWeapon` on the handgun puts the rifle on the back while the player is attached, what the vanilla ladder states do with a selected pistol, whether a pistol can be aimed and fired from the standing pistol state while attached, whether `action ["SwitchWeapon", unit, unit, 299]` puts every weapon away (the index ACE3 uses), and whether `selectWeapon` brings the rifle back after detaching. Also dumps the weapon flags of the candidate animation states.

## Record

- Game version (logged), date.
- Mods: none.
- Setup: singleplayer.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer with a `B_Soldier_F` (MX rifle and P07 pistol); its `init.sqf` runs `weapons.sqf` at mission start and ends the run.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test weapons-on-rope -Setup sp -Mods @()
```

The player is lifted 3 m and held on a helper; the script logs the weapon state after each step. At step 3 it fires the pistol once with `forceWeaponFire`, in place of the player pulling the trigger, and logs the ammunition before and after. Whether aiming and the sights work, and what shows on the back, are the user's in-game checks, done in a manual run:

```
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test weapons-on-rope -Setup sp -Mods @() -Manual"
```

`manual.sqf` puts a target 20 m ahead and gives the player scroll actions that hang them 3 m up on a hidden helper with the pistol or the rifle in a standing state, or with the pistol in `LadderCivilStatic`. Once held, the scroll menu is not available, so the other hangs and the way down are debug-console lines (Local Exec):

```
[primaryWeapon player, "AmovPercMstpSrasWrflDnon"] spawn AGHT_fnc_wpnHang;
[handgunWeapon player, "LadderCivilStatic"] spawn AGHT_fnc_wpnHang;
[] call AGHT_fnc_wpnOff;
player switchCamera "EXTERNAL";
```

## Expected

- Step 1: pistol in hand, rifle on back.
- Step 4: no weapon in hand (`currentWeapon` empty), per ACE3's use of index 299.
- Step 5: rifle in hand.
- Unknown: steps 2 and 3, and the config flags.

## Result

| Step | In hands | On back | Can aim / fire |
|---|---|---|---|
| 1 selectWeapon handgun | P07 (`currentWeapon hgun_P07_F`, standing pistol state) | rifle still carried (`primaryWeapon` set); how it shows is the user's check | not tried |
| 2 LadderCivilStatic | P07 stays the current weapon | as step 1 | not tried |
| 3 AmovPercMstpSrasWpstDnon attached | P07 | as step 1 | fires: one scripted shot took the magazine from 16 to 15 rounds while attached. Aiming and sights: user's check |
| 4 SwitchWeapon 299 | nothing (`currentWeapon` empty, unarmed state) | rifle and pistol still carried | — |
| 5 detach, selectWeapon rifle | MX rifle | — | not tried |

Config flags: the six ladder states (`LadderCivil*`, `LadderRifle*`) all have `disableWeapons` 1, `disableWeaponsLong` 1, `showHandGun` 0, `showWeaponAim` 1, `enableOptics` 0, `canPullTrigger` 1, empty `weaponIK` and `stamina` 1. `AmovPercMstpSrasWpstDnon` has `disableWeapons` 0, `showHandGun` 1, `enableOptics` 2, `canPullTrigger` 1. `AmovPercMstpSnonWnonDnon` has `disableWeaponsLong` 1, `enableOptics` -1, `canPullTrigger` 0.

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-10-31

### Manual run: aiming and firing while held

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC, with the manual run above: held 3 m up by `attachTo` a hidden helper, a target 20 m ahead. The quotes are theirs. The run's log lines are in [manual-2026-11-01.txt](manual-2026-11-01.txt).

| Held with | Aim and sights | Fire, reload | Looks |
|---|---|---|---|
| P07, `AmovPercMstpSrasWpstDnon` | "I cannot aim. When not ADS, I can aim up and down. When ADS I cannot aim at all"; "I cannot turn at all" | "firing works, I cannot reload" | "looks like standing still aimed. Gun doesn't move, but crosshairs do" |
| MX rifle, `AmovPercMstpSrasWrflDnon` | "exact same as previous one, just with a rifle" | as the pistol | as the pistol |
| P07 selected, `LadderCivilStatic` | "in ladder animation, no pistol selected, can't aim"; the game still logs `currentWeapon` `hgun_P07_F` | "firing does nothing, I can throw a grenade though" | where the weapons show was not asked about |

While held in any of the three states, the scroll menu is not available. Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-11-01 · Setup: singleplayer.

[^eng05]: research/05-engine-player-on-rope.md
[^r14]: research/14-test-automation.md
