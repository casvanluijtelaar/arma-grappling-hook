---
type: User Story
id: US-021
role: player
title: Knocked out or killed on the rope
kind: error
requirements: [CLB-05, CMP-01]
description: "As a player, I want a player who falls unconscious or dies on a rope to fall off, so that the rope is free and the fall is believable."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-021 Knocked out or killed on the rope

As a player, I want a player who falls unconscious or dies on a rope to fall off, so that the rope is free and the fall is believable.

## Acceptance criteria

1. Given a player on a rope, when they fall unconscious or die, then they are released at once and fall, drawn as a whole body on every machine.
2. With ACE loaded, ACE's unconscious state releases them the same way.
3. A player who wakes up lies where they fell and can move and look around.
4. The rope is free for the next player at once.
