---
type: User Story
id: US-027
role: player
title: Placing a hook where there is no edge
kind: mistake
requirements: [PLC-01, FB-03]
description: "As a player, I want to be told when there is no edge to place a hook on, so that I do not lose time at the wrong spot."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-027 Placing a hook where there is no edge

As a player, I want to be told when there is no edge to place a hook on, so that I do not lose time at the wrong spot.

## Acceptance criteria

1. Given no lip is within reach of my feet, when I choose Place hook, then no rope goes up, I see "No edge a hook can catch here.", and I keep the hook.
2. A step down shorter than the drop setting is not an edge, and placing there is refused the same way.
