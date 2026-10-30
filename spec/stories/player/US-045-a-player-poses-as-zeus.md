---
type: User Story
id: US-045
role: player
title: A player poses as Zeus
kind: malicious intent
requirements: [MSN-02, MP-04]
description: "As a player, I want only Zeus to place and remove ropes from above the game rules, so that a player cannot fake it."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-045 A player poses as Zeus

As a player, I want only Zeus to place and remove ropes from above the game rules, so that a player cannot fake it.

- Given a player who is not Zeus, when their client asks to place or remove a rope as Zeus, then the server refuses.
- Ropes stay as they were.
