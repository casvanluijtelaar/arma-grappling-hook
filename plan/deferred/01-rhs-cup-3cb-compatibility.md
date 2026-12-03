---
type: Deferred
title: RHS, CUP and 3CB compatibility
description: "Making the 40mm grapple round load in the launchers of RHS, CUP and 3CB, and hooks catch on their buildings, in a compatibility addon if it needs one."
id: DEF-01
state: open
milestone: null
generated: { by: "claude-code/writer", at: 2026-11-01T12:00:00+01:00 }
---

# RHS, CUP and 3CB compatibility

## Summary

CMP-03 asks that the 40mm grapple round fires from the 40mm launchers of RHS, CUP and 3CB, and that hooks catch on the buildings of those mods. The first version is built and checked against vanilla Arma 3 with CBA. Support for the three mod sets is later work, done in a compatibility addon if it needs one.

## Current behaviour

- The grapple round goes in the `CBA_40mm_M203` and `UGL_40x36` magazine wells (GL-01). Every vanilla 40mm launcher takes it, which the `gl-40mm-magwells` test confirmed in the game.
- RHS puts its own 40x46mm rounds in the same two wells, according to a config dump. That reading has not been confirmed in the game.
- CUP and 3CB publish no config source. Which wells their launchers take is not known.
- RHS adds almost no buildings. "Buildings of those mods" means CUP Terrains buildings in practice. Whether their models have the surfaces the edge finder needs is not known.

The research is in `research/10-throw-mods-launchers-buildings.md`, sections 2 and 3, and in `research/07-engine-edge-detection.md`.

## The gap

- Runs B, C and D of `research/tests/gl-40mm-magwells/` have not run, because RHS, CUP and 3CB were not installed on the machine the research ran on.
- The modded rows of `research/tests/edge-probe/` have not run. They also wait on the reworked edge finder, which ROPE-03 needs for vanilla first.
- No acceptance check names an RHS, CUP or 3CB launcher or building.

## Options

1. **Rely on the magazine wells alone.** If every CUP and 3CB launcher takes `CBA_40mm_M203` or `UGL_40x36`, the round already fits, and nothing more is built.
2. **A compatibility addon per mod set.** The addon loads only when its mod is present (`skipWhenMissingDependencies`, as for the ACE addon in CMP-01). It adds the round to launchers that use other wells, and adjusts edge detection for buildings that need it.
3. **Leave a mod set out.** The spec says which launchers and buildings are not supported.

## Recommendation

First write runs B, C and D of `gl-40mm-magwells` and the modded rows of `edge-probe` as backend Shakedown checks, in setups with RHS, CUP and 3CB that `shakedown.toml` then declares, and run the edge probe's rows once the edge finder is reworked. Take option 1 where the results allow it, and option 2 only for the launchers and buildings that fail.

## Acceptance criteria

- The 40mm grapple round loads and fires from every single-shot 40x46mm launcher of RHS, CUP and 3CB (GL-01). The M32 and the GP-25 family stay out.
- A hook catches on the named CUP Terrains buildings and on any RHS and 3CB objects with an edge, as ROPE-03 defines an edge.
- A server with none of the three mods starts and runs without errors (CMP-05).
