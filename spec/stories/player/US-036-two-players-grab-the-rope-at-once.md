---
type: User Story
id: US-036
role: player
title: Two players grab the rope at once
kind: error
requirements: [ROPE-04, MP-04, AUTH-04, AUTH-06]
description: "As a player, I want exactly one of two players who grab a free rope at the same moment to get on, so that the one-at-a-time rule always holds."
generated: { by: "claude-code/writer", at: 2026-10-30T22:45:00+01:00 }
---

# US-036 Two players grab the rope at once

As a player, I want exactly one of two players who grab a free rope at the same moment to get on, so that the one-at-a-time rule always holds.

## Acceptance criteria

1. Given a free rope, when two players ask to get on in the same server frame, then exactly one of them gets on.
2. The other sees "Someone is on this rope." and is never moved onto the rope, not even for a moment.
