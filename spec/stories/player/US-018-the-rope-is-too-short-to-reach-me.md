---
type: User Story
id: US-018
role: player
title: The rope is too short to reach me
kind: error
requirements: [ROPE-02, GUN-06]
description: "As a player, I want a hook that lands further away than its rope is long to hold and leave its rope ending short of me, so that I see how far it reaches and can walk to it."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-018 The rope is too short to reach me

As a player, I want a hook that lands further away than its rope is long to hold and leave its rope ending short of me, so that I see how far it reaches and can walk to it.

## Acceptance criteria

1. Given an edge further away in a straight line than my hook's rope is long, when my hook touches it, then it catches, and its rope runs from the hook back toward me for its whole length and ends there.
2. Where the rope runs out on its way down a face, its end hangs in the air, and I can get on it only where I can reach it; where it runs out on its way up something, it ends at the foot of that.
3. The hook of 30 m, landing where the hook of 15 m did, reaches further back.
4. The same holds for a hook fired from the grapple gun further than its rope of 100 m, or than the length the server sets for it.
