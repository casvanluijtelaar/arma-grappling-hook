---
type: User Story
id: US-057
role: player
title: A climber does not jump about
kind: system fail
requirements: [MP-06, PERF-03]
description: "As a player, I want to see a squadmate climb smoothly, so that I can cover them and know where they are."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-057 A climber does not jump about

As a player, I want to see a squadmate climb smoothly, so that I can cover them and know where they are.

## Acceptance criteria

1. Given another player climbs a rope, then I see them move along it smoothly, without jumping back and forth.
2. When they stop, I see them stop at the same point on the rope as they do.
3. This holds on a dedicated server for a player who joined in progress.
