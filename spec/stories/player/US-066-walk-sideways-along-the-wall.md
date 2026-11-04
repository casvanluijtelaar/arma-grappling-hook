---
type: User Story
id: US-066
role: player
title: Walk sideways along the wall
kind: feature
requirements: [CLB-11, CLB-04, MP-06, AUTH-06]
description: "As a player, I want to walk left and right along the wall while I am on a rope, so that I can reach a window, get around an obstacle or come up beside the enemy instead of under them."
generated: { by: "claude-code/backend", at: 2026-11-04T05:07:44-08:00 }
---

# US-066 Walk sideways along the wall

As a player, I want to walk left and right along the wall while I am on a rope, so that I can reach a window, get around an obstacle or come up beside the enemy instead of under them.

## Acceptance criteria

1. Given I hang on a rope down a wall, when I hold move left or move right, then I move along the wall that way, as I see it facing the wall, at the sideways speed, slowed by my load as climbing is, and I stay where I stop.
2. While I move sideways I can also climb up, climb down or slide, and the rope runs taut from the lip to my hands.
3. I go no further sideways than the sideways reach at my height, and as I climb toward the lip I am brought in, so I reach the top straight below the anchor.
4. Moving sideways drains my stamina as climbing up does; at zero stamina it stops and I see the "out of stamina" hint, while I can still hold, climb down, slide and let go.
5. With no wall within reach of my feet, at the top, or on my grapple gun's line, move left and move right do nothing.
6. By default move left and move right are my own strafe keys while I am on a rope; I can rebind them in the addon controls, and each is also in the scroll menu, where one choice moves me 1 m.
7. Another player, on a dedicated server and after joining in progress, sees me move sideways smoothly and sees the rope run from the lip to my hands as I see it.
8. My client cannot move me further sideways than the server's range: every machine draws the rope through my hands only within that range, and no other machine's rope changes.
