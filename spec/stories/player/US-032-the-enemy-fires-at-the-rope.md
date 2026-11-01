---
type: User Story
id: US-032
role: player
title: The enemy fires at the rope
kind: malicious intent
requirements: [ROPE-06, CLB-10]
description: "As a player, I want my rope to hold when the enemy shoots or blasts it, so that the only way to stop me is to stop me."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-032 The enemy fires at the rope

As a player, I want my rope to hold when the enemy shoots or blasts it, so that the only way to stop me is to stop me.

## Acceptance criteria

1. Given a rope is up, when rifle fire or an explosion hits it at its middle, then it stays up.
2. A player on the rope stays on it unless they themselves fall unconscious or die.
3. No action of any player cuts it.
