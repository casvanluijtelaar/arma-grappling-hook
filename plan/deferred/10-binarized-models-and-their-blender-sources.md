---
type: Deferred
title: Binarized models and their Blender sources
description: "Making the hook's and the grapple gun's models in Blender with textures, LODs and a fitted grip, and binarizing them with Arma 3 Tools, in place of the unbinarized models a Python script in tools/ makes, once Blender and Arma 3 Tools are on the machine that builds the mod."
id: DEF-10
state: open
milestone: M05
generated: { by: "claude-code/backend", at: 2026-12-11T12:00:00+01:00 }
---

# Binarized models and their Blender sources

## Summary

`spec/07-tech-stack.md`, section 2, names Blender with the Arma 3 Object Builder add-on to make the mod's models and Arma 3 Tools to binarize them. Neither is on the machine that builds the mod (`docs/milestones/m05.md`, "SPK-05"). By the user's standing instruction of 2026-12-09 (`coordinator.md`), M05 keeps the most of the promise with what the machine has: `tools/make_assets.py`, Python and HEMTT alone, makes the models as unbinarized MLOD files and the pictures as PAA, the same bytes on every run (`docs/assets.md`).

## Current behaviour

- `addons/items/data/hook.p3d`: a four-pronged grapnel with its rope coiled round the shank, one visual LOD in two flat colours, the model of the thrown and placed hooks, the missed hook and both hooks in flight.
- `addons/gun/data/gun.p3d`: the grapple gun, a grip, a body, a barrel with the hook's head in the muzzle and a reel of line, one visual LOD and a memory LOD with the muzzle, the barrel's start and the eye; held in the P07's grip (`handAnim` of the P07).
- Pictures of 256 × 256 pixels, DXT5, for every item.
- The build is `hemtt build --no-bin`, so the models go into the PBOs unbinarized; the game loads them as they are.

## The gap

- No Blender source: the models are made from shapes in a script, which is hard to grow into a detailed model.
- No texture, normal map, material, shadow LOD, geometry LOD or lower-detail LOD: every model draws its one LOD at every distance with no shadow.
- Unbinarized: the game binarizes nothing at load, so the models take longer to load and lack what binarizing adds; `spec/07-tech-stack.md`, section 4, has the build binarize from the milestone with the first model.
- The gun's grip and sights are fitted to the P07's hand pose by eye in M05's G7, not to the P07's model.

## Options

1. **Blender and Arma 3 Tools, as section 2 names them.** With DEF-09's installs, the models are made in Blender from a script in `tools/`, with a texture, a shadow LOD and lower LODs, exported with the add-on and binarized by `hemtt build`.
2. **Grow the Python models.** Add LODs and textures to `tools/make_assets.py`; it can never binarize without Arma 3 Tools.
3. **Leave them.** They read as a hook and a gun if the user's G7 says so.

## Recommendation

Option 1, together with DEF-09, before M06 cuts release 0.1.0; the build then runs `hemtt build` without `--no-bin`.

## Acceptance criteria

1. The hook's and the gun's models have Blender sources in the repository, and one run of a script in `tools/` rebuilds them to the same files.
2. Each model has a texture, a shadow LOD and at least one lower LOD; the build binarizes them, and G1 passes with no warning.
3. `backend/items/ITM-03-own-models-and-pictures` passes, and no machine's log names a model error.
4. The user signs off the models in G7.
