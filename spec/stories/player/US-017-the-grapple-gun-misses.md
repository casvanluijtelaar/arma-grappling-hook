---
type: User Story
id: US-017
role: player
title: The grapple gun misses
kind: error
requirements: [GUN-04, ROPE-11, FB-02]
description: "As a player, I want a grapple gun shot that misses to leave its hook where I can find it, so that I can pick it up and try again."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-017 The grapple gun misses

As a player, I want a grapple gun shot that misses to leave its hook where I can find it, so that I can pick it up and try again.

## Acceptance criteria

1. Given I fire the gun and the hook does not catch, then it falls to the ground with its loose rope and lies there.
2. Given I fire it where there is nothing within its rope's length, the sky included, then the hook flies on as the shot takes it, its rope does not stop it, and it lies where it comes down with all its rope, nothing of it left where I fired from.
3. I hear the miss sound and am not moved.
4. When I pick the hook up I have the gun hook I fired, the same version, and I can load it into the gun and fire it.
