# SPK-03 The reworked edge finder meets the bar of ROPE-03

The spike of `plan/implementation-plan.md`, section 4, run before M01. It serves ROPE-03, PLC-01, CLB-08 and PERF-06. Its result, with the readings, is in `docs/milestones/m01.md`.

## The finder

`spk_fn.sqf` holds the reworked finder, which M01 moves into the mod. `docs/milestones/m01.md` says step by step how it decides.

- **`SPK_fnc_findEdge [touched, arrival, origin]`** is the landing decision of PR-04 step 1.3.
  - It finds the touched surface again and checks its host.
  - On a top, it drags the hook toward the rope's side (the origin) up to the catch depth, over railings no higher than the catch height and down steps.
  - On a face, it goes over the face's end, up to the catch height above, and drags the hook back out from behind it.
  - `SPK_fnc_walk` does the dragging and `SPK_fnc_judge` judges each place the surface falls away: top, host, drop and open.
- **`SPK_fnc_findEdgeTop [feet, facing]`** is the placement scan of PR-05 step 3. It makes the same walk from the top under the feet, up to the placing reach, the way the player faces and turned 30° and 60° each way. The lip must be within 0.5 m up or down of the feet.
- **`SPK_fnc_room [lip, outward]`** is the room check of CLB-08.

`SPK_cfg` holds the values it runs with:
- top normal 0.8
- top depth 0.15 m
- drop 1.5 m
- catch height 1.0 m
- catch depth 3.0 m
- LOD pair `GEOM`, then `VIEW`

## What the mission does

The server sets up the targets in a row on VR, each set straight with its simulation off:
- **The catch targets of ROPE-03:** shop and HQ flat roofs, two houses with balconies and window sills, a stone house, two walls, two containers, the patrol tower and the cargo tower.
- **The miss targets:**
  - a pitched roof and a VR slope
  - two vehicles and a person
  - two wire fences
  - two trees and two bushes, whose models are placed as simple objects because vanilla has no tree or bush class
- **The first 24 rock classes in the config.** The ones with a lip are the rock cliffs.
- **Open ground** is the terrain beside them.

The mission runs in five steps:

1. **The oracle.** For each object, independent of the finder, horizontal rays every 0.05 m up three columns of each of its four sides find each lip. A lip is where an outward face ends upward, with a level top 0.08 m and 0.2 m behind it and nothing within 1.5 m below outside.
2. **The landings.** A landing's touched point is the first `GEOM` surface on its line, and its thrower stands 10 m back along it.
   - **Catch landings.** At each lip (at most 24 per object), hooks arrive from the rope's side, straight on and 45° either way. They come in descending at 15°, 45° and 80° onto the top 0.3 m and 1.5 m in from the lip, and rising at 15° or level onto the face 0.3 m below it. Each must catch. A landing whose first surface is not the aimed point is dropped.
   - **Miss landings.** Each must miss:
     - faces whose face runs on 1.5 m (the catch height plus 0.5 m) above the touched point, three per column, from rising, level and descending hooks
     - the ground at the foot of those faces
     - the slopes, from four sides
     - the vehicles, the person, the fences, the trees and the bushes, from eight sides at three heights and on their tops
     - open ground
3. **The placements.** From the top 0.6 m in from each lip, facing out and turned 40° each way, the placement scan must find a lip within 1.6 m. Standing on a vehicle's roof, on a slope or on open ground, it must find none.
4. **The bar.** `AGH_CHECK|spk03-<class>|PASS|FAIL` per object, `spk03-open-ground`, and `spk03-cost` for PERF-06. Each decision is timed as the mean of 20 repetitions; the largest must be under 1 ms for a landing and under 5 ms for a placement. Each object's wrong decisions are logged by kind of aim, decision and reason, with two examples each.
5. **The LODs and the margins.** Every landing and placement runs again with each other LOD pair (`VIEW`, `FIRE`, `PHYSX`, `ROADWAY`, and `GEOM` with no fallback), and with each value moved up and down, one at a time. Each pass logs `AGH_SPK03|<label>|landings|<right>|of|<n>|placements|...|sig|<checksum>`.

Two files in the mission folder change the run, for trying the finder out:
- `spk_quick.sqf` (any content) skips step 5.
- `spk_debug.sqf`, returning `[[touched, arrival], ...]`, decides the nearest landing to each once, logs every ray it casts, and ends the run.

## How to run it

From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`:

```powershell
.\harness\run.ps1 -Mission tests\spk-03-edge-finder -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\spk-03-edge-finder -Setup dedicated -Clients 1 -Mods cba -CeilingSec 900 -StallSec 500
```

A singleplayer run takes about 3 minutes and a dedicated one about 8. The dedicated run needs only one client, because the server alone decides (P1). Its timing pass is silent for more than the default 90 s, hence `-StallSec`.
