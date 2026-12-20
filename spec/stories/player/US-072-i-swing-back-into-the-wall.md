---
type: User Story
id: US-072
role: player
title: I swing back into the wall
kind: mistake
requirements: [CLB-14, CLB-10, CLB-13, CLB-16]
description: "As a player, I want the wall to stop me when I swing back into it too hard, so that I never pass through it, stick in it or fall off the rope."
generated: { by: "claude-code/backend", at: 2026-11-04T05:40:31-08:00 }
---

# US-072 I swing back into the wall

As a player, I want the wall to stop me when I swing back into it too hard, so that I never pass through it, stick in it or fall off the rope.

## Acceptance criteria

1. Given I push off, or release the walk key far out along the wall, when I swing back into the wall, then I stop against it with my feet on it, with no part of me through it, and I do not bounce off it.
2. Swinging along a face past its end and round a corner, the face round the corner stops me as well.
3. A railing, a rock, a vehicle or a tree in the way of my swing stops me as a wall does.
4. I stay on the rope through all of it.
5. Climbing or sliding past a sill or a step in the face too shallow to stand on, which the rope runs over or through, I pass it as the rope does, and am not pushed out of it sideways. A ledge or a lower roof with room for a crouch above it is not passed: climbing down or sliding onto it I go onto my feet on it, off the rope (CLB-16, US-080); climbing up under one the rope runs through I stop below it and do not climb through it (CLB-14, US-080); and climbing up to the lip of one the rope lies over I stop there and climb over onto it (CLB-13, US-069).
