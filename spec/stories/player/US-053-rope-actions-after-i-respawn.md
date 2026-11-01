---
type: User Story
id: US-053
role: player
title: Rope actions after I respawn
kind: system fail
requirements: [CTL-03]
description: "As a player, I want every rope action and key back as soon as I respawn, so that I am not locked out of ropes for the rest of the mission."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-053 Rope actions after I respawn

As a player, I want every rope action and key back as soon as I respawn, so that I am not locked out of ropes for the rest of the mission.

## Acceptance criteria

1. Given I respawn, then get on, retrieve and place hook are offered where they apply, on a dedicated server as in singleplayer.
2. The rope keys work for my new unit.
3. If I died on a rope, that rope was freed when I died.
