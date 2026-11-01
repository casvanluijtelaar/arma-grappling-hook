---
type: Research
title: "Engine test: stamina while held on a rope"
description: "Reads the vanilla stamina values of the sprint, stand and ladder states and measures drain and recovery for a player held on a rope, with and without ACE fatigue."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng05, resource: "research/05-engine-player-on-rope.md", read: 2026-10-31 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: stamina while held on a rope

Settles open claims in `research/05-engine-player-on-rope.md`[^eng05] for CLB-04: the vanilla `stamina` value of the sprint, run, stand and ladder states (the wiki explains the parameter but lists no values), the stamina pool parameters, whether the engine applies an animation state's `stamina` value to a unit held by `attachTo`, and how getStamina moves while sprinting and standing on the ground, to give the numbers that "drains as sprinting" and "recovers as standing still" mean. With ACE3 loaded, it also logs ACE advanced fatigue's reserves.

## Record

- Game version (logged), date.
- Mods: none; then a second run with CBA_A3 and ACE3 (versions), ACE advanced fatigue enabled.
- Setup: singleplayer.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer on VR with a `B_Soldier_F` in its default loadout; its `init.sqf` runs `stamina.sqf` at mission start and ends the run.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test stamina-on-rope -Setup sp -Mods @()
powershell -File research/tests/run-test.ps1 -Test stamina-on-rope -Setup sp -Mods cba,ace
```

1. Phase 1: sprint on the ground for 20 s. In place of the player holding Shift and W, the sprint state `AmovPercMevaSrasWrflDf` is played again every frame it is not current; the stamina system reads the animation state, which is what the test measures.
2. Phase 2: stand for 20 s (`AmovPercMstpSrasWrflDnon`).
3. Stamina is set to 5, the player is attached 2 m up, and held 25 s in `LadderCivilUpLoop` (phase 3), then 25 s in `LadderCivilStatic` (phase 4).

Every second the script logs `getStamina`, `getFatigue`, `load`, the animation state, `isStaminaEnabled` and, with ACE, the advanced fatigue reserves.

## Expected

- `staminaDuration` 60, `staminaRestoration` 30, `staminaCooldown` 10 (CfgMovesFatigue wiki page).
- Sprint drains about 1 stamina-second per second times the sprint state's `stamina` magnitude; standing regenerates (wiki: Arma 3 Stamina).
- Unknown: the per-state values, and whether phases 3 and 4 follow the ladder states' values while attached.
- With ACE: `isStaminaEnabled` false (ACE turns vanilla stamina off) and the ACE reserves move instead.

## Result

| Check | Vanilla | ACE |
|---|---|---|
| Sprint state `stamina` value | -1 (`AmovPercMevaSrasWrflDf`); run `AmovPercMrunSrasWrflDf` -0.1 | same |
| Stand state `stamina` value | 1 | same |
| Ladder states `stamina` values | 1 (`LadderCivilUpLoop`, `LadderCivilDownLoop`, `LadderCivilStatic`, `LadderRifleUpLoop`, `LadderRifleStatic`) | same |
| Stamina change/s sprinting | -1.00 (30.80 to 11.71 in 19.1 s) | `getStamina` stays 60; ACE `ae2Reserve` -16.1/s |
| Stamina change/s standing | +1.09 | `ae2Reserve` +6.05/s |
| Change/s attached, UpLoop | +1.09 (6.08 to 31.27 in 23.1 s) | `ae2Reserve` +6.04/s |
| Change/s attached, Static | full when the phase began (31.68); no rate | `ae2Reserve` +5.8/s until full (84000) |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none; then CBA_A3 (450814997) and ACE3 (463939057) with ACE's default settings · Date: 2026-10-31

Notes:

- `CfgMovesFatigue`: `staminaDuration` 60, `staminaRestoration` 30, `staminaCooldown` 10, as the wiki says. `maxSoldierLoad` 1000.
- The stamina pool with the default loadout (`load` 0.472) tops out at 31.68 = 60 × (1 − 0.472).
- A unit held by `attachTo` in a ladder state regains stamina at the same rate as standing on the ground: the engine applies the state's `stamina` value while attached.
- With ACE, `isStaminaEnabled` is false and `getStamina` stays 60; the advanced fatigue reserves move instead. `ae1Reserve` moved by less than 0.01 % in every phase.
- A first run replayed the sprint only every 0.25 s, so one sample in three was standing, and read `CfgMovesFatigue` from the wrong path; it is not counted.

[^eng05]: research/05-engine-player-on-rope.md
[^r14]: research/14-test-automation.md
