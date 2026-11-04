---
type: User Story
id: US-009
role: player
title: Let go at any height
kind: feature
requirements: [CLB-02, CTL-01, CTL-02]
description: "As a player, I want to let go of the rope at any height, so that I can get off it fast when I have to."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-009 Let go at any height

As a player, I want to let go of the rope at any height, so that I can get off it fast when I have to.

## Acceptance criteria

1. On a rope at any height, pressing let go drops me at once.
2. Letting go 2 m above the ground does me no damage; from higher, I take the game's normal fall damage for that height, no more and no less.
3. While I am on a rope, "Let go of the rope" is also in the scroll menu, and choosing it drops me as the key does; off a rope it is not offered.
