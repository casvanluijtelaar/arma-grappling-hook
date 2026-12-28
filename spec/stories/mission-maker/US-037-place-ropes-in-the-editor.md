---
type: User Story
id: US-037
role: mission-maker
title: Place ropes in the editor
kind: feature
requirements: [MSN-01, CFG-03]
description: "As a mission maker, I want to place hooked ropes on buildings and cliffs in the editor, so that the mission starts with ways up ready."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-037 Place ropes in the editor

As a mission maker, I want to place hooked ropes on buildings and cliffs in the editor, so that the mission starts with ways up ready.

## Acceptance criteria

1. In the editor I can place a Hooked rope near an edge, and it snaps to the lip and faces out over the drop. In the mission its rope hangs straight down to the first thing a player can stand on.
2. when the mission starts, in singleplayer and on a dedicated server, exactly one rope is up there, and it works like any other rope.
3. An init that runs on every machine, or a respawn module, adds no second rope.
4. Every editor rope goes up even beyond the rope limit, and saving warns me when the mission places more ropes than the limit.
