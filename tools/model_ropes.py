# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""The pieces a rope that is up is drawn with (ROPE-05, PERF-01; docs/assets.md, "The rope's pieces").

A piece looks as the game's own rope segment does: 2.5 cm thick, ten sides, and the game's own rope textures, named
and not copied, one repeat to 0.3 m along and two round it, under a material that shines as the game's rope does. The
build looks for the textures a model names, so include/a3 holds a plain stand-in of the rope's mean colour, which no
release carries and no game reads. A straight piece runs along z from its
origin. An _end piece is a quarter of a millimetre thinner: it lies back over the piece before it, under its surface,
so the two never flicker. A coil piece is 9 m of the spiral that rope left over lies in, with the spiral's start at
the origin and the ground's normal against z (agh_fnc_layPose).
"""

import math
import os

import bpy
from mathutils import Vector

RADIUS = 0.0125
SIDES = 10
REPEAT = 0.3
TEXTURE = "a3\\data_f\\proxies\\rope\\data\\rope_co.paa"
MATERIAL = "z\\agh\\addons\\rope\\data\\rope_piece.rvmat"
MEAN = (99, 98, 87)
STRAIGHTS = {"rope_030": (0.3, 0), "rope_090": (0.9, 0), "rope_300": (3.0, 0), "rope_900": (9.0, 0),
             "rope_030_end": (0.3, 1), "rope_090_end": (0.9, 1), "rope_300_end": (3.0, 1), "rope_900_end": (9.0, 1)}
THINNER = 0.00025
# The coil of agh_fnc_layPose: points 0.3 m apart along the rope, COIL_POINTS of them to a piece.
COIL_PIECES = 11
COIL_POINTS = 30
# Every piece has the same bounds, as far as this from its middle, m: the engine stops drawing an object by the size
# of its bounds on screen, so the short pieces and the long ones of a rope go out of sight together.
BOUND = 4.55


def _tube(verts, faces, uvs, path, r, sides, start=0.0):
    """A closed tube along path. The texture runs from its first point, start metres into a repeat."""
    n = len(path)
    side = None
    first = len(verts)
    along = [start]
    for i in range(1, n):
        along.append(along[-1] + (path[i] - path[i - 1]).length)
    for i, p in enumerate(path):
        d = (path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized()
        if side is None:
            side = Vector((1, 0, 0)) if abs(d.z) > 0.9 else Vector((0, 0, 1))
        side = (side - d * side.dot(d)).normalized()
        other = d.cross(side)
        for k in range(sides):
            a = 2 * math.pi * k / sides
            verts.append(p + side * r * math.cos(a) + other * r * math.sin(a))
    for i in range(n - 1):
        for k in range(sides):
            m = (k + 1) % sides
            faces.append((first + i * sides + k, first + i * sides + m, first + (i + 1) * sides + m, first + (i + 1) * sides + k))
            u0, u1 = 1 - along[i] / REPEAT, 1 - along[i + 1] / REPEAT
            v0, v1 = -0.595 + 2 * k / sides, -0.595 + 2 * (k + 1) / sides
            uvs.append(((u0, v0), (u0, v1), (u1, v1), (u1, v0)))
    for i, turn in ((0, True), (n - 1, False)):
        ring = [first + i * sides + k for k in range(sides)]
        uv = [(0.5 + 0.25 * math.cos(2 * math.pi * k / sides), 0.5 + 0.25 * math.sin(2 * math.pi * k / sides)) for k in range(sides)]
        for k in range(1, sides - 1):
            corners = (0, k + 1, k) if turn else (0, k, k + 1)
            faces.append(tuple(ring[c] for c in corners))
            uvs.append(tuple(uv[c] for c in corners))


def _specks(verts, faces, uvs, middle):
    """Triangles too small to see, on every side, that give the piece its bounds."""
    e = 0.00005
    for s in (-1, 1):
        for axis in range(3):
            c = Vector(middle)
            c[axis] += s * BOUND
            i = len(verts)
            verts += [c, c + Vector((e, 0, e)), c + Vector((0, e, e))]
            faces.append((i, i + 1, i + 2))
            uvs.append(((0, 0), (0, 0), (0, 0)))


def coil_path(piece):
    """The middle line of one coil piece: through each of its points of the drawn spiral, curved between them."""
    pts = [(0.0, 0.25)]
    phi, r = 0.0, 0.25
    for _ in range(COIL_PIECES * COIL_POINTS):
        phi += REPEAT / r
        r = 0.25 + 0.00716 * phi
        pts.append((phi, r))
    pts = pts[piece * COIL_POINTS:(piece + 1) * COIL_POINTS + 1]
    out = []
    for (p0, r0), (p1, r1) in zip(pts, pts[1:]):
        n = max(1, math.ceil(math.degrees(p1 - p0) / 20))
        out += [(p0 + (p1 - p0) * i / n, r0 + (r1 - r0) * i / n) for i in range(n)]
    out.append(pts[-1])
    # x is the spiral's side and y the way the rope goes, as agh_fnc_layPose has them.
    return [Vector((r * math.sin(p), 0.25 - r * math.cos(p), 0)) for p, r in out]


def _thinned(path, share):
    return path[::share] if (len(path) - 1) % share == 0 else path[::share] + [path[-1]]


def _object(name, level, build):
    verts, faces, uvs = [], [], []
    build(verts, faces, uvs)
    me = bpy.data.meshes.new("%s_lod%d" % (name, level))
    me.from_pydata([tuple(v) for v in verts], [], faces)
    layer = me.uv_layers.new(name="UVMap")
    for poly, uv in zip(me.polygons, uvs):
        poly.use_smooth = len(poly.vertices) == 4
        for loop, c in zip(poly.loop_indices, uv):
            layer.data[loop].uv = c
    mat = bpy.data.materials.get("game_rope") or bpy.data.materials.new("game_rope")
    mat.a3ob_properties_material.texture_type = "CUSTOM"
    mat.a3ob_properties_material.color_raw = TEXTURE
    mat.a3ob_properties_material.material_path = MATERIAL
    me.materials.append(mat)
    obj = bpy.data.objects.new(me.name, me)
    bpy.context.scene.collection.objects.link(obj)
    p = obj.a3ob_properties_object
    p.is_a3_lod = True
    p.lod = "0"
    p.resolution = level
    return obj


def write_material(folder):
    """The pieces' material: the values of the game's rope, on the game's own maps."""
    game = "a3\\data_f\\proxies\\rope\\data\\"
    plain = "#(argb,8,8,3)color(%s)"
    stages = [(game + "rope_nohq.paa", "0"), (plain % "0.5,0.5,0.5,1,DT", "0"), (plain % "0,0,0,0,MC", "0"),
              (plain % "1,1,1,1,AS", "0"), (game + "rope_smdi.paa", "0")]
    move = "    class uvTransform {\n        aside[] = {1, 0, 0};\n        up[] = {0, 1, 0};\n        dir[] = {0, 0, %s};\n        pos[] = {0, 0, 0};\n    };\n"
    text = """// SPDX-License-Identifier: GPL-2.0-or-later
// Written by tools/make_models.py (docs/assets.md).
ambient[] = {1, 1, 1, 1};
diffuse[] = {1, 1, 1, 1};
forcedDiffuse[] = {0, 0, 0, 0};
emmisive[] = {0, 0, 0, 1};
specular[] = {0.25, 0.25, 0.25, 1};
specularPower = 80;
PixelShaderID = "Super";
VertexShaderID = "Super";
"""
    for i, (texture, z) in enumerate(stages, 1):
        text += 'class Stage%d {\n    texture = "%s";\n    uvSource = "tex";\n%s};\n' % (i, texture, move % z)
    text += 'class Stage6 {\n    texture = "#(ai,64,64,1)fresnel(4.2,3.0)";\n    uvSource = "none";\n};\n'
    text += 'class Stage7 {\n    texture = "a3\\data_f\\env_land_co.paa";\n    uvSource = "tex";\n    useWorldEnvMap = "true";\n%s};\n' % (move % "1")
    with open(os.path.join(folder, "rope_piece.rvmat"), "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def write_stand_in(root, png_to_paa, tmp):
    """The plain picture the build finds where the game has its rope's colour."""
    image = bpy.data.images.new("stand_in", 16, 16)
    image.pixels = [c / 255 for c in MEAN + (255,)] * 256
    image.filepath_raw = os.path.join(tmp, "rope_co.png")
    image.file_format = "PNG"
    image.save()
    folder = os.path.join(root, "include", *TEXTURE.split("\\")[:-1])
    os.makedirs(folder, exist_ok=True)
    png_to_paa(image.filepath_raw, os.path.join(folder, "rope_co.paa"))


def names():
    return list(STRAIGHTS) + ["rope_coil_%02d" % i for i in range(COIL_PIECES)]


def build():
    """Makes every piece's LODs in the scene, each named <piece>_lod<n>."""
    for name, (length, end) in STRAIGHTS.items():
        r = RADIUS - THINNER * end

        def straight(v, f, u, length=length, r=r):
            _tube(v, f, u, [Vector((0, 0, 0)), Vector((0, 0, length))], r, SIDES)
            _specks(v, f, u, (0, 0, length / 2))
        _object(name, 1, straight)
    for i in range(COIL_PIECES):
        path = coil_path(i)
        for level, share, sides in ((1, 1, SIDES), (2, 2, 5)):
            def coil(v, f, u, path=_thinned(path, share), sides=sides):
                _tube(v, f, u, path, RADIUS, sides)
                _specks(v, f, u, (0, 0.25, 0))
            _object("rope_coil_%02d" % i, level, coil)
    for name in names():
        _origin(name)


def _origin(name):
    """A geometry LOD with no solid. It tells the engine to keep the origin: left to itself the engine centres a model on
    its bounds, or not, by how it was first loaded, and a piece would lie beside its rope."""
    me = bpy.data.meshes.new(name + "_lod_geometry")
    me.from_pydata([(0, 0, 0)], [], [])
    obj = bpy.data.objects.new(me.name, me)
    bpy.context.scene.collection.objects.link(obj)
    p = obj.a3ob_properties_object
    p.is_a3_lod = True
    p.lod = "6"
    item = p.properties.add()
    item.name = "autocenter"
    item.value = "0"


def lods(name):
    return [o for o in bpy.data.objects if o.type == "MESH" and o.name.rpartition("_lod")[0] == name]
