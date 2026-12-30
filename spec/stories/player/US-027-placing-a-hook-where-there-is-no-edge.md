---
type: User Story
id: US-027
role: player
title: Placing a hook where there is no edge
kind: mistake
requirements: [PLC-01, CTL-02, FB-03, PERF-08]
description: "As a player, I want to be offered to place a hook only where there is an edge for it, and to be told when there is none after all, so that I do not lose time at the wrong spot."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-027 Placing a hook where there is no edge

As a player, I want to be offered to place a hook only where there is an edge for it, and to be told when there is none after all, so that I do not lose time at the wrong spot.

## Acceptance criteria

1. Given no lip is within reach of my feet, then Place hook is not in the scroll menu, whatever hooks I carry.
2. A step down shorter than the drop setting is not an edge, and Place hook is not offered there either.
3. Given I choose Place hook just as I leave the edge, or the edge goes before the server has my request, then no rope goes up, I see "No edge a hook can catch here.", and I keep the hook.
4. Looking for an edge does not slow my game: while I stand still nothing looks, and while I run it takes no more of a frame than PERF-08 allows.
