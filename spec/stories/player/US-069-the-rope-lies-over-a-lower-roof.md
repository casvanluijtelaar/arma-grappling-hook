---
type: User Story
id: US-069
role: player
title: The rope lies over a lower roof
kind: feature
requirements: [ROPE-10, CLB-13, CLB-14, CLB-16, MP-01]
description: "As a player, I want a rope to lie over a lower roof, a ledge or a balcony that sticks out below the edge it hangs from, and to climb past it, so that the rope hangs as a real one would and never runs through a building."
generated: { by: "claude-code/backend", at: 2026-11-04T05:07:44-08:00 }
---

# US-069 The rope lies over a lower roof

As a player, I want a rope to lie over a lower roof, a ledge or a balcony that sticks out below the edge it hangs from, and to climb past it, so that the rope hangs as a real one would and never runs through a building.

## Acceptance criteria

1. Given a hook catches on a roof edge with a lower roof sticking out below it, then the rope hangs down to the lower roof, lies across it, and hangs on down over its edge to the ground, its spare length lying there; it never runs through the lower roof.
2. The same holds for a balcony, a ledge and a step in the face below the anchor, and for a thrown, fired and placed hook alike.
3. Every machine, a player who joined in progress included, draws the rope over the same edges, every point within 1 m of the server's rope, and no point is ever at the map origin.
4. When I climb down to a lower roof the rope lies across, I stand on it, off the rope (CLB-16), and the rope stays where it lies; climbing up from below, I stop at the lower roof's edge and climb over onto it as at the top, refused with the "no room" hint where there is no room.
5. Standing on that lower roof I can get on the rope from the top at its edge and go on down.
6. A sill or a step too shallow to stand on I climb and slide past on the rope without stopping.
7. Below a lip the rope lies over, I swing about that lip, not about the anchor.
