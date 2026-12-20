---
type: User Story
id: US-029
role: player
title: I disconnect while on a rope
kind: system fail
requirements: [MP-02, PLAT-09]
description: "As a player, I want a rope to free up when the player on it disconnects, so that it is not blocked for the rest of the mission."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-029 I disconnect while on a rope

As a player, I want a rope to free up when the player on it disconnects, so that it is not blocked for the rest of the mission.

## Acceptance criteria

1. Given a player on a rope, when their game leaves the mission or crashes, then the rope is free as soon as the server learns of it.
2. If the server missed that, the rope is free the moment the next player asks for it.
3. The same holds for a player standing tied to a rope on solid ground (CLB-16): the rope is free and stays up for the next player.
