# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""The shapes make_models.py builds its models of (docs/assets.md): solids with bevelled edges, turned parts,
swept bars, lofts and ropes, each a part with the surface it is made of. Lengths are in millimetres, x right,
y forward, z up, as the add-on maps them to the model's axes; a finished mesh is in metres."""

import math

import bmesh
import bpy
from mathutils import Matrix, Vector

import a3_blender as a3

MM = 0.001
# Faces that meet at more than this angle meet at a hard edge.
SHARP = math.radians(38)
# The length of rope one tile of the rope's texture covers, as a share of the rope's girth.
ROPE_TILE = 1.0


def smooth_path(pts, steps):
    """The points of a Catmull-Rom curve through pts, steps to each span."""
    p = [Vector(q) for q in pts]
    out = []
    for i in range(len(p) - 1):
        a, b, c, d = p[max(i - 1, 0)], p[i], p[i + 1], p[min(i + 2, len(p) - 1)]
        for k in range(steps):
            t = k / steps
            out.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(p[-1])
    return out


def frames(pts, up):
    """A frame (side, up) at each point of a path, turning as little as it can from the first one."""
    out = []
    u = Vector(up).normalized()
    for i in range(len(pts)):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        u = (u - d * u.dot(d))
        u = u.normalized() if u.length > 1e-6 else d.orthogonal().normalized()
        out.append((d.cross(u).normalized(), u))
    return out


class Model:
    """A model's parts. The hard parts take the model's baked texture and are unwrapped together; the rope
    parts take the tiled rope texture by their own UVs."""

    def __init__(self, surfaces):
        self.surfaces = surfaces
        self.hard = []
        self.rope = []
        self.group = None

    # --- Building a part ---

    def _finish(self, bm, surface, bevel=0.0, segments=1, cuts=()):
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        if bevel > 0:
            edges = [e for e in bm.edges if e.is_manifold and e.calc_face_angle(0) > math.radians(25)]
            bmesh.ops.bevel(bm, geom=edges, offset=bevel, offset_type="OFFSET", segments=segments, profile=0.5,
                            affect="EDGES", clamp_overlap=True)
        if cuts:
            bm = _cut(bm, cuts)
        self._check(bm, surface)
        self.hard.append((bm, surface, self.group))

    @staticmethod
    def _check(bm, what):
        """Stops on a part that is open or inside out: the game draws a face from its front alone, so a part
        turned inside out shows its far side and lets the near one be seen through."""
        open_edges = [e for e in bm.edges if not e.is_manifold]
        if open_edges:
            a3.fail("a part of %s has %d open edges." % (what, len(open_edges)))
        if bm.calc_volume(signed=True) <= 0:
            a3.fail("a part of %s is inside out." % what)

    def prism(self, axis, profile, lo, hi, surface, bevel=0.0, segments=1, cuts=()):
        self._finish(_prism(axis, profile, lo, hi), surface, bevel, segments, cuts)

    def box(self, lo, hi, surface, bevel=0.0, segments=1, cuts=()):
        self.prism("x", [(lo[1], lo[2]), (hi[1], lo[2]), (hi[1], hi[2]), (lo[1], hi[2])], lo[0], hi[0], surface, bevel, segments, cuts)

    def lathe(self, centre, axis, profile, sides, surface, cuts=()):
        self._finish(_lathe(centre, axis, profile, sides), surface, cuts=cuts)

    def torus(self, centre, axis, big, small, segs, sides, surface):
        centre, axis = Vector(centre), Vector(axis).normalized()
        a = axis.orthogonal().normalized()
        b = axis.cross(a)
        bm = bmesh.new()
        rings = []
        for i in range(segs):
            t = 2 * math.pi * i / segs
            radial = a * math.cos(t) + b * math.sin(t)
            rings.append([bm.verts.new(centre + radial * (big + small * math.cos(2 * math.pi * k / sides))
                                       + axis * small * math.sin(2 * math.pi * k / sides)) for k in range(sides)])
        for i in range(segs):
            for k in range(sides):
                bm.faces.new((rings[i][k], rings[(i + 1) % segs][k], rings[(i + 1) % segs][(k + 1) % sides], rings[i][(k + 1) % sides]))
        self._finish(bm, surface)

    def sweep(self, pts, section, up, surface, scales=None, steps=4, bevel=0.0):
        """A bar of the section (side, up) along the curve through pts, scaled at each point of pts."""
        path = smooth_path(pts, steps)
        bm = bmesh.new()
        rings = []
        for i, (p, (s, u)) in enumerate(zip(path, frames(path, up))):
            k = 1.0
            if scales:
                f = i / steps
                j = min(int(f), len(scales) - 2)
                k = scales[j] + (scales[j + 1] - scales[j]) * (f - j)
            rings.append([bm.verts.new(p + s * a * k + u * b * k) for a, b in section])
        _skin(bm, rings)
        self._finish(bm, surface, bevel)

    def tube(self, pts, r, sides, surface, steps=4, scales=None):
        self.sweep(pts, _circle(r, sides), (0, 0, 1) if abs((Vector(pts[1]) - Vector(pts[0])).normalized().z) < 0.9 else (1, 0, 0), surface, scales, steps)

    def loft(self, sections, surface, bevel=0.0):
        """A body through rings of points, each a list as long as the others."""
        bm = bmesh.new()
        _skin(bm, [[bm.verts.new(Vector(p)) for p in ring] for ring in sections])
        self._finish(bm, surface, bevel)

    def screw(self, p, axis, r, surface="steel", height=None, sides=8):
        h = height or r * 0.55
        self.lathe(p, axis, [(0, -r * 0.5), (r, -r * 0.5), (r, h * 0.7), (r * 0.85, h), (r * 0.52, h), (r * 0.52, h * 0.2), (0, h * 0.2)], sides, surface)

    # --- Rope ---

    def rope_path(self, path, r, sides, up=(0, 0, 1)):
        """A rope of radius r along the points of path, its texture running along it."""
        bm = bmesh.new()
        uv = bm.loops.layers.uv.new("UVMap")
        rings = []
        along = [0.0]
        for i in range(1, len(path)):
            along.append(along[-1] + (path[i] - path[i - 1]).length / (2 * math.pi * r * ROPE_TILE))
        for p, (s, u) in zip(path, frames(path, up)):
            rings.append([bm.verts.new(p + u * r * math.cos(2 * math.pi * k / sides) + s * r * math.sin(2 * math.pi * k / sides)) for k in range(sides)])
        for i in range(len(path) - 1):
            for k in range(sides):
                m = (k + 1) % sides
                f = bm.faces.new((rings[i][k], rings[i][m], rings[i + 1][m], rings[i + 1][k]))
                for loop, (a, b) in zip(f.loops, ((i, k), (i, k + 1), (i + 1, k + 1), (i + 1, k))):
                    loop[uv].uv = (along[a], b / sides)
        for ring, rev in ((rings[0], True), (rings[-1], False)):
            f = bm.faces.new(list(reversed(ring)) if rev else ring)
            for j, loop in enumerate(f.loops):
                t = 2 * math.pi * j / sides
                loop[uv].uv = (0.5 + 0.1 * math.cos(t), 0.5 + 0.1 * math.sin(t))
        self._rope(bm)

    def rope_turns(self, centre, axis, big, r, x0, x1, segs, sides, start=0.0):
        """A rope wound round an axis from x0 to x1 along it, turn beside turn."""
        centre, axis = Vector(centre), Vector(axis).normalized()
        a = axis.orthogonal().normalized()
        b = axis.cross(a)
        turns = abs(x1 - x0) / (2 * r)
        n = max(int(turns * segs), 2)
        path = []
        for i in range(n + 1):
            t = start + 2 * math.pi * turns * i / n
            path.append(centre + axis * (x0 + (x1 - x0) * i / n) + (a * math.cos(t) + b * math.sin(t)) * big)
        self.rope_path(path, r, sides, axis)

    def rope_bundle(self, centre, axis, big, turns, r, segs, sides):
        """Turns of rope laid round an axis as a bundle: each turn a closed ring at (radius, along) of the
        list turns, turned a little against the next so their braids do not line up."""
        centre, axis = Vector(centre), Vector(axis).normalized()
        a = axis.orthogonal().normalized()
        b = axis.cross(a)
        for j, (dr, dz) in enumerate(turns):
            bm = bmesh.new()
            uv = bm.loops.layers.uv.new("UVMap")
            rings = []
            wraps = round((big + dr) / (r * ROPE_TILE))
            for i in range(segs):
                t = 2 * math.pi * i / segs + j * 0.7
                # A bundle tied by hand is not quite round: each turn wanders a little.
                wob = 0.35 * r * math.sin(3 * t + j * 2.1) * 0.6
                radial = a * math.cos(t) + b * math.sin(t)
                c = centre + axis * (dz + 0.3 * r * math.sin(2 * t + j * 1.3)) + radial * (big + dr + wob)
                # The ring runs against the turn's way, so its faces look out.
                rings.append([bm.verts.new(c + radial * r * math.cos(2 * math.pi * k / sides) - axis * r * math.sin(2 * math.pi * k / sides)) for k in range(sides)])
            for i in range(segs):
                for k in range(sides):
                    m = (k + 1) % sides
                    n = (i + 1) % segs
                    f = bm.faces.new((rings[i][k], rings[i][m], rings[n][m], rings[n][k]))
                    for loop, (p, q) in zip(f.loops, ((i, k), (i, k + 1), (i + 1, k + 1), (i + 1, k))):
                        loop[uv].uv = (wraps * p / segs, q / sides)
            self._rope(bm)

    def rope_drum(self, centre, axis, r0, r1, x0, x1, rope_r, sides):
        """The mass of rope under the last layer of a spool: a ring whose two faces show the layers' edges."""
        bm = _lathe(centre, axis, [(r0, x0), (r1, x0), (r1, x1), (r0, x1), (r0, x0)], sides)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        uv = bm.loops.layers.uv.new("UVMap")
        centre, axis = Vector(centre), Vector(axis).normalized()
        a = axis.orthogonal().normalized()
        b = axis.cross(a)
        around = round(r1 / rope_r)
        for f in bm.faces:
            angles = []
            for loop in f.loops:
                d = loop.vert.co - centre
                h = d.dot(axis)
                q = d - axis * h
                t = math.atan2(q.dot(b), q.dot(a)) / (2 * math.pi)
                if angles and t - angles[0] > 0.5:
                    t -= 1
                if angles and t - angles[0] < -0.5:
                    t += 1
                angles.append(t)
                loop[uv].uv = (t * around, (q.length + h) / (2 * rope_r))
        self._rope(bm)

    def _rope(self, bm):
        self._check(bm, "the rope")
        self.rope.append((bm, "rope", self.group))

    # --- The finished meshes ---

    def mesh(self, parts, name):
        """One mesh object of the parts, in metres, with a material slot to each surface and the parts' groups."""
        me = bpy.data.meshes.new(name)
        out = bmesh.new()
        out.loops.layers.uv.new("UVMap")
        deform = out.verts.layers.deform.verify()
        names = []
        for s in self.surfaces:
            me.materials.append(bpy.data.materials.get("surface_" + s) or bpy.data.materials.new("surface_" + s))
        index = {s: i for i, s in enumerate(self.surfaces)}
        for bm, surface, group in parts:
            tmp = bpy.data.meshes.new("tmp")
            big = [f for f in bm.faces if len(f.verts) > 4]
            work = bm.copy()
            if big:
                work.faces.ensure_lookup_table()
                bmesh.ops.triangulate(work, faces=[f for f in work.faces if len(f.verts) > 4], quad_method="BEAUTY", ngon_method="BEAUTY")
            for f in work.faces:
                f.material_index = index[surface]
                f.smooth = True
            work.to_mesh(tmp)
            work.free()
            nv, nf = len(out.verts), len(out.faces)
            out.from_mesh(tmp)
            out.verts.ensure_lookup_table()
            out.faces.ensure_lookup_table()
            for f in out.faces[nf:]:
                f.material_index = index[surface]
            if group:
                if group not in names:
                    names.append(group)
                for v in out.verts[nv:]:
                    v[deform][names.index(group)] = 1.0
            bpy.data.meshes.remove(tmp)
        bmesh.ops.scale(out, vec=(MM, MM, MM), verts=out.verts)
        out.to_mesh(me)
        out.free()
        obj = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(obj)
        for n in names:
            obj.vertex_groups.new(name=n)
        return obj


def mark_sharp(obj):
    """Round parts shade smooth and every edge sharper than SHARP stays a hard edge; the faces' normals are
    weighted by their area, so a bevel shades as a bevel and the flat beside it stays flat."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    for f in bm.faces:
        f.smooth = True
    for e in bm.edges:
        e.smooth = e.is_manifold and e.calc_face_angle(math.pi) < SHARP
    bm.to_mesh(obj.data)
    bm.free()


def coarse(name, parts):
    """A coarse closed mesh in metres for a shadow or a geometry: a list of bmeshes in millimetres."""
    out = bmesh.new()
    for bm in parts:
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        Model._check(bm, name)
        tmp = bpy.data.meshes.new("tmp")
        bm.to_mesh(tmp)
        out.from_mesh(tmp)
        bpy.data.meshes.remove(tmp)
    bmesh.ops.scale(out, vec=(MM, MM, MM), verts=out.verts)
    # A shadow's edges are all hard, as the game's shadow volumes need. The faces are smooth so that the add-on
    # writes the hard edges in the mesh's own order: of a mesh shaded flat it writes them from a set, in another
    # order on every run, and the model would differ from build to build.
    for f in out.faces:
        f.smooth = True
    for e in out.edges:
        e.smooth = False
    me = bpy.data.meshes.new(name)
    out.to_mesh(me)
    out.free()
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    return obj


def points(name, named):
    """A memory LOD: one vertex to each name, in millimetres."""
    me = bpy.data.meshes.new(name)
    me.from_pydata([Vector(p) * MM for _, p in named], [], [])
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    for i, (n, _) in enumerate(named):
        obj.vertex_groups.new(name=n).add([i], 1.0, "REPLACE")
    return obj


# --- Plain solids ----------------------------------------------------------------------------------------------

def _circle(r, sides):
    return [(r * math.cos(2 * math.pi * k / sides), r * math.sin(2 * math.pi * k / sides)) for k in range(sides)]


def _skin(bm, rings):
    n = len(rings[0])
    for i in range(len(rings) - 1):
        for k in range(n):
            bm.faces.new((rings[i][k], rings[i][(k + 1) % n], rings[i + 1][(k + 1) % n], rings[i + 1][k]))
    bm.faces.new(rings[0])
    bm.faces.new(rings[-1])


def _prism(axis, profile, lo, hi):
    """The profile pushed along an axis: (y, z) along x, (x, z) along y, (x, y) along z."""
    put = {"x": lambda a, b, h: (h, a, b), "y": lambda a, b, h: (a, h, b), "z": lambda a, b, h: (a, b, h)}[axis]
    bm = bmesh.new()
    _skin(bm, [[bm.verts.new(put(a, b, h)) for a, b in profile] for h in (lo, hi)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def _box(lo, hi):
    return _prism("x", [(lo[1], lo[2]), (hi[1], lo[2]), (hi[1], hi[2]), (lo[1], hi[2])], lo[0], hi[0])


def _lathe(centre, axis, profile, sides):
    """The profile (radius, along) turned round the axis. It closes on the axis, or on itself."""
    centre, axis = Vector(centre), Vector(axis).normalized()
    a = axis.orthogonal().normalized()
    b = axis.cross(a)
    bm = bmesh.new()
    rings = []
    for r, h in profile:
        c = centre + axis * h
        if r < 1e-6:
            rings.append([bm.verts.new(c)] * sides)
        else:
            rings.append([bm.verts.new(c + (a * math.cos(2 * math.pi * k / sides) + b * math.sin(2 * math.pi * k / sides)) * r) for k in range(sides)])
    for i in range(len(rings) - 1):
        for k in range(sides):
            m = (k + 1) % sides
            vs = []
            for v in (rings[i][k], rings[i][m], rings[i + 1][m], rings[i + 1][k]):
                if v not in vs:
                    vs.append(v)
            if len(vs) > 2:
                bm.faces.new(vs)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def slot(axis, a0, a1, b0, b1, lo, hi, steps=6):
    """A cutter with round ends along its first direction."""
    r = (b1 - b0) / 2
    m = (b0 + b1) / 2
    pts = [(a1 - r + r * math.cos(t), m + r * math.sin(t)) for t in [math.pi * (-0.5 + k / steps) for k in range(steps + 1)]]
    pts += [(a0 + r + r * math.cos(t), m + r * math.sin(t)) for t in [math.pi * (0.5 + k / steps) for k in range(steps + 1)]]
    return _prism(axis, pts, lo, hi)


def _cut(bm, cutters):
    """The solid less each cutter."""
    def obj_of(b, name):
        me = bpy.data.meshes.new(name)
        bmesh.ops.recalc_face_normals(b, faces=b.faces)
        b.to_mesh(me)
        o = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(o)
        return o
    base = obj_of(bm, "cut_base")
    tools = [obj_of(c, "cut_tool") for c in cutters]
    for t in tools:
        mod = base.modifiers.new("cut", "BOOLEAN")
        mod.operation = "DIFFERENCE"
        mod.solver = "EXACT"
        mod.object = t
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(base.evaluated_get(dg))
    out = bmesh.new()
    out.from_mesh(me)
    for o in [base] + tools:
        bpy.data.objects.remove(o)
    bmesh.ops.dissolve_limit(out, angle_limit=math.radians(0.5), verts=out.verts, edges=out.edges)
    bmesh.ops.triangulate(out, faces=[f for f in out.faces if len(f.verts) > 4])
    bmesh.ops.remove_doubles(out, verts=out.verts, dist=1e-3)
    bmesh.ops.recalc_face_normals(out, faces=out.faces)
    return out
