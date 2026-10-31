---
type: Research
title: "Engine test: three ways to hold a player on a rope"
description: "Compares attachTo a moved helper, per-frame setVelocityTransformation and per-frame setPosASL for holding a player on a rope, for smoothness, collision, damage and how ladder animations look off a ladder."
status: draft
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

[^eng05]: research/05-engine-player-on-rope.md
[^r14]: research/14-test-automation.md
