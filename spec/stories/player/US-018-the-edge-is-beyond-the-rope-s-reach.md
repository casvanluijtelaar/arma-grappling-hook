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

- Given an edge further away than the rope's length, when my hook reaches it, then it does not catch and falls as a miss.
- A long version of the same item reaches edges the short one does not.
- A grapple gun hook aimed beyond the gun's maximum range does not catch either.
