---
type: Finding
title: "M01-007 Two hooks thrown at the south lip of a patrol tower miss every time"
description: "On the mod of main at 7ac71ac, the two throws at the middle of Land_Cargo_Patrol_V1_F's south lip from 45 degrees either side touch a vertical surface 9 cm above the floor and miss with no edge in each of two runs, which puts the tower platform at 30 of 32 and 32 of 34 judged throws, under US-025's 95 in 100."
id: M01-007
milestone: M01
raised_by: tester
for: backend
checks: [acceptance/m01/US-025-4-flat-roof-and-tower-platform]
stories: [US-025]
addressed:
  - by: claude-code/tester
    at: 2026-12-18T14:58:00+01:00
    note: "The check was wrong to judge the two throws. Probed on the geometry LOD (sp-cba, session s-20261218-122214), the middle of the south side of Land_Cargo_Patrol_V1_F's platform has floor only 0.08 to 0.13 m deep behind the lip, then the ladder hatch, 2.5 m deep, with a beam 0.06 m wide (x 129.98 to 130.04) running back across it at the floor's height. The check's lip column, x = 130, ran along that beam and read it as a top the top depth deep; from 45 degrees the hook meets the beam's side over the hatch, where ROPE-03 part 1 gives no top, as the backend found (docs/milestones/m05.md, 'Findings M02-013, M02-014 and M01-007'). The check now throws only at lips with a top under the hook's way back from all three approaches (topEachWay, tests/acceptance/docs/m01-suite.md), so that side is thrown at the next column. On the mod of 61368e4, with the backend's step down to a lower top (ROPE-03, 'down any step'), the check passed in sp-cba (r-20261218-122652-3): tower platform 33 of 33 judged throws caught, flat roof 32 of 32. The east throw the backend saw miss caught; the check's evidence holds each throw's touch and origin, not the hook's arrival, so a miss that turns on the arrival would show as a judged miss with its origin."
verified:
  - by: claude-code/tester
    at: 2026-12-18T15:00:00+01:00
---

# M01-007 Two hooks thrown at the south lip of a patrol tower miss every time

## The promise

US-025 criterion 3: a hook thrown at a flat roof, a balcony, a window sill, a wall top, a container, a tower platform or a cliff edge within reach catches "at least 95 times in 100 for each kind of target". ROPE-03 (`spec/04-functional-requirements.md`) names `Land_Cargo_Patrol_V1_F` and `Land_Cargo_Tower_V1_F` as the tower platforms and holds the edge check to that rate per kind. M01-004, closed on 2026-12-10, left the tower platform at 30 of 31, 30 of 30, 31 of 31 and 30 of 30 in the four setups.

## What the mod does

In `sp-cba`, on the mod of `main` at `7ac71ac`, the check throws at every lip of both towers from straight on and 45 degrees either side. The same two throws missed in both runs, with the same touch:

| Run | Throw (`dir`, approach, aim) | Aimed at | Touched | Surface normal | Decision |
|---|---|---|---|---|---|
| `r-20261218-091350-3`, `r-20261218-104111-21` | `Land_Cargo_Patrol_V1_F`, 180, 45, top | [130, 132.182, 11.563] | [130.049, 132.235, 11.65] | [1, 0, 0] | `miss`, `noEdge` |
| `r-20261218-091350-3`, `r-20261218-104111-21` | `Land_Cargo_Patrol_V1_F`, 180, −45, top | [130, 132.182, 11.563] | [129.959, 132.22, 11.645] | [−1, 0, 0] | `miss`, `noEdge` |

Both hooks touch the side of something upright at x = 130, the middle of the lip the throw aims at, about 0.085 m above the floor the check aims at, from the east and from the west. Every other judged throw at both towers caught. The tower platform as a kind: 30 of 32 in `r-20261218-091350-3` and 32 of 34 in `r-20261218-104111-21`, 93.8% and 94.1%, under the bar; the flat roof met it, 31 of 31 and the same. Thrown at the same aim straight on, the hook catches.

The two runs ran the same throws twice; the misses are not scatter. Whether ROPE-03 gives an edge where the hook touches is the question: a face touched within 0.05 m above a top at its foot is on that top, and this touch is 0.085 m above the floor's top the check reads, so a reading that this is no edge by ROPE-03 would make these two throws ones the check must not judge. The check reads its own lip from the fire geometry, the server decides on the geometry LOD (M01-004).

## What it costs the player

A hook thrown at the middle of a patrol tower's south platform from a quarter to either side falls every time, where a player would expect it to catch on the platform's edge as it does straight on.

## The check

`acceptance/m01/US-025-4-flat-roof-and-tower-platform`, in `sp-*` and `dedicated-hc-*`: it fails with "of each kind's judged throws at least 95 in 100 catch" and lists every judged throw that did not catch with its aim, its touch, the surface's normal and the server's decision.
