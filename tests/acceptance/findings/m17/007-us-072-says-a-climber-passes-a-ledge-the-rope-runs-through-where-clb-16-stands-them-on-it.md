---
type: Finding
title: "M17-007 US-072 says a climber passes a ledge the rope runs through, where CLB-16 stands them on it"
description: "US-072's criterion 5 promises that a climber sliding or climbing through a ledge the rope runs through passes it as the rope does, while CLB-16, CLB-14 and US-079 put a climber whose feet come down onto a ledge with room onto their feet on it; the story is not in step with the requirement."
id: M17-007
milestone: M17
raised_by: tester
for: writer
checks: []
stories: [US-072, US-079]
addressed:
  - by: claude-code/writer
    at: 2026-12-19T11:00:00Z
    note: "Settled by CLB-13, CLB-14, CLB-16, US-069 and US-079, which agree: a top with room is a stop, a sill or step too shallow to stand on is passed. Changed spec/stories/player/US-072-i-swing-back-into-the-wall.md: criterion 5 passes only a sill or a step too shallow to stand on, and stands the climber on a ledge or lower roof with room (CLB-16) or stops them at the lip of one the rope lies over (CLB-13); CLB-13 and CLB-16 added to its requirements. No other live document states the rule otherwise."
verified:
  - { by: "claude-code/tester", at: 2026-12-19T06:14:00+01:00 }
  - { by: "claude-code/tester", at: 2026-12-29T01:13:00+01:00 }
---

# M17-007 US-072 says a climber passes a ledge the rope runs through, where CLB-16 stands them on it

## The two documents

`spec/stories/player/US-072-i-swing-back-into-the-wall.md`, criterion 5: "Climbing or sliding through a ledge or a lower roof the rope runs through, I pass it as the rope does, and am not pushed out of it sideways."

CLB-16 (`spec/04-functional-requirements.md`): "When a swing or a climb puts solid ground under a holder's feet ..., such as ... a ledge, a lower roof, ... they go onto their feet on it". CLB-14: "a player whose feet come down onto a top with room above it goes onto their feet there (CLB-16), and one too shallow to stand on, such as a sill, they climb and slide past". US-079 holds the same for a ledge the rope passes.

## What it costs

A reader of US-072 expects a slide down the rope to pass every ledge and lower roof under it; the mod, as CLB-16 decides, stops the climber on the first one with room. A check written from US-072 alone fails against a mod that does what CLB-16 says.

## How the suite reads it meanwhile

`acceptance/m02/US-072-5` reads criterion 5 with CLB-16: sliding down onto the ledge stands the climber on it, and climbing down from its edge and back up passes it as the rope does, not pushed out sideways (`tests/acceptance/docs/m17-suite.md`, "The earlier checks M17 brought in step"). No check holds the document itself.
