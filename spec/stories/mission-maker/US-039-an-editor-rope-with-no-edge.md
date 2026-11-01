---
type: User Story
id: US-039
role: mission-maker
title: An editor rope with no edge
kind: mistake
requirements: [MSN-01, MSN-03]
description: "As a mission maker, I want to be told when I place a rope where no hook can catch, so that I do not ship a mission with a broken rope."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-039 An editor rope with no edge

As a mission maker, I want to be told when I place a rope where no hook can catch, so that I do not ship a mission with a broken rope.

## Acceptance criteria

1. Given I place a Hooked rope where no hook can catch, then the editor shows its red warning once, when the placement settles, and not while I drag it.
2. Saving the mission shows the warning again for each such rope.
3. In the mission, no rope appears there.
