---
type: User Story
id: US-047
role: player
title: Flooding the server with ropes
kind: malicious intent
requirements: [CFG-03, AUTH-09, PERF-07]
description: "As a player, I want new ropes refused once the server's rope limit is reached, so that nobody can drag the server down by putting up ropes without end."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-047 Flooding the server with ropes

As a player, I want new ropes refused once the server's rope limit is reached, so that nobody can drag the server down by putting up ropes without end.

## Acceptance criteria

1. Given the rope count is at the limit, when a player throws a hook or fires one from a launcher or the grapple gun at an edge, then no rope goes up, the hook falls as a miss, and the player sees "The server's rope limit is reached."
2. When a player places a hook, it is refused with the same hint and they keep the hook; when Zeus places a rope, Zeus sees the rope limit message.
3. Once a rope comes down, a new one can go up.
