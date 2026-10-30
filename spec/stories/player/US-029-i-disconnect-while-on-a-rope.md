---
type: User Story
id: US-029
role: player
title: I disconnect while on a rope
kind: system fail
requirements: [MP-02]
description: "As a player, I want a rope to free up when the player on it disconnects, so that it is not blocked for the rest of the mission."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-029 I disconnect while on a rope

As a player, I want a rope to free up when the player on it disconnects, so that it is not blocked for the rest of the mission.

- Given a player on a rope, when they disconnect, then the rope is free.
- Any other player can get on it at once.
