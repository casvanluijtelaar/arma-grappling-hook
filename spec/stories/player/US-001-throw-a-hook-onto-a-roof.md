---
type: User Story
id: US-001
role: player
title: Throw a hook onto a roof
kind: feature
requirements: [THR-01, THR-02, ROPE-01, FB-01, FB-02]
description: "As a player, I want to throw a grappling hook onto a roof edge, so that I leave a rope my squad and I can climb."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-001 Throw a hook onto a roof

As a player, I want to throw a grappling hook onto a roof edge, so that I leave a rope my squad and I can climb.

## Acceptance criteria

1. Given I select the thrown hook with the game's throwable selection, when I throw it at a flat roof's edge within its rope length, then it catches and within one second a rope hangs taut from the lip down the face.
2. The rope runs from the lip toward where I threw from, its spare length lies on the ground toward me in the same place for every player, and it is not attached to me.
3. I, and players within about 50 m, hear the catch sound once, at the anchor.
4. The hook has left my inventory, and the server's rope count is one higher.
