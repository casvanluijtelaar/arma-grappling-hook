---
type: User Story
id: US-074
role: player
title: A long frame does not fling me
kind: system fail
requirements: [CLB-14, CLB-10, MP-06]
description: "As a player, I want my swing to stay the same when my game stutters, so that a frame drop never flings me across the wall or off the rope."
generated: { by: "claude-code/backend", at: 2026-11-04T05:40:31-08:00 }
---

# US-074 A long frame does not fling me

As a player, I want my swing to stay the same when my game stutters, so that a frame drop never flings me across the wall or off the rope.

## Acceptance criteria

1. Given I swing on a rope, when one frame takes half a second, then I move no further in it than 0.05 s of my swing takes me, and I swing on after it on the same path.
2. At 20 frames a second and at 60, the same push off takes me out the same distance within 0.1 m and back onto the wall in the same time within 0.2 s.
3. I stay on the rope through it, and another player sees no jump.
