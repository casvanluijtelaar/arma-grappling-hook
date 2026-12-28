---
type: User Story
id: US-069
role: player
title: The rope lies over a lower roof
kind: feature
requirements: [ROPE-01, ROPE-10, CLB-13, CLB-14, CLB-16, MP-01]
description: "As a player, I want a rope to lie over a lower roof, a ledge or a balcony under the edge it hangs from, and to climb it part by part, so that the rope hangs as a real one would and never runs through a building."
generated: { by: "claude-code/backend", at: 2026-11-04T05:07:44-08:00 }
---

# US-069 The rope lies over a lower roof

As a player, I want a rope to lie over a lower roof, a ledge or a balcony under the edge it hangs from, and to climb it part by part, so that the rope hangs as a real one would and never runs through a building.

## Acceptance criteria

1. Given a hook I throw or fire catches on a roof edge with a lower roof sticking out below it, then the rope hangs down to the lower roof, lies across it, and hangs on down over its edge to the ground, its spare length lying at its end; it never runs through the lower roof.
2. The same holds for a balcony, a ledge, a wall, a rock and a step in the face under the rope, for a thrown and a fired hook alike, and for throws from the side as from the front. The rope of a hook I place, or one put up in the editor or by Zeus, ends on the first of them that I can stand on (US-005).
3. Every machine, a player who joined in progress included, draws the rope through the same corners, every point within 1 m of the server's rope, and no point is ever at the map origin.
4. When I climb down to a lower roof the rope lies across, I stand on it, off the rope (CLB-16), and the rope stays where it lies; climbing up from below, I stop at the lower roof's edge and climb over onto it, by the key or the scroll menu, as at the top, refused with the "no room" hint where there is no room.
5. Standing on that lower roof with both parts in reach, I get on the one I face: facing out over its edge I get on from the top and go on down, and facing the wall I get on at the foot of the part above and go on up. With one part in reach I get on it whichever way I face, and facing none of several I get on the nearest.
6. A slight kink, or a sill or a step less than 0.6 m deep, which the rope is pulled taut over, I climb and slide past on the rope without stopping.
7. Below a lip the rope lies over, I swing about that lip, not about the anchor.
