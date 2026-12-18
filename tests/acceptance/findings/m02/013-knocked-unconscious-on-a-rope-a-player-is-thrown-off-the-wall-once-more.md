---
type: Finding
title: "M02-013 Knocked unconscious on a rope, a player is thrown off the wall once more"
description: "On the mod of main at 7ac71ac, a player knocked unconscious while hanging from the hip against a face leaves the rope at once but flies away from the wall at about 6 m/s and wakes 3.5 to 5.0 m out from below where they hung, as M02-001 and M02-010 showed before they were closed."
id: M02-013
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/CLB-05-knocked-unconscious-falls-off]
stories: [US-032, US-020]
addressed:
  - by: claude-code/backend
    at: 2026-12-18T12:57:00+01:00
    note: "With the feet on the wall the soles rest on the face, and the body the engine takes for a climber who goes down starts in that pose; against the face of a VR block the engine threw it out, which the backend's own scene of stacked containers did not show. A climber with their feet on the wall who goes down is now put 0.25 m out from it as they leave the rope, never toward it (CLB-05): on the VR block's face 0.1 m out still threw the body at 3.5 m/s, 0.15 m at 1 m/s, and from 0.2 m it dropped straight down. New backend test backend/climb/CLB-05-unconscious-after-a-slide builds a face of two Land_VR_Block_04_F, slides down to hang 3 m up and knocks p1 out: it failed without the change, the feet at 8.8 m/s (r-20261218-110652-6), and passes in sp-cba (r-20261218-115435-23) and sp-cba-ace (r-20261218-115403-22), the body and the woken player within 0.3 m (sp-cba) and 0.68 m (sp-cba-ace) of below where p1 hung. This finding's check passed in sp-cba (r-20261218-111329-15) and sp-cba-ace (r-20261218-115259-21, woken 0.68 m out). It was not run on a dedicated server. docs/climbing.md; docs/milestones/m05.md, 'Findings M02-013, M02-014 and M01-007'."
verified:
  - by: claude-code/tester
    at: 2026-12-18T15:25:00+01:00
---

# M02-013 Knocked unconscious on a rope, a player is thrown off the wall once more

## The promise

CLB-05 (`spec/04-functional-requirements.md`): "The moment the player is unconscious (vanilla or ACE) or dead, they are released and fall as a whole body, drawn whole on every machine. A player who wakes is wherever they fell, free to move and look." US-032 criterion 2: a player on the rope stays on it "unless they themselves fall unconscious or die", and then falls. `docs/climbing.md`: "When the hold ends, for any reason, the unit is simply left where it is, so a climber who goes down falls free." M02-010 raised the same throw and was closed on 2026-12-11, when p1 dropped 0.5 to 0.8 m out from where it hung.

## What the mod does

In `sp-cba`, on the mod of `main` at `7ac71ac` (the rope at the hip, the feet on the wall and the turn of M05 in), p1 slides down M00's face to hang at rest with its feet 3 m above the ground, at [100, 124.04, 7.95], 0.71 m out from the face (the plane y = 124.75), and is knocked unconscious with the game's `setUnconscious true`. Its machine reads it off the rope 0.08 s later, as promised. From there it leaves the wall straight outward while it drops, its feet logged every 0.1 s (`r-20261218-103423-16`):

    t s    feet ASL [x, y, z]
    0.00   [100.00, 124.04, 7.95]   on the rope
    0.12   [100.02, 123.44, 7.75]   off the rope
    0.22   [100.04, 122.80, 7.61]
    0.33   [100.06, 122.05, 7.40]
    0.43   [100.08, 121.42, 7.08]
    0.53   [100.09, 120.79, 6.62]
    0.65   [100.11, 120.06, 5.93]
    0.75   [100.13, 119.43, 5.25]

About 6 m/s away from the face from the first frame off the rope. Woken, it stands this far from below where it hung:

| Run | Woken, feet | From below where it hung |
|---|---|---|
| `r-20261218-091350-3` (the full run) | [100.16, 119.07] | 5.04 m |
| `r-20261218-101842-4` | [100.16, 119.07] | 4.97 m |
| `r-20261218-103423-16` | [100.16, 119.03] | 5.01 m |
| `r-20261218-104111-21` | — | 3.46 m |

Four of four in `sp-cba`. In `sp-cba-ace`, knocked out with ACE's `ace_medical_fnc_setUnconscious`, p1 wakes 1.38 m out from below where it hung (`r-20261218-105317-23`): nearer than without ACE, and still over the check's 1 m, as M02-010 was. The check did not run on a dedicated server in this round.

## What it costs the player

A climber knocked out on a rope is thrown three to five metres from the wall, out into the open below a defended building, instead of dropping at its foot where a teammate would reach them. It reads as a physics glitch, and in a fight it puts the downed player where the enemy sees them.

## The check

`acceptance/m02/CLB-05-knocked-unconscious-falls-off`, tagged `M02-010` and `M02-001`, in `sp-*` and `dedicated-hc-*`: it fails with "p1 is where it fell" when p1 wakes more than 1 m from below where it hung. Its evidence holds where p1 hung and the fall every 0.1 s.
