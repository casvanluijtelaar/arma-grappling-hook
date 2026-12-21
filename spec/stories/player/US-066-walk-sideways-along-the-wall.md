---
type: User Story
id: US-066
role: player
title: Walk sideways along the wall
kind: feature
requirements: [CLB-11, CLB-14, CLB-04, MP-06, AUTH-06]
description: "As a player, I want to walk left and right along the wall while I am on a rope, and swing back under the rope when I stop, so that I can reach a window, get around an obstacle or come up beside the enemy instead of under them."
generated: { by: "claude-code/backend", at: 2026-11-04T05:40:31-08:00 }
---

# US-066 Walk sideways along the wall

As a player, I want to walk left and right along the wall while I am on a rope, and swing back under the rope when I stop, so that I can reach a window, get around an obstacle or come up beside the enemy instead of under them.

## Acceptance criteria

1. Given I hang on a rope with my feet against a wall, when I hold move left or move right, then I walk along the wall that way, as I see it facing the wall, at up to the sideways speed, slowed by my load as climbing is.
2. While I hold the key I walk on until gravity's pull back under the rope's top matches my push, about 30° off straight below the top on a straight wall, to the side by about half the rope above my hip, and I stay there while I hold it.
3. When I release the key, I swing back under the rope's top, past it a little at most and back once at most, my feet braking me on the wall, and come to rest straight below it within a swing or two; from a swing 2 m out I am at rest within 15 s.
4. While I walk the wall I can also climb up, climb down or slide. As I climb toward the top the swing narrows with the rope, and I reach the top straight below the anchor.
5. Walking the wall drains my stamina as climbing up does; at zero stamina it stops and I see the "out of stamina" hint, while I can still hold on, swing, climb down, slide and let go.
6. With no wall within reach of my feet, such as while I swing clear of it, or at the top, move left and move right do nothing.
7. By default move left and move right are my own strafe keys while I am on a rope; I can rebind them in the addon controls, and each is also in the scroll menu, where one choice walks me 1 m that way, or until gravity holds me, and then lets me swing back.
8. Another player, on a dedicated server and after joining in progress, sees me walk and swing back smoothly, on the path I take, and sees the rope run from the lip to my hip as I see it.
9. My client cannot move me further from the rope's top than the server's length of rope above my hip, plus the range tolerance: every machine draws the rope through my hip only within that range, and no other machine's rope changes.
