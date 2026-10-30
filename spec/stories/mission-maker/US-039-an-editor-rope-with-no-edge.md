---
type: User Story
id: US-039
role: mission-maker
title: An editor rope with no edge
kind: mistake
requirements: [MSN-01]
description: "As a mission maker, I want to be told when I place a rope where no hook can catch, so that I do not ship a mission with a broken rope."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-039 An editor rope with no edge

As a mission maker, I want to be told when I place a rope where no hook can catch, so that I do not ship a mission with a broken rope.

- Given I place a rope in the editor where there is no edge a hook can catch, then the editor tells me.
- The rope does not appear in the mission until I move it to an edge.
