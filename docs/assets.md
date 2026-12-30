---
type: Documentation
title: The models and pictures
description: "Which models, textures and inventory pictures the hooks, the grapple gun and the drawn rope have, their parts, surfaces and LODs, how tools/make_models.py makes them in Blender, and how to rebuild them and look at them while working on them."
---

# The models and pictures

The grappling hooks, the grapple gun's round, the 40mm round, the hooks in flight, the missed hook and the grapple gun have models and pictures of the mod's own (ITM-03, THR-03, GUN-01). One script makes all of them in Blender, `tools/make_models.py`, with the Arma 3 Object Builder add-on and the texture converter of Arma 3 Tools (`spec/07-tech-stack.md`, section 2), and `hemtt build` binarizes the models with Arma 3 Tools.

## What there is

| File | What | Used by |
|---|---|---|
| `addons/items/data/hook.p3d` | A four-pronged grapnel with its rope in a tied coil round the shank, its end made fast below the eye, about 0.4 m tall, centred on its origin | the grappling hooks `agh_hook_short` and `agh_hook_long`, the gun's round `agh_gunhook_long` where one lies in the world, the hidden classes of release 0.1.0, a hook a player drops, and the config model of the hook in flight `agh_ammo_hook`, which no machine with a player shows |
| `addons/items/data/hook_bare.p3d` | The bare hook: the hook's own grapnel without the coil, with the rope's end made fast to the eye, from which the drawn rope runs on, 1 kg (ROPE-11, ROPE-05, THR-03) | the missed hook `agh_hook_holder`, which the server lays flat where it comes to rest, and the falling hook `agh_hook_falling` |
| `addons/items/data/hook_bare_fly.p3d` | The bare hook without its geometry LOD, on the bare hook's textures, so that no projectile meets it | the hook in flight, drawn at the projectile, and the hook on the lip of a thrown or fired hook's rope (`docs/thrown-hook.md`, "The loose rope") |
| `addons/items/data/round.p3d` | The 40mm grapple round, 172 mm long and 44 mm across its rim: a single-shot launcher's low-pressure case, 46 mm long with an orange band, and in it the gun's grapnel with its prongs folded in to the bore and its line wound on the shank, centred on its origin | the round `agh_40mm` where one lies in the world; its hook flies, holds and lies as the bare hook |
| `addons/rope/data/rope_*.p3d`, `rope_piece.rvmat` | The pieces a rope that is up is drawn with (below) | `agh_fnc_ropeObject`, and the classes `agh_rope_*` for a held rope |
| `addons/gun/data/gun.p3d` | The grapple gun, about 0.41 m long (below) | `agh_gun`, held in the P07's hand pose (`handAnim`), its grip at the P07's |
| `addons/gun/data/model.cfg` | The gun's one animation: the selection `hook`, the grapnel in the muzzle and the line at its tail, is hidden while the gun is empty (ITM-04) | the build, which binarizes the gun with it |
| `hook_co.paa`, `hook_nohq.paa`, `hook_smdi.paa`, `hook_as.paa`, `hook.rvmat` in `addons/items/data`, the same of `hook_bare` and `round` there, and of `gun` in `addons/gun/data` | Each model's colour, normal, specular and ambient shadow maps and its material: the gun's 2048 × 2048 pixels and the others' 1024 × 1024, the specular and shadow maps half that | the visual LODs' hard parts |
| `rope_co.paa`, `rope_nohq.paa`, `rope_smdi.paa`, `rope.rvmat` in `addons/items/data` | One tile of a braided rope, sand with a dark tracer, 512 × 512, which repeats along and round a rope | the rope of every model |
| `addons/items/data/ui/gear_hook_short_ca.paa`, `gear_hook_long_ca.paa` | The grapnel and its coil from above and in front, the long one with a second coil | the grappling hooks of 15 m and 30 m (ITM-03) |
| `addons/items/data/ui/gear_gunhook_long_ca.paa` | The bare hook from the side with a tail of rope from its eye that runs down past the prongs (`gun_hook_tail` in `tools/model_items.py`), rendered with `hook_bare` | the grapple gun's round (ITM-04) |
| `addons/items/data/ui/gear_40mm_ca.paa` | The round at a slant, its case to the left | the 40mm round (ITM-03) |
| `addons/gun/data/ui/gear_gun_x_ca.paa` | The gun side on | `agh_gun` |

The pictures are 512 × 512 pixels with an alpha channel, rendered from the textured model on a clear ground.

## The grapple gun's parts

The gun has the proportions of a stand-alone, side-opening single-shot 40 mm launcher, and its line laid out as on a hand-held pneumatic grapnel launcher (`research/11-real-equipment.md`, section 3). It is no maker's weapon and carries no name or mark. In the game model its barrel points along -x, 21.5 mm left of the middle, and the eye is 0.43 m behind, which is how the game holds and aims a hand weapon; `GUN_PLACE` of `tools/model_items.py` puts the parts, laid out along y, there.

- **Frame and barrel.** A slab-sided alloy frame, open at both sides through a long window that shows the 45 mm steel barrel, with the barrel's hinge, its pin and its spring at the front right, its latch at the rear left, a cap with a sling loop behind, and a muzzle collar ahead.
- **Grip.** A polymer trigger housing on cross pins, with the guard, the trigger, a safety lever on both sides marked white and red, and a raked, stippled grip whose foot is the motor's battery.
- **Sights.** A rail on top carries a folding rear leaf with a square notch and two white dots, and a front post with an orange dot between two wings. The memory point `eye` lies on the line from the notch to the post, so the sights line up when a player aims.
- **Spool and motor.** Under the barrel a spool with pierced flanges, the line wound on it turn beside turn, between two arms bolted to the frame. On its right side sit the gearbox and the finned motor, with a cable to the housing.
- **Hook.** The line runs from the spool through a ring under the muzzle to the tail of a grapnel with four prongs swept back round its shank, which stands in the muzzle on a cup with an orange band.

## The rope's pieces

`tools/model_ropes.py` makes them, all from one source, `addons/rope/source/rope.blend`. The straight ones are 9, 3, 0.9 and 0.3 m long, each once more a quarter of a millimetre thinner for the end of a straight, where it lies back inside the piece before it and the two would flicker. The eleven of the coil are each 9 m of the spiral of `agh_fnc_layPose`, whose numbers the script repeats: a change of the spiral there is a change here.

- **They look as the game's rope segment does.** 2.5 cm thick, ten sides, its texture once along 0.3 m and twice round, twisted the same way. They name the game's own colour, normal and specular maps, `a3\data_f\proxies\rope\data\`, and copy none; `rope_piece.rvmat` has the shine of the game's. HEMTT looks for the colour map a model names, and warns when it is not in the project, so `include/a3` holds a plain picture of the same mean colour at that path, made by the script. No release carries it and no game reads it.
- **They have the same bounds.** Triangles too small to see stand 4.55 m from each piece's middle on every side, so that the engine drops them from sight together.
- **They keep their origin.** A geometry LOD with no solid carries `autocenter=0`. Without it the engine centres a model on its bounds or not by how it was first loaded, and the coil lay 0.25 m beside its rope.

## LODs

| LOD | What |
|---|---|
| Resolution 1 | Every part, its edges bevelled; the first-person view uses it too |
| Resolutions 2, 3 and 4 | The hard parts thinned out to 42 %, 16 % and 9 % of their faces, on the same textures; the rope laid out anew with fewer sides, and from 3 on as the outline of its coil or its spool |
| Shadow volume | Closed, coarse solids inside the model's outline, their edges all hard |
| Geometry | One box with the item's mass, 1.6 kg for the hook, 3 kg for the round and 5 kg for the gun, the hook's 0.08 m across at its centre, about the game's hand grenade's, so a thrown hook touches a surface where its centre meets it, as the edge finder reads a touch (ROPE-03) |
| Memory (the gun) | The muzzle `usti hlavne`, the barrel's start `konec hlavne`, the eye `eye`, and the case points |

The game draws a face from its front alone. A part turned inside out shows its far side and lets its near side be seen through, which on a coil of rope reads as a see-through, flickering rope. The script therefore measures each part as it builds it, and stops on one that is open or whose faces look inwards.

## How a model is made

- `tools/model_shapes.py` holds the kinds of part: bevelled solids with slots and holes cut in them, turned parts, swept bars, lofts and ropes. `tools/model_items.py` holds the hook, the gun and the round, part by part in millimetres, each part with the surface it is made of. `tools/model_textures.py` holds the surfaces, the bake and the materials.
- A surface, such as dark alloy, steel, titanium, polymer or the stippled grip, is a Blender material with a colour, a sheen and a fine relief, whose finish is rubbed off along its outer edges and whose corners gather dust. Blender's Cycles bakes a model's surfaces into its maps: the rounded edges and the relief into the normal map, how much and how sharply each surface shines into the specular map.
- The rope's tile is painted from its braid by the script.
- The converter of Arma 3 Tools packs each map as the game's shaders read it, told by the ending of its name; the pictures are converted by HEMTT.

## The Blender sources

`hook.blend`, `hook_bare.blend` and `round.blend` in `addons/items/source` and `addons/gun/source/gun.blend` hold each model's LODs as objects of the add-on's LOD types, with their materials, properties and mass, and two objects that are no LOD, `<model>_surfaces` and `<model>_surfaces_rope`: the hard parts with their surfaces, which the maps are baked from, and the rope that shades them. The build leaves the sources out of the PBOs.

## Rebuilding them

From the repository root, with HEMTT on the path and Arma 3 Tools installed:

```
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py -- gun
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py -- rope
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py -- --from-blend hook_bare
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py -- --from-blend
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py -- --look <folder> gun
"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --python tools/make_models.py -- --pictures hook_bare
```

The first builds every model from its parts, saves its Blender source, exports it, bakes its textures and renders its pictures; the second does so for the model named, `hook`, `hook_bare`, `round` or `gun`, and the rope's tile is made with the hook; `hook_bare` writes `hook_bare_fly.p3d` beside `hook_bare.p3d`, and its picture is that of the gun's round, as the bare hook itself is never an item. The third makes the rope's pieces, which need no bake and have no picture, in seconds. The fourth line shows the fifth for one model. The fifth builds nothing: it bakes, exports and renders the `.blend` files as they are, after a person has changed them in Blender; a changed shape is changed in the LODs and in `<model>_surfaces` both. The sixth writes nothing into `addons/`: it builds and bakes the model and renders it from all sides, and each LOD, into the folder, to look at while working on it. The seventh bakes the `.blend` as it is and writes the model's pictures alone, leaving its `.p3d` and textures as they are. The script checks Blender 4.2 and the add-on v2.5.1 and stops on another version.

Baking takes minutes, about seven for the gun on the project's machine, and uses every core, so it is not run beside a Shakedown session: a game that starts beside it does not reach its start in time.

Run on the committed sources with `--from-blend`, the script gives the same models, textures and materials byte for byte. Blender writes a `.blend` with other bytes each time though its content is the same, so a commit takes it only when the model changed. The files are committed, and the build does not run the script.
