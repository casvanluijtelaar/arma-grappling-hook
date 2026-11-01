---
type: User Story
id: US-017
role: player
title: The grapple gun misses
kind: error
requirements: [GUN-04, FB-02]
description: "As a player, I want a grapple gun shot that misses to reel its hook back, so that I am never left on a dangling line."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-017 The grapple gun misses

As a player, I want a grapple gun shot that misses to reel its hook back, so that I am never left on a dangling line.

## Acceptance criteria

1. Given I fire the gun and the hook does not catch, or passes the maximum range, then the line reels it back into the gun and nothing lies on the ground.
2. I hear the miss sound and am not moved.
3. Once the hook is back the gun fires again.
