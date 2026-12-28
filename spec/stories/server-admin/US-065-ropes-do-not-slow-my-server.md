---
type: User Story
id: US-065
role: server-admin
title: Ropes do not slow my server
kind: system fail
requirements: [PERF-01, PERF-02, PERF-04, PERF-05, PERF-06, PLAT-05]
description: "As a server admin, I want ropes to cost my server little, so that the mod does not drag down a full mission."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-065 Ropes do not slow my server

As a server admin, I want ropes to cost my server little, so that the mod does not drag down a full mission.

## Acceptance criteria

1. Given 20 ropes up and two players climbing, then the server's and a client's average frame rate stay within 15% of the same mission without ropes.
2. A rope nobody is on, whatever it lies over, and the loose rope of a missed hook once it lies still, run no per-frame script and send nothing over the network.
3. Working out where hooks hold and laying their ropes takes the server a small share of each frame, the same for one hook and for ten that land at once, whose ropes then come one after another (PERF-06), and a joining player receives each rope as one entry.
4. A headless client runs none of the mod's player code.
