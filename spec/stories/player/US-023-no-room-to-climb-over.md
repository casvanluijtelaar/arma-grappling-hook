---
type: User Story
id: US-023
role: player
title: No room to climb over
kind: error
requirements: [CLB-06, CLB-08, FB-03]
description: "As a player, I want to be told when there is no room to climb over at the top, so that I am not stuck guessing."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-023 No room to climb over

As a player, I want to be told when there is no room to climb over at the top, so that I am not stuck guessing.

## Acceptance criteria

1. Given there is no room above the lip for a crouching player, when I press climb over, then I stay hanging at the top and see "No room to climb over here."
2. I can still wait, climb down, slide or let go.
