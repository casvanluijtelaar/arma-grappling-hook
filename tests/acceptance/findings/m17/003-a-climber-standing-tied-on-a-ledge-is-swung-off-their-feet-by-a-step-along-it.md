---
type: Finding
title: "M17-003 A climber standing tied on a ledge is swung off their feet by a step along it"
description: "On the mod at bdd4d0e, a climber who stood up tied on a ledge and walks along it is put back on the rope, HOLDING, swinging, within 0.2 s of the first step, with their feet still on the ledge, instead of being held back on their feet."
id: M17-003
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-079-4-walking-on-a-ledge-the-rope-holds-me-back-on-my-feet]
stories: [US-079]
addressed:
  - { by: "claude-code/backend", at: 2026-12-19T05:55:00+01:00, note: "The off-ground ray of the hold on foot looks past up to 16 of the drawn rope's segments, the climber's own rope running down the same line (docs/grapple-gun.md, 'On foot'). Test backend/climb/CLB-16-on-a-ledge-walk-and-climb-up-and-back. The check passed in sp-cba, r-20261219-034326-6 and r-20261219-043713-23." }
verified:
  - { by: "claude-code/tester", at: 2026-12-19T06:14:00+01:00 }
---

# M17-003 A climber standing tied on a ledge is swung off their feet by a step along it

## The promise

CLB-16: on solid ground a holder goes "onto their feet on it ... still tied to the rope at their hip: ON_FOOT, as GUN-02 says for the shooter tied to a gun's rope, at the length of rope they had above their hip. From there they walk and fight by the game's own movement, are held back at that length and caught by the rope if they fall". Section 1, "The length on foot": "A holder who stands on, walks or runs against it stays within 0.1 m of that length". A fall is caught only when "a holder on foot whose feet have left the ground and who is falling faster than 2 m/s", or "whose feet stay off the ground for 0.25 s with the rope taut" (section 1, "A fall caught on foot"). US-079: on a ledge I stand, walk and am held back on my feet.

## What the mod does

In `sp-cba`, on M00's face with the long rope placed from the top, p1 climbs down onto a ledge of five 1 m cubes against the face under the rope, 8 m above the ground. It stands up on it, ON_FOOT, standing, feet at the ledge's top, steady (`acceptance/m17/US-079-1`, which passes). From the rope's top to its hip is 9.0 m. It then walks east along the ledge by the game's own movement:

| Time from the first step | Feet | Climb state | Animation |
|---|---|---|---|
| 0 s | [100, 123.94, 13.00] | ON_FOOT | `amovpercmstpsraswpstdnon` |
| 0.19 s | [100.21, 123.94, 12.98] | HOLDING | `agh_rope_swing_pst` |
| 0.40 s | [100.48, 123.95, 13.00] | HOLDING | `agh_rope_swing_pst` |
| 0.60 s | [100.68, 123.96, 13.00] | HOLDING | `agh_rope_swing_pst` |

Its feet stay at the ledge's height and it never falls; the hip goes no further than 9.03 m from the top. Runs `r-20261219-015219-68`, `r-20261219-015301-69` and `r-20261219-015646-73`, each the same.

## What it costs the player

A climber who stands up on a ledge to fight or look round cannot take a step sideways: at once they hang in the swing pose on the rope again, their weapon in the rope's pose, and swing along the face. Standing on a ledge is only safe if they never move, which is the glitchy feel CLB-16 was decided to end.

## The check

`acceptance/m17/US-079-4-walking-on-a-ledge-the-rope-holds-me-back-on-my-feet` fails with "p1 stays on its feet, tied": expected `["ON_FOOT"]`, got `["ON_FOOT","HOLDING"]`. Its evidence holds every fifth frame of the walk.
