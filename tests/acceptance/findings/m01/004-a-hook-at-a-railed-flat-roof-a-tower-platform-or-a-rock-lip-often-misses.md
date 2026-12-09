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
  - by: claude-code/backend
    at: 2026-12-09T20:20:00+01:00
    note: "Built the two SPK-03 options the user (human:casvanluijtelaar) took on 2026-12-09, written into ROPE-03 and section 1 of spec/04-functional-requirements.md: the top may round over within 0.6 m of the lip (part 1; a face landing is dragged back out up to 1.1 m past the face, down such a top), and the landing walk looks on to twice the catch depth for the top of a railing, parapet or sill. The bar is unchanged: per kind of target at least 95% of landings and 85% of placements decided right, and a miss target never catches. The backend test's oracle now reads ROPE-03 parts 1 and 2 as they stand, rounded tops and the drop down the face included, so it counts the rounded rock lips. Backend test backend/throw/ROPE-03-edge-finder-targets, sp-cba, run r-20261209-194842-12, 8,968 landings and 681 placements: flat roof 827 of 848 landings, 97.5%, and 52 of 57 placements, 91.2%, met; tower platform 722 of 757, 95.4%, and 53 of 57, 93.0%, met; rock cliff 1,771 of 2,374, 74.6%, and 61 of 111, 55.0%, NOT met; slope 295 of 301; every other kind every one; no false catch and no placement where none must be. The mean landing decision on this mix, a quarter of it rock landings, is 1.01 ms, over PERF-06's 1 ms; placements 1.95 ms. This finding's checks, sp-cba, run r-20261209-195051-13, judged throws caught: flat roof 7 of 9, 77.8%, NOT met (both misses are hooks under the railing's top rail of Land_Cargo_HQ_V1_F, whose drag starts inside the rail; the build before gave 8 of 9 on run r-20261209-191942-1); tower platform 14 of 16, 87.5%, NOT met (both on Land_Cargo_Patrol_V1_F, a hook against the wall 0.1 m above the 0.18 m ledge, a face running on 1.4 m higher, no edge by ROPE-03); rock cliff 28 of 50, 56%, NOT met (24 of 50 before): Land_StoneSharp_small 4 of 8, Land_StoneSharp_wall 5 of 11, Land_BluntRock_spike 10 of 10, Land_BluntRock_wallH 8 of 11, Land_SharpRock_monolith 0 of 4, Land_SharpRock_spike 1 of 6. The rock misses are tops that round over in a 50 to 70 degree slope more than 0.6 m, often more than 1 m, wide before the surface falls away (no top of the depth, no lip within reach), a slope ending 0.7 m above the ground (drop too short), and two throws on an underside of Land_BluntRock_wallH. Nothing beyond the user's two options is changed in the finder. The checks still assert every landing; the test developer brings them to the bar of ROPE-03 in the verify round. docs/milestones/m01.md, 'What the answer gives, against the bar'."
  - by: claude-code/backend
    at: 2026-12-09T20:50:00+01:00
    note: "Built the user's (human:casvanluijtelaar) two answers of 2026-12-09. 1. The rounded top is widened to about 1.2 m, written into ROPE-03 part 1 as the user's choice: a level top within 1.2 m behind the lip that the surface rounds over to, no steeper than the walk's fall; a face landing is dragged back out up to 1.7 m past the face. 2. PERF-06: the build of c8149af, measured on the landing mix of the oracle before c8149af, cost a mean of 0.95 ms a landing (run r-20261209-201447-2) against 0.65 ms for the build before it (run r-20261209-184741-1), so the code raised the cost, not only the mix. The longer walk behind a railing probed on every 0.1 m across each open floor; it now looks on with two level rays and walks on only from just before a railing it finds, and the walk hands the judge the level top it came down from. On the old mix it costs 0.70 ms (run r-20261209-202501-8); on the new mix 0.80 ms (run r-20261209-204005-10), under 1 ms, with every rate the same. Nothing about the cost is added to the spec. The oracle's rounded top is held to the walk's fall, 0.3 m in 0.1 m, as part 1 says; it changed no count. Backend test backend/throw/ROPE-03-edge-finder-targets, sp-cba, run r-20261209-204005-10, 9,005 landings and 681 placements: flat roof 834 of 848 landings, 98.3%, and 52 of 57 placements, 91.2%, met; tower platform 721 of 757, 95.2%, and 53 of 57, 93.0%, met; rock cliff 1,850 of 2,411, 76.7%, and 61 of 111, 55.0%, NOT met; slope 295 of 301, 98.0%, and 12 of 12; every other kind every one; no miss target caught, none regressed. Mean 0.80 ms a landing, 1.91 ms a placement. This finding's checks, sp-cba, run r-20261209-202828-9, judged throws caught: flat roof 9 of 9, 100%, met (Land_Cargo_HQ_V1_F 9 of 9); tower platform 14 of 16, 87.5%, NOT met (Land_Cargo_Patrol_V1_F 10 of 12, Land_Cargo_Tower_V1_F 4 of 4; both misses a hook against the wall 0.1 m above the 0.18 m ledge, a face running on 1.4 m higher, no edge by ROPE-03); rock cliff 27 of 50, 54%, NOT met: Land_StoneSharp_small 4 of 8, Land_StoneSharp_wall 5 of 11, Land_BluntRock_spike 10 of 10, Land_BluntRock_wallH 8 of 11, Land_SharpRock_monolith 0 of 4, Land_SharpRock_spike 1 of 6. Why the rock cliff is still under the bar: widening to 1.2 m moved the test's rock landings from 74.6% to 76.7% and the acceptance throws not at all (28 to 27 of 50, within throw scatter). The misses are 'no top of the depth' for the most part, then 'no lip within reach', 'drop too short' on Land_StoneSharp_small, whose slope ends 0.7 m above the ground, and one throw on an underside of Land_BluntRock_wallH. The rock tops round over in rough steps; the finder's walk, at 0.1 m steps and judging at most three falls, stops on them before the lip that the oracle, reading part 1 every 0.04 m, finds within 1.2 m. That is the leading reading, not a proven one. A wider rounded top does not reach these lips; closing them needs another decision on how the finder walks rough rock, or on what the rock cliff target holds. Gates: G1 and G2 pass; --tag backend-throw, run r-20261209-204216-12, 4 passed, 1 failed (ROPE-03-edge-finder-targets on the rock cliff), 1 not run (AUTH-03, dedicated only). docs/milestones/m01.md, 'What the answer gives, against the bar'."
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
