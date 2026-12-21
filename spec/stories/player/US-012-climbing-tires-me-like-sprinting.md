---
type: User Story
id: US-012
role: player
title: Climbing tires me like sprinting
kind: feature
requirements: [CLB-04, GEN-02]
description: "As a player, I want climbing to cost stamina and to depend on my load, so that the rope feels like real effort."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-012 Climbing tires me like sprinting

As a player, I want climbing to cost stamina and to depend on my load, so that the rope feels like real effort.

## Acceptance criteria

1. Without ACE advanced fatigue and with no grapple gun in my hand, climbing up and climbing down drain my stamina at half the rate sprinting on the ground does, sliding neither drains nor recovers it, and holding still recovers it as fast as standing still.
2. Carrying half of what a soldier can carry, I climb by hand at three quarters of the hand speed while the load slowdown multiplier is at its default, 0.5; with more, slower, but never slower than the load factor floor allows.
3. With ACE advanced fatigue on, climbing costs me no ACE reserve.
