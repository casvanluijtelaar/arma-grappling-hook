# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""Makes the mod's own models and pictures from this script alone (M05, docs/assets.md).

    python tools/make_assets.py

writes every model (.p3d, unbinarized MLOD) and every picture (.paa) the mod ships, at the paths in ASSETS
below, and makes the same bytes on every run. The pictures are drawn here as PNG and converted to PAA by
HEMTT (`hemtt utils paa convert`), the one other tool it calls. It needs Python 3 and HEMTT on the path,
nothing else: no Blender and no Arma 3 Tools, which the machine that builds the mod does not have (DEF-10,
plan/deferred/10-binarized-models-and-their-blender-sources.md).

Model space is the game's: x to the right, y up, z forward, in metres.
"""

import math
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Procedural textures, so a model needs no texture file: dark steel for the hook and the gun, a sand rope.
STEEL = "#(argb,8,8,3)color(0.18,0.19,0.2,1.0,co)"
GRIP = "#(argb,8,8,3)color(0.08,0.08,0.08,1.0,co)"
ROPE = "#(argb,8,8,3)color(0.55,0.47,0.33,1.0,co)"
ORANGE = "#(argb,8,8,3)color(0.75,0.35,0.08,1.0,co)"

# The resolutions of the LODs the models use.
LOD_VISUAL = 0.0
LOD_MEMORY = 1.0e15


# ---------------------------------------------------------------------------------------------------------
# Meshes


class Mesh:
    """Points and faces of one LOD. A face is a list of point indices, clockwise seen from its front, as the
    game draws them; every face is also written the other way round so it is seen from both sides."""

    def __init__(self):
        self.points = []
        self.faces = []
        self.selections = {}

    def point(self, p):
        self.points.append(tuple(float(c) for c in p))
        return len(self.points) - 1

    def face(self, idx, texture):
        self.faces.append((list(idx), texture))

    def select(self, name, idx):
        self.selections.setdefault(name, set()).update(idx)


def _add(a, b):
    return (a[0] + b[0], a[1] + b[1], a[2] + b[2])


def _sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def _mul(a, k):
    return (a[0] * k, a[1] * k, a[2] * k)


def _cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def _norm(a):
    n = math.sqrt(a[0] ** 2 + a[1] ** 2 + a[2] ** 2)
    return (a[0] / n, a[1] / n, a[2] / n) if n > 1e-9 else (0.0, 0.0, 0.0)


def _basis(axis):
    """Two unit vectors at right angles to axis and to each other."""
    a = _norm(axis)
    helper = (0.0, 1.0, 0.0) if abs(a[1]) < 0.9 else (1.0, 0.0, 0.0)
    u = _norm(_cross(a, helper))
    v = _cross(a, u)
    return u, v


def tube(mesh, p0, p1, r0, r1, sides, texture, caps=True):
    """A closed prism from p0 to p1, radius r0 at p0 and r1 at p1."""
    u, v = _basis(_sub(p1, p0))
    ring0, ring1 = [], []
    for i in range(sides):
        a = 2 * math.pi * i / sides
        d = _add(_mul(u, math.cos(a)), _mul(v, math.sin(a)))
        ring0.append(mesh.point(_add(p0, _mul(d, r0))))
        ring1.append(mesh.point(_add(p1, _mul(d, r1))))
    for i in range(sides):
        j = (i + 1) % sides
        mesh.face([ring0[i], ring0[j], ring1[j], ring1[i]], texture)
    if caps:
        c0 = mesh.point(p0)
        c1 = mesh.point(p1)
        for i in range(sides):
            j = (i + 1) % sides
            mesh.face([c0, ring0[j], ring0[i]], texture)
            mesh.face([c1, ring1[i], ring1[j]], texture)


def path(mesh, pts, r, sides, texture):
    """A bent bar along pts, one prism a segment."""
    for a, b in zip(pts, pts[1:]):
        tube(mesh, a, b, r, r, sides, texture)


def box(mesh, lo, hi, texture):
    """A box from corner lo to corner hi."""
    x0, y0, z0 = lo
    x1, y1, z1 = hi
    c = [mesh.point(p) for p in [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
                                 (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]]
    for q in [(0, 1, 2, 3), (5, 4, 7, 6), (4, 0, 3, 7), (1, 5, 6, 2), (3, 2, 6, 7), (4, 5, 1, 0)]:
        mesh.face([c[i] for i in q], texture)


def torus(mesh, centre, axis, big, small, segs, sides, texture):
    """A ring round axis through centre: a coil of rope."""
    u, v = _basis(axis)
    a = _norm(axis)
    rings = []
    for i in range(segs):
        t = 2 * math.pi * i / segs
        radial = _add(_mul(u, math.cos(t)), _mul(v, math.sin(t)))
        c = _add(centre, _mul(radial, big))
        ring = []
        for k in range(sides):
            s = 2 * math.pi * k / sides
            d = _add(_mul(radial, math.cos(s)), _mul(a, math.sin(s)))
            ring.append(mesh.point(_add(c, _mul(d, small))))
        rings.append(ring)
    for i in range(segs):
        j = (i + 1) % segs
        for k in range(sides):
            m = (k + 1) % sides
            mesh.face([rings[i][k], rings[i][m], rings[j][m], rings[j][k]], texture)


def grapnel(mesh, base, scale, texture):
    """A four-pronged grappling hook standing on base: a shank up y with an eye at the top, the prongs
    curving out and up from its foot."""
    s = scale
    top = _add(base, (0, 0.34 * s, 0))
    tube(mesh, base, top, 0.016 * s, 0.014 * s, 8, texture)
    # The eye the rope is tied to.
    eye_c = _add(top, (0, 0.03 * s, 0))
    torus(mesh, eye_c, (0, 0, 1), 0.028 * s, 0.007 * s, 10, 5, texture)
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        d = (math.cos(a), 0.0, math.sin(a))
        pts = []
        for i in range(6):
            t = i / 5 * (math.pi * 0.62)
            out = 0.11 * s * math.sin(t)
            up = 0.11 * s * (1 - math.cos(t)) - 0.01 * s
            pts.append(_add(base, (d[0] * out, up, d[2] * out)))
        path(mesh, pts, 0.011 * s, 6, texture)
        # The barb at the prong's tip, pointing back in.
        tip = pts[-1]
        tube(mesh, tip, _add(tip, (d[0] * 0.012 * s, 0.035 * s, d[2] * 0.012 * s)), 0.011 * s, 0.002 * s, 6, texture)


# ---------------------------------------------------------------------------------------------------------
# MLOD writing


def _asciiz(s):
    return s.encode("ascii") + b"\0"


def _tagg(name, data):
    return b"\x01" + _asciiz(name) + struct.pack("<I", len(data)) + data


def _property(name, value):
    return _tagg("#Property#", name.encode("ascii").ljust(64, b"\0") + value.encode("ascii").ljust(64, b"\0"))


def _lod(mesh, resolution, props=()):
    faces = []
    for idx, tex in mesh.faces:
        faces.append((idx, tex))
        faces.append((list(reversed(idx)), tex))
    normals = []
    for idx, _ in faces:
        p = [mesh.points[i] for i in idx[:3]]
        normals.append(_norm(_cross(_sub(p[1], p[0]), _sub(p[2], p[0]))))
    out = bytearray(b"P3DM")
    out += struct.pack("<IIIIII", 0x1C, 0x100, len(mesh.points), len(normals), len(faces), 0)
    for p in mesh.points:
        out += struct.pack("<fffI", p[0], p[1], p[2], 0)
    for n in normals:
        out += struct.pack("<fff", *n)
    for f, (idx, tex) in enumerate(faces):
        out += struct.pack("<I", len(idx))
        for k in range(4):
            if k < len(idx):
                out += struct.pack("<IIff", idx[k], f, 0.0, 0.0)
            else:
                out += struct.pack("<IIff", 0, 0, 0.0, 0.0)
        out += struct.pack("<I", 0)
        out += _asciiz(tex) + _asciiz("")
    out += b"TAGG"
    for name, value in props:
        out += _property(name, value)
    for name in sorted(mesh.selections):
        sel = mesh.selections[name]
        data = bytes(1 if i in sel else 0 for i in range(len(mesh.points))) + bytes(len(faces))
        out += _tagg(name, data)
    out += _tagg("#EndOfFile#", b"")
    out += struct.pack("<f", resolution)
    return bytes(out)


def write_mlod(path, lods):
    """lods: [(mesh, resolution, properties)]."""
    data = b"MLOD" + struct.pack("<II", 0x101, len(lods))
    for mesh, res, props in lods:
        data += _lod(mesh, res, props)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


# ---------------------------------------------------------------------------------------------------------
# The models


def hook_model():
    """The hook of every item that leaves a rope: thrown, placed, the missed hook on the ground and the hook in
    flight. The grapnel with its rope coiled round its shank, about 0.4 m tall, centred on the origin."""
    m = Mesh()
    grapnel(m, (0, -0.2, 0), 1.0, STEEL)
    torus(m, (0, -0.06, 0), (0, 1, 0), 0.075, 0.022, 16, 6, ROPE)
    torus(m, (0, -0.02, 0), (0, 1, 0), 0.07, 0.022, 16, 6, ROPE)
    return [(m, LOD_VISUAL, [])]


def gun_model():
    """The grapple gun: a pistol grip under a launcher body, a reel of line under the barrel, and the hook's
    head in the muzzle. The barrel runs along z; the grip and its trigger sit where the game's pistol pose
    holds a handgun (docs/assets.md, "What there is")."""
    m = Mesh()
    # Grip, raked back under the body.
    box(m, (-0.016, -0.115, -0.07), (0.016, -0.02, -0.035), GRIP)
    # Trigger guard and body.
    box(m, (-0.022, -0.02, -0.08), (0.022, 0.03, 0.16), STEEL)
    # Barrel.
    tube(m, (0, 0.005, 0.16), (0, 0.005, 0.30), 0.021, 0.021, 10, STEEL)
    # The reel of line under the barrel.
    tube(m, (-0.03, -0.04, 0.09), (0.03, -0.04, 0.09), 0.035, 0.035, 12, ROPE)
    # The hook's head in the muzzle: a cone and four short prongs.
    tube(m, (0, 0.005, 0.30), (0, 0.005, 0.35), 0.018, 0.004, 8, ORANGE)
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        d = (math.cos(a) * 0.026, math.sin(a) * 0.026, 0)
        tube(m, (0, 0.005, 0.31), _add((0, 0.005, 0.29), d), 0.004, 0.003, 5, ORANGE)
    # Sights: a rear notch and a front post.
    box(m, (-0.01, 0.03, -0.07), (0.01, 0.045, -0.055), STEEL)
    box(m, (-0.003, 0.03, 0.15), (0.003, 0.045, 0.157), STEEL)

    mem = Mesh()
    for name, p in [("usti hlavne", (0, 0.005, 0.35)), ("konec hlavne", (0, 0.005, 0.16)),
                    ("eye", (0, 0.039, -0.2)), ("nabojnicestart", (0, 0.02, 0.05)),
                    ("nabojniceend", (0.05, 0.03, 0.05))]:
        mem.select(name, [mem.point(p)])
    return [(m, LOD_VISUAL, [("autocenter", "0")]), (mem, LOD_MEMORY, [])]


# ---------------------------------------------------------------------------------------------------------
# The pictures: 256 x 256, a light silhouette on a clear ground, as the game's gear pictures are.

SIZE = 256
SAMPLES = 3


def _inside(poly, x, y):
    c = False
    n = len(poly)
    for i in range(n):
        x0, y0 = poly[i]
        x1, y1 = poly[(i + 1) % n]
        if (y0 > y) != (y1 > y) and x < x0 + (y - y0) * (x1 - x0) / (y1 - y0):
            c = not c
    return c


class Picture:
    def __init__(self):
        self.shapes = []

    def poly(self, pts, shade):
        self.shapes.append(("poly", pts, shade))

    def bar(self, a, b, w, shade):
        """A bar of width w from a to b."""
        d = _norm((b[0] - a[0], b[1] - a[1], 0))
        n = (-d[1] * w / 2, d[0] * w / 2)
        self.poly([(a[0] + n[0], a[1] + n[1]), (b[0] + n[0], b[1] + n[1]),
                   (b[0] - n[0], b[1] - n[1]), (a[0] - n[0], a[1] - n[1])], shade)

    def ring(self, c, r_out, r_in, shade, squash=1.0):
        self.shapes.append(("ring", (c, r_out, r_in, squash), shade))

    def render(self):
        rows = []
        for py in range(SIZE):
            row = bytearray()
            for px in range(SIZE):
                acc = 0.0
                shade_sum = 0.0
                for sy in range(SAMPLES):
                    for sx in range(SAMPLES):
                        x = px + (sx + 0.5) / SAMPLES
                        y = py + (sy + 0.5) / SAMPLES
                        hit = None
                        for kind, geo, shade in self.shapes:
                            if kind == "poly":
                                if _inside(geo, x, y):
                                    hit = shade
                            else:
                                c, ro, ri, sq = geo
                                d = math.hypot(x - c[0], (y - c[1]) / sq)
                                if ri <= d <= ro:
                                    hit = shade
                        if hit is not None:
                            acc += 1
                            shade_sum += hit
                a = acc / SAMPLES ** 2
                g = int(round(255 * (shade_sum / acc))) if acc else 0
                row += bytes((g, g, g, int(round(255 * a))))
            rows.append(bytes(row))
        return rows


def write_png(path, rows):
    raw = b"".join(b"\0" + r for r in rows)
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    path.write_bytes(png)


def pic_grapnel(p, cx, cy, s, shade=0.92):
    """A grapnel seen from the side: the shank up, two prongs out and up, a third toward the eye."""
    p.bar((cx, cy - 70 * s), (cx, cy + 40 * s), 12 * s, shade)
    p.ring((cx, cy - 80 * s), 13 * s, 6 * s, shade)
    for side in (-1, 1):
        pts = []
        for i in range(7):
            t = i / 6 * math.pi * 0.62
            pts.append((cx + side * 46 * s * math.sin(t), cy + 40 * s - 46 * s * (1 - math.cos(t))))
        for a, b in zip(pts, pts[1:]):
            p.bar(a, b, 10 * s, shade)
        tip = pts[-1]
        p.poly([(tip[0] - 6 * s, tip[1]), (tip[0] + 6 * s, tip[1]), (tip[0] - side * 6 * s, tip[1] - 22 * s)], shade)
    p.bar((cx, cy + 40 * s), (cx, cy + 20 * s), 10 * s, shade * 0.8)


def pic_coil(p, cx, cy, s, turns, shade=0.72):
    for k in range(turns):
        p.ring((cx, cy - k * 9 * s), 40 * s, 32 * s, shade, squash=0.35)


def picture_hook(version):
    p = Picture()
    pic_coil(p, 128, 190, 1.0, 3 if version == "short" else 5)
    pic_grapnel(p, 128, 120, 1.15)
    return p


def picture_placed(version):
    p = Picture()
    pic_coil(p, 150, 200, 1.1, 3 if version == "short" else 5)
    # Lying on its side, ready to be set on a lip.
    q = Picture()
    pic_grapnel(q, 0, 0, 1.0)
    a = math.radians(-60)
    for kind, geo, shade in q.shapes:
        if kind == "poly":
            pts = [(95 + x * math.cos(a) - y * math.sin(a), 120 + x * math.sin(a) + y * math.cos(a)) for x, y in geo]
            p.poly(pts, shade)
        else:
            (x, y), ro, ri, sq = geo
            p.ring((95 + x * math.cos(a) - y * math.sin(a), 120 + x * math.sin(a) + y * math.cos(a)), ro, ri, shade, sq)
    return p


def picture_gun():
    p = Picture()
    # Grip, body, barrel, reel and the hook's head, side on, muzzle to the right.
    p.poly([(70, 130), (100, 130), (92, 205), (58, 205)], 0.55)
    p.poly([(55, 100), (180, 100), (180, 135), (55, 135)], 0.85)
    p.poly([(180, 105), (225, 105), (225, 128), (180, 128)], 0.85)
    p.ring((150, 150), 22, 0, 0.7)
    p.poly([(225, 102), (248, 116), (225, 131)], 0.95)
    p.bar((100, 135), (112, 160), 6, 0.6)
    p.poly([(60, 92), (72, 92), (72, 100), (60, 100)], 0.85)
    return p


ASSETS = {
    "addons/items/data/hook.p3d": lambda path: write_mlod(path, hook_model()),
    "addons/gun/data/gun.p3d": lambda path: write_mlod(path, gun_model()),
    "addons/items/data/ui/gear_hook_short_ca.paa": lambda path: _paa(path, picture_hook("short")),
    "addons/items/data/ui/gear_hook_long_ca.paa": lambda path: _paa(path, picture_hook("long")),
    "addons/items/data/ui/gear_placed_short_ca.paa": lambda path: _paa(path, picture_placed("short")),
    "addons/items/data/ui/gear_placed_long_ca.paa": lambda path: _paa(path, picture_placed("long")),
    "addons/gun/data/ui/gear_gun_ca.paa": lambda path: _paa(path, picture_gun()),
}


def _paa(path, picture):
    hemtt = shutil.which("hemtt")
    if hemtt is None:
        sys.exit("make_assets: HEMTT is not on the path; it converts the pictures to PAA.")
    with tempfile.TemporaryDirectory() as tmp:
        png = Path(tmp) / (path.stem + ".png")
        write_png(png, picture.render())
        path.parent.mkdir(parents=True, exist_ok=True)
        if path.exists():
            path.unlink()
        subprocess.run([hemtt, "utils", "paa", "convert", str(png), str(path)], check=True)


def main():
    only = sys.argv[1:]
    for rel, make in ASSETS.items():
        if only and rel not in only:
            continue
        make(ROOT / rel)
        print("made", rel)


if __name__ == "__main__":
    main()
