---
type: Research
title: "Engine test: weapons while held on a rope"
description: "Checks handgun selection, holstering and firing a pistol while held on a rope, and the weapon flags of the ladder animation states."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng05, resource: "research/05-engine-player-on-rope.md", read: 2026-10-31 }
---

# Engine test: weapons while held on a rope

Settles open claims in `research/05-engine-player-on-rope.md`[^eng05] for CLB-03 and CLB-09: whether `selectWeapon` on the handgun puts the rifle on the back while the player is attached, what the vanilla ladder states do with a selected pistol, whether a pistol can be aimed and fired from the standing pistol state while attached, whether `action ["SwitchWeapon", unit, unit, 299]` puts every weapon away (the index ACE3 uses), and whether `selectWeapon` brings the rifle back after detaching. Also dumps the weapon flags of the candidate animation states.

## Record

- Game version (logged), date.
- Mods: none.
- Setup: singleplayer.

## Setup

1. In Eden, VR map, one playable `B_Soldier_F` (rifle and P07 pistol), debug console enabled. Place a target 20 m ahead. Copy `weapons.sqf` into the mission folder.

## Steps

1. Run `[] execVM "weapons.sqf";`. The player is lifted 3 m and held. Hints name each step.
2. At step 3 (15 s), aim and fire the pistol at the target. Note whether aiming works, whether the sights work, and whether shots go where aimed.
3. Note at each step what is in the player's hands and on the back.
4. Collect the `AGHT_WPN` lines next to this README as `result-<version>.txt`.

## Expected

- Step 1: pistol in hand, rifle on back.
- Step 4: no weapon in hand (`currentWeapon` empty), per ACE3's use of index 299.
- Step 5: rifle in hand.
- Unknown: steps 2 and 3, and the config flags.

## Result

(blank until run)

| Step | In hands | On back | Can aim / fire |
|---|---|---|---|
| 1 selectWeapon handgun | | | |
| 2 LadderCivilStatic | | | |
| 3 AmovPercMstpSrasWpstDnon attached | | | |
| 4 SwitchWeapon 299 | | | |
| 5 detach, selectWeapon rifle | | | |

Config flags: see result file.

Game version: · Mods: · Date:

[^eng05]: research/05-engine-player-on-rope.md
