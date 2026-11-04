---
type: User Story
id: US-067
role: player
title: Push off the wall
kind: feature
requirements: [CLB-12, CLB-02, CLB-04, FB-04, MP-06]
description: "As a player, I want to push off the wall while I am on a rope, so that I can bound down it fast, swing past a window, or jump clear of the wall."
generated: { by: "claude-code/backend", at: 2026-11-04T05:07:44-08:00 }
---

# US-067 Push off the wall

As a player, I want to push off the wall while I am on a rope, so that I can bound down it fast, swing past a window, or jump clear of the wall.

## Acceptance criteria

1. Given I hang on a rope with my feet against the wall, when I press push off, then I swing out from the wall to the push-off distance and back onto it in the push-off time, and I am still on the rope.
2. Holding climb down or slide while I push off takes me down at that speed meanwhile, so I bound down the wall; holding move left or move right swings me sideways as well, within the sideways reach.
3. Letting go during a push off leaves the rope with the velocity I have, so I jump off the wall, and the game's own fall damage applies.
4. Each push off costs the stamina of one second of climbing up; at zero stamina it is refused with the "out of stamina" hint.
5. With no wall within reach of my feet, at the top, while climbing over, or on my grapple gun's line, push off does nothing.
6. Push off is a key I can rebind, its default none of Shift+V, Alt+V, V or Shift+X, and it is also in the scroll menu; the key hint names it when I get on a rope.
7. Another player, on a dedicated server and after joining in progress, sees me swing out and back smoothly, without jumps, and sees the rope run from the lip to my hands as I see it.
