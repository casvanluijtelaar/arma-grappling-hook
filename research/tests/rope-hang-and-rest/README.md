---
type: Research
title: "Engine test: how a rope hangs, rests and collides"
description: "Checks how a rope from a fixed anchor hangs and rests, whether it collides with roofs, walls, terrain and players, its length and segment limits, and which anchor set-ups work."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng04, resource: "research/04-engine-ropes.md", read: 2026-10-31 }
---

# Engine test: how a rope hangs, rests and collides

Settles open claims in `research/04-engine-ropes.md`[^eng04]: whether a rope from a fixed anchor hangs under gravity, whether its free end rests on terrain and on a roof, whether it collides with a building wall and with a player, how long a rope can be made, what the segment limit does, whether the anchor must be simulated, whether a hidden anchor hides its rope, and the vanilla `Rope` class values (`maxRelLenght`, `maxExtraLenght`, `springFactor`) that decide when a rope breaks from stretch.

## Record

- Game version (`productVersion` is logged), date.
- Mods: none.
- Setup: singleplayer.

## Setup

1. In Eden, open the VR map, place one playable rifleman, enable the debug console (Attributes > General > Debug Console: Available for everyone), save as `aght_rope_hang.VR`.
2. Copy `rope-hang.sqf` into the mission folder.

## Steps

1. Play the mission. Face open ground. Run `[] execVM "rope-hang.sqf";` in the debug console (Local Exec).
2. Wait about 20 seconds until the `done` line appears.
3. Copy the `AGHT_ROPE` lines from the RPT next to this README as `result-<version>.txt`.
4. Look at the ropes and note: do they sag and swing, do the long ones lie on the ground, is the `A-hiddenAnchor` rope visible, does `B-overRoof` lie on the tower roof or fall through it, does `B-downWall` hang against the wall or pass through it, and does its spare length lie on the ground.
5. Walk into a hanging rope. Note whether the rope moves, whether it pushes or blocks the player, or whether the player walks through it.

## Expected

- `config Rope` shows the vanilla stretch-break values.
- The 150 m rope is cut to 100 m or fails, if the 0.5–100 m range on the `ropeUnwind` page also binds `ropeCreate`.
- `A-seg64` fails or is clamped to 63 segments.
- Free ends come to rest: `endMovedIn1s` near 0, end height (`endAGL` z) near 0 on open ground.
- Unknown, the reason for the test: rope collision with buildings, roof, terrain and players; whether a non-simulated or attached anchor works; the hidden anchor.

## Result

(blank until run)

| Check | Observed |
|---|---|
| Rope class values | |
| Longest length reached | |
| Segment limit behaviour | |
| Free end rests on terrain | |
| Rope on roof / through roof | |
| Rope against wall / through wall | |
| Rope vs player | |
| Non-simulated anchor works | |
| Simulated anchor | |
| Hidden anchor hides rope | |

Game version: · Mods: · Date:

[^eng04]: research/04-engine-ropes.md
