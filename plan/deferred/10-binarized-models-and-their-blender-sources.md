---
type: Deferred
title: Binarized models and their Blender sources
description: "Making the hook's and the grapple gun's models in Blender with textures and LODs, and binarizing them with Arma 3 Tools, in place of the unbinarized models a Python script made; taken back into M05 once Blender and Arma 3 Tools were on the machine that builds the mod, and done there."
id: DEF-10
state: done
milestone: M05
generated: { by: "claude-code/backend", at: 2026-12-11T12:00:00+01:00 }
---

# Binarized models and their Blender sources

## Summary

`spec/07-tech-stack.md`, section 2, names Blender with the Arma 3 Object Builder add-on to make the mod's models and Arma 3 Tools to binarize them. The first M05 round found neither on the machine and made the models as unbinarized files with a Python script, and this deferral held the gap. The user installed them on 2026-12-15, and M05 took the work back and did it (`docs/milestones/m05.md`).

## Current behaviour

`tools/make_models.py` makes the hook and the gun in Blender headless, saves each as its Blender source, `addons/items/source/hook.blend` and `addons/gun/source/gun.blend`, and exports it with the add-on: two textured visual LODs, a shadow volume, a geometry LOD with the item's mass and, for the gun, a memory LOD; it paints their texture and renders the five pictures from the textured model. Every run makes the same files. `hemtt build` binarizes the models with Arma 3 Tools (`docs/assets.md`, `docs/building.md`).

## The gap

None. The gun's grip sits at the P07's, whose hand pose it takes; the user judges the fit in M05's G7.

## Options

1. **Blender and Arma 3 Tools, as section 2 names them**, taken.
2. **Grow the Python models**, which could never binarize.
3. **Leave them.**

## Recommendation

Option 1, done in M05.

## Acceptance criteria

1. The hook's and the gun's models have Blender sources in the repository, and one run of a script in `tools/` rebuilds them to the same files. Met.
2. Each model has a texture, a shadow LOD and at least one lower LOD; the build binarizes them, and G1 passes with no warning. Met.
3. A check that every item and object of the mod shows a model and a picture of its own passes (ITM-03), and no machine's log names a model error. Met (`docs/milestones/m05.md`).
4. The user signs off the models in G7.
