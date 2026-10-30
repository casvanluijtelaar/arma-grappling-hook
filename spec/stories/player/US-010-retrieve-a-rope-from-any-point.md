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

- Given nobody is on the rope, when I retrieve it at the anchor, at the bottom or anywhere along it, then the rope comes down.
- The hook and its rope go into my inventory as the item they came from.
