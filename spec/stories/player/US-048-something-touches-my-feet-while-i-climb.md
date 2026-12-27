---
type: User Story
id: US-048
role: player
title: Something touches my feet while I climb
kind: system fail
requirements: [CLB-10, CLB-16, MP-05]
description: "As a player, I want to stay on the rope when my feet touch a ledge or the server lags, so that I never fall to my death without letting go."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-048 Something touches my feet while I climb

As a player, I want to stay on the rope when my feet touch a ledge or the server lags, so that I never fall to my death without letting go.

## Acceptance criteria

1. Given I climb past a ledge, a window sill or a roof overhang with no room above it for a crouch, when my feet touch it, then I stay on the rope. A ledge or a lower roof with that room is solid ground: with my feet on it I am on my feet, off the rope, and do not fall (CLB-16, US-080).
2. Given the server's frame rate drops or my connection lags while I climb, then I stay on the rope.
3. Given another player gets on or off another rope nearby, then I stay on mine.
4. Given my server blocks one of the mod's remote calls, then I stay on the rope.
