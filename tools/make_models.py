# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""Makes the models, textures and inventory pictures of the hooks, the 40mm round and the grapple gun (ITM-03, docs/assets.md).

    blender --background --python tools/make_models.py -- [--from-blend | --pictures] [--look <folder>] [hook] [hook_bare] [round] [gun] [rope]

Each model is built in Blender from the parts of model_items.py, with its LODs as the Arma 3 Object Builder
add-on knows them, and saved as its Blender source, addons/<addon>/source/<model>.blend. The add-on exports it
to addons/<addon>/data/<model>.p3d, which the build binarizes. Its maps are baked from its surfaces
(model_textures.py) and converted by Arma 3 Tools, and its pictures are rendered from the model. With
--from-blend the script builds nothing, and bakes, exports and renders the .blend as it is, after a person has
changed it. With --pictures it bakes the .blend as it is and writes its inventory pictures alone, leaving the
model and its textures as they are. With --look it only builds and bakes, and renders the model from all sides into a folder, to look
at while working on it: it writes nothing into addons/. The name rope makes the pieces of model_ropes.py, which wear the
game's own rope texture, so nothing is baked and no picture is made of them.
"""

import math
import os
import sys
import tempfile

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_blender as a3  # noqa: E402
import model_items as items  # noqa: E402
import model_ropes as ropes  # noqa: E402
import model_shapes as ms  # noqa: E402
import model_textures as mt  # noqa: E402

# LOD types of the add-on (utilities/data.py, class LOD).
VISUAL, SHADOW, GEOMETRY, MEMORY = 0, 4, 6, 9
PICTURE = 512
# The share of its faces a model's hard parts keep in each visual LOD.
SHARES = {1: 1.0, 2: 0.42, 3: 0.16, 4: 0.09}

MODELS = {
    # name: (addon, texture size, weight in kg, hard parts, rope parts, shadow, geometry box in mm, memory points)
    "hook": ("items", 1024, 1.6, items.hook_hard, items.hook_rope, items.hook_shadow, ((-40, -40, -40), (40, 40, 40)), None),
    # The bare hook: the hook in flight, on the lip and after a miss, its own parts without the coil (ROPE-11).
    "hook_bare": ("items", 1024, 1.0, items.hook_hard, items.hook_bare_rope, items.hook_bare_shadow, ((-40, -40, -40), (40, 40, 40)), None),
    # The 40mm grapple round (GL-01), its box the case and the grapnel.
    "round": ("items", 1024, 3.0, items.round_hard, items.round_rope, items.round_shadow, ((-20, 136, 2), (20, 304, 42)), None),
    "gun": ("gun", 2048, 5.0, items.gun_hard, items.gun_rope, items.gun_shadow, ((-31, -96, -127), (74, 306, 90)), items.GUN_POINTS),
}

# Where a model stands in its game model, when that is not where its parts are laid out.
PLACES = {"gun": items.GUN_PLACE, "round": items.ROUND_PLACE}

ROPE_FOLDER = "z\\agh\\addons\\items\\data\\"


# --- Building --------------------------------------------------------------------------------------------------

def lod(obj, kind, resolution, props=()):
    p = obj.a3ob_properties_object
    p.is_a3_lod = True
    p.lod = str(kind)
    p.resolution = resolution
    for name, value in props:
        item = p.properties.add()
        item.name = name
        item.value = value
    return obj


def run_on(obj, op, **args):
    for o in bpy.data.objects:
        o.select_set(o is obj)
    bpy.context.view_layer.objects.active = obj
    return op(**args)


def unwrap(obj):
    """Lays the hard parts out on the model's one texture."""
    run_on(obj, bpy.ops.object.mode_set, mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.0025, area_weight=0.0, correct_aspect=True, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")


def weigh_normals(obj):
    ms.mark_sharp(obj)
    mod = obj.modifiers.new("normals", "WEIGHTED_NORMAL")
    mod.weight = 50
    mod.keep_sharp = True
    run_on(obj, bpy.ops.object.modifier_apply, modifier=mod.name)


def game_material(name, texture, rvmat):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mp = mat.a3ob_properties_material
    mp.texture_type = "CUSTOM"
    mp.color_raw = texture
    mp.material_path = rvmat
    return mat


def game_materials(name):
    addon = MODELS[name][0]
    base = "z\\agh\\addons\\%s\\data\\" % addon
    return (game_material("agh_" + name, base + name + "_co.paa", base + name + ".rvmat"),
            game_material("agh_rope", ROPE_FOLDER + "rope_co.paa", ROPE_FOLDER + "rope.rvmat"))


def one_material(obj, mats, index):
    obj.data.materials.clear()
    for m in mats:
        obj.data.materials.append(m)
    for p in obj.data.polygons:
        p.material_index = index


def joined(objs, name):
    for o in bpy.data.objects:
        o.select_set(o in objs)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    objs[0].name = name
    objs[0].data.name = name
    return objs[0]


def visual_lod(name, hard, level):
    """A visual LOD: the hard parts thinned out to their share, and the rope as that LOD draws it."""
    _, _, _, _, rope, _, _, _ = MODELS[name]
    mats = game_materials(name)
    obj = hard.copy()
    obj.data = hard.data.copy()
    bpy.context.scene.collection.objects.link(obj)
    if SHARES[level] < 1:
        mod = obj.modifiers.new("thin", "DECIMATE")
        mod.ratio = SHARES[level]
        mod.use_collapse_triangulate = True
        run_on(obj, bpy.ops.object.modifier_apply, modifier=mod.name)
    one_material(obj, mats, 0)
    m = ms.Model(["rope"])
    rope(m, level)
    line = m.mesh(m.rope, name + "_line")
    one_material(line, mats, 1)
    obj = joined([obj, line], "%s_lod%d" % (name, level))
    weigh_normals(obj)
    print("tools: %s LOD %d has %d faces" % (name, level, sum(len(p.vertices) - 2 for p in obj.data.polygons)))
    return lod(obj, VISUAL, level)


def set_mass(obj, kg):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    layer = bm.verts.layers.float.new("a3ob_mass")
    for v in bm.verts:
        v[layer] = kg / len(bm.verts)
    bm.to_mesh(obj.data)
    bm.free()


def build(name):
    """Builds every LOD of a model, and the two meshes its textures are baked from."""
    _, _, kg, hard, rope, shadow, box, memory = MODELS[name]
    m = ms.Model(items.HARD)
    hard(m)
    body = m.mesh(m.hard, name + "_surfaces")
    unwrap(body)
    for level in SHARES:
        visual_lod(name, body, level)
    weigh_normals(body)
    m = ms.Model(["rope"])
    rope(m, 1)
    m.mesh(m.rope, name + "_surfaces_rope")
    lod(ms.coarse(name + "_shadow", shadow()), SHADOW, 0)
    # The geometry: one box with the model's weight, kept where it is modelled. The hook's is 0.08 m across at the
    # origin, about the game's hand grenade's: a thrown hook meets a surface by its geometry, and the edge
    # finder reads the touch as where the hook's centre came to the surface (ROPE-03), so a box round the whole
    # hook would report a touch up to 0.2 m short of it.
    g = lod(ms.coarse(name + "_geometry", [ms._box(*box)]), GEOMETRY, 0, (("autocenter", "0"),))
    set_mass(g, kg)
    if memory:
        lod(ms.points(name + "_memory", memory), MEMORY, 0)
    if name in PLACES:
        for o in lods():
            o.data.transform(PLACES[name])


def lods():
    return [o for o in bpy.data.objects if o.type == "MESH" and o.a3ob_properties_object.is_a3_lod]


def export_p3d(path, objs):
    for o in bpy.data.objects:
        o.select_set(o in objs)
    bpy.context.view_layer.objects.active = objs[0]
    res = bpy.ops.a3ob.export_p3d(filepath=path, use_selection=True, apply_transforms=True, apply_modifiers=True,
                                  force_lowercase=True, relative_paths=False, validate_lods=False,
                                  renumber_components=True, generate_components=True)
    if "FINISHED" not in res or not os.path.isfile(path):
        a3.fail("the export of %s failed." % path)


# --- Pictures --------------------------------------------------------------------------------------------------

def studio():
    """A lit, empty scene: a key light, a fill, a rim and a soft sky."""
    sc = mt.cycles(48)
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.get("agh_world") or bpy.data.worlds.new("agh_world")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.82, 0.92, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 1.6
    sc.world = world
    for name, at, size, power in (("key", (0.8, -0.7, 1.1), 0.5, 34), ("fill", (-1.0, -0.8, 0.3), 1.0, 16), ("rim", (-0.5, 1.0, 0.9), 0.5, 26),
                                  ("side", (1.2, 0.5, 0.1), 0.8, 14)):
        light = bpy.data.objects.get("agh_" + name)
        if light is None:
            light = bpy.data.objects.new("agh_" + name, bpy.data.lights.new("agh_" + name, "AREA"))
            sc.collection.objects.link(light)
        light.data.size = size
        light.data.energy = power
        light.location = at
        light.rotation_euler = (-Vector(at)).to_track_quat("-Z", "Y").to_euler()
    return sc


def shown_material(name, pngs):
    """A Blender material of the baked maps, for the pictures alone."""
    mat = bpy.data.materials.new("shown_" + name)
    n = mt.Nodes(mat)
    out = n.node("ShaderNodeOutputMaterial")
    bsdf = n.node("ShaderNodeBsdfPrincipled")
    n.link(bsdf.outputs[0], out.inputs[0])

    def image(kind):
        t = n.node("ShaderNodeTexImage")
        t.image = bpy.data.images.load(pngs[kind])
        t.image.colorspace_settings.name = "sRGB" if kind == "co" else "Non-Color"
        return t.outputs["Color"]
    n.link(image("co"), bsdf.inputs["Base Color"])
    parts = n.node("ShaderNodeSeparateColor")
    n.link(image("smdi"), parts.inputs[0])
    n.link(n.math("MULTIPLY", parts.outputs[1], 0.8), bsdf.inputs["Metallic"])
    n.link(n.math("SUBTRACT", 0.95, n.math("MULTIPLY", parts.outputs[2], 0.85)), bsdf.inputs["Roughness"])
    flip = n.node("ShaderNodeSeparateColor")
    n.link(image("nohq"), flip.inputs[0])
    join = n.node("ShaderNodeCombineColor")
    n.link(flip.outputs[0], join.inputs[0])
    n.link(n.math("SUBTRACT", 1.0, flip.outputs[1]) if mt.NORMAL_GREEN == "NEG_Y" else flip.outputs[1], join.inputs[1])
    n.link(flip.outputs[2], join.inputs[2])
    nm = n.node("ShaderNodeNormalMap")
    n.link(join.outputs[0], nm.inputs["Color"])
    n.link(nm.outputs[0], bsdf.inputs["Normal"])
    return mat


def shown(name, pngs, rope_pngs, level=1, parts=None):
    """A copy of a visual LOD with the materials of the pictures."""
    src = parts or next(o for o in lods() if o.a3ob_properties_object.lod == str(VISUAL) and o.a3ob_properties_object.resolution == level)
    obj = src.copy()
    obj.data = src.data.copy()
    obj.a3ob_properties_object.is_a3_lod = False
    bpy.context.scene.collection.objects.link(obj)
    if parts is None and name in PLACES:
        # The views are given along the axes the parts are laid out on.
        obj.matrix_world = PLACES[name].inverted()
    mats = [shown_material(name, pngs), shown_material("rope", rope_pngs)]
    for i in range(len(obj.material_slots)):
        obj.material_slots[i].material = mats[i] if len(obj.material_slots) > 1 else mats[1]
    return obj


def render(objs, png, view, scale, at=(0, 0, 0), size=(PICTURE, PICTURE), up="Y"):
    """Renders objs from the direction view onto a clear ground."""
    sc = studio()
    sc.render.resolution_x, sc.render.resolution_y = size
    for o in bpy.data.objects:
        o.hide_render = o.type == "MESH" and o not in objs
    cam = bpy.data.objects.get("agh_cam")
    if cam is None:
        cam = bpy.data.objects.new("agh_cam", bpy.data.cameras.new("agh_cam"))
        sc.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = scale
    cam.data.clip_start = 0.01
    sc.camera = cam
    view = Vector(view).normalized() * 1.5
    cam.location = Vector(at) + view
    cam.rotation_euler = (-view).to_track_quat("-Z", up).to_euler()
    sc.render.filepath = png
    bpy.ops.render.render(write_still=True)


def pictures(name, pngs, rope_pngs, tmp):
    """Renders a model's inventory pictures and gives them as (name, png)."""
    obj = shown(name, pngs, rope_pngs)
    if name == "gun":
        shots = [("gear_gun_x_ca", (1.0, -0.12, 0.10), 0.47, (0, 0.104, -0.018), [])]
    elif name == "round":
        shots = [("gear_40mm_ca", (1.0, -0.45, 0.4), 0.2, (0, 0.22, 0.022), [])]
    elif name == "hook_bare":
        # The grapple gun's round (ITM-04): the bare hook with a tail of rope from its eye, seen from the side, so it
        # shows apart from the thrown hooks' coils.
        m = ms.Model(["rope"])
        items.gun_hook_tail(m)
        tail = shown("rope", pngs, rope_pngs, parts=m.mesh(m.rope, "tail"))
        shots = [("gear_gunhook_long_ca", (0.2, -1.0, 0.25), 0.47, (0, 0, 0), [tail])]
    else:
        m = ms.Model(["rope"])
        items.hook_rope(m, 1, extra=1)
        more = shown("rope", pngs, rope_pngs, parts=m.mesh(m.rope, "long_rope"))
        top = (0.55, -0.9, 0.45)
        shots = [("gear_hook_short_ca", top, 0.47, (0, 0, 0), []), ("gear_hook_long_ca", top, 0.47, (0, 0, 0), [more])]
    out = []
    for pic, view, scale, at, extra in shots:
        png = os.path.join(tmp, pic + ".png")
        render([obj] + extra, png, view, scale, at)
        out.append((pic, png))
    return out


def look(name, pngs, rope_pngs, folder):
    """Renders a model from all sides and each LOD of it, for the eye of who works on it."""
    obj = shown(name, pngs, rope_pngs)
    size = (1400, 1000)
    at = {"gun": (0.01, 0.104, -0.02), "round": (0, 0.22, 0.022)}.get(name, (0, 0, 0))
    for tag, view, scale, centre in (
            ("right", (1, 0, 0), 0.5, at), ("left", (-1, 0, 0), 0.5, at), ("rear_left", (-0.7, -1, 0.5), 0.46, at), ("front_right", (0.9, 1, 0.35), 0.46, at),
            ("top", (0.02, 0, 1), 0.5, at), ("below", (-0.5, 0.5, -0.9), 0.46, at),
            ("near_left", (-0.9, -0.5, 0.35), 0.2, {"gun": (0, 0.03, 0), "round": at}.get(name, (0, 0, -0.03))),
            ("near_spool", (-0.9, 0.6, -0.2), 0.2, {"gun": (0, 0.13, -0.03), "round": at}.get(name, (0, 0, 0.1)))):
        render([obj], os.path.join(folder, "%s_%s.png" % (name, tag)), view, scale, centre, size)
    for level in (2, 3, 4):
        render([shown(name, pngs, rope_pngs, level)], os.path.join(folder, "%s_lod%d.png" % (name, level)), (-0.7, -1, 0.5), 0.46, at, (700, 500))


# --- Main ------------------------------------------------------------------------------------------------------

def bake_all(name, tmp):
    """Bakes a model's maps with nothing else in the scene to shade it, and paints the rope's."""
    body = bpy.data.objects.get(name + "_surfaces")
    line = bpy.data.objects.get(name + "_surfaces_rope")
    if body is None or line is None:
        a3.fail("the source of %s has no %s_surfaces and %s_surfaces_rope to bake from." % (name, name, name))
    for o in bpy.data.objects:
        o.hide_render = o not in (body, line)
    return mt.bake(body, MODELS[name][1], tmp, name), mt.paint_rope(tmp)


def make(name, from_blend, tmp, pictures_only=False):
    addon = MODELS[name][0]
    folder = os.path.join(a3.ROOT, "addons", addon)
    data = os.path.join(folder, "data")
    blend = os.path.join(folder, "source", name + ".blend")
    ui = os.path.join(data, "ui")
    if pictures_only:
        # The pictures alone, from the .blend as it is: the model and its textures stay as they are.
        bpy.ops.wm.open_mainfile(filepath=blend)
        pngs, rope_pngs = bake_all(name, tmp)
        os.makedirs(ui, exist_ok=True)
        for pic, png in pictures(name, pngs, rope_pngs, tmp):
            a3.hemtt_paa(png, os.path.join(ui, pic + ".paa"))
        print("tools: made the pictures of %s" % name)
        return
    if from_blend:
        bpy.ops.wm.open_mainfile(filepath=blend)
    else:
        a3.empty_scene()
        build(name)
        os.makedirs(os.path.dirname(blend), exist_ok=True)
        bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)
    export_p3d(os.path.join(data, name + ".p3d"), lods())
    if name == "hook_bare":
        # The bare hook drawn in flight, in front of the projectile it follows, has no geometry for the projectile
        # to meet (ROPE-11); it shares the bare hook's textures.
        export_p3d(os.path.join(data, "hook_bare_fly.p3d"), [o for o in lods() if not o.name.endswith("_geometry")])
    pngs, rope_pngs = bake_all(name, tmp)
    mt.put_textures(pngs, data, name)
    base = "z\\agh\\addons\\%s\\data\\%s" % (addon, name)
    mt.write_rvmat(os.path.join(data, name + ".rvmat"), 0.7, 90, "1.4,0.8", base + "_nohq.paa", base + "_smdi.paa", base + "_as.paa")
    if name == "hook":
        mt.put_textures(rope_pngs, data, "rope")
        mt.write_rvmat(os.path.join(data, "rope.rvmat"), 0.3, 15, "1.3,0.1", ROPE_FOLDER + "rope_nohq.paa", ROPE_FOLDER + "rope_smdi.paa")
    os.makedirs(ui, exist_ok=True)
    # The bare hook is never an item; its picture is that of the gun's round, the bare hook with a tail of rope.
    for pic, png in pictures(name, pngs, rope_pngs, tmp):
        a3.hemtt_paa(png, os.path.join(ui, pic + ".paa"))
    print("tools: made %s, its textures and its pictures" % name)


def make_ropes(from_blend, tmp):
    """Makes the pieces a rope that is up is drawn with, all from one Blender source."""
    folder = os.path.join(a3.ROOT, "addons", "rope")
    blend = os.path.join(folder, "source", "rope.blend")
    if from_blend:
        bpy.ops.wm.open_mainfile(filepath=blend)
    else:
        a3.empty_scene()
        ropes.build()
        os.makedirs(os.path.dirname(blend), exist_ok=True)
        bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)
    os.makedirs(os.path.join(folder, "data"), exist_ok=True)
    ropes.write_material(os.path.join(folder, "data"))
    ropes.write_stand_in(a3.ROOT, mt.to_paa, tmp)
    for name in ropes.names():
        export_p3d(os.path.join(folder, "data", name + ".p3d"), ropes.lods(name))
    print("tools: made the %d pieces of the rope" % len(ropes.names()))


def main():
    a3.check_versions()
    argv = a3.args()
    from_blend = "--from-blend" in argv
    pictures_only = "--pictures" in argv
    folder = None
    if "--look" in argv:
        i = argv.index("--look")
        folder = argv[i + 1]
        del argv[i:i + 2]
    names = [a for a in argv if not a.startswith("--")] or list(MODELS) + ["rope"]
    for name in names:
        if name not in MODELS and name != "rope":
            a3.fail("no model %s; the models are %s and rope." % (name, ", ".join(MODELS)))
    if "rope" in names:
        names.remove("rope")
        if not folder and not pictures_only:
            with tempfile.TemporaryDirectory() as tmp:
                make_ropes(from_blend, tmp)
    with tempfile.TemporaryDirectory() as tmp:
        for name in names:
            if folder:
                a3.empty_scene()
                build(name)
                pngs, rope_pngs = bake_all(name, folder)
                look(name, pngs, rope_pngs, folder)
            else:
                make(name, from_blend, tmp, pictures_only)


main()
