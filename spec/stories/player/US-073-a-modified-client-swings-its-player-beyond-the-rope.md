---
type: User Story
id: US-073
role: player
title: A modified client swings its player beyond the rope
kind: malicious intent
requirements: [AUTH-06, AUTH-03, CLB-15]
description: "As a player, I want the server to bound where a climber can be on a rope, so that a cheater cannot fly about on a rope or step off it onto a top it never reached."
generated: { by: "claude-code/backend", at: 2026-11-04T05:40:31-08:00 }
---

# US-073 A modified client swings its player beyond the rope

As a player, I want the server to bound where a climber can be on a rope, so that a cheater cannot fly about on a rope or step off it onto a top it never reached.

## Acceptance criteria

1. Given a client moves its climbing player further from the rope's top than the server's length of rope above their hip, plus the range tolerance, or above the top, then every other machine and the server draw the rope through the nearest point within that range, and no rope's state changes on any machine. A move of more than 5 m in one frame is the one exception, as the climber's own machine cannot tell it from a mission's or an admin's: it takes that player off the rope, which is free, as a let go is (CLB-10, MP-02), and no other rope changes.
2. Given a client asks to step off onto a top that is not within the reach to step off of its player's feet as the server has them, or where the server's room check finds no room, then the server refuses, and the player stays on the rope.
3. Given a client asks to climb over or step off for a player who is not the rope's holder, nothing happens.
