---
type: User Story
id: US-067
role: player
title: Push off the wall
kind: feature
requirements: [CLB-12, CLB-14, CLB-02, CLB-04, FB-04, MP-06]
description: "As a player, I want to push off the wall while I am on a rope and swing out and back, so that I can bound down it fast, swing to one side, or jump clear of the wall."
generated: { by: "claude-code/backend", at: 2026-11-04T05:40:31-08:00 }
---

# US-067 Push off the wall

As a player, I want to push off the wall while I am on a rope and swing out and back, so that I can bound down it fast, swing to one side, or jump clear of the wall.

## Acceptance criteria

1. Given I hang on a rope with my feet against the wall, when I press push off, then I swing straight out from the wall and back onto it, and I am still on the rope. With 10 m of rope above my hands I go about 2 m out and am back in about 3.5 s; with 3 m, about 1.3 m out and back in about 2 s.
2. Holding move left or move right as I press push off, I push off at 45° toward that side and swing out and along the wall that way.
3. Holding climb down or slide during a push off pays out rope, so I come back onto the wall lower down and bound down it.
4. I come back onto the wall and stop against it; I never pass through it or bounce off it.
5. Letting go mid-swing leaves the rope with the velocity I have, so I jump off the wall, and the game's own fall damage applies.
6. A push off drains my stamina as climbing up does for as long as it lasts, until I am back on the face; at zero stamina it is refused with the "out of stamina" hint.
7. With no wall within reach of my feet, while I am still swinging away from the wall, at the top, while climbing over, or on my grapple gun's line, push off does nothing.
8. Push off is a key I can rebind, its default my own jump key, the game's "Step over", and on a rope pressing it does not step over or vault; it is also in the scroll menu; the key hint names it when I get on a rope.
9. Another player, on a dedicated server and after joining in progress, sees me swing out and back smoothly, on the path I take, without jumps, and sees the rope run from the lip to my hands as I see it.
