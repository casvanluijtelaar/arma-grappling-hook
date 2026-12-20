---
type: User Story
id: US-077
role: player
title: Attached to the grapple gun's rope on foot
kind: feature
requirements: [GUN-02, ROPE-04, CLB-05, CLB-14, FB-03, AUTH-06]
status: deprecated
description: "As a player, I want to be attached to my grapple gun's rope the moment it catches and still walk and fight, so that I can get to the wall under fire and go straight up."
generated: { by: "claude-code/backend", at: 2026-12-17T22:00:00+01:00 }
---

# US-077 Attached to the grapple gun's rope on foot

This story is deprecated. A grapple gun shot ties nobody to its rope: it is a throw from the gun, and the shooter walks to the rope and gets on as on any rope (GUN-02, US-003). This is the user's decision of 2026-12-20 (`human:casvanluijtelaar`): "being far from the wall when shooting the rope and then being stuck to it and having to walk is also too glitchy". Standing tied to a rope on solid ground, held back and caught, is US-079 (CLB-16). The criteria below are kept as the story was written and are tested by nothing.

As a player, I want to be attached to my grapple gun's rope the moment it catches and still walk and fight, so that I can get to the wall under fire and go straight up.

## Acceptance criteria

1. Given the hook I fired caught, then I walk, run, crouch, switch weapons, shoot and reload as I do without a rope, and every player sees the rope run from the edge to my hip.
2. My move keys walk me; only at the wall does climb up take me up the rope.
3. When I let go, the rope comes off me where I stand, and stays up and free.
4. When I have walked out the rope's whole length, it holds me back: I can go any way that keeps me within it, and a step further stops me as a wall would, without throwing me back; the rope stays on me.
5. When I step off a roof or a ledge and fall further than the rope's slack, the rope catches me: I hang at its end and swing, unhurt, and can climb up or down, or let go, as on any rope. A fall that reaches the ground first lands as it would without a rope, and I stay attached.
6. When I get into a vehicle, fall unconscious or die, the rope is free at once and stays up.
7. While I am attached, another player who asks for the rope is told someone is on it, and nobody can retrieve it.
8. Given I fire the gun while I hang on a rope, sit in a vehicle or am attached to another rope, then its rope goes up free and I stay as I am.
