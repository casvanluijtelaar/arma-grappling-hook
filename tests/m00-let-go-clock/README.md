# M00 let go clock

A backend test of M00 (`plan/milestones/m00.md`) for US-009 criterion 1, written for finding M00-002: a player who let go stayed in the air while the game's own clock, `time`, stood still. It lets go many times in one game start, in the order the finding's runs did, and watches the game's clock the whole time, so a stop shows with what the engine said about the game and the player while it lasted, and what started the clock again.

## What the mission does

The server builds the scene and the player `p1` puts a long rope up. The scene is seven containers stacked 40 m north of the player, as in `tests/m00-let-go-falls`, with the rope from their south lip. With `-Define T_SCENES` every mission of the run uses the castle tower `Land_Castle_01_tower_F` 60 m north instead: the mission logs its top and its face in four directions (`AGH_T|castle`) and tries the hook from 0.3 m to 1.2 m in from the edge of each side's level top until one takes (`AGH_T|place`). Every check writes `AGH_CHECK|<id>|PASS|FAIL|<detail>`.

1. `clock-watch`: the player's machine watches the game's clock against the real one, every second of real time. A second in which the game's clock ran less than a fifth of the real one is a stop, logged as `AGH_T|clock|stopped`, `AGH_T|clock|still` every 5 s while it lasts and `AGH_T|clock|resumed` with its length, each with `isGamePaused`, `isGameFocused`, `accTime`, `dialog`, the pause menu, the open displays, the frame rate, the active scripts and the player's simulation, ground contact, velocity, animation, position, climb state and damage. `AGH_T|clock|beat` comes every 10 s, and every key the game's main display gets is logged as `AGH_T|key|<DIK code>`. A stop starts a probe: it watches 15 s, then tries one thing at a time for 10 s each, toggling the player's damage, raising the player 0.5 m, putting the player on the top and setting `accTime` to 1, and logs after each whether the clock ran (`AGH_T|probe|<step>|clockRan=<bool>`). The let gos wait while it runs.
2. `let-go-clock-<kind>-c<cycle>`: three cycles (the mission config value `t_cycles`) of six let gos: with damage off at the top, while climbing down and while climbing up, then with damage on, holding still at 2 m, 3 m and 5 m, got on from below. Each passes when the player is off the rope the next frame, 5 cm lower within 0.3 s of game time (0.8 s while climbing up, which first carries the player up) and on the ground after. Each let go logs where the player was (`AGH_T|letgo`), and its check line carries the engine's view after the wait.
3. With `-Define T_WALL`, the first mission moves the rope's line 0.2 m, 0.4 m, 0.6 m and 0.9 m into the containers' wall instead of the cycles, and lets go 2 m up from each (`AGH_T|wall`), so a held player is let go partly inside the wall.
4. With `-Define T_FOCUS`, in the last mission of the run, `tests/m00-let-go-clock/focus.ps1`, started beside the harness, minimises the game at the mission's `AGH_T|steal` line. The mission logs `AGH_T|focus|minimize` with the engine's view, the game and real seconds over 5 s, and a let go 2 m up made while the game has no focus; then the game gets its window and the focus back. These lines only log.
5. `clock-ran`: the game's clock never stopped during the mission.

## What it showed on 2026-11-03

In four game starts, 222 let gos in thirteen missions, the game's clock never stopped and every let go held to the rope's line dropped the player at once: 146 on the containers, 72 on the castle tower, one of them with the game minimised, where `isGameFocused` was false, the frame rate about 32 and the clock ran on. The keep-alive key of the test machine (F15, every 60 s) reaches the game as `AGH_T|key|0` and changed nothing. Of the four let gos held into the wall, the two from 0.2 m and 0.4 m fell; the two from 0.6 m and 0.9 m left the player standing 2.8 m up inside the containers' face, with the clock running, which the mod never does from a line that hangs clear of the wall.

## How to run it

From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`:

```powershell
.\harness\run.ps1 -Mission tests\m00-let-go-clock,tests\m00-let-go-clock,tests\m00-let-go-clock -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\m00-let-go-clock,tests\m00-let-go-clock -Setup sp -Mods cba -Define T_SCENES
```

The focus round, with the watcher started first and its log in a file of your choice:

```powershell
Start-Process powershell -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','tests\m00-let-go-clock\focus.ps1','-Log',"$env:TEMP\agh-focus.log"
.\harness\run.ps1 -Mission tests\m00-let-go-clock,tests\m00-let-go-clock -Setup sp -Mods cba -Define T_FOCUS
```

One mission takes about 90 s. `harness/gates.ps1 -Gate G3` runs it with both mod sets.
