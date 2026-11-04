---
type: Finding
title: "ROPE-03 names as a slope a pitched roof whose surface is as level as a top"
description: "ROPE-03 lists Land_i_House_Small_01_V1_F's pitched roof as a slope a hook must miss, while its roof is as level as ROPE-03 part 1's top, about 26 degrees, so a hook on it dragged back to the eave meets every part of an edge; a hook thrown there caught."
id: M01-002
milestone: M01
raised_by: claude-code/tester
for: claude-code/writer
checks: [US-025-1#pitched]
stories: [US-025]
addressed:
  - { by: claude-code/writer, at: 2026-11-04T14:33:25-08:00, note: "Part 1 holds, grounded in research/07-engine-edge-detection.md section 2, where a slope misses as a steep slope (top normal below 0.8) or a low slope with no drop beyond its lip, and in client ROPE-03, where a hook catches on roof edges. spec/04-functional-requirements.md ROPE-03: a slope target is one steeper than the top-normal setting or one that runs down to the ground with no drop at its foot; a pitched roof no steeper than the top normal is a top and no slope target, its eave with the drop below an edge; Land_i_House_Small_01_V1_F leaves the slope targets, which keep Land_VR_Slope_01_F. docs/milestones/m01.md: SPK-03's row for the pitched roof reads as run as a slope and not a target, with the reason below the table. No edge value changed. US-025-1#pitched holds the pitched roof to a miss, which ROPE-03 does not ask; the tester settles the check." }
verified: []
---

# ROPE-03 names as a slope a pitched roof whose surface is as level as a top

## The promise

`spec/04-functional-requirements.md`, ROPE-03: "the miss targets are a flat wall face, open ground, a slope, ..." and "slope `Land_i_House_Small_01_V1_F` (a pitched roof) and `Land_VR_Slope_01_F`"; the bar: "on the acceptance targets, every catch target catches and every miss target misses".

The same requirement, part 1: "**Top.** A surface that faces up, at least as level as the top-normal setting", 0.8 by default (about 37°), with section 1 calling a top normal of 0.8 "within about 37° of level"; and a hook "back across a top it touched, up to the catch depth, ... and down any step" is dragged to a lip, where the drop and the host decide.

US-025 criterion 1: "Given I throw a hook at a flat wall face, open ground, a slope, ... then it misses."

## What the documents say

Measured from above at 81 points over `Land_i_House_Small_01_V1_F`'s footprint on the geometry LOD, the steepest point of its roof has a normal of z 0.90, about 26° from level; `Land_VR_Slope_01_F`'s steepest is z 0.93, about 22°. Both are tops by part 1. A hook landing on the pitched roof from below its eave and dragged back toward the thrower reaches the eave, a lip with a drop of about 3 m below it, on a building: by parts 1 to 4 an edge, so a catch; by the list of miss targets, a miss.

In the run of 2026-11-04 13:23 Pacific (singleplayer, CBA, `m01-throws`, case `pitched`), a 30 m hook thrown at that roof point arriving from downhill caught (`agh_decided` `catch`), and `US-025-1` fails. A hook on the VR slope missed.

The spec gives two readings for the same throw, and a check cannot tell which the bar holds.

## What it costs

`US-025-1` holds the list: a throw at either slope target must miss, so on this roof it fails while the mod reads part 1, and a check that held part 1 would fail a mod that keeps to the list. A player throwing at a shallow pitched roof cannot know whether a hook there makes a rope they can climb.

## The check

The gap is in a document, so no check decides it. Until the spec says which reading holds, `US-025-1#pitched` holds the list of miss targets and shows what the mod does: `.\acceptance\run.ps1 -Milestone m01 -Checks US-025-1#pitched -NoBuild`.
