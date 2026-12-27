---
type: Finding
title: "M06-009 US-048 keeps a climber on the rope at a ledge where CLB-16 stands them on it"
description: "US-048 criterion 1 has a climber whose feet touch a ledge or a roof overhang stay on the rope, where CLB-10 and CLB-16 take them off it, standing, on solid ground with room."
id: M06-009
milestone: M06
raised_by: tester
for: writer
checks: []
stories: [US-048]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T06:30:00+01:00, note: "Changed spec/stories/player/US-048-something-touches-my-feet-while-i-climb.md, criterion 1: the climber stays on the rope at a ledge, sill or overhang with no room above it for a crouch, and is on their feet, off the rope, on one with that room (CLB-16, US-080); CLB-16 is among its requirements, and in spec/stories/coverage.md." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T07:10:00+01:00 }
---

# M06-009 US-048 keeps a climber on the rope at a ledge where CLB-16 stands them on it

## The promise

US-048, criterion 1: "Given I climb past a ledge, a window sill or a roof overhang, when my feet touch it, then I stay on the rope."

CLB-10: "only these take them off: ... and solid ground under their feet away from the rope's foot (CLB-16), which ends the climb as the rope's foot does." US-080 has a climber who comes down onto a ledge the rope runs through step off onto it.

## What the documents say together

Criterion 1 holds for a ledge or a sill too shallow to stand on, which the feet pass over, and not for a ledge with room to stand, which takes the climber off the rope on their feet. The story names both without telling them apart. [M17-007](../m17/007-us-072-says-a-climber-passes-a-ledge-the-rope-runs-through-where-clb-16-stands-them-on-it.md) is the same gap in US-072.

## What it costs the reader

Who reads the story alone takes the step off onto a ledge (US-080) for the fall US-048 promises against.

## The check

None holds the document. `acceptance/m06/US-048-1-i-climb-past-a-sill-my-feet-touch` holds the criterion where the sill is too shallow to stand on.

## The verify of 2026-12-27

Criterion 1 keeps the climber on the rope at a ledge, sill or overhang with no room above it for a crouch, and has them on their feet, off the rope, on one with that room. That agrees with CLB-10, CLB-16 and US-080, criteria 2 and 5, and US-072, criterion 5. `spec/stories/coverage.md` lists US-048 under CLB-16, and US-072, whose requirements name it too. `acceptance/m06/US-048-1-i-climb-past-a-sill-my-feet-touch` holds the sill and passes (`r-20261227-053522-1`): 3528 frames, none off the rope. Closed.
