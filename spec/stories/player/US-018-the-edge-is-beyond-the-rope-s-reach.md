---
type: User Story
id: US-018
role: player
title: The edge is beyond the rope's reach
kind: error
requirements: [ROPE-02, GUN-06]
description: "As a player, I want a hook aimed at an edge further away than its rope's length not to catch, so that a rope never appears that could not reach."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-018 The edge is beyond the rope's reach

As a player, I want a hook aimed at an edge further away than its rope's length not to catch, so that a rope never appears that could not reach.

## Acceptance criteria

1. Given an edge further away in a straight line than my hook's rope length, when my hook touches it, then it misses.
2. The long version of the same item catches that edge when it is within the long length.
3. A hook fired from the grapple gun at an edge beyond its rope's length misses, the short hook beyond the short length and the long hook beyond the long length.
