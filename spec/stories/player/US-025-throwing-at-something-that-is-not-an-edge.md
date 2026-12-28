---
type: User Story
id: US-025
role: player
title: Throwing at something that is not an edge
kind: mistake
requirements: [ROPE-03, FB-01]
description: "As a player, I want a hook that lands on something it cannot hold to fall on and lie where it stops, so that no rope ever hangs from a bare wall, a vehicle or a tree."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-025 Throwing at something that is not an edge

As a player, I want a hook that lands on something it cannot hold to fall on and lie where it stops, so that no rope ever hangs from a bare wall, a vehicle or a tree.

## Acceptance criteria

1. Given I throw a hook at a flat wall face, open ground, a slope, a vehicle, a person, a tree, a bush or a wire fence, with no edge near, then it does not catch: it falls or slides until it lies still, and its rope is laid from there (THR-03).
2. Thrown at a vehicle, a person, a tree, a bush or a wire fence, it falls on to the ground, and neither the hook nor the rope rests on any of them.
3. Thrown at a flat roof, a balcony, a window sill, a wall top, a container, a tower platform or a cliff edge with a real lip, it catches, also where it hits the face up to the catch height below the lip, from every side a hook can arrive, in singleplayer and on a dedicated server, at least 95 times in 100 for each kind of target (ROPE-03). A rock lip whose top rounds over or whose face leans out below it is a rough rounded rock, not held to this (`plan/deferred/06-rough-rounded-rocks.md`).
