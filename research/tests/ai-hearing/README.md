---
type: Research
title: "Engine test: what AI hear from scripted sounds, quiet shots and hook impacts"
description: "Measures whether say3D and playSound3D alert AI at all, and how AI at 10 to 80 m react to a hook fired with audibleFire 0.5, 2 and 8, to suppressed and unsuppressed 6.5 mm shots, and to a hook impact with dangerRadiusHit."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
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

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer on VR with the `@aght_t08` addon, which the runner builds with HEMTT (`-Mods hook-projectile/aght_t08`). The mission is `mission/`; when the runner's files are in it, `init.sqf` starts `mission/drive.sqf`, which does the steps below. Without them the mission runs by hand as before: build a wall in Eden 3 m north of the player and run the steps from the debug console.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test ai-hearing -Setup sp -Mods hook-projectile/aght_t08 -CeilingSec 900
```

`drive.sqf`:

1. Builds the wall by script: two rows of `Land_Mil_WallBig_4m_F`, 24 m wide, 3 m north of the player; logs that the 20 m rifleman is out of sight (`checkVisibility` 0). The player kneels behind it.
2. Before every stimulus, makes four fresh OPFOR riflemen at 10, 20, 40 and 80 m (the mission's `AGHT_fnc_setup`) and waits until all four are `SAFE`. `AGHT_fnc_reset` did not bring alerted riflemen back to `SAFE` within 120 s, so each stimulus gets fresh ones.
3. `say3D` on the player, `say3D` on an object, `playSound3D`.
4. One `AGHT test 40mm hook` round each with `audibleFire` 0.5, 2 and 8, fired from the 3GL with `forceWeaponFire`. A script cannot aim, so the rounds go level into the wall instead of straight up.
5. One 6.5 mm round with the suppressor, then one without, fired level into the wall.
6. In place of lobbing a hook: the hook ammo with `dangerRadiusHit` -1, then the one with 10, created 10 m above a point 5 m behind the 20 m rifleman (seen from the player) and sent down at 20 m/s. This tests the impact only; a created projectile makes no firing sound.

The mission samples `knowsAbout`, behaviour and facing of every rifleman 0, 2, 5 and 10 s after each stimulus. The `AGHT_HEAR` lines are in `result.txt` in the run folder under `%TEMP%`. The ACE and LAMBS repeats are not run.

## Expected

- 1 to 3: `knowsAbout` stays 0 and behaviour stays `SAFE` at every distance.
- 4: the distance at which behaviour changes grows with `audibleFire`.
- 5: the suppressed shot alerts fewer of the four than the unsuppressed one.
- 6: the `danger 10` hook alerts the 20 m rifleman, the `af 0.5` hook with `dangerRadiusHit = -1` does not.
- `FIREDNEAR` lines appear for the 10, 20 and 40 m riflemen and not for the 80 m one.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods | `@aght_t08`, built with HEMTT 1.23.1 |
| say3D (unit): knowsAbout / behaviour per distance | 0 / `SAFE` at 10, 20, 40 and 80 m |
| say3D (object): per distance | 0 / `SAFE` at every distance |
| playSound3D: per distance | 0 / `SAFE` at every distance |
| Hook af 0.5 / 2 / 8: per distance | 0 / `SAFE` at every distance, for all three |
| 6.5 mm suppressed / unsuppressed: per distance | suppressed: 10 m `COMBAT` (knowsAbout 0.88), 20, 40 and 80 m unchanged. Unsuppressed: 10 m and 20 m `COMBAT` (1.35), 40 m unchanged, 80 m turned towards the shot with knowsAbout 0.34 and stayed `SAFE` |
| Impact near AI, danger -1 / danger 10 | neither changed any rifleman, the 20 m one 5 m from the impact included |
| FiredNear distances seen | 10, 20 and 40 m for every shot, hooks included; never 80 m |
| With ACE / LAMBS: differences | not run |
| Notes | Values 10 s after each stimulus, with the player kneeling behind the wall. Fired level into a wall 3 m away, so every round also struck the wall near the player. |

Notes:

- Scripted sounds, all three hooks up to `audibleFire` 8, and a hook landing with `dangerRadiusHit` 10 alerted none of the riflemen; a suppressed 6.5 mm shot alerted the one at 10 m.
- That the 80 m rifleman partly noticed the unsuppressed shot while the 40 m one did not is one sample; a repeat would show whether it holds.
- A first run reused the same four riflemen for every stimulus; after the rifle shots they never went back to `SAFE`, and it is not counted.

[^r08]: research/08-engine-projectiles-and-sound.md
[^r14]: research/14-test-automation.md
