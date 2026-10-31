---
type: Research
title: "Engine test: how a rope hangs, rests and collides"
description: "Checks how a rope from a fixed anchor hangs and rests, whether it collides with roofs, walls, terrain and players, its length and segment limits, and which anchor set-ups work."
status: draft
generated: { by: "claude-code/research", at: 2026-10-31T00:30:00+01:00 }
sources:
  - { id: eng04, resource: "research/04-engine-ropes.md", read: 2026-10-31 }
  - { id: r14, resource: "research/14-test-automation.md", read: 2026-10-31 }
---

# Engine test: how a rope hangs, rests and collides

Settles open claims in `research/04-engine-ropes.md`[^eng04]: whether a rope from a fixed anchor hangs under gravity, whether its free end rests on terrain and on a roof, whether it collides with a building wall and with a player, how long a rope can be made, what the segment limit does, whether the anchor must be simulated, whether a hidden anchor hides its rope, and the vanilla `Rope` class values (`maxRelLenght`, `maxExtraLenght`, `springFactor`) that decide when a rope breaks from stretch.

## Record

- Game version (`productVersion` is logged), date.
- Mods: none.
- Setup: singleplayer.

## Setup

The test runs through `research/tests/run-test.ps1`[^r14] in singleplayer on VR; its `init.sqf` runs `rope-hang.sqf` at mission start and ends the run.

## Steps

```
powershell -File research/tests/run-test.ps1 -Test rope-hang-and-rest -Setup sp -Mods @()
```

1. The script makes the ropes 15 m ahead of the player, waits 15 s, and logs each rope's type, length, segments, end positions, how far the free end moved in 1 s, and the ropes on its anchor.
2. In place of the player walking into a rope, it puts the player 3 m from the free end of `A-len20`, facing it, and plays the walk forward for 4 s, logging the rope's end and the player each second.
3. How the ropes look is the user's in-game check: whether they sag and swing, whether the long ones lie on the ground, whether the `A-hiddenAnchor` rope shows, and how `B-overRoof` and `B-downWall` meet the tower.

`ropeEndPosition` gives positions above ground level: on VR, where the ground is 5 m above sea level, the free ends lie at 0.2 to 0.4.

## Expected

- `config Rope` shows the vanilla stretch-break values.
- The 150 m rope is cut to 100 m or fails, if the 0.5–100 m range on the `ropeUnwind` page also binds `ropeCreate`.
- `A-seg64` fails or is clamped to 63 segments.
- Free ends come to rest: `endMovedIn1s` near 0, end height (`endAGL` z) near 0 on open ground.
- Unknown, the reason for the test: rope collision with buildings, roof, terrain and players; whether a non-simulated or attached anchor works; the hidden anchor.

## Result

| Check | Observed |
|---|---|
| Rope class values | `Rope`: `maxRelLenght` 1.1, `maxExtraLenght` 20; `springFactor`, `torqueFactor` 0, `dampingFactor` and `segmentType` empty. `Rope` is the only rope class in the vanilla game |
| Longest length reached | 100 m: a rope asked for 150 m was made 100 m long |
| Segment limit behaviour | by default about 2 segments per metre (5 m: 10, 20 m: 40, 30 m: 60), at most 63 (60 m and 100 m: 63). Asking for 10 gives 10, for 63 gives 63, for 64 gives 63 |
| Free end rests on terrain | yes: every free end was still within 1 s after 15 s (moved 0 m), 0.2 to 0.4 m above the ground |
| Rope on roof / through roof | the 30 m rope from an anchor above the cargo tower's roof (start 28.6 m) ended at 0.47 m above the ground, straight below its start: it hangs through the tower instead of lying on the roof. Look: user's check |
| Rope against wall / through wall | the 40 m rope from an anchor 0.5 m outside the tower's bounding box hung to the ground (end 0.42 m); it did not test contact with the wall |
| Rope vs player | the player walked through `A-len20` where it hangs, from 3 m before it to 2.6 m past it; the rope's free end did not move. Whether the rope swings visibly: user's check |
| Non-simulated anchor works | yes: quad bikes with simulation off held their ropes in place |
| Simulated anchor | the quad bike fell to the ground (anchor at 0 m) with its rope still attached |
| Hidden anchor hides rope | the rope exists and hangs like the others; whether it shows is the user's check |

Game version: 2.22.154089 Stable, Windows x64 · Mods: none · Date: 2026-10-31

[^eng04]: research/04-engine-ropes.md
[^r14]: research/14-test-automation.md
