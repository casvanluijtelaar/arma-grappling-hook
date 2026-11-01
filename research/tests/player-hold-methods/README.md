---
type: Research
title: "Engine test: three ways to hold a player on a rope"
description: "Compares attachTo a moved helper, per-frame setVelocityTransformation and per-frame setPosASL for holding a player on a rope, for smoothness, collision, damage and how ladder animations look off a ladder."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng05, resource: "research/05-engine-player-on-rope.md", read: 2026-10-31 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: three ways to hold a player on a rope

Compares the three ways `research/05-engine-player-on-rope.md`[^eng05] finds to keep a player on a rope and move them along it: `attachTo` a helper object that the script moves, `setVelocityTransformation` on the player each frame (the wiki's own ladder-climb example), and `setPosASL` each frame. For each it records how smooth the climb looks to the climber and to another player, what the camera does, whether gravity or collision fights the method, whether the climber can be hit, and how the vanilla ladder states look off a ladder.

## Record

- Game version (logged), date.
- Mods: none.
- Setup: singleplayer first; then **dedicated** server with two clients, client 1 climbing and client 2 watching from 15 m.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] on VR. Its `init.sqf` runs `hold.sqf` with `attach`, `svt` and `setpos` in turn on the first player's machine and ends the run; on a dedicated server `initServer.sqf` ends it when that player is done.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test player-hold-methods -Setup sp -Mods @()
powershell -File research/tests/run-test.ps1 -Test player-hold-methods -Setup dedicated -Clients 2 -Mods @()
```

Smoothness for the climber and the watcher, camera jumps, clipping, the shots at the climber's legs (step 4) and the ladder states off a ladder (step 5) are in-game checks. The `AGHT_HOLD` lines are in `result.txt` in the run folder under `%TEMP%`.

The in-game checks run in manual mode:

```
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test player-hold-methods -Setup sp -Mods @() -Manual"
powershell -ExecutionPolicy Bypass -Command "& ./research/tests/run-test.ps1 -Test player-hold-methods -Setup dedicated -Clients 2 -Mods @() -Manual"
```

`manual.sqf` gives the climber (the singleplayer player, or p1) scroll actions that run `hold.sqf` with each method, the climb speeds of `research/13-defaults-and-spec-gaps.md` section 1 with the method last chosen (`hold.sqf` takes a speed, a direction and an animation state), and `ladder-states.sqf`, which holds the player 10 m up the wall and plays each ladder state of the player's moves config. A ladder state hides the scroll menu, so "Ladder states: show all, 8 s each, then back down" plays them all in turn. Any other player gets "Watch: stand 15 m from the climber".

## Expected

- `svt` moves smoothly for the climber and, because the velocity is set, for other clients (wiki: the velocity helps other clients predict the position).
- `setpos` may jitter as gravity acts between frames.
- `attach`: the player follows the helper; a community note says an animation attached to a static object can lag.
- Unknown: damage while attached, collision with the wall, and how the ladder states look without a ladder.

## Result

| Check | attach | svt | setpos |
|---|---|---|---|
| Smooth for climber | user's check | user's check | user's check |
| Smooth for watcher (dedicated) | user's check | user's check | user's check |
| Camera glitches | user's check | user's check | user's check |
| Sinks / bounces | no: held at 15.04 m ASL (0.04 above the target) every second of the 10 s hold | no: held at 15.00 m | no: held at 15.00 m |
| Clips into wall | user's check | user's check | user's check |
| Takes damage when shot | not run; no damage and no `HandleDamage` from the hold itself | as attach | as attach |
| `isTouchingGround` / freefall state while held | `isTouchingGround` true at the first climb sample, freefall `[false,false,100]` | `isTouchingGround` false, freefall `[true,false,100]` (falling, not in the freefall pose) | as svt |

Ladder states off a ladder: user's check.

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-10-31 · singleplayer and dedicated (two clients) gave the same values.

Notes: a first dedicated run stopped mid-climb with no error in any log; the repeat ran through.

### Manual run: how it looks and feels

Observed by human:casvanluijtelaar at the screen, connected through Shadow PC, in singleplayer with the manual run above. The quotes are theirs. Each climb is 10 m up the face of a `Land_Cargo_Tower_V1_F`.

| Check | Observed |
|---|---|
| attach, 0.5 m/s, `LadderCivilUpLoop` | "all looked fine, no jerking, no clipping". The animation is "very much a climbing ladder animation, and not a climbing rope", and will not be the final one |
| svt, 0.5 m/s | "still smooth, maybe a little stutter between climbing animation loops, but fine in my opinion. No jumping or clipping" |
| setpos, 0.5 m/s | "feels the same as the other two" |
| Climb up at 0.3 m/s (setpos, `LadderCivilUpLoop`) | "feels right for me, would be a nice number to be configurable by admin" |
| Climb down at 0.5 m/s (setpos, `LadderCivilDownLoop`) | "feels right, again configuration would be useful here" |
| Slide down at 3 m/s (setpos, `LadderCivilStatic`) | the speed: "that's great", configurable as the others. The pose: "the animation is very much for ladders … I think we'll need custom animation" |
| Motor up at 1.0 m/s (setpos, `LadderCivilStatic`) | "feels right, it is faster" |
| Ladder states off a ladder, 10 m up the wall on a hidden helper | 13 states: `LadderCivilStatic`, `LadderCivilOn_Top`, `LadderCivilOn_Bottom`, `LadderCivilUpLoop`, `LadderCivilTopOff`, `LadderCivilDownOff`, `LadderCivilDownLoop`, `LadderRifleStatic`, `LadderRifleOn`, `LadderRifleTopOff`, `LadderRifleDownOff`, `LadderRifleUpLoop`, `LadderRifleDownLoop`. "None of the poses looked very useful, I think we'll have to make custom animations". While a ladder state plays, the scroll menu is not available |
| Smooth for a watcher 15 m away (dedicated) | attach: "looks smooth, no clipping"; svt: "same, smooth"; setpos: "jittery and glitchy". Seen from p2 while p1 climbed at 0.5 m/s and held at the top |
| Takes damage when shot (dedicated, attach) | p2 shot p1 in the legs during the climb. "The getting hit looks realistic"; "hurt but alive looked good". Four 6.5 mm hits fired `HandleDamage` on p1 and killed p1 (damage 1). Then the body went "flailing, glitching, stretching whilst falling to the floor, then staying on the floor in a stretched-out state", while the game kept p1 attached at 15 m in `deadstate` until the hold ended |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-11-01 · Setup: singleplayer; the watcher and damage rows on a dedicated server with two clients, log lines in [manual-2026-11-01-dedicated.txt](manual-2026-11-01-dedicated.txt).

The run's `result.txt` was lost when the machine switched off; the ladder states above are from its RPT, read during the run.

[^eng05]: research/05-engine-player-on-rope.md
[^r14]: research/14-test-automation.md
