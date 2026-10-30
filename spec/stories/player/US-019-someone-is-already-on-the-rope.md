---
type: User Story
id: US-019
role: player
title: Someone is already on the rope
kind: error
requirements: [ROPE-04, CTL-03]
description: "As a player, I want to be told when a rope is taken, so that I know to wait instead of pressing keys that do nothing."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-019 Someone is already on the rope

As a player, I want to be told when a rope is taken, so that I know to wait instead of pressing keys that do nothing.

- Given another player is on a rope, when I try to get on it, then I am refused.
- A short hint tells me someone is on the rope.
- When they get off, I can get on.
