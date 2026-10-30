---
type: User Story
id: US-026
role: player
title: Retrieving a rope someone is on
kind: mistake
requirements: [RET-02]
description: "As a player, I want retrieving a rope to be refused while a player is on it, so that I cannot drop a squadmate by accident."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-026 Retrieving a rope someone is on

As a player, I want retrieving a rope to be refused while a player is on it, so that I cannot drop a squadmate by accident.

- Given a player is on a rope, when I try to retrieve it, then I am refused and the rope stays.
- A short hint tells me someone is on the rope.
