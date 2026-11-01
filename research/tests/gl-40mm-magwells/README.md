---
type: Research
title: "Mod test: 40mm magazine wells of vanilla, RHS, CUP and 3CB launchers"
description: "Logs the magazine wells of every 40mm launcher muzzle with vanilla, RHS, CUP and 3CB loaded, and whether a single round in UGL_40x36 or CBA_40mm_M203 loads in each."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:55:00+01:00 }
sources:
  - { id: r10, resource: "research/10-throw-mods-launchers-buildings.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Mod test: 40mm magazine wells of vanilla, RHS, CUP and 3CB launchers

Settles the `(unconfirmed)` claims of section 2 of `research/10-throw-mods-launchers-buildings.md`[^r10] (GL-01, CMP-03, US-002):

1. A single round in `UGL_40x36` and `CBA_40mm_M203` loads in every vanilla and RHS 40x46mm single-shot launcher, underbarrel and standalone.
2. RHS 0.5.6's wells are as read in the unofficial dump: M203 `UGL_40x36, CBA_40mm_M203`; M320, M79, AG36, VHS-BG add `CBA_40mm_EGLM`; M32 only `CBA_40mm_M203_6rnds`; GP-25 family `VOG_40mm, CBA_40mm_GP`.
3. Which wells CUP Weapons and 3CB launchers take (unknown).
4. Whether vanilla (with DLC) has a standalone 40mm launcher (unknown).

## Record

- Game version (`productVersion`), date.
- Mod versions as loaded (Workshop "updated" date or version in the launcher): CBA_A3 (v3.19.0 at the time of writing), RHS AFRF/USAF/GREF/SAF (0.5.6), CUP Weapons (1.19.1), 3CB Factions (9.0.1), 3CB BAF Weapons (2022-01-05 update), RKSL Attachments (required by 3CB BAF Weapons). Optionally `@aght_t08` from `research/tests/hook-projectile/` to probe its `AGHT_mag_hook_40mm`, which is in `UGL_40x36` only.
- Setup: singleplayer, Eden editor. Config does not change between singleplayer and multiplayer.

## Steps

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer on VR; its `init.sqf` runs `dump_40mm_wells.sqf` at mission start and ends the run. Only run A can run: RHS, CUP and 3CB are not installed on the test machine.

```
powershell -File research/tests/run-test.ps1 -Test gl-40mm-magwells -Setup sp -Mods cba,hook-projectile/aght_t08
```

The `AGHT_GL` lines are in `result.txt` in the run folder under `%TEMP%`. The dump's `isKindOf` test took a config on its left; it takes the ammo class name, which the game requires.

## Expected

- Run A: every vanilla UGL muzzle lists `UGL_40x36` (or `3UGL_40x36`) plus `CBA_40mm_M203` and `CBA_40mm_EGLM`; the MX 3GL adds `CBA_40mm_3GL`; `1Rnd_HE_Grenade_shell` fits all of them. No standalone vanilla 40mm launcher appears, or one does and is listed.
- Run B: the RHS rows match claim 2; `1Rnd_HE_Grenade_shell` fits all of them except the M32 and the GP-25 family.
- Runs C and D: any row where neither `UGL_40x36` nor `CBA_40mm_M203` is listed is a launcher a grapple round in those two wells would not fit; list each.

## Result

| Field | Value |
|---|---|
| Date | 2026-10-31 |
| Game version | 2.22.154089, Stable, Windows x64 |
| Mods and versions | CBA_A3 (450814997, v3.19.0) and `@aght_t08`; every vanilla data folder and DLC on the machine |
| Run A summary | 62 muzzles logged. Every vanilla 40mm launcher is an underbarrel muzzle: the EGLM of the Katiba, Mk20, TRG-21, AK-12, CAR-95 and SPAR-16 GL rifles and the Promet's `UGL` take wells `UGL_40x36`, `CBA_40mm_M203` and `CBA_40mm_EGLM` (21 magazines); the MX 3GL's `GL_3GL_F` takes those plus `3UGL_40x36` and `CBA_40mm_3GL` (38 magazines). Both `1Rnd_HE_Grenade_shell` and `AGHT_mag_hook_40mm` (in `UGL_40x36` only) load in every one. No standalone 40mm launcher. The M320 LRR .408 rifle and `AGHT_gun_A` were logged by the filter (well name `M320_408` contains "40"; an empty well list) and take neither round |
| Run B summary | not run (RHS not installed) |
| Run C summary | not run (CUP not installed) |
| Run D summary | not run (3CB not installed) |
| Launchers that take neither `UGL_40x36` nor `CBA_40mm_M203` | none among vanilla 40mm launchers |

Notes: a first run stopped on the script error above and logged no muzzles; a second exited with code 53 within 1 s before the game started; the third is the counted run.

[^r10]: research/10-throw-mods-launchers-buildings.md
[^r14]: research/14-test-automation.md
