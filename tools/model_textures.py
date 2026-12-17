# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""The surfaces of the mod's models and the textures baked from them (docs/assets.md): each surface is a
Blender material of its own, dark anodised aluminium, steel, polymer and so on, with worn edges, scratches
and grime, and Blender's Cycles bakes a model's surfaces into its colour (_co), normal (_nohq), specular
(_smdi) and ambient shadow (_as) maps. The rope's tiled maps are painted here from its braid."""

import math
import os
import shutil
import subprocess

import bpy
import numpy as np

import a3_blender as a3

# name: colour (sRGB), specular, gloss, worn colour, how far the wear reaches, bump: (kind, depth in mm).
# The specular and the gloss are the game's _smdi values; the worn places take WORN's.
SURFACES = {
    "alloy": dict(colour=(0.165, 0.166, 0.168), spec=0.34, gloss=0.52, worn=(0.50, 0.50, 0.51), wear=0.75, bump=("fine", 0.02)),
    "steel": dict(colour=(0.125, 0.125, 0.130), spec=0.52, gloss=0.66, worn=(0.44, 0.44, 0.45), wear=0.70, bump=("fine", 0.012)),
    "motor": dict(colour=(0.235, 0.245, 0.225), spec=0.26, gloss=0.46, worn=(0.50, 0.50, 0.50), wear=0.6, bump=("fine", 0.03)),
    "bare": dict(colour=(0.30, 0.30, 0.305), spec=0.60, gloss=0.62, worn=(0.62, 0.62, 0.62), wear=0.4, bump=("turned", 0.012)),
    "titan": dict(colour=(0.285, 0.275, 0.265), spec=0.50, gloss=0.58, worn=(0.46, 0.45, 0.43), wear=0.7, bump=("fine", 0.03)),
    "polymer": dict(colour=(0.165, 0.163, 0.158), spec=0.13, gloss=0.34, worn=(0.28, 0.275, 0.265), wear=0.35, bump=("cast", 0.05)),
    "grip": dict(colour=(0.155, 0.153, 0.148), spec=0.10, gloss=0.28, worn=(0.25, 0.245, 0.235), wear=0.3, bump=("stipple", 0.28)),
    "orange": dict(colour=(0.80, 0.33, 0.09), spec=0.18, gloss=0.40, worn=(0.50, 0.42, 0.36), wear=0.6, bump=("fine", 0.02)),
    "white": dict(colour=(0.82, 0.82, 0.78), spec=0.12, gloss=0.30, worn=(0.7, 0.7, 0.66), wear=0.1, bump=("fine", 0.01)),
    "red": dict(colour=(0.66, 0.10, 0.07), spec=0.12, gloss=0.30, worn=(0.5, 0.2, 0.15), wear=0.1, bump=("fine", 0.01)),
    "bore": dict(colour=(0.060, 0.060, 0.062), spec=0.20, gloss=0.40, worn=(0.10, 0.10, 0.10), wear=0.1, bump=("fine", 0.02)),
    "rope": dict(colour=(0.5, 0.45, 0.35), spec=0.05, gloss=0.2, worn=(0.5, 0.45, 0.35), wear=0.0, bump=("fine", 0.0)),
}
WORN_SPEC, WORN_GLOSS = 0.70, 0.60


def linear(c):
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


class Nodes:
    """Short hands for a material's node tree."""

    def __init__(self, mat):
        mat.use_nodes = True
        self.tree = mat.node_tree
        self.tree.nodes.clear()

    def node(self, kind, **values):
        n = self.tree.nodes.new(kind)
        for k, v in values.items():
            setattr(n, k, v)
        return n

    def link(self, a, b):
        self.tree.links.new(a, b)

    def put(self, socket, v):
        if isinstance(v, bpy.types.NodeSocket):
            self.link(v, socket)
        else:
            socket.default_value = v

    def math(self, op, a, b=0.0, clamp=False):
        n = self.node("ShaderNodeMath", operation=op, use_clamp=clamp)
        self.put(n.inputs[0], a)
        self.put(n.inputs[1], b)
        return n.outputs[0]

    def ramp(self, v, lo, hi):
        n = self.node("ShaderNodeMapRange", clamp=True)
        self.put(n.inputs["Value"], v)
        n.inputs["From Min"].default_value = lo
        n.inputs["From Max"].default_value = hi
        return n.outputs["Result"]

    def mix(self, f, a, b):
        n = self.node("ShaderNodeMix", data_type="RGBA")
        self.put(n.inputs[0], f)
        for s, v in ((n.inputs[6], a), (n.inputs[7], b)):
            self.put(s, v if isinstance(v, bpy.types.NodeSocket) else (*v, 1.0))
        return n.outputs[2]

    def noise(self, scale, detail=4.0, stretch=(1, 1, 1)):
        co = self.node("ShaderNodeTexCoord").outputs["Object"]
        m = self.node("ShaderNodeMapping")
        m.inputs["Scale"].default_value = stretch
        self.link(co, m.inputs["Vector"])
        n = self.node("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value = scale
        n.inputs["Detail"].default_value = detail
        self.link(m.outputs[0], n.inputs["Vector"])
        return n.outputs["Fac"]


def surface(name):
    """The Blender material of a surface, whose outputs the bake picks from: colour, smdi, as and normal."""
    s = SURFACES[name]
    mat = bpy.data.materials.get("surface_" + name) or bpy.data.materials.new("surface_" + name)
    n = Nodes(mat)
    geo = n.node("ShaderNodeNewGeometry")

    # Where an edge stands out, the rounded normal leaves the face's own: there the finish rubs off.
    round_edge = n.node("ShaderNodeBevel", samples=8)
    round_edge.inputs["Radius"].default_value = 0.0009
    dot = n.node("ShaderNodeVectorMath", operation="DOT_PRODUCT")
    n.link(round_edge.outputs[0], dot.inputs[0])
    n.link(geo.outputs["Normal"], dot.inputs[1])
    edge = n.ramp(n.math("SUBTRACT", 1.0, dot.outputs["Value"]), 0.004, 0.12)
    ao = n.node("ShaderNodeAmbientOcclusion", samples=12)
    ao.inputs["Distance"].default_value = 0.012
    open_ = n.ramp(ao.outputs["AO"], 0.45, 0.95)
    wide = n.node("ShaderNodeAmbientOcclusion", samples=12)
    wide.inputs["Distance"].default_value = 0.05

    patch = n.ramp(n.noise(70.0, 6.0), 0.5 - 0.22 * s["wear"], 0.74 - 0.22 * s["wear"])
    worn = n.math("MULTIPLY", n.math("MULTIPLY", edge, patch), open_, clamp=True)
    # Fine scratches and rubbed patches on the open faces.
    scratch = n.math("MULTIPLY", n.ramp(n.noise(260.0, 2.0, (0.12, 1.0, 1.4)), 0.70, 0.76), n.ramp(n.noise(35.0, 2.0), 0.52, 0.66))
    worn = n.math("MAXIMUM", worn, n.math("MULTIPLY", n.math("MULTIPLY", scratch, open_), 0.35 * s["wear"]))
    worn = n.math("MULTIPLY", worn, s["wear"] * 1.5, clamp=True)

    tone = n.math("ADD", 0.82, n.math("MULTIPLY", n.noise(45.0, 5.0), 0.36))
    base = n.node("ShaderNodeVectorMath", operation="SCALE")
    base.inputs[0].default_value = linear(s["colour"])
    n.link(tone, base.inputs["Scale"])
    colour = n.mix(worn, base.outputs[0], linear(s["worn"]))
    # Dust settles where the finish is not rubbed, in the corners.
    dust = n.math("MULTIPLY", n.math("SUBTRACT", 1.0, open_), n.ramp(n.noise(90.0, 4.0), 0.40, 0.72))
    colour = n.mix(n.math("MULTIPLY", dust, 0.28), colour, linear((0.33, 0.30, 0.25)))
    shade = n.math("ADD", 0.55, n.math("MULTIPLY", wide.outputs["AO"], 0.45))
    out = n.node("ShaderNodeVectorMath", operation="SCALE")
    n.link(colour, out.inputs[0])
    n.link(shade, out.inputs["Scale"])

    spec = n.math("ADD", n.math("MULTIPLY", n.math("SUBTRACT", 1.0, worn), s["spec"]), n.math("MULTIPLY", worn, max(WORN_SPEC, s["spec"]) if s["spec"] > 0.2 else s["spec"] * 1.6))
    spec = n.math("MULTIPLY", spec, n.math("SUBTRACT", 1.0, n.math("MULTIPLY", dust, 0.7)))
    spec = n.math("MULTIPLY", spec, n.math("ADD", 0.35, n.math("MULTIPLY", open_, 0.65)))
    gloss = n.math("MULTIPLY", n.math("ADD", n.math("MULTIPLY", n.math("SUBTRACT", 1.0, worn), s["gloss"]), n.math("MULTIPLY", worn, max(WORN_GLOSS, s["gloss"]) if s["spec"] > 0.2 else s["gloss"])),
                   n.math("ADD", 0.85, n.math("MULTIPLY", n.noise(120.0, 3.0), 0.3)))
    smdi = n.node("ShaderNodeCombineColor")
    smdi.inputs[0].default_value = 1.0
    n.link(spec, smdi.inputs[1])
    n.link(gloss, smdi.inputs[2])
    shadow = n.node("ShaderNodeCombineColor")
    shadow.inputs[0].default_value = 1.0
    shadow.inputs[2].default_value = 1.0
    n.link(n.ramp(wide.outputs["AO"], 0.0, 0.9), shadow.inputs[1])

    kind, depth = s["bump"]
    if kind == "stipple":
        # A moulded grip: close small points.
        co = n.node("ShaderNodeTexCoord").outputs["Object"]
        v = n.node("ShaderNodeTexVoronoi", feature="F1")
        v.inputs["Scale"].default_value = 620.0
        v.inputs["Randomness"].default_value = 0.35
        n.link(co, v.inputs["Vector"])
        height = n.math("SUBTRACT", 1.0, n.ramp(v.outputs["Distance"], 0.1, 0.55))
    elif kind == "cast":
        height = n.noise(900.0, 3.0)
    elif kind == "turned":
        height = n.noise(1200.0, 2.0, (1.0, 0.1, 0.1))
    else:
        height = n.noise(1600.0, 2.0)
    height = n.math("SUBTRACT", height, n.math("MULTIPLY", worn, 0.3))
    bump = n.node("ShaderNodeBump")
    bump.inputs["Distance"].default_value = depth * 0.001
    bump.inputs["Strength"].default_value = 1.0
    n.link(height, bump.inputs["Height"])
    n.link(round_edge.outputs[0], bump.inputs["Normal"])

    emit = n.node("ShaderNodeEmission", name="agh_emit")
    diffuse = n.node("ShaderNodeBsdfDiffuse", name="agh_bsdf")
    n.link(bump.outputs[0], diffuse.inputs["Normal"])
    end = n.node("ShaderNodeOutputMaterial", name="agh_out")
    target = n.node("ShaderNodeTexImage", name="agh_target")
    n.tree.nodes.active = target
    return mat, {"co": out.outputs[0], "smdi": smdi.outputs[0], "as": shadow.outputs[0]}, emit, diffuse, end, target


def cycles(samples):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = samples
    sc.cycles.seed = 1
    sc.cycles.use_adaptive_sampling = False
    sc.cycles.use_denoising = False
    return sc


def bake(obj, size, folder, stem):
    """Bakes the maps of obj's surfaces at its UVs into PNGs of folder, and gives their paths by kind."""
    made = {s.material.name: surface(s.material.name[len("surface_"):]) for s in obj.material_slots}
    for o in bpy.data.objects:
        o.select_set(o is obj)
    bpy.context.view_layer.objects.active = obj
    sc = cycles(12)
    sc.render.bake.use_clear = True
    sc.render.bake.margin = max(size // 256, 4)
    sc.render.bake.margin_type = "EXTEND"
    paths = {}
    for kind, res in (("co", size), ("nohq", size), ("smdi", size // 2), ("as", size // 2)):
        img = bpy.data.images.new("agh_" + kind, res, res, alpha=False)
        img.colorspace_settings.name = "sRGB" if kind == "co" else "Non-Color"
        for mat, outs, emit, diffuse, end, target in made.values():
            target.image = img
            if kind == "nohq":
                mat.node_tree.links.new(diffuse.outputs[0], end.inputs["Surface"])
            else:
                mat.node_tree.links.new(outs[kind], emit.inputs["Color"])
                mat.node_tree.links.new(emit.outputs[0], end.inputs["Surface"])
        if kind == "nohq":
            # The game's green runs down the texture, against Blender's.
            bpy.ops.object.bake(type="NORMAL", normal_space="TANGENT", normal_r="POS_X", normal_g=NORMAL_GREEN, normal_b="POS_Z")
        else:
            bpy.ops.object.bake(type="EMIT")
        path = os.path.join(folder, "%s_%s.png" % (stem, kind))
        img.filepath_raw = path
        img.file_format = "PNG"
        img.save()
        bpy.data.images.remove(img)
        paths[kind] = path
        print("tools: baked %s" % os.path.basename(path))
    return paths


NORMAL_GREEN = "NEG_Y"


# --- The rope --------------------------------------------------------------------------------------------------

def save(array, path, srgb=False):
    """Writes an array of rows, bottom row first, of 0..1 colours as a PNG."""
    h, w, _ = array.shape
    img = bpy.data.images.new("agh_paint", w, h, alpha=False)
    img.colorspace_settings.name = "sRGB" if srgb else "Non-Color"
    px = np.ones((h, w, 4), dtype=np.float32)
    px[:, :, :3] = np.clip(array, 0, 1)
    img.pixels.foreach_set(px.ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def paint_rope(folder):
    """The sheath of a kernmantle rope, one tile round its girth and as long: strands that cross over and under
    each other on the slant, each of fine yarns, sand with a dark tracer pair. It tiles both ways."""
    size = 512
    v, u = np.mgrid[0:size, 0:size] / size
    around, along = 8, 8
    a = u * along + v * around
    b = u * along - v * around
    fa, fb = a % 1.0, b % 1.0
    ia, ib = np.floor(a).astype(int), np.floor(b).astype(int)
    over = (ia + ib) % 2 == 0
    # A strand of one set runs where b stays the same, of the other where a does.
    across = np.where(over, fb, fa)
    runs = np.where(over, fa, fb)
    which = np.where(over, ib % 8, (ia % 8) + 8)
    height = np.sqrt(np.clip(1 - (2 * across - 1) ** 2, 0, 1)) * (0.55 + 0.45 * np.sin(np.pi * runs))
    yarn = 0.5 + 0.5 * np.sin(2 * np.pi * (across * 5 + runs * 1.5))
    height = height + 0.10 * yarn * height
    rng = np.random.RandomState(7)
    grain = rng.rand(size, size)
    tint = rng.rand(16)[which]
    shade = (0.42 + 0.58 * np.clip(height, 0, 1)) * (0.90 + 0.12 * tint) * (0.93 + 0.10 * grain) * (0.92 + 0.10 * yarn)
    sand = np.array([0.56, 0.505, 0.395])
    dark = np.array([0.20, 0.21, 0.19])
    tracer = (which == 2) | (which == 10)
    co = np.where(tracer[..., None], dark, sand) * shade[..., None]
    k = 5.0
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * k
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * k
    length = np.sqrt(dx * dx + dy * dy + 1)
    green = dy if NORMAL_GREEN == "NEG_Y" else -dy
    nohq = np.stack([-dx / length, green / length, 1 / length], -1) * 0.5 + 0.5
    smdi = np.stack([np.ones_like(u), 0.10 * np.clip(height, 0, 1), np.full_like(u, 0.22)], -1)
    paths = {}
    for kind, arr in (("co", co), ("nohq", nohq), ("smdi", smdi)):
        paths[kind] = os.path.join(folder, "rope_%s.png" % kind)
        save(arr, paths[kind], kind == "co")
    return paths


# --- The game's files ------------------------------------------------------------------------------------------

def to_paa(png, paa):
    """Converts a texture with Arma 3 Tools' converter, which packs each kind, told by the name's ending, as the
    game's shaders read it: a normal map's channels among them, which HEMTT's converter leaves as they are."""
    exe = os.path.join(a3.arma3_tools(), "ImageToPAA", "ImageToPAA.exe")
    if os.path.exists(paa):
        os.remove(paa)
    result = subprocess.run([exe, png, paa], capture_output=True, text=True)
    if not os.path.isfile(paa):
        a3.fail("ImageToPAA %s failed: %s %s" % (png, result.stdout, result.stderr))


RVMAT = """// SPDX-License-Identifier: GPL-2.0-or-later
// Written by tools/make_models.py (docs/assets.md).
ambient[] = {1, 1, 1, 1};
diffuse[] = {1, 1, 1, 1};
forcedDiffuse[] = {0, 0, 0, 0};
emmisive[] = {0, 0, 0, 1};
specular[] = {%(spec)s, %(spec)s, %(spec)s, 1};
specularPower = %(power)s;
PixelShaderID = "Super";
VertexShaderID = "Super";
class Stage1 {
    texture = "%(nohq)s";
    uvSource = "tex";
    class uvTransform {
        aside[] = {1, 0, 0};
        up[] = {0, 1, 0};
        dir[] = {0, 0, 0};
        pos[] = {0, 0, 0};
    };
};
class Stage2 {
    texture = "#(argb,8,8,3)color(0.5,0.5,0.5,0.5,DT)";
    uvSource = "tex";
    class uvTransform {
        aside[] = {1, 0, 0};
        up[] = {0, 1, 0};
        dir[] = {0, 0, 0};
        pos[] = {0, 0, 0};
    };
};
class Stage3 {
    texture = "#(argb,8,8,3)color(0,0,0,0,MC)";
    uvSource = "tex";
    class uvTransform {
        aside[] = {1, 0, 0};
        up[] = {0, 1, 0};
        dir[] = {0, 0, 0};
        pos[] = {0, 0, 0};
    };
};
class Stage4 {
    texture = "%(as)s";
    uvSource = "tex";
    class uvTransform {
        aside[] = {1, 0, 0};
        up[] = {0, 1, 0};
        dir[] = {0, 0, 0};
        pos[] = {0, 0, 0};
    };
};
class Stage5 {
    texture = "%(smdi)s";
    uvSource = "tex";
    class uvTransform {
        aside[] = {1, 0, 0};
        up[] = {0, 1, 0};
        dir[] = {0, 0, 0};
        pos[] = {0, 0, 0};
    };
};
class Stage6 {
    texture = "#(ai,64,64,1)fresnel(%(fresnel)s)";
    uvSource = "none";
};
class Stage7 {
    texture = "a3\\data_f\\env_land_co.paa";
    uvSource = "none";
};
"""


def write_rvmat(path, spec, power, fresnel, nohq, smdi, shadow=None):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(RVMAT % {"spec": spec, "power": power, "fresnel": fresnel, "nohq": nohq, "smdi": smdi,
                         "as": shadow or "#(argb,8,8,3)color(1,1,1,1,AS)"})


def put_textures(pngs, folder, stem):
    """Converts the PNGs by kind to <stem>_<kind>.paa in folder."""
    os.makedirs(folder, exist_ok=True)
    for kind, png in pngs.items():
        named = os.path.join(os.path.dirname(png), "%s_%s.png" % (stem, kind))
        if named != png:
            shutil.copyfile(png, named)
        to_paa(named, os.path.join(folder, "%s_%s.paa" % (stem, kind)))
