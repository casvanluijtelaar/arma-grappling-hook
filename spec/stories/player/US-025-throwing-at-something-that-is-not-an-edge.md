---
type: User Story
id: US-025
role: player
title: Throwing at something that is not an edge
kind: mistake
requirements: [ROPE-03, FB-01]
description: "As a player, I want a hook that lands on something it cannot hold to fall as a miss, so that I never climb a rope that holds on nothing."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-025 Throwing at something that is not an edge

As a player, I want a hook that lands on something it cannot hold to fall as a miss, so that I never climb a rope that holds on nothing.

## Acceptance criteria

1. Given I throw a hook at a flat wall face, open ground, a slope, a vehicle, a person, a tree, a bush or a wire fence, then it misses.
2. It falls as a missed hook and I can pick it up.
3. Thrown at a flat roof, a balcony, a window sill, a wall top, a container, a tower platform or a cliff edge with a real lip within reach, it catches, from every side a hook can arrive, in singleplayer and on a dedicated server, at least 95 times in 100 for each kind of target (ROPE-03). A rock lip whose top rounds over or whose face leans out below it is a rough rounded rock, not held to this (`plan/deferred/06-rough-rounded-rocks.md`).
