---
type: User Story
id: US-034
role: player
title: A modified client forces a rope action
kind: malicious intent
requirements: [MP-04, RET-02, ROPE-04, AUTH-01, AUTH-02, AUTH-03, AUTH-09]
description: "As a player, I want the server to refuse a rope action the rules refuse, so that a cheating player cannot drop me or crowd my rope."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-034 A modified client forces a rope action

As a player, I want the server to refuse a rope action the rules refuse, so that a cheating player cannot drop me or crowd my rope.

## Acceptance criteria

1. Given a player is on a rope, when a modified client sends the retrieve request for it, then the server refuses and the rope stays.
2. When a modified client sends a get-on request for an occupied rope, or one that names another player's unit, the server refuses.
3. A request with wrong or missing arguments is dropped without a script error on the server.
4. Every player keeps seeing the rope as the server holds it.
