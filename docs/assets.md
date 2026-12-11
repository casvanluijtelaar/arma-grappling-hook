---
type: Documentation
title: The models and pictures
description: "Which models and inventory pictures the hooks and the grapple gun have, how tools/make_assets.py makes them with Python and HEMTT alone, how to rebuild them, and what they lack until they are made in Blender."
---

# The models and pictures

The thrown and placed hooks, the hooks in flight, the missed hook and the grapple gun have models and pictures of the mod's own (ITM-03, THR-03, GUN-01). One script makes all of them, `tools/make_assets.py`, with the Python standard library and HEMTT alone (`spec/07-tech-stack.md`, section 2), because Blender and Arma 3 Tools are not on the machine that builds the mod (DEF-10, `plan/deferred/10-binarized-models-and-their-blender-sources.md`).

## What there is

| File | What | Used by |
|---|---|---|
| `addons/items/data/hook.p3d` | A four-pronged grapnel with its rope coiled round the shank, about 0.4 m tall, centred on its origin, in two flat colours | the thrown hooks `agh_hook_short` and `agh_hook_long`, the placed hooks `agh_placed_short` and `agh_placed_long`, the hooks in flight `agh_ammo_hook` and `agh_ammo_gun`, and so the missed hook `agh_hook_holder` on the ground |
| `addons/gun/data/gun.p3d` | The grapple gun, about 0.4 m long: a grip, a body, a barrel with the hook's orange head in its muzzle, a reel of line under it and sights; a memory LOD with the muzzle `usti hlavne`, the barrel's start `konec hlavne`, the eye `eye`, and the case points | `agh_gun`, held in the P07's hand pose (`handAnim`) |
| `addons/items/data/ui/gear_hook_short_ca.paa`, `gear_hook_long_ca.paa` | The grapnel and its coil, the long one with a second coil | the thrown hooks |
| `addons/items/data/ui/gear_placed_short_ca.paa`, `gear_placed_long_ca.paa` | The grapnel with the rope hanging from it | the placed hooks |
| `addons/gun/data/ui/gear_gun_ca.paa` | The gun side on | `agh_gun` |

The models are MLOD, as Object Builder saves them: one visual LOD whose faces are drawn from both sides, coloured by the game's procedural textures (`#(argb,8,8,3)color(...)`), and for the gun a memory LOD. The build does not binarize them, and the game loads them as they are. The pictures are 256 × 256 pixels with an alpha channel, DXT5.

## Rebuilding them

From the repository root:

```
python tools/make_assets.py
python tools/make_assets.py addons/gun/data/gun.p3d
```

The first makes every file, the second the ones it names. The script draws each picture as a PNG at three times its size, scales it down, and has `hemtt utils paa convert` make the PAA, so HEMTT must be on the path. The same script makes the same bytes on every run; the files are committed, and the build does not run it. A change to a model or a picture is a change to the script, run, and both committed together.

## What they lack

No texture or material, no shadow, geometry or lower LOD, and no Blender source; the gun is fitted to the P07's hand pose by eye. DEF-10 makes them in Blender and binarizes them.
