---
type: User Story
id: US-024
role: player
title: The rope ends above the ground
kind: error
requirements: [CLB-07]
description: "As a player, I want to stop at the end of a rope that does not reach the ground, so that I do not slide off it by surprise."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-024 The rope ends above the ground

As a player, I want to stop at the end of a rope that does not reach the ground, so that I do not slide off it by surprise.

## Acceptance criteria

1. Given a rope whose bottom end is above the ground, when I climb down or slide to its end, then I stop there, holding on.
2. I can climb back up or let go; climbing down and sliding do nothing there.
