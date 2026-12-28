---
type: User Story
id: US-061
role: player
title: A modified client forges a hook landing
kind: malicious intent
requirements: [AUTH-03, THR-02, ROPE-02]
description: "As a player, I want the server to check every hook landing itself, so that a cheater cannot put a rope on an edge their hook never reached."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-061 A modified client forges a hook landing

As a player, I want the server to check every hook landing itself, so that a cheater cannot put a rope on an edge their hook never reached.

## Acceptance criteria

1. Given a client reports a landing its hook could not have flown to from its origin, at a speed the item does not leave at or on an arc that does not pass there, then no rope goes up.
2. Given a client reports an origin more than 5 m from where the server has that player, now and at the throw the report belongs to (the report tolerance), then no rope goes up.
3. Given a client reports an edge where the server's own edge check finds none, then no rope hangs from there: the server decides where the hook holds or lies, and the rope's every corner.
4. Given a client reports a landing for a hook it never threw, or reports the same landing again, then no rope goes up and no missed hook appears.
