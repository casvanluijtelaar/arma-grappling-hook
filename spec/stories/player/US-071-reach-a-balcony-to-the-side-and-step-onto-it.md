---
type: User Story
id: US-071
role: player
title: Reach a balcony to the side and step onto it
kind: feature
requirements: [CLB-15, CLB-11, CLB-12, CLB-14, CLB-08, FB-03, CTL-02]
description: "As a player, I want to swing to a balcony, a ledge or a window sill beside my rope mid-climb and step off onto it, so that I can get onto any floor of a building, not only its roof."
generated: { by: "claude-code/backend", at: 2026-11-04T05:40:31-08:00 }
---

# US-071 Reach a balcony to the side and step onto it

As a player, I want to swing to a balcony, a ledge or a window sill beside my rope mid-climb and step off onto it, so that I can get onto any floor of a building, not only its roof.

## Acceptance criteria

1. Given a balcony or a ledge to the side of my rope, below its top, when I walk the wall toward it and push off to that side, then my swing carries my feet to it.
2. While my feet are within the reach to step off of its edge, climb over is offered in the scroll menu and acts on its key; pressing it steps me off the rope over that edge, and I end crouched on it.
3. The rope is free behind me and hangs from its anchor as before, and another player can get on it.
4. Where there is no room for a crouching player, such as under a low overhang, climb over is refused with the "no room" hint, and I stay on the rope where I am.
5. The same holds for a window sill I swing in front of, a ledge below me and a lower roof beside my rope.
6. With no such top in reach, climb over is not offered and its key does nothing; at the top it climbs over at the anchor, as always.
7. On a dedicated server the same holds, and the server decides with its own edge and room checks.
