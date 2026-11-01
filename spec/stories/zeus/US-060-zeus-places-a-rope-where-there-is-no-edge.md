---
type: User Story
id: US-060
role: zeus
title: Zeus places a rope where there is no edge
kind: mistake
requirements: [MSN-02, FB-03]
description: "As Zeus, I want to be told when a rope I place has no edge, so that I do not think a route is open when it is not."
generated: { by: "claude-code/writer", at: 2026-11-01T21:30:00+01:00 }
---

# US-060 Zeus places a rope where there is no edge

As Zeus, I want to be told when a rope I place has no edge, so that I do not think a route is open when it is not.

## Acceptance criteria

1. Given I place a Hooked rope where no hook can catch, then no rope goes up and I see "No edge a hook can catch here." as a Zeus message.
2. Given the rope limit is reached, then I see the rope limit message and no rope goes up.
