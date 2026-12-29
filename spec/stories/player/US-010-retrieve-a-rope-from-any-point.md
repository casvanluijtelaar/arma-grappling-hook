---
type: User Story
id: US-010
role: player
title: Retrieve a rope from any point
kind: feature
requirements: [RET-01, CTL-02]
description: "As a player, I want to take a rope back from wherever I stand along it, so that I can reuse the hook."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-010 Retrieve a rope from any point

As a player, I want to take a rope back from wherever I stand along it, so that I can reuse the hook.

## Acceptance criteria

1. Given nobody is on a rope, when I stand within reach of its hook, its end or any point along it, hanging or lying flat, and choose Retrieve rope, then it comes down on every machine.
2. I get the item it came from, the hook of that length or the round; if it does not fit in my inventory, it lies at my feet.
3. The server's rope count is one lower.
4. Retrieving an editor or Zeus rope gives me the grappling hook of 30 m.
