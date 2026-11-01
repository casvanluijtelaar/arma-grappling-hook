---
type: User Story
id: US-048
role: player
title: Something touches my feet while I climb
kind: system fail
requirements: [CLB-10, MP-05]
description: "As a player, I want to stay on the rope when my feet touch a ledge or the server lags, so that I never fall to my death without letting go."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-048 Something touches my feet while I climb

As a player, I want to stay on the rope when my feet touch a ledge or the server lags, so that I never fall to my death without letting go.

## Acceptance criteria

1. Given I climb past a ledge, a window sill or a roof overhang, when my feet touch it, then I stay on the rope.
2. Given the server's frame rate drops or my connection lags while I climb, then I stay on the rope.
3. Given another player gets on or off another rope nearby, then I stay on mine.
4. Given my server blocks one of the mod's remote calls, then I stay on the rope.
