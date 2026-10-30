---
type: Research
title: "Engine test: which LOD and probe find edges on vanilla and modded objects"
description: "Runs the proposed edge probe with each intersection LOD against a fixed set of vanilla, RHS, CUP and 3CB buildings, walls, containers, rocks, trees, vehicles and a terrain cliff, and logs hits, normals, the edge it finds, the room-to-climb result and the time each probe costs."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:59:00+01:00 }
sources:
  - { id: edge07, resource: "research/07-engine-edge-detection.md", read: 2026-10-30 }
---

# Engine test: which LOD and probe find edges on vanilla and modded objects

`research/07-engine-edge-detection.md`[^edge07] proposes an edge definition and a probe built on `lineIntersectsSurfaces`. The wiki lists the LODs the command accepts and says only one LOD is checked per object (the second only if the first is missing), but it does not say which LOD models of each kind carry, how buildings from RHS, CUP and 3CB are built, or what a probe costs. This test measures that, for ROPE-03, US-025, CLB-08 and CMP-03.

## Record

- Game version, date.
- Mods and versions for each run: vanilla only; then + RHS (AFRF, USAF, GREF, SAF) ; then + CUP Terrains Core / Maps and CUP Units/Vehicles ; then + 3CB Factions. Record each version from the launcher.
- Setup: **singleplayer** (Eden preview) for the full run. Then once on a **dedicated** server (vanilla only): the server runs the same row (`init.sqf` runs on the server) and the RPT lines are compared with the singleplayer ones. This shows whether a dedicated server, which never renders, still answers `VIEW`, `FIRE` and `GEOM` intersections the same way, which the server-side re-check of a claimed edge (MP-04) depends on.

## Setup

1. Load the mods for the run. In Eden, open **VR** (for objects) — the terrain cliff case runs on **Malden** or **Altis** (see step 4).
2. Save an empty scenario as `aght_edge_probe.VR`, copy this folder's files except `README.md`.
3. Class lists are in `classes.sqf`. Add or remove classes per run so that each list holds only classes present in the loaded mods; missing classes are skipped and logged.

## Steps

1. Preview. The script spawns each class in a row along the X axis, 40 m apart, waits 3 s, then for each object:
   - casts a grid of probes at the object's four sides from 1 m outside its bounding box, rays at heights 0.5 m to the box top in 0.25 m steps, once per LOD in `GEOM`, `VIEW`, `FIRE`, `ROADWAY`, `PHYSX`;
   - runs the proposed edge finder (`AGHT_fnc_findEdge`) once per LOD pair `["GEOM","VIEW"]`, `["VIEW","GEOM"]`, `["ROADWAY","GEOM"]`;
   - times one call of the finder with `diag_codePerformance` (1000 cycles).
2. Read `AGHT_EDGE` lines in the RPT. Copy them into the Result table (one row per class).
3. In-game, fly the debug camera along the row: green spheres mark found edges, red ones mark rejected candidates; confirm the edges sit on real roof lines, sills and wall tops.
4. Terrain: on Malden or Altis, stand at the top of a terrain cliff (not a rock object) and run `[player] call AGHT_fnc_findEdge` in the debug console; repeat facing a rock object (`Land_W_sharpRock_*` on Malden/Altis) and a slope that is not a cliff.

## Expected

- `GEOM` finds roof edges, wall tops and container tops; `FIRE` and `VIEW` find most of them; `ROADWAY` finds only walkable tops and only from above.
- Trees, bushes, vehicles and units are rejected by type, not by geometry.
- A flat wall face with no top inside the probe range is rejected (no upward surface found).
- Terrain cliffs are found through the terrain branch (`intersectObject` is null), with a top normal pointing up and a drop.
- Cost per finder call is recorded; the target is under 1 ms on the client.

## Result

(blank until run)

| Mod set | Class | Kind | GEOM | VIEW | FIRE | ROADWAY | PHYSX | Edge found (pair) | Room to climb over | µs per call |
|---|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | | |

Terrain cliff: · Rock object: · Slope: · Game version: · Date:

[^edge07]: research/07-engine-edge-detection.md
