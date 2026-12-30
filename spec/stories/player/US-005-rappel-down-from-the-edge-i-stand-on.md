---
type: User Story
id: US-005
role: player
title: Rappel down from the edge I stand on
kind: feature
requirements: [ITM-01, PLC-01, PLC-02, CLB-01]
description: "As a player, I want to place a hook at the edge I stand on and go down its rope, so that I can get off a roof or a cliff without a ladder."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-005 Rappel down from the edge I stand on

As a player, I want to place a hook at the edge I stand on and go down its rope, so that I can get off a roof or a cliff without a ladder.

## Acceptance criteria

1. Given I stand within reach of a roof edge with a grappling hook, when I choose Place hook, then a rope hangs from the lip straight down the face below me to the first thing I can stand on, a balcony, a ledge, a lower roof or the ground, its spare length lying there, and the hook leaves my inventory. On what I cannot stand on, a slanted rock or a sill, it goes on down.
2. I can get on the rope from the top and hang at the anchor.
3. From there I can climb down or slide down to the ground, and I end up standing.
4. The hook I place is the one I throw: chosen for a throw or not, it can be placed, and one I threw and took back I can place, and the other way round.
5. Given I carry a hook of 15 m and one of 30 m, then at an edge I am offered "Place hook (15 m)" and "Place hook (30 m)", and the one I choose is the one that leaves my inventory, its rope of that length.
6. Given I walk up to an edge with a grappling hook, then Place hook is in the scroll menu within about half a second of my getting there, and it goes as I walk away.
