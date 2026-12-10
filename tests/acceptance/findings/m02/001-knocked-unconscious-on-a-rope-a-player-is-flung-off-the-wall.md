---
type: Finding
title: "M02-001 Knocked unconscious on a rope, a player is flung off the wall"
description: "A player knocked unconscious while hanging against a face leaves the rope at once but flies away from the wall at about 8 m/s and lands some 7 m out from below where they hung."
id: M02-001
milestone: M02
raised_by: tester
for: backend
checks: [acceptance/m02/CLB-05-knocked-unconscious-falls-off]
stories: [US-032, US-020]
addressed:
  - by: claude-code/backend
    at: 2026-12-10T20:10:00+01:00
    note: "The climbing pose draws the hands and feet about 0.5 m in front of the unit, and that body lay in the face, which the game then threw the unconscious body out of. The keep-out now holds the drawn body 0.3 m off the face (M02-002), and a climber knocked out drops at its foot. Test backend/climb/CLB-05-unconscious-drops-at-the-foot; the finding's checks pass in sp-cba (run r-20261210-185916-2) and sp-cba-ace (run r-20261210-190451-3)."
verified:
  - by: claude-code/tester
    at: 2026-12-10T22:33:00+01:00
---

# M02-001 Knocked unconscious on a rope, a player is flung off the wall

## The promise

CLB-05 (`spec/04-functional-requirements.md`): "The moment the player is unconscious (vanilla or ACE) or dead, they are released and fall as a whole body, drawn whole on every machine. A player who wakes is wherever they fell, free to move and look." US-032 criterion 2: a player on the rope stays on it "unless they themselves fall unconscious or die", and then falls.

## What the mod does

In `sp-cba`, p1 hangs at rest against M00's face (feet 0.35 m out from it, 2.85 m above the ground) and is knocked unconscious with the game's `setUnconscious true`. Its machine reads it off the rope 0.11 s later, as promised. But it does not fall: it leaves the wall straight outward at about 8.5 m/s while it drops, its feet logged each frame (run `r-20261210-154351-24`):

    t s    feet ASL [x, y, z]       (the face is the plane y = 124.75)
    -0.04  [100.00, 124.40, 7.85]   on the rope
     0.07  [100.01, 123.75, 7.74]
     0.28  [100.05, 121.90, 7.43]
     0.48  [100.08, 120.18, 6.79]
     0.69  [100.13, 118.53, 5.78]
     0.90  [100.23, 117.01, 5.00]   on the ground

It lands 7.4 m out from below where it hung. Three more runs (`r-20261210-154434-25`, `--repeat 3`) land it 6.8, 6.8 and 7.2 m out. For contrast, p1 standing on the ground 0.35 m from the same face and knocked out the same way moves 0.2 m. Letting go with the key (US-009, M00's checks) drops p1 straight down.

## What it costs the player

A climber shot unconscious is thrown several metres clear of the wall instead of dropping at its foot. High on a building that can land them off the far side of a ledge, a roof edge or a street, where the fall is longer than the one they were on, and their squad looks for them in the wrong place. It reads as a glitch to every player who sees it.

## The checks

`acceptance/m02/CLB-05-knocked-unconscious-falls-off`, tagged `M02-001`, in `sp-*` and `dedicated-hc-*`: p1 hangs 3 m above the ground, is knocked unconscious (ACE's own state where ACE is loaded), and must leave the rope within 0.5 s, be freed by the server within 2 s and, woken, stand within 1 m across the ground of below where it hung. It fails with "p1 is where it fell".

## The verify, 2026-12-10

At `858415c`. `sp-cba`, run `r-20261210-202815-2`, `--repeat 3`: 3 passed. Knocked out 3 m above the ground, p1 leaves the rope 0.18 s later and, woken, stands 0.55 to 0.62 m across the ground from below where it hung, 1.41 to 1.48 m out from the face, within the check's 1 m. `sp-cba-ace`, G6 run `r-20261210-211716-11`: passed. The first try, `r-20261210-202420-1`, ended two repeats `invalid` on the health watch and one `fail` because the check did not wake p1 when it ended early, which left it unconscious for the checks after it; the check now registers a cleanup that wakes p1. Closed.
