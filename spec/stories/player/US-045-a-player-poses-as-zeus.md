---
type: User Story
id: US-045
role: player
title: A player poses as Zeus
kind: malicious intent
requirements: [MSN-02, MP-04, AUTH-05]
description: "As a player, I want only Zeus to place and remove ropes from above the game rules, so that a player cannot fake it."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-045 A player poses as Zeus

As a player, I want only Zeus to place and remove ropes from above the game rules, so that a player cannot fake it.

## Acceptance criteria

1. Given a player who is not Zeus, when their client sends the Zeus place or remove request, then the server refuses and every rope stays as it was.
2. When a client sends a Zeus request naming the Zeus player's unit from another machine, the server refuses.
