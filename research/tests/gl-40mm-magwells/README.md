---
type: Research
title: "Mod test: 40mm magazine wells of vanilla, RHS, CUP and 3CB launchers"
description: "Logs the magazine wells of every 40mm launcher muzzle with vanilla, RHS, CUP and 3CB loaded, and whether a single round in UGL_40x36 or CBA_40mm_M203 loads in each."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:55:00+01:00 }
sources:
  - { id: r10, resource: "research/10-throw-mods-launchers-buildings.md", read: 2026-10-30 }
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

1. Run A: start the game with CBA_A3 only. Open Eden on VR, place a unit, start the scenario, open the debug console, paste `dump_40mm_wells.sqf` and press LOCAL EXEC.
2. Run B: CBA_A3 and the four RHS mods. Repeat step 1.
3. Run C: CBA_A3 and CUP Weapons. Repeat.
4. Run D: CBA_A3, the four RHS mods, 3CB Factions, 3CB BAF Weapons and RKSL Attachments. Repeat.
5. From each RPT, copy the lines starting `AGHT_GL` into `result-A.txt` to `result-D.txt` in this folder.
6. If `compatibleMagazines [weapon, muzzle]` errors on this game version, replace it with `compatibleMagazines _weapon` and note it.

## Expected

- Run A: every vanilla UGL muzzle lists `UGL_40x36` (or `3UGL_40x36`) plus `CBA_40mm_M203` and `CBA_40mm_EGLM`; the MX 3GL adds `CBA_40mm_3GL`; `1Rnd_HE_Grenade_shell` fits all of them. No standalone vanilla 40mm launcher appears, or one does and is listed.
- Run B: the RHS rows match claim 2; `1Rnd_HE_Grenade_shell` fits all of them except the M32 and the GP-25 family.
- Runs C and D: any row where neither `UGL_40x36` nor `CBA_40mm_M203` is listed is a launcher a grapple round in those two wells would not fit; list each.

## Result

(blank until run)

| Field | Value |
|---|---|
| Date | |
| Game version | |
| Mods and versions | |
| Run A summary | |
| Run B summary | |
| Run C summary | |
| Run D summary | |
| Launchers that take neither `UGL_40x36` nor `CBA_40mm_M203` | |

[^r10]: research/10-throw-mods-launchers-buildings.md
