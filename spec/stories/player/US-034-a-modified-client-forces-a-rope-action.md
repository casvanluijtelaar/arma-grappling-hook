---
type: User Story
id: US-034
role: player
title: A modified client forces a rope action
kind: malicious intent
requirements: [MP-04, RET-02, ROPE-04]
description: "As a player, I want the server to refuse a rope action the rules refuse, so that a cheating player cannot drop me or crowd my rope."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-034 A modified client forces a rope action

As a player, I want the server to refuse a rope action the rules refuse, so that a cheating player cannot drop me or crowd my rope.

- Given a player is on a rope, when a modified client asks to retrieve it, then the server refuses and the rope stays.
- When a modified client asks to put a second player on an occupied rope, the server refuses.
- Every player keeps seeing the rope as the server holds it.
