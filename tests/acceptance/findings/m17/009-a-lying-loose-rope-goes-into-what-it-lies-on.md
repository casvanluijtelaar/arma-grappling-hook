---
type: Finding
title: "M17-009 A lying loose rope goes into what it lies on"
description: "On the mod at bdd4d0e, a missed hook's loose rope lies with its hook end 0.12 m under open ground, and a rope that fell over a roof's edge ends 0.32 m inside the foot of the wall below, against a bar of 0.1 m."
id: M17-009
milestone: M17
raised_by: tester
for: backend
checks: [acceptance/m17/US-076-1-6-a-thrown-hook-flies-bare-with-its-rope-as-far-as-ever-and-lies-on-the-ground, acceptance/m17/US-076-3-a-hook-that-misses-on-a-roof-lies-with-its-rope-over-the-edge]
stories: [US-076]
addressed: []
verified: []
---

# M17-009 A lying loose rope goes into what it lies on

## The promise

Section 1, "The loose rope as a check reads it": "lying, no point of it is more than 0.1 m under the surface it lies on nor more than 0.3 m above it but where it crosses an edge". "The loose rope's fall": "a rope that crosses the edge of a roof stays on the roof up to the edge and drops beside it, not through it". ROPE-11, "On a miss": "from a roof it fell across over its edge and down beside it, within the bars of section 1". US-076: a missed hook lies with its rope on the ground or over a roof's edge.

## What the mod does

In `sp-cba`, the check reads each point of the lying rope against the surface found by one ray down on the geometry LOD from 0.5 m above it.

- **On open ground.** p1 throws the short hook at open ground; it misses and comes to rest at [100.006, 74.650, 5.202]. The rope's first point, at the hook, lies at [100.007, 74.678, 4.91], 0.12 m under the ground at 5.03; the rest lies at 5.02. Runs `r-20261219-013322-40` and `r-20261219-030614-80`, the same 0.120 m in both.
- **Over a roof's edge.** p1 throws the short hook onto the top of a 9 m VR block, where it misses and lies. The rope runs back across the top at 14.02 to the lip at y 124.6, then straight down beside the face to [100.102, 124.300, 5.02], where the surface is the block's foot at 5.342: that point and those after it lie 0.32 m inside it. Runs `r-20261219-013427-41`, `r-20261219-013503-42` and `r-20261219-030614-80`, 0.317 m to 0.322 m.

## What it costs the player

The rope that lies with a missed hook is drawn sunk into the ground at the hook and into the foot of a wall below a roof, which is the look of a rope that passes through things, the look M17 was decided to end.

## The checks

- `acceptance/m17/US-076-1-6-a-thrown-hook-flies-bare-with-its-rope-as-far-as-ever-and-lies-on-the-ground` fails with "the loose rope lies on the ground, as long as the short rope": got "point 0 lies 0.120111 m under the surface below it".
- `acceptance/m17/US-076-3-a-hook-that-misses-on-a-roof-lies-with-its-rope-over-the-edge` fails with "the loose rope lies on the top and over its edge, never through it": got "point 21 lies 0.322002 m under the surface below it".
