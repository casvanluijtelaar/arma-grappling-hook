---
type: User Story
id: US-044
role: player
title: Throw a hook with an animated throw mod
kind: feature
requirements: [CMP-02, CMP-01, THR-01]
description: "As a player, I want my hook to work with the throw mods my unit runs, so that I do not have to pick one or the other."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-044 Throw a hook with an animated throw mod

As a player, I want my hook to work with the throw mods my unit runs, so that I do not have to pick one or the other.

## Acceptance criteria

1. With ACE loaded, a hook thrown with ACE's advanced throw catches on an edge, and lies where it stops without one, as a vanilla throw does.
2. With Animated Grenade Throwing loaded and the hook entered in its "External scripts for grenades" setting, a hook thrown with its throw lands as a vanilla throw does.
3. With either mod loaded, the game's own throw of a hook still lands as without them.
4. With Animated Grenade Throwing loaded and no entry in its setting, a hook thrown with its throw still catches or lies with its rope, and no hook is lost.
