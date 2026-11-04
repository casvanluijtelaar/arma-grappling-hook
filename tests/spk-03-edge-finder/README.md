# SPK-03 The reworked edge finder meets the bar of ROPE-03

The spike of `plan/implementation-plan.md`, section 4, run before M01. It serves ROPE-03, PLC-01, CLB-08 and PERF-06. Its result, with the readings, is in `docs/milestones/m01.md`.

## The finder

`spk_fn.sqf` holds the reworked finder, which M01 moves into the mod:

- `SPK_fnc_findEdge [touched, arrival, origin]`, the landing decision of PR-04 step 1.3. It finds the surface the hook touched again on the server, checks its host, and finds the lip from there: on a top, by walking across the top toward the rope's side (the origin) up to the catch depth; on a face, by finding a top up to the catch height above the touched point and walking out to the face. At the lip it checks the top's level and depth, its host, the drop on the outer side, and that the lip is open toward the rope's side.
- `SPK_fnc_findEdgeTop [feet, facing]`, the placement scan of PR-05 step 3: the same walk from the top under the feet, up to the placing reach, the way the player faces and turned 30 and 60 degrees each way, with the lip within 0.5 m up or down of the feet.
- `SPK_fnc_room [lip, outward]`, the room check of CLB-08.

`SPK_cfg` holds the values it runs with: top normal 0.8, top depth 0.15 m, drop 1.5 m, catch height 1.0 m, catch depth 3.0 m, LOD pair `GEOM` then `VIEW`.

## What the mission does

The server sets up the targets in a row on VR, each set straight with its simulation off: the catch targets of ROPE-03 (shop and HQ flat roofs, two houses with balconies and window sills, a stone house, two walls, two containers, the patrol tower and the cargo tower), the miss targets (a pitched roof and a VR slope, two vehicles, a person, two wire fences, the first two trees and bushes in the config) and the first 24 rocks in the config, of which the ones with a lip are the rock cliffs. Open ground is the terrain between them.

1. **The oracle.** For each object, independent of the finder, horizontal rays every 0.05 m up three columns of each of its four sides find each lip: where a face that faces out ends upward, with a top behind it and nothing within 1.5 m below outside.
2. **The landings.** At each lip (at most 24 per object), hooks arrive from the rope's side, straight and 45 degrees either way: descending at 15, 45 and 80 degrees onto the top 0.3 m and 1.5 m in from the lip, and rising at 15 degrees and level onto the face 0.3 m below it. Each must catch. Faces whose nearest lip above is more than 1.5 m up (the catch height plus 0.5 m), three per column, take hooks rising, level and descending: each must miss, as must the ground at their foot. The slopes take hooks on their slope from four sides, and the vehicles, the person, the fences, the trees and the bushes take hooks from eight sides at three heights and on their tops: each must miss. A landing's touched point is the first `GEOM` surface on its line, its thrower 10 m back along it.
3. **The placements.** From the top 0.6 m in from each lip, facing out and turned 40 degrees each way, the placement scan must find the lip within 0.6 m; standing on a vehicle's roof, on a slope or on open ground, it must find none.
4. **The bar.** `AGH_CHECK|spk03-<class>|PASS|FAIL` per object, `spk03-open-ground`, and `spk03-cost` for PERF-06: each decision timed over 5 repetitions, the largest under 1 ms for a landing and under 5 ms for a placement.
5. **The LODs and the margins.** Every landing and placement again with each other LOD pair (`VIEW`, `FIRE`, `PHYSX`, `ROADWAY` and `GEOM` with no fallback), and with each value moved up and down, one at a time. Each pass logs `AGH_SPK03|<label>|landings|<right>|of|<n>|placements|...|sig|<checksum>`; the checksum of the decisions compares the singleplayer and dedicated runs.

## How to run it

From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`:

```powershell
.\harness\run.ps1 -Mission tests\spk-03-edge-finder -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\spk-03-edge-finder -Setup dedicated -Clients 1 -Mods cba
```

The server alone decides (P1), so the dedicated run needs one client only to be a server with a player.
