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

1. The short and the long grapple round each load into and fire from every vanilla 40mm underbarrel launcher, the MX 3GL included.
2. Given I fire a grapple round at an edge within its rope length, then it catches and leaves a rope as a thrown hook does.
3. Given I fire it at an edge beyond its rope length, then it misses, and picking it up gives me the grapple round of the version I fired.
4. The round's hook flies with its loose rope behind it and lies with it after a miss, as a thrown hook's does.
