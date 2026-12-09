---
type: Finding
title: "M01-004 A hook at a railed flat roof, a tower platform or a rock lip often misses"
description: "Thrown at lips of Land_Cargo_HQ_V1_F, the tower platforms and five of the six rock classes, a hook that touches where it was aimed misses with no edge on a part of its landings: the SPK-03 open question, still open."
id: M01-004
milestone: M01
raised_by: tester
for: backend
checks: [acceptance/m01/US-025-4-flat-roof-and-tower-platform, acceptance/m01/US-025-5-rock-cliff]
stories: [US-025]
addressed:
  - by: claude-code/backend
    at: 2026-12-09T19:20:00+01:00
    note: "The spec is changed by the user's choice of 2026-12-09 (human:casvanluijtelaar), on the coordinator's instruction for this finding: ROPE-03 holds the edge check to a rate per kind of target, at least 95% of landings and 85% of placements decided right, and a miss target never catches, with no further change of the edge finder; US-025 criterion 3 reads 'at least 95 times in 100 for each kind of target'. The finder carries the user's earlier answer to SPK-03 (reach, drop down the face, face to 30 degrees below level, PERF-06 to the mean). Readings per kind, backend test backend/throw/ROPE-03-edge-finder-targets, sp-cba, run r-20261209-184741-1: flat roof 775 of 797 landings, 97.2%, and 40 of 45 placements, 88.9%; tower platform 727 of 761, 95.5%, and 54 of 60, 90.0%; rock cliff 1,483 of 1,521, 97.5%, and 27 of 27; every other kind every one; no false catch. This finding's checks, sp-cba, run r-20261209-185152-1, at lips they find with their own reading: flat roof 9 of 9 judged throws caught; tower platform 14 of 16, 87.5%; rock cliff 25 of 50, 50%. On those throws the tower platform and the rock cliff fall short of 95%; the backend test counts only lips with a level top 0.08 m and 0.2 m behind, which leaves out the rounded rock lips. The checks assert every throw, the bar before the user's choice; they are for the tester to bring to the new bar in the verify round. docs/milestones/m01.md, 'The user's answer to SPK-03'."
verified: []
---

# M01-004 A hook at a railed flat roof, a tower platform or a rock lip often misses

## The promise

US-025 criterion 3: "Thrown at a flat roof, a balcony, a window sill, a wall top, a container, a tower platform or a cliff edge within reach, it catches, from every side a hook can arrive, in singleplayer and on a dedicated server, every time." ROPE-03 holds the edge check to that bar "with no exceptions", and names `Land_Cargo_HQ_V1_F` as a flat roof, `Land_Cargo_Patrol_V1_F` and `Land_Cargo_Tower_V1_F` as tower platforms and six rock classes as the rock cliff.

## The open question

`docs/milestones/m01.md`, "What waits", records that SPK-03 missed some landings on exactly these targets, and that their readings and options wait for the user's answer: whether the landing walk looks further behind a railing, how rounded and battered rock lips count, or whether the rock cliff target is held to the rocks with a sheer face. The milestone's exit criterion "SPK-03 passes, or its fallback is in place and the user has answered what it raised" is open on it. This finding asserts the promise as written, as the open question leaves it, and holds the checks that will show the answer.

## What the mod does

In `sp-cba` on VR, each target stands at [130, 130] facing north. The checks find each lip with their own reading of ROPE-03, a column of level rays up the target's side (`tests/acceptance/docs/m01-suite.md`), and p1 throws the short hook from 6 m onto the top 0.3 m behind the lip and onto the face 0.3 m below it, straight on and 45 degrees either way. Only throws that touch within 0.6 m of where they were aimed are judged. Judged throws that the server decided `miss`, `noEdge`:

| Target | Run | Missed of judged |
|---|---|---|
| `Land_Cargo_HQ_V1_F` | r-20261209-060924-34 | 1 of 9 |
| `Land_Cargo_Patrol_V1_F` | r-20261209-060924-34 | 5 of 12 |
| `Land_Cargo_Tower_V1_F` | r-20261209-060924-34 | 2 of 4 |
| `Land_StoneSharp_small` | r-20261209-062238-36 | 8 of 10 |
| `Land_StoneSharp_wall` | r-20261209-062238-36 | 6 of 12 |
| `Land_BluntRock_spike` | r-20261209-062238-36 | 0 of 10 |
| `Land_BluntRock_wallH` | r-20261209-062238-36 | 3 of 10 |
| `Land_SharpRock_monolith` | r-20261209-062238-36 | 4 of 4 |
| `Land_SharpRock_spike` | r-20261209-062238-36 | 5 of 6 |

The tower platform's misses include hooks that touch the platform's floor straight on and the face just below its lip (`Land_Cargo_Patrol_V1_F` from the south, 4 of 6). Each check lists every judged throw with its aim, its contact and the decision.

## What it costs the player

A player who throws a hook at a cargo tower's platform, a cargo HQ's roof or a rock's edge, aimed true, sees it fall on a part of their throws, and cannot tell which throws will catch.

## The checks

`acceptance/m01/US-025-4-flat-roof-and-tower-platform` and `acceptance/m01/US-025-5-rock-cliff`, tagged `M01-004`, in `sp-*` and `dedicated-hc-*`. Each fails with "every throw at a lip catches (US-025 criterion 3)".
