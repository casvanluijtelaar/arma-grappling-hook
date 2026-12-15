---
type: Documentation
title: The models and pictures
description: "Which models, textures and inventory pictures the hooks and the grapple gun have, their LODs, how tools/make_models.py makes them in Blender from their Blender sources, and how to rebuild them."
---

# The models and pictures

The thrown and placed hooks, the hooks in flight, the missed hook and the grapple gun have models and pictures of the mod's own (ITM-03, THR-03, GUN-01). One script makes all of them in Blender, `tools/make_models.py`, with the Arma 3 Object Builder add-on (`spec/07-tech-stack.md`, section 2), and `hemtt build` binarizes the models with Arma 3 Tools.

## What there is

| File | What | Used by |
|---|---|---|
| `addons/items/data/hook.p3d` | A four-pronged grapnel with its rope coiled twice round the shank, about 0.4 m tall, centred on its origin | the thrown hooks `agh_hook_short` and `agh_hook_long`, the placed hooks `agh_placed_short` and `agh_placed_long`, the hooks in flight `agh_ammo_hook` and `agh_ammo_gun`, and so the missed hook `agh_hook_holder` on the ground |
| `addons/gun/data/gun.p3d` | The grapple gun, about 0.43 m long: a black grip, a body, a barrel with the hook's orange head and prongs in its muzzle, a reel of line under it and sights; a memory LOD with the muzzle `usti hlavne`, the barrel's start `konec hlavne`, the eye `eye`, and the case points | `agh_gun`, held in the P07's hand pose (`handAnim`), its grip at the P07's |
| `addons/items/data/hook_co.paa`, `addons/gun/data/gun_co.paa` | The texture both models share, 256 × 256: dark worn steel, a sand braided rope, a black grip and safety orange, each a quarter of it | the visual LODs |
| `addons/items/data/ui/gear_hook_short_ca.paa`, `gear_hook_long_ca.paa` | The grapnel and its coil from above and in front, the long one with a third coil | the thrown hooks |
| `addons/items/data/ui/gear_placed_short_ca.paa`, `gear_placed_long_ca.paa` | The grapnel side on from below, as it hangs | the placed hooks |
| `addons/gun/data/ui/gear_gun_x_ca.paa` | The gun side on | `agh_gun`, and its magazine `agh_gun_hook` |

Each model has two visual LODs, resolution 1 and a coarser 2, textured; a shadow volume, closed, its edges all hard; a geometry LOD, one box with the item's mass, 1.6 kg for the hook and 5 kg for the gun, the hook's 0.08 m across at its centre, about the game's hand grenade's, so a thrown hook touches a surface where its centre meets it, as the edge finder reads a touch (ROPE-03); and for the gun the memory LOD. Round parts shade smooth and edges sharper than 40° stay hard. The pictures are 256 × 256 pixels with an alpha channel, rendered from the textured model on a clear ground.

## The Blender sources

`addons/items/source/hook.blend` and `addons/gun/source/gun.blend` hold each model's LODs as objects of the add-on's LOD types, with their material, properties and mass. The build leaves them out of the PBOs.

## Rebuilding them

From the repository root, with HEMTT on the path, which converts the textures and pictures to PAA:

```
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py -- gun
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py -- --from-blend
```

The first builds every model from the shapes in the script, saves its Blender source and exports it; the second only the model named, `hook` or `gun`; the third builds nothing and exports the `.blend` files as they are, after a person has changed them in Blender. Each also paints the texture and renders the pictures. The script checks Blender 4.2 and the add-on v2.5.1 and stops on another version.

Every run makes the same `.p3d` and `.paa` files byte for byte, and `--from-blend` the same as the run that saved the source. The faces are shaded smooth with their hard edges marked so that the add-on writes the hard edges in the mesh's own order: of a mesh shaded flat it writes them from a set, in another order each run. Blender writes a `.blend` with other bytes each time though its content is the same, so a commit takes it only when the model changed. The files are committed, and the build does not run the script.
