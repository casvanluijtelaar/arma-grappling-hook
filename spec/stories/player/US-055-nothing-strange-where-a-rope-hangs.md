---
type: User Story
id: US-055
role: player
title: Nothing strange where a rope hangs
kind: system fail
requirements: [ROPE-08, CMP-01]
description: "As a player, I want the mod's hidden objects never to show up or act as something else, so that no stray launcher, missile or crate appears where a rope hangs."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-055 Nothing strange where a rope hangs

As a player, I want the mod's hidden objects never to show up or act as something else, so that no stray launcher, missile or crate appears where a rope hangs.

## Acceptance criteria

1. Given a rope is up, with or without ACE, then nothing but the rope and the hook shows at its anchor.
2. No ACE interaction offers to crew, load, open or carry the anchor.
3. No object of the mod has an inventory a player can open, except a missed hook's own ground holder.
