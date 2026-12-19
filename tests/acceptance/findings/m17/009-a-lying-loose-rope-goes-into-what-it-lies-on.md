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
addressed:
  - { by: "claude-code/backend", at: 2026-12-19T06:20:00+01:00, note: "Built in 66e218d: a lying hook's end of the loose rope is pulled back from the hook's eye toward the holder to the first surface between them, 0.03 m clear of it, and lies no lower than the floor under the holder, so on open ground and at the foot of a wall it lies on the surface and not in it (docs/thrown-hook.md, 'The loose rope'). The roof half of the check was the check's own reading of the rope's segment, which the tester's verify of 6a6be5e set right. This round also keeps that end no more than 0.25 m above the ground below the holder while the hook still stands on its prongs or its side before the server lays it flat, which held the eye 0.30 m to 0.31 m up in about one run of three of acceptance/m17/US-076-1-6. Both checks pass in sp-cba on the round's build, US-076-1-6 four runs in four, run r-20261219-072851-32." }
verified:
  - { by: "claude-code/tester", at: 2026-12-19T08:51:00+01:00 }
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

## The verify of 2026-12-19

- **On open ground** it holds on the mod at 66e218d: `US-076-1-6` passed in `sp-cba` (`r-20261219-045853-1`, `r-20261219-050303-4`).
- **Over a roof's edge** the reading was the check's error. Section 1 reads a lying rope against "the surface it lies on", which is the world's, not the rope's own. The check's ray down took the first thing it met, and the mod's own drawn rope is a surface on the geometry LOD (spec/07, section 6.1: local simple objects of `rope.p3d`): a rope that hangs down a face and turns onto the ground has its own piece above its first point on the ground, which the ray met 0.32 m above that point. The check now passes through the rope's drawn pieces and the bare hook and keeps, per point, the models it passed through; in its run every point's ray passed through `rope.p3d`, and the rope lies on the top at 14.02 over a top at 14, then on the ground at 5.02 over ground at 5. `US-076-3` passed (`r-20261219-050648-6`). In the run before the fix it failed the same way, 0.318 m (`r-20261219-050303-4`).

Both halves hold. The finding has no `addressed` entry, so it stays open by the rule of CLAUDE.md, "Findings", until the backend records the fix of the open-ground half, which these runs then verify.

## The verify of the backend's answer, on the mod at 8349dd2

The answer holds the lying rope within section 1's bars (`docs/thrown-hook.md`, "The loose rope": on the surface, and no more than 0.25 m above the ground while the hook is not yet laid flat, inside the bar of 0.3 m). `US-076-1-6` and `US-076-3` passed in `sp-cba`, run `r-20261219-073637-2`.
