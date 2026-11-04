# M00 let go damage

A backend test of M00 (`plan/milestones/m00.md`) for US-009 criterion 2, US-064 criterion 1 and CLB-02 at the height of finding M00-004: a let go held still 8 m up deals the game's own fall damage from that point, no more and no less.

## What the mission does

The server puts the castle tower `Land_Castle_01_tower_F` 60 m north of the player, finds the level top more than 8 m up in each direction from its centre as `tests/m00-let-go-clock` does, and the player `p1` places a long rope from the first spot the hook takes. Every check writes `AGH_CHECK|<id>|PASS|FAIL|<detail>`.

1. `let-go-8m-as-the-game-fall-v0.5-<n>`: the player gets on from the top, climbs down to 8 m, fast and the last metre at the default 0.5 m/s, holds still until its velocity is 0, is healed and lets go with `agh_fnc_letGo`. The fall is traced each frame: height, vertical velocity, animation, and every damage the engine deals. Then the same unit is healed and put at rest at the point it let go from, facing the same way, twice, and each of the game's own falls is traced alike. It passes when the let go's damage and leg damage are within 0.05 of each of the game's two falls.
2. `let-go-8m-as-the-game-fall-v2-whole-<n>`: the same, climbing the whole way down at 2 m/s.
3. `AGH_T|game-falls`: six agents of the player's class are put at rest 8.00 m to 8.10 m up, 2 cm apart, away from the tower, and the leg damage of each landing is logged. It is not judged: it shows how the game's own fall damage steps with the height in the run's setup.

Each check line carries both traces' summaries: the leg damage, the damage, the frames, the fastest fall speed, the height and speed in the last frame before the first hit, and the animations.

## How to run it

From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`:

```powershell
.\harness\run.ps1 -Mission tests\m00-let-go-damage -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\m00-let-go-damage -Setup sp -Mods cba -Define "T_COUNT 10"   # ten let gos of each kind
```

Five let gos of each kind take about 2.5 minutes.

## What it found

On 2026-11-04, game 2.22.154089, singleplayer with CBA, the mod at `db52257`: 67 let gos 8 m up, at 0.5 m/s, at 2 m/s, the whole climb at 0.5 m/s, after a 30 s hold, and with the input, the camera, the HUD and the backpack changed, each did the game's own fall from its point within 0.011 on the leg damage (0.642 to 0.653 against 0.642 to 0.653). The engine simulated the falling player every frame. The agents of `AGH_T|game-falls` took 0.625 on the legs from 8.00 m to 8.08 m and 0.693 from 8.10 m, the values the acceptance mission's player takes (below).

In the acceptance suite's `m00-falls` mission (finding M00-004's case `8x10`), the same build let go 0.616 to 0.637 on the legs in most let gos and 0.682 to 0.684 in one to three of ten, against the game's 0.625 from the point. A trace of those falls, added to a build for the run alone and not kept, showed what differs there: the engine moved the falling player only every ninth or tenth frame, about every 0.06 s, after about 0.11 s of moving it every frame following the let go; a unit put at rest moved every tenth frame from the start. The leg damage follows the last step before the unit touches the ground: a let go whose step ended 1 cm above the ground touched one step later, at -12.6 m/s, and took 0.683. In the same runs, agents put at rest 8.00 m, 8.02 m, 8.04 m, 8.06 m and 8.08 m up took 0.625 on the legs and an agent 8.10 m up took 0.693, in each of nine let gos' runs: the game's own fall damage there steps by 0.07 within 2 cm of height, and a let go from 8.01 m lands on either side of that step. Releasing with a `setPosASL` at the let go, or without the animation reset, left the first 0.11 s of every-frame steps and the 0.683 let gos as they were.
