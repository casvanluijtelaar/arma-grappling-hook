---
type: Research
title: "Engine test: which LOD and probe find edges on vanilla and modded objects"
description: "Runs the proposed edge probe with each intersection LOD against a fixed set of vanilla, RHS, CUP and 3CB buildings, walls, containers, rocks, trees, vehicles and a terrain cliff, and logs hits, normals, the edge it finds, the room-to-climb result and the time each probe costs."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: edge07, resource: "research/07-engine-edge-detection.md", read: 2026-10-30 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: which LOD and probe find edges on vanilla and modded objects

`research/07-engine-edge-detection.md`[^edge07] proposes an edge definition and a probe built on `lineIntersectsSurfaces`. The wiki lists the LODs the command accepts and says only one LOD is checked per object (the second only if the first is missing), but it does not say which LOD models of each kind carry, how buildings from RHS, CUP and 3CB are built, or what a probe costs. This test measures that, for ROPE-03, US-025, CLB-08 and CMP-03.

## Record

- Game version, date.
- Mods and versions for each run: vanilla only; then + RHS (AFRF, USAF, GREF, SAF) ; then + CUP Terrains Core / Maps and CUP Units/Vehicles ; then + 3CB Factions. Record each version from the launcher.
- Setup: **singleplayer** (Eden preview) for the full run. Then once on a **dedicated** server (vanilla only): the server runs the same row (`init.sqf` runs on the server) and the RPT lines are compared with the singleplayer ones. This shows whether a dedicated server, which never renders, still answers `VIEW`, `FIRE` and `GEOM` intersections the same way, which the server-side re-check of a claimed edge (MP-04) depends on.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] on VR, vanilla only (RHS, CUP and 3CB are not installed on the test machine). `init.sqf` runs the row and, under the runner, ends the run.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test edge-probe -Setup sp -Mods @()
powershell -File research/tests/run-test.ps1 -Test edge-probe -Setup dedicated -Clients 1 -Mods @()
```

Step 1 of the manual run, in singleplayer and on a dedicated server where `init.sqf` runs on the server. The markers along the row (step 3), the terrain cliff, rock and slope on Malden or Altis (step 4), and the modded runs are not run. The `AGHT_EDGE` lines are in `result.txt` in the run folder under `%TEMP%`.

## Expected

- `GEOM` finds roof edges, wall tops and container tops; `FIRE` and `VIEW` find most of them; `ROADWAY` finds only walkable tops and only from above.
- Trees, bushes, vehicles and units are rejected by type, not by geometry.
- A flat wall face with no top inside the probe range is rejected (no upward surface found).
- Terrain cliffs are found through the terrain branch (`intersectObject` is null), with a top normal pointing up and a drop.
- Cost per finder call is recorded; the target is under 1 ms on the client.

## Result

Grid columns: rays that hit the object / rays cast, per LOD. Finder columns: the result of `AGHT_fnc_findEdge` per LOD pair, with its reason when it found no edge. Room: `AGHT_fnc_roomToClimb` on the first edge found.

| Mod set | Class | Kind | GEOM | VIEW | FIRE | ROADWAY | PHYSX | Edge found (pair) | Room to climb over | µs per call |
|---|---|---|---|---|---|---|---|---|---|---|
| vanilla | `Land_i_House_Small_01_V1_F` | house, pitched roof | 24/76|24/76|24/76|6/76|24/76 | GEOM/VIEW: no face; VIEW/GEOM: no face; ROADWAY/GEOM: no face | — | 94 |
| vanilla | `Land_i_House_Big_02_V1_F` | house, balconies | 40/92|40/92|40/92|0/92|40/92 | GEOM/VIEW: no face; VIEW/GEOM: no face; ROADWAY/GEOM: no face | — | 116 |
| vanilla | `Land_i_Shop_01_V1_F` | shop, flat roof | 38/96|38/96|38/96|0/96|38/96 | GEOM/VIEW: no face; VIEW/GEOM: no face; ROADWAY/GEOM: no face | — | 119 |
| vanilla | `Land_Cargo_HQ_V1_F` | military HQ, flat roof | 0/104|0/104|0/104|0/104|0/104 | GEOM/VIEW: top too steep; VIEW/GEOM: no top surface (thin or open top); ROADWAY/GEOM: no face | — | 118 |
| vanilla | `Land_Cargo_Tower_V1_F` | tower | 62/236|59/236|63/236|1/236|0/236 | GEOM/VIEW: no top within range; VIEW/GEOM: no top within range; ROADWAY/GEOM: no face | — | 331 |
| vanilla | `Land_Cargo_Patrol_V1_F` | patrol tower | 18/100|24/100|24/100|0/100|0/100 | GEOM/VIEW: edge; VIEW/GEOM: edge; ROADWAY/GEOM: no face | yes | 146 |
| vanilla | `Land_CncWall4_F` | concrete wall | 10/24|10/24|10/24|0/24|0/24 | GEOM/VIEW: edge; VIEW/GEOM: edge; ROADWAY/GEOM: edge | yes | 98 |
| vanilla | `Land_Mil_WallBig_4m_F` | military wall | 28/32|16/32|16/32|0/32|0/32 | GEOM/VIEW: no top within range; VIEW/GEOM: no top within range; ROADWAY/GEOM: no top within range | — | 74 |
| vanilla | `Land_Cargo20_military_green_F` | container | 16/16|16/16|16/16|0/16|0/16 | GEOM/VIEW: edge; VIEW/GEOM: edge; ROADWAY/GEOM: no face | yes | 81 |
| vanilla | `Land_BagBunker_Small_F` | bunker | 4/16|4/16|4/16|0/16|0/16 | GEOM/VIEW: drop under 1.5 m; VIEW/GEOM: drop under 1.5 m; ROADWAY/GEOM: no face | — | 50 |
| vanilla | `Land_Wall_Tin_4` | tin wall | 16/16|16/16|16/16|0/16|0/16 | GEOM/VIEW: no top surface (thin or open top); VIEW/GEOM: no top surface (thin or open top); ROADWAY/GEOM: no top surface (thin or open top) | — | 59 |
| vanilla | `Land_New_WiredFence_5m_F` | wire fence | 8/16|0/16|0/16|0/16|0/16 | GEOM/VIEW: edge; VIEW/GEOM: no face; ROADWAY/GEOM: edge | yes | 74 |
| vanilla | `Land_W_sharpRock_spike` | rock object | 12/220|12/220|12/220|11/220|0/220 | GEOM/VIEW: top too steep; VIEW/GEOM: top too steep; ROADWAY/GEOM: top too steep | — | 203 |
| vanilla | `Land_BluntRock_wallH` | rock wall object | 54/224|54/224|54/224|54/224|0/224 | GEOM/VIEW: no top within range; VIEW/GEOM: no top within range; ROADWAY/GEOM: no top within range | — | 549 |
| vanilla | `B_MRAP_01_F` | vehicle | 1/28|1/28|1/28|0/28|0/28 | GEOM/VIEW: host: vehicle or unit; VIEW/GEOM: host: vehicle or unit; ROADWAY/GEOM: host: vehicle or unit | — | 74 |
| vanilla | `Land_Pier_F` | pier (out of scope target, logged only) | 59/88|59/88|59/88|32/88|59/88 | GEOM/VIEW: edge; VIEW/GEOM: top too steep; ROADWAY/GEOM: no face | yes | 78 |

Terrain cliff: not run · Rock object: the two rock objects on VR are above · Slope: not run · Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-10-31

Notes:

- The dedicated server gave the same result for every row and every LOD as singleplayer, with costs 10 to 60 % higher: a server that never renders answers `GEOM`, `VIEW`, `FIRE` and `ROADWAY` intersections the same way.
- The proposed finder found an edge on 4 of the 13 objects expected to have one (the patrol tower, the concrete wall, the container; the wire fence and pier, expected not to, also gave an edge). On the three houses it found "no face" in every pair, while the grid's rays did hit them: the finder's probe from its start point misses objects the grid hits. The finder needs work before the numbers can set ROPE-03's defaults.
- Every call cost under 0.62 ms (the large rock wall), well under the 1 ms target.
- `Land_t_FicusB2s_F` and `Land_b_ficusC2d_F` are not vanilla classes and were skipped.

[^edge07]: research/07-engine-edge-detection.md
[^r14]: research/14-test-automation.md
