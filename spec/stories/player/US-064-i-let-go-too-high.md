---
type: User Story
id: US-064
role: player
title: I let go too high
kind: mistake
requirements: [CLB-02]
description: "As a player, I want letting go high up to hurt as a fall from that height does, so that I think before I let go."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-064 I let go too high

As a player, I want letting go high up to hurt as a fall from that height does, so that I think before I let go.

## Acceptance criteria

1. Given I let go 3 m or more above the ground, then I take the game's leg damage for a fall from that height.
2. Given I let go 15 m up, then the fall does what the game's own fall from 15 m does, no more and no less. Whether it kills me is the game's, with ACE's medical where ACE is loaded; the mod promises a death at no height (CLB-02).
