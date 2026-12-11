---
type: Finding
title: "M02-010 Knocked unconscious on a rope, a player is flung off the wall again"
description: "On the mod of main at cf14730, a player knocked unconscious while hanging against a face leaves the rope at once but flies away from the wall at about 9 m/s and wakes 6.5 to 6.9 m out from below where they hung, as M02-001 showed before it was closed."
id: M02-010
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/CLB-05-knocked-unconscious-falls-off]
stories: [US-032, US-020]
addressed:
  - by: claude-code/backend
    at: 2026-12-11T11:04:00+01:00
    note: "A climber who went down was moved toward the face as one who lets go is, to 0.45 m off it, and the unconscious body around that point lay in the face, which the engine threw it out of. A climber who goes down is now left where they hang. Test backend/climb/CLB-05-unconscious-drops-at-the-foot also holds the first frame off the rope. The finding's check passes in sp-cba (r-20261211-095220-5, and 2 more passes in r-20261211-095535-6, whose third repeat was invalid, the frame rate at 7 a second), sp-cba-ace (r-20261211-095745-7) and dedicated-hc-cba (r-20261211-100035-9). The test passes in sp-cba (r-20261211-095220-5), sp-cba-ace (r-20261211-095856-8) and dedicated-hc-cba (r-20261211-100256-10). The let go tests US-070, CLB-15 and US-066 pass in sp-cba (r-20261211-095220-5)."
verified:
  - by: claude-code/tester
    at: 2026-12-11T11:40:00+01:00
---

# M02-010 Knocked unconscious on a rope, a player is flung off the wall again

## The promise

CLB-05 (`spec/04-functional-requirements.md`): "The moment the player is unconscious (vanilla or ACE) or dead, they are released and fall as a whole body, drawn whole on every machine. A player who wakes is wherever they fell, free to move and look." US-032 criterion 2: a player on the rope stays on it "unless they themselves fall unconscious or die", and then falls. M02-001 raised the same fling and was closed on 2026-12-10, when the check passed in all four setups.

## What the mod does

In `sp-cba`, on the mod of `main` at `cf14730` (M02-005 to M02-008's answers and M04 in), p1 slides down M00's face to hang at rest with its feet 3 m above the ground, at [100, 123.89, 7.85], 0.86 m out from the face (the plane y = 124.75), and is knocked unconscious with the game's `setUnconscious true`. Its machine reads it off the rope 0.11 s later, as promised. In the first frame off the rope its feet are at [100.00, 124.30, 7.85], 0.41 m nearer the face than where it hung, and from there it leaves the wall straight outward while it drops, its feet logged each frame (`r-20261211-073213-7`, repeat 3):

    t s    feet ASL [x, y, z]
    0.00   [100.00, 124.30, 7.85]   off the rope
    0.21   [100.04, 122.46, 7.54]
    0.41   [100.07, 120.80, 7.07]
    0.65   [100.12, 118.80, 5.98]
    0.85   [100.18, 117.14, 4.99]   on the ground

About 8.8 m/s away from the face. Woken, it stands this far from below where it hung:

| Run | Woken, from below where it hung |
|---|---|
| `r-20261211-071215-6` (G6) | 6.88 m, at [100.24, 117.02, 5.00] |
| `r-20261211-073213-7`, repeats 1 to 3 | 6.52 m, 6.65 m, 6.93 m |

Four of four. In `sp-cba-ace`, knocked out with ACE's `ace_medical_fnc_setUnconscious`, p1 leaves the rope 0.15 to 0.18 s later and wakes 1.23 to 1.26 m out from below where it hung, at about [99.93, 122.65, 5.00], four of four (`r-20261211-074431-10`, the G6 run; `r-20261211-080141-11`, three repeats): nearer than without ACE, and still over the check's 1 m.

## What it costs the player

A climber knocked out on a rope is thrown seven metres from the wall, out into the open below a defended building, instead of dropping at its foot where a teammate would reach them. It reads as a physics glitch, and in a fight it puts the downed player where the enemy sees them.

## The checks

`acceptance/m02/CLB-05-knocked-unconscious-falls-off`, tagged `M02-010` beside `M02-001`, in `sp-*` and `dedicated-hc-*`: it fails with "p1 is where it fell" when p1 wakes more than 1 m from below where it hung.

## The verify of 2026-12-11, the final round

On the mod of `main` at `dd994c0`, built from the main checkout. p1 hung with its feet at [100, 123.89] and the face at y = 124.75; knocked out, it falls, takes the fall's damage (none read under ACE's own medical state) and wakes standing, off the rope:

| Run | Setup | Outcome | Woken, feet [x, y] | Out from below where it hung |
|---|---|---|---|---|
| `r-20261211-100728-1`, `--repeat 3` | `sp-cba` | 3 passed | [100.02, 123.33], [100.01, 123.34], [100.03, 123.35] | 0.56, 0.55, 0.54 m |
| `r-20261211-101008-3` | `sp-cba-ace`, ACE's unconscious | passed | [100.00, 123.12] | 0.77 m |
| `r-20261211-101255-4` (G6) | `dedicated-hc-cba` | passed | [100.03, 123.33] | 0.56 m |
| `r-20261211-105130-10` (G6) | `dedicated-hc-cba-ace` | passed | [99.98, 123.08] | 0.81 m |

Off the rope 0.18 to 0.19 s after being knocked out in every run. Against the 6.5 to 6.9 m of the finding, and 1.23 to 1.26 m with ACE, p1 now drops at the foot of the wall, 0.5 to 0.8 m out from where it hung, 1.4 to 1.7 m from the face: "released and fall as a whole body", and "wherever they fell" is where a teammate would look. CLB-05 holds. Closed.
