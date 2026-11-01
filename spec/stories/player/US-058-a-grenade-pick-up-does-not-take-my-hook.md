---
type: User Story
id: US-058
role: player
title: A grenade pick-up does not take my hook
kind: error
requirements: [THR-03, CMP-01]
description: "As a player, I want a missed hook to stay a hook, so that no grenade pick-up takes it and leaves me without it."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-058 A grenade pick-up does not take my hook

As a player, I want a missed hook to stay a hook, so that no grenade pick-up takes it and leaves me without it.

## Acceptance criteria

1. Given my hook missed, with ACE loaded, then ACE's grenade pick-up does not offer it, and Pick up hook does.
2. With Animated Grenade Throwing loaded, its pick-up does not offer it.
3. The hook never explodes or disappears on the ground.
