---
type: Research
title: "Engine test: three ways to hold a player on a rope"
description: "Compares attachTo a moved helper, per-frame setVelocityTransformation and per-frame setPosASL for holding a player on a rope, for smoothness, collision, damage and how ladder animations look off a ladder."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng05, resource: "research/05-engine-player-on-rope.md", read: 2026-10-31 }
---

# Engine test: three ways to hold a player on a rope

Compares the three ways `research/05-engine-player-on-rope.md`[^eng05] finds to keep a player on a rope and move them along it: `attachTo` a helper object that the script moves, `setVelocityTransformation` on the player each frame (the wiki's own ladder-climb example), and `setPosASL` each frame. For each it records how smooth the climb looks to the climber and to another player, what the camera does, whether gravity or collision fights the method, whether the climber can be hit, and how the vanilla ladder states look off a ladder.

## Record

- Game version (logged), date.
- Mods: none.
- Setup: singleplayer first; then **dedicated** server with two clients, client 1 climbing and client 2 watching from 15 m.

## Setup

1. In Eden, VR map, two playable riflemen (one is enough for singleplayer), debug console enabled. Copy `hold.sqf` into the mission folder (inside the PBO for the dedicated run).

## Steps

1. Face open ground. Run `["attach"] execVM "hold.sqf";` (Local Exec, on the climbing player's machine). A cargo tower appears; the player climbs its face for 20 s in `LadderCivilUpLoop`, holds 10 s in `LadderCivilStatic`, then is put back on the ground.
2. Repeat with `["svt"]` and `["setpos"]`.
3. In each run, note: smoothness for the climber (first and third person), camera jumps, whether the feet and hands stay near the wall, whether the player sinks or bounces between frames. In the dedicated run, client 2 notes how smooth the climber looks.
4. In the dedicated run, client 2 fires a few rounds at the climber's legs during the hold. Note whether the climber takes damage (`hits` in the log).
5. Optional: during a hold, run `player switchMove ["LadderCivilTopOff"];` and `player switchMove ["LadderRifleStatic"];` and note what each looks like off a real ladder.
6. Collect the `AGHT_HOLD` lines next to this README as `result-<version>.txt`.

## Expected

- `svt` moves smoothly for the climber and, because the velocity is set, for other clients (wiki: the velocity helps other clients predict the position).
- `setpos` may jitter as gravity acts between frames.
- `attach`: the player follows the helper; a community note says an animation attached to a static object can lag.
- Unknown: damage while attached, collision with the wall, and how the ladder states look without a ladder.

## Result

(blank until run)

| Check | attach | svt | setpos |
|---|---|---|---|
| Smooth for climber | | | |
| Smooth for watcher (dedicated) | | | |
| Camera glitches | | | |
| Sinks / bounces | | | |
| Clips into wall | | | |
| Takes damage when shot | | | |
| `isTouchingGround` / freefall state while held | | | |

Ladder states off a ladder: 

Game version: · Mods: · Date:

[^eng05]: research/05-engine-player-on-rope.md
