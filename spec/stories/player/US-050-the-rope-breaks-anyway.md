---
type: User Story
id: US-050
role: player
title: The rope breaks anyway
kind: system fail
requirements: [ROPE-07]
description: "As a player, I want a rope the game breaks or deletes to drop me as if I let go and free everything, so that no broken rope blocks the mission."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-050 The rope breaks anyway

As a player, I want a rope the game breaks or deletes to drop me as if I let go and free everything, so that no broken rope blocks the mission.

## Acceptance criteria

1. Given I am on a rope, when the game breaks or deletes the rope or its anchor, then I fall as if I let go.
2. The rope and its actions are gone from every machine, and the rope count is one lower.
3. The rope stays down, and its hook lies at the anchor's foot as a missed hook anyone can pick up.
