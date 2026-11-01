---
type: User Story
id: US-049
role: player
title: Another player tries to grab my grapple line
kind: mistake
requirements: [GUN-05]
description: "As a player, I want nobody else to get on my grapple gun's line, so that the line only ever carries me."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-049 Another player tries to grab my grapple line

As a player, I want nobody else to get on my grapple gun's line, so that the line only ever carries me.

## Acceptance criteria

1. Given I am on my grapple gun's line, then no other player is offered Get on for it.
2. When another client sends a get-on request for my line, the server refuses and I stay as I am.
