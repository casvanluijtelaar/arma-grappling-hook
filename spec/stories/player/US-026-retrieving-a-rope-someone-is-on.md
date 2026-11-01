---
type: User Story
id: US-026
role: player
title: Retrieving a rope someone is on
kind: mistake
requirements: [RET-02, FB-03]
description: "As a player, I want retrieving a rope to be refused while a player is on it, so that I cannot drop a squadmate by accident."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-026 Retrieving a rope someone is on

As a player, I want retrieving a rope to be refused while a player is on it, so that I cannot drop a squadmate by accident.

## Acceptance criteria

1. Given a player is on a rope, when I choose Retrieve rope, then I am refused, I see "Someone is on this rope.", and the rope stays with them on it.
2. Once they are off it, I can retrieve it.
