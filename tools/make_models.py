# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""Makes the models, textures and inventory pictures of the hooks and the grapple gun (ITM-03, docs/assets.md).

    blender --background --python tools/make_models.py -- [--from-blend] [hook] [gun]

Each model is built in Blender from the shapes below, with its LODs as the Arma 3 Object Builder add-on
knows them, and saved as its Blender source, addons/<addon>/source/<model>.blend. The add-on exports it to
addons/<addon>/data/<model>.p3d, which the build binarizes. Its texture is painted here, written as a PNG
and made a PAA by HEMTT (`hemtt utils paa convert`), and its pictures are rendered from the model. With
--from-blend the script builds nothing and exports the .blend as it is, after a person has changed it.
"""

import math
import os
import sys
import tempfile

import bmesh
import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_blender as a3  # noqa: E402

# LOD types of the add-on (utilities/data.py, class LOD).
VISUAL, SHADOW, GEOMETRY, MEMORY = 0, 4, 6, 9
TEX = 256
# Faces that meet at more than this angle meet at a hard edge.
SHARP = math.radians(40)

# The texture's regions, in UV space: (u0, v0, u1, v1).
R_STEEL = (0.0, 0.0, 0.5, 0.5)
R_ROPE = (0.5, 0.0, 1.0, 0.5)
R_GRIP = (0.0, 0.5, 0.5, 1.0)
R_ORANGE = (0.5, 0.5, 1.0, 1.0)


# --- Shapes ----------------------------------------------------------------------------------------------------

class Shape:
    """A mesh built of parts, each with the region of the texture it takes."""

    def __init__(self):
        self.bm = bmesh.new()
        self.uv = self.bm.loops.layers.uv.new("UVMap")

    def ring_faces(self, rings, region, closed_u=True, caps=True):
        bm = self.bm
        verts = [[bm.verts.new(p) for p in ring] for ring in rings]
        sides = len(rings[0])
        u0, v0, u1, v1 = region
        for i in range(len(rings) - 1):
            for k in range(sides if closed_u else sides - 1):
                m = (k + 1) % sides
                f = bm.faces.new((verts[i][k], verts[i][m], verts[i + 1][m], verts[i + 1][k]))
                for loop, (a, b) in zip(f.loops, ((k, i), (k + 1, i), (k + 1, i + 1), (k, i + 1))):
                    loop[self.uv].uv = (u0 + (u1 - u0) * a / sides, v0 + (v1 - v0) * b / (len(rings) - 1))
        if caps:
            for ring, rev in ((verts[0], True), (verts[-1], False)):
                f = bm.faces.new(list(reversed(ring)) if rev else ring)
                c = Vector(((u0 + u1) / 2, (v0 + v1) / 2))
                for j, loop in enumerate(f.loops):
                    a = 2 * math.pi * j / len(ring)
                    loop[self.uv].uv = c + Vector((math.cos(a), math.sin(a))) * (u1 - u0) * 0.2

    def path(self, pts, radii, sides, region, caps=True):
        """A tube along pts, of the radius at each point."""
        rings = []
        for i, p in enumerate(pts):
            d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            a = d.orthogonal().normalized()
            b = d.cross(a)
            rings.append([p + (a * math.cos(2 * math.pi * k / sides) + b * math.sin(2 * math.pi * k / sides)) * radii[i] for k in range(sides)])
        self.ring_faces(rings, region, caps=caps)

    def tube(self, p0, p1, r0, r1, sides, region, caps=True):
        self.path([Vector(p0), Vector(p1)], [r0, r1], sides, region, caps)

    def box(self, lo, hi, region):
        lo, hi = Vector(lo), Vector(hi)
        c = [Vector((x, y, z)) for z in (lo.z, hi.z) for y in (lo.y, hi.y) for x in (lo.x, hi.x)]
        bm = self.bm
        v = [bm.verts.new(p) for p in c]
        u0, v0, u1, v1 = region
        for q in ((0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)):
            f = bm.faces.new([v[i] for i in q])
            for loop, uv in zip(f.loops, ((u0, v0), (u1, v0), (u1, v1), (u0, v1))):
                loop[self.uv].uv = uv

    def torus(self, centre, axis, big, small, segs, sides, region):
        centre, axis = Vector(centre), Vector(axis).normalized()
        a = axis.orthogonal().normalized()
        b = axis.cross(a)
        rings = []
        for i in range(segs + 1):
            t = 2 * math.pi * i / segs
            radial = a * math.cos(t) + b * math.sin(t)
            c = centre + radial * big
            rings.append([c + (radial * math.cos(2 * math.pi * k / sides) + axis * math.sin(2 * math.pi * k / sides)) * small for k in range(sides)])
        self.ring_faces(rings, region, caps=False)

    def point(self, name, p, groups):
        v = self.bm.verts.new(Vector(p))
        groups.setdefault(name, []).append(v)

    def to_object(self, name, groups=None, triangles=False):
        me = bpy.data.meshes.new(name)
        bmesh.ops.remove_doubles(self.bm, verts=self.bm.verts, dist=1e-6)
        # A model's face has three or four corners; a shadow's and a geometry's three.
        faces = [f for f in self.bm.faces if len(f.verts) > (3 if triangles else 4)]
        if faces:
            bmesh.ops.triangulate(self.bm, faces=faces, quad_method="BEAUTY", ngon_method="BEAUTY")
        # Round parts shade smooth and every edge sharper than SHARP stays a hard edge. The faces are smooth so
        # that the add-on writes the hard edges in the mesh's own order: of a mesh shaded flat it writes them
        # from a set, in another order on every run, and the model would differ from build to build.
        for f in self.bm.faces:
            f.smooth = True
        # A shadow's edges are all hard, as the game's shadow volumes need.
        for e in self.bm.edges:
            e.smooth = not triangles and e.is_manifold and e.calc_face_angle(math.pi) < SHARP
        self.bm.verts.index_update()
        self.bm.to_mesh(me)
        obj = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(obj)
        if groups:
            for gname, verts in groups.items():
                vg = obj.vertex_groups.new(name=gname)
                vg.add([v.index for v in verts], 1.0, "REPLACE")
        return obj


def lod(obj, kind, resolution, texture=None, props=()):
    p = obj.a3ob_properties_object
    p.is_a3_lod = True
    p.lod = str(kind)
    p.resolution = resolution
    for name, value in props:
        item = p.properties.add()
        item.name = name
        item.value = value
    if texture:
        mat = bpy.data.materials.get(texture) or bpy.data.materials.new(texture)
        mp = mat.a3ob_properties_material
        mp.texture_type = "CUSTOM"
        mp.color_raw = texture
        obj.data.materials.append(mat)
    return obj


# --- The hook --------------------------------------------------------------------------------------------------
# Blender's axes as the add-on maps them to the model's: x right, y forward, z up.

def grapnel(s, sides, base=Vector((0, 0, -0.2)), prong_steps=6):
    top = base + Vector((0, 0, 0.34))
    s.tube(base, top, 0.016, 0.014, sides, R_STEEL)
    s.torus(top + Vector((0, 0, 0.03)), (0, 1, 0), 0.028, 0.007, max(sides, 6), max(sides // 2, 4), R_STEEL)
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        d = Vector((math.cos(a), math.sin(a), 0))
        pts = []
        for i in range(prong_steps):
            t = i / (prong_steps - 1) * (math.pi * 0.62)
            pts.append(base + d * (0.11 * math.sin(t)) + Vector((0, 0, 0.11 * (1 - math.cos(t)) - 0.01)))
        s.path(pts, [0.012 - 0.002 * i / (prong_steps - 1) for i in range(prong_steps)], max(sides - 2, 4), R_STEEL)
        tip = pts[-1]
        s.tube(tip, tip + d * 0.012 + Vector((0, 0, 0.035)), 0.01, 0.002, max(sides - 2, 4), R_STEEL)


def coil(s, z, sides, segs):
    s.torus((0, 0, z), (0, 0, 1), 0.075, 0.022, segs, sides, R_ROPE)


def hook_objects(tex):
    objs = []
    for res, sides, segs, steps in ((1, 10, 20, 7), (2, 6, 12, 4)):
        s = Shape()
        grapnel(s, sides, prong_steps=steps)
        coil(s, -0.06, sides - 2, segs)
        coil(s, -0.02, sides - 2, segs)
        objs.append(lod(s.to_object("hook_lod%d" % res), VISUAL, res, tex))
    # The shadow: a closed shape of each part, coarse.
    s = Shape()
    s.tube((0, 0, -0.2), (0, 0, 0.17), 0.016, 0.014, 4, R_STEEL)
    s.tube((0, 0, -0.08), (0, 0, 0.0), 0.095, 0.095, 6, R_ROPE)
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        d = Vector((math.cos(a), math.sin(a), 0))
        s.tube(Vector((0, 0, -0.21)), d * 0.11 + Vector((0, 0, -0.08)), 0.012, 0.01, 4, R_STEEL)
    objs.append(lod(s.to_object("hook_shadow", triangles=True), SHADOW, 0))
    # The geometry: a box 0.08 m across at the origin, about the game's hand grenade's, with the hook's mass,
    # kept where it is modelled. A thrown hook meets a surface by its geometry, and the edge finder reads the
    # touch as where the hook's centre came to the surface (ROPE-03): a box round the whole hook reports a
    # touch up to 0.2 m short of it.
    s = Shape()
    s.box((-0.04, -0.04, -0.04), (0.04, 0.04, 0.04), R_STEEL)
    g = s.to_object("hook_geometry", triangles=True)
    objs.append(lod(g, GEOMETRY, 0, props=(("autocenter", "0"),)))
    set_mass(g, 1.6)
    return objs


# --- The gun ---------------------------------------------------------------------------------------------------
# In the add-on's axes: x right, y along the barrel, z up; the grip at the P07's.

def gun_shape(s, sides):
    s.box((-0.016, -0.07, -0.115), (0.016, -0.035, -0.02), R_GRIP)
    s.box((-0.022, -0.08, -0.02), (0.022, 0.16, 0.03), R_STEEL)
    s.tube((0, 0.16, 0.005), (0, 0.30, 0.005), 0.021, 0.021, sides, R_STEEL)
    s.tube((-0.03, 0.09, -0.04), (0.03, 0.09, -0.04), 0.035, 0.035, sides + 2, R_ROPE)
    s.tube((0, 0.30, 0.005), (0, 0.35, 0.005), 0.018, 0.004, sides, R_ORANGE)
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        d = Vector((math.cos(a) * 0.026, 0, math.sin(a) * 0.026))
        s.tube(Vector((0, 0.31, 0.005)), Vector((0, 0.29, 0.005)) + d, 0.004, 0.003, max(sides // 2, 4), R_ORANGE)
    s.box((-0.01, -0.07, 0.03), (0.01, -0.055, 0.045), R_STEEL)
    s.box((-0.003, 0.15, 0.03), (0.003, 0.157, 0.045), R_STEEL)


def gun_objects(tex):
    objs = []
    for res, sides in ((1, 10), (2, 6)):
        s = Shape()
        gun_shape(s, sides)
        objs.append(lod(s.to_object("gun_lod%d" % res), VISUAL, res, tex))
    s = Shape()
    s.box((-0.016, -0.07, -0.115), (0.016, -0.035, -0.02), R_GRIP)
    s.box((-0.022, -0.08, -0.02), (0.022, 0.16, 0.03), R_STEEL)
    s.tube((0, 0.16, 0.005), (0, 0.35, 0.005), 0.021, 0.018, 4, R_STEEL)
    s.tube((-0.03, 0.09, -0.04), (0.03, 0.09, -0.04), 0.035, 0.035, 6, R_ROPE)
    objs.append(lod(s.to_object("gun_shadow", triangles=True), SHADOW, 0))
    s = Shape()
    s.box((-0.03, -0.08, -0.115), (0.03, 0.35, 0.045), R_STEEL)
    g = s.to_object("gun_geometry", triangles=True)
    objs.append(lod(g, GEOMETRY, 0, props=(("autocenter", "0"),)))
    set_mass(g, 5.0)
    s = Shape()
    groups = {}
    for name, p in (("usti hlavne", (0, 0.35, 0.005)), ("konec hlavne", (0, 0.16, 0.005)),
                    ("eye", (0, -0.065, 0.045)), ("nabojnicestart", (0, 0.05, 0.02)),
                    ("nabojniceend", (0.05, 0.05, 0.03))):
        s.point(name, p, groups)
    objs.append(lod(s.to_object("gun_memory", groups), MEMORY, 0))
    return objs


def set_mass(obj, kg):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    layer = bm.verts.layers.float.new("a3ob_mass")
    for v in bm.verts:
        v[layer] = kg / len(bm.verts)
    bm.to_mesh(obj.data)
    bm.free()


# --- Textures --------------------------------------------------------------------------------------------------

def noise(x, y, seed):
    """A repeatable value in 0..1 for a pixel: no random module, so every run paints the same texture."""
    n = (x * 374761393 + y * 668265263 + seed * 2147483647) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def paint_texture(path):
    """The texture of both models: dark worn steel, a sand braided rope, black grip and safety orange."""
    px = []
    for y in range(TEX):
        for x in range(TEX):
            u, v = x / TEX, y / TEX
            n = noise(x, y, 1)
            if v < 0.5 and u < 0.5:
                g = 0.20 + 0.05 * n + 0.04 * math.sin(y * 0.9)
                col = (g, g * 1.02, g * 1.06)
            elif v < 0.5:
                braid = 0.5 + 0.5 * math.sin((x + y) * 0.55) * math.sin((x - y) * 0.55)
                k = 0.55 + 0.25 * braid + 0.08 * n
                col = (0.78 * k, 0.70 * k, 0.52 * k)
            elif u < 0.5:
                g = 0.07 + 0.03 * n + (0.03 if (x // 4 + y // 4) % 2 else 0)
                col = (g, g, g)
            else:
                k = 0.9 + 0.1 * n
                col = (0.95 * k, 0.42 * k, 0.08 * k)
            px.extend((col[0], col[1], col[2], 1.0))
    img = bpy.data.images.new("agh_tex", TEX, TEX, alpha=True)
    img.pixels.foreach_set(px)
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


# --- Pictures --------------------------------------------------------------------------------------------------

def render_picture(objs, png, view, scale):
    """Renders the visual LOD of objs from view onto a clear ground, as the game's gear pictures are drawn."""
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.render.film_transparent = True
    sc.render.resolution_x = TEX
    sc.render.resolution_y = TEX
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "TEXTURE"
    for o in bpy.data.objects:
        o.hide_render = o not in objs
    cam = bpy.data.objects.get("agh_cam")
    if cam is None:
        cam = bpy.data.objects.new("agh_cam", bpy.data.cameras.new("agh_cam"))
        sc.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = scale
    sc.camera = cam
    cam.location = Vector(view)
    cam.rotation_euler = (-Vector(view)).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = png
    bpy.ops.render.render(write_still=True)


def preview_material(objs, png_tex):
    """Gives the visual LODs a Blender material with the painted texture, for the pictures alone."""
    img = bpy.data.images.load(png_tex)
    for o in objs:
        for slot in o.material_slots:
            m = slot.material
            m.use_nodes = True
            nodes = m.node_tree.nodes
            texn = nodes.get("agh_tex") or nodes.new("ShaderNodeTexImage")
            texn.name = "agh_tex"
            texn.image = img
            bsdf = nodes.get("Principled BSDF")
            if bsdf:
                m.node_tree.links.new(texn.outputs["Color"], bsdf.inputs["Base Color"])


# --- Main ------------------------------------------------------------------------------------------------------

MODELS = {
    # name: (addon, builder, texture, pictures)
    "hook": ("items", hook_objects, r"z\agh\addons\items\data\hook_co.paa"),
    "gun": ("gun", gun_objects, r"z\agh\addons\gun\data\gun_co.paa"),
}


def export_p3d(path, objs):
    for o in bpy.data.objects:
        o.select_set(o in objs)
    bpy.context.view_layer.objects.active = objs[0]
    res = bpy.ops.a3ob.export_p3d(filepath=path, use_selection=True, apply_transforms=True, apply_modifiers=True,
                                  force_lowercase=True, relative_paths=False, validate_lods=False,
                                  renumber_components=True, generate_components=True)
    if "FINISHED" not in res or not os.path.isfile(path):
        a3.fail("the export of %s failed." % path)


def make(name, from_blend, tmp):
    addon, builder, tex = MODELS[name]
    folder = os.path.join(a3.ROOT, "addons", addon)
    blend = os.path.join(folder, "source", name + ".blend")
    if from_blend:
        bpy.ops.wm.open_mainfile(filepath=blend)
        objs = [o for o in bpy.data.objects if o.type == "MESH" and o.a3ob_properties_object.is_a3_lod]
    else:
        a3.empty_scene()
        objs = builder(tex)
        os.makedirs(os.path.dirname(blend), exist_ok=True)
        bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)
    p3d = os.path.join(folder, "data", name + ".p3d")
    export_p3d(p3d, objs)
    print("tools: made %s" % os.path.relpath(p3d, a3.ROOT))
    png = os.path.join(tmp, name + "_co.png")
    paint_texture(png)
    a3.hemtt_paa(png, os.path.join(folder, "data", name + "_co.paa"))
    print("tools: made %s" % os.path.relpath(os.path.join(folder, "data", name + "_co.paa"), a3.ROOT))
    visual = [o for o in objs if o.a3ob_properties_object.lod == str(VISUAL) and o.a3ob_properties_object.resolution == 1]
    preview_material(visual, png)
    ui = os.path.join(folder, "data", "ui")
    os.makedirs(ui, exist_ok=True)
    pictures = []
    if name == "hook":
        pictures = [("gear_hook_short_ca", (0.55, -0.9, 0.45), 0.62), ("gear_hook_long_ca", (0.55, -0.9, 0.45), 0.62),
                    ("gear_placed_short_ca", (0.9, -0.6, -0.2), 0.62), ("gear_placed_long_ca", (0.9, -0.6, -0.2), 0.62)]
    else:
        pictures = [("gear_gun_x_ca", (1.0, 0.05, 0.08), 0.5)]
    for pic, view, scale in pictures:
        png_pic = os.path.join(tmp, pic + ".png")
        extra = []
        if pic.endswith("long_ca") and pic.startswith("gear_hook"):
            s = Shape()
            coil(s, 0.02, 8, 20)
            extra = [s.to_object("pic_coil")]
            preview_material(extra, png) if extra[0].material_slots else None
            lod(extra[0], VISUAL, 99, tex)
            preview_material(extra, png)
        render_picture(visual + extra, png_pic, view, scale)
        for o in extra:
            bpy.data.objects.remove(o)
        a3.hemtt_paa(png_pic, os.path.join(ui, pic + ".paa"))
        print("tools: made %s" % os.path.relpath(os.path.join(ui, pic + ".paa"), a3.ROOT))


def main():
    a3.check_versions()
    argv = a3.args()
    from_blend = "--from-blend" in argv
    names = [a for a in argv if not a.startswith("--")] or list(MODELS)
    with tempfile.TemporaryDirectory() as tmp:
        for name in names:
            if name not in MODELS:
                a3.fail("no model %s; the models are %s." % (name, ", ".join(MODELS)))
            make(name, from_blend, tmp)


main()
