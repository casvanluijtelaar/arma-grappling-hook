---
type: User Story
id: US-052
role: mission-maker
title: My mission removes all player actions
kind: mistake
requirements: [CTL-03]
description: "As a mission maker, I want the rope actions to stay when my mission removes all player actions or hides the commanding menu, so that my mission's scripts do not break the mod."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-052 My mission removes all player actions

As a mission maker, I want the rope actions to stay when my mission removes all player actions or hides the commanding menu, so that my mission's scripts do not break the mod.

## Acceptance criteria

1. Given my mission removes all actions from the player, then get on, retrieve and place hook are still offered where they apply.
2. Given my mission hides the commanding menu, then every rope action and key still works.
