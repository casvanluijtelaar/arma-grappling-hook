---
type: User Story
id: US-036
role: player
title: Two players grab the rope at once
kind: error
requirements: [ROPE-04, MP-04]
description: "As a player, I want exactly one of two players who grab a free rope at the same moment to get on, so that the one-at-a-time rule always holds."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-036 Two players grab the rope at once

As a player, I want exactly one of two players who grab a free rope at the same moment to get on, so that the one-at-a-time rule always holds.

- Given a free rope, when two players try to get on it at the same moment, then exactly one gets on.
- The other is refused with the hint that someone is on the rope.
