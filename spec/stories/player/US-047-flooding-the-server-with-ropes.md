---
type: User Story
id: US-047
role: player
title: Flooding the server with ropes
kind: malicious intent
requirements: [CFG-03]
description: "As a player, I want new ropes refused once the server's rope limit is reached, so that nobody can drag the server down by putting up ropes without end."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-047 Flooding the server with ropes

As a player, I want new ropes refused once the server's rope limit is reached, so that nobody can drag the server down by putting up ropes without end.

- Given the server has as many ropes up as its limit, when a player throws, fires, places or Zeus places another, then it does not go up.
- The player is told the rope limit is reached.
- Once a rope comes down, a new one can go up.
