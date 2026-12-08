---
type: User Story
id: US-068
role: player
title: The rope swings as I move on it
kind: feature
requirements: [ROPE-09, MP-01, PERF-01, PERF-02, PERF-05]
description: "As a player, I want the rope to swing as I climb, slide, walk the wall and push off, and to settle when I stop, the same for everyone, so that it looks and feels like a rope and not a rod."
generated: { by: "claude-code/backend", at: 2026-11-04T05:07:44-08:00 }
---

# US-068 The rope swings as I move on it

As a player, I want the rope to swing as I climb, slide, walk the wall and push off, and to settle when I stop, the same for everyone, so that it looks and feels like a rope and not a rod.

## Acceptance criteria

1. Given I am on a rope, when I climb, slide, swing, walk the wall or push off, then the rope below my hands swings, and above my hands it runs from the lip to my hands, taut while I hang at the length of rope above them.
2. When I come to rest or leave the rope, it settles back to hanging still within the settling time.
3. On a dedicated server, for another player watching me, a player who joined in progress and a player who joins while the rope swings, every point of the rope on every machine lies within 1 m of the server's rope, it hangs the same way, and no point is ever at the map origin, while I climb at the default speeds, slide at 3 m/s, swing, walk the wall and push off.
4. A rope nobody is on, once settled, costs no per-frame script on any machine.
5. With 20 ropes up and two players climbing and pushing off, the server's and a client's frame rate stay within 5% of the same mission with no ropes.
