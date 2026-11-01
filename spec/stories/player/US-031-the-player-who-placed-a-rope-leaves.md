---
type: User Story
id: US-031
role: player
title: The player who placed a rope leaves
kind: system fail
requirements: [MP-03, PLAT-09]
description: "As a player, I want a rope to stay when the player who put it up leaves, so that my squad's way up does not vanish."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-031 The player who placed a rope leaves

As a player, I want a rope to stay when the player who put it up leaves, so that my squad's way up does not vanish.

## Acceptance criteria

1. Given a rope a player put up, when that player leaves the mission or crashes, then the rope stays.
2. Any player can still get on it and retrieve it.
