---
type: User Story
id: US-002
role: player
title: Fire a grapple round from a grenade launcher
kind: feature
requirements: [GL-01, GL-02, ROPE-11]
description: "As a player, I want to fire a 40mm grapple round at an edge out of throwing reach, so that I can put a rope up from a distance."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-002 Fire a grapple round from a grenade launcher

As a player, I want to fire a 40mm grapple round at an edge out of throwing reach, so that I can put a rope up from a distance.

## Acceptance criteria

1. The grapple round loads into and fires from every vanilla 40mm underbarrel launcher, the MX 3GL included, and leaves each at the same speed: fired at 45° it carries about 50 m over flat ground. My weapon key reaches the launcher with the round in it, the launcher fires it with its own sound and no throw, and it leaves where I aim, right after I loaded it too.
2. Given I fire a grapple round at an edge beyond my throw, then it catches and leaves a rope of 100 m as a thrown hook does, which reaches back to me.
3. When I retrieve its rope, I have the grapple round again and can load and fire it.
4. The round's hook flies with its loose rope behind it, and with no edge near it lies where it stops with its rope laid from there, as a thrown hook's does (US-016).
