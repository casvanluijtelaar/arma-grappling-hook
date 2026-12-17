---
type: User Story
id: US-022
role: player
title: Out of stamina halfway up
kind: error
requirements: [CLB-04, FB-03]
description: "As a player, I want to be able to hold on when I run out of stamina, so that I can rest instead of falling."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-022 Out of stamina halfway up

As a player, I want to be able to hold on when I run out of stamina, so that I can rest instead of falling.

## Acceptance criteria

1. Given I run out of stamina on a rope with no grapple gun in my hand, then climbing up stops and I see "Too tired to climb."
2. I can still hold on, climb down, slide or let go.
3. While I hold still my stamina recovers, and I can climb up again as soon as any stamina has come back.
