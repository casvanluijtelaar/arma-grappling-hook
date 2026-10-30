---
type: Research
title: "Engine test: stamina while held on a rope"
description: "Reads the vanilla stamina values of the sprint, stand and ladder states and measures drain and recovery for a player held on a rope, with and without ACE fatigue."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng05, resource: "research/05-engine-player-on-rope.md", read: 2026-10-31 }
---

# Engine test: stamina while held on a rope

Settles open claims in `research/05-engine-player-on-rope.md`[^eng05] for CLB-04: the vanilla `stamina` value of the sprint, run, stand and ladder states (the wiki explains the parameter but lists no values), the stamina pool parameters, whether the engine applies an animation state's `stamina` value to a unit held by `attachTo`, and how getStamina moves while sprinting and standing on the ground, to give the numbers that "drains as sprinting" and "recovers as standing still" mean. With ACE3 loaded, it also logs ACE advanced fatigue's reserves.

## Record

- Game version (logged), date.
- Mods: none; then a second run with CBA_A3 and ACE3 (versions), ACE advanced fatigue enabled.
- Setup: singleplayer.

## Setup

1. In Eden, VR map, one playable `B_Soldier_F` with its default loadout, debug console enabled. Copy `stamina.sqf` into the mission folder.

## Steps

1. Run `[] execVM "stamina.sqf";`.
2. Phase 1 (hint): sprint on the ground for 20 s. Phase 2: stand still 20 s. Phases 3 and 4 run by themselves with the player held 2 m up.
3. Collect the `AGHT_STAM` lines next to this README as `result-<version>[-ace].txt`.
4. Work out from the log: stamina lost per second while sprinting, gained per second while standing, and the change per second in phases 3 and 4.

## Expected

- `staminaDuration` 60, `staminaRestoration` 30, `staminaCooldown` 10 (CfgMovesFatigue wiki page).
- Sprint drains about 1 stamina-second per second times the sprint state's `stamina` magnitude; standing regenerates (wiki: Arma 3 Stamina).
- Unknown: the per-state values, and whether phases 3 and 4 follow the ladder states' values while attached.
- With ACE: `isStaminaEnabled` false (ACE turns vanilla stamina off) and the ACE reserves move instead.

## Result

(blank until run)

| Check | Vanilla | ACE |
|---|---|---|
| Sprint state `stamina` value | | |
| Stand state `stamina` value | | |
| Ladder states `stamina` values | | |
| Stamina change/s sprinting | | |
| Stamina change/s standing | | |
| Change/s attached, UpLoop | | |
| Change/s attached, Static | | |

Game version: · Mods: · Date:

[^eng05]: research/05-engine-player-on-rope.md
