---
type: Finding
title: "M17-004 A climber who climbs up from a ledge climbs back down through it"
description: "On the mod at bdd4d0e, a climber who stood tied on a ledge and climbed up from it with climb up does not stand on the ledge again when they climb back down onto it: they climb on down through it, HOLDING, 1 m to 2 m below its top."
id: M17-004
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-079-5-2-on-a-ledge-climb-up-and-back-down-onto-it-i-stand-again]
stories: [US-079]
addressed:
  - { by: "claude-code/backend", at: 2026-12-19T05:55:00+01:00, note: "The surface a climber got on from is skipped only until their feet have been 0.5 m above or below it, in any frame (docs/climbing.md, 'Ground under the feet'). Test backend/climb/CLB-16-on-a-ledge-walk-and-climb-up-and-back. The check passed in sp-cba, r-20261219-034326-6 and r-20261219-043713-23." }
verified:
  - { by: "claude-code/tester", at: 2026-12-19T06:14:00+01:00 }
---

# M17-004 A climber who climbs up from a ledge climbs back down through it

## The promise

CLB-16: "When a swing or a climb puts solid ground under a holder's feet ... a ledge ... they go onto their feet on it", and they "get on again at the edge with climb up or climb down". Section 1, "Ground under the feet": the ground is "found by one ray down from the feet in each frame the climber moves down or swings". ROPE-01: "The rope runs straight down from the lip, through anything that sticks out below the lip on its way down, such as ... a ledge", so the rope passing through the ledge does not stand in for it. US-079, criteria 2 and 5.

## What the mod does

In `sp-cba`, on M00's face with the long rope placed from the top, p1 climbs down from the top onto the ledge of the M17 suite, 8 m above the ground, and stands on it, ON_FOOT, feet at 13.00 m. Climb up takes it back onto the rope, CLIMBING_UP, as US-079 says, and after 1.5 s it is 1.8 m above the ledge. Then it climbs down again, over the same ledge it stood on, with the same rope:

| Run | Feet when it stopped | Climb state | Ledge top |
|---|---|---|---|
| `r-20261219-015348-70` | below 13.0 | HOLDING | 13.0 |
| `r-20261219-015500-71` | [100, 124.02, 10.96] | HOLDING | 13.0 |
| `r-20261219-015646-73` (two checks) | [100, 124.02, 11.00] and [100, 124.04, 11.99] | HOLDING | 13.0 |

Its feet at y 124.02 are over the ledge, which spans y 123.75 to 124.75. The first climb down from the top, on the same rope and ledge, stands it on the ledge every time.

## What it costs the player

A climber who climbs up off a ledge to look over it, or by a wrong key, cannot get back onto it by climbing down: they go through the ledge into the face below and hang there, and the ledge they chose is lost to them on that rope.

## The check

`acceptance/m17/US-079-5-2-on-a-ledge-climb-up-and-back-down-onto-it-i-stand-again` fails with "climbed down onto the ledge again, p1 stands on it tied": expected "ON_FOOT", got "HOLDING".
