# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""The hook and the grapple gun (docs/assets.md), in millimetres: x right, y forward, z up.

The gun's proportions are those of a stand-alone side-opening single-shot 40 mm launcher, a 45 mm barrel in an
open alloy frame with the pistol grip close behind it, and its line, on a spool slung under the barrel and led
round the muzzle to the grapnel's tail, is laid out as on a hand-held pneumatic grapnel launcher
(research/11-real-equipment.md, section 3). A motor on the spool's right side drives it (GUN-02)."""

import math

from mathutils import Matrix, Vector

import model_shapes as ms
from model_shapes import Model

HARD = ["alloy", "steel", "motor", "bare", "titan", "polymer", "grip", "orange", "white", "red", "bore"]

# --- The hook --------------------------------------------------------------------------------------------------

HOOK_BASE = -200.0
COIL_R, COIL_Z = 75.0, -40.0


def hook_hard(m):
    """A grapnel: a shank with an eye at its head, and four prongs curling up from its foot."""
    b = HOOK_BASE
    m.lathe((0, 0, b), (0, 0, 1), [(0, -14), (10, -12), (19, -4), (21, 4), (21, 14), (17, 20), (16, 22), (14.5, 180), (14, 318),
                                   (17, 320), (17, 330), (12, 337), (9, 341), (0, 341)], 20, "titan")
    m.torus((0, 0, b + 370), (0, 1, 0), 28, 7, 28, 10, "titan")
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        d = Vector((math.cos(a), math.sin(a), 0))
        pts, scales = [], []
        for i in range(8):
            t = i / 7 * (math.pi * 0.62)
            pts.append(Vector((0, 0, b - 10 + 110 * (1 - math.cos(t)))) + d * 110 * math.sin(t))
            scales.append(1.0 - 0.18 * i / 7)
        tip = pts[-1]
        pts += [tip + d * 5 + Vector((0, 0, 18)), tip + d * 12 + Vector((0, 0, 38))]
        scales += [0.72, 0.12]
        # A forged bar, a rounded rectangle in section, drawn to a point.
        section = [(-8, -11), (8, -11), (12, -6), (12, 6), (8, 11), (-8, 11), (-12, 6), (-12, -6)]
        m.sweep(pts, section, d, "titan", scales, steps=3)
        # The weld at the foot, and the band of paint that shows the hook in grass.
    m.lathe((0, 0, b), (0, 0, 1), [(15.0, 292), (15.6, 293), (15.6, 309), (15.0, 310), (13, 310), (13, 292), (15.0, 292)], 20, "orange")


def coil_turns(r):
    """Where the turns of the hand coil lie round its middle: its outer layer, 44 mm deep and 84 mm tall."""
    rows = 7
    out = []
    for i in range(rows):
        dz = (i - (rows - 1) / 2) * r * 2.05
        bulge = 1 - abs(i - (rows - 1) / 2) / ((rows - 1) / 2)
        out.append((22 - r - (1 - bulge) * 4, dz))
        out.append((-22 + r + (1 - bulge) * 4, dz))
    for dz in (-3, 3):
        out.append((-5.5, dz * r * 2.05 + (2 if dz > 0 else -2)))
        out.append((5.5, dz * r * 2.05 + (2 if dz > 0 else -2)))
    return out


def hook_rope(m, lod, extra=0):
    """The hook's rope: coiled round the shank, tied twice, its end made fast to the eye. From a distance the
    coil is its outline alone."""
    r = 5.6
    if lod <= 2:
        segs, sides = ((36, 7), (18, 5))[lod - 1]
        m.rope_bundle((0, 0, COIL_Z), (0, 0, 1), COIL_R, coil_turns(r), r, segs, sides)
        if extra:
            m.rope_bundle((0, 0, COIL_Z + 78), (0, 0, 1), COIL_R, coil_turns(r), r, segs, sides)
        n = 20 if lod == 1 else 10
        for a in (0.35, 0.35 + math.pi):
            d = Vector((math.cos(a), math.sin(a), 0))
            s = Vector((-d.y, d.x, 0))
            for off in (-6.5, 6.5):
                ring = []
                for i in range(n + 1):
                    t = 2 * math.pi * i / n
                    c, q = math.cos(t), math.sin(t)
                    ring.append(d * (COIL_R + 27 * math.copysign(abs(c) ** 0.6, c)) + s * (off + 2.5 * math.sin(t)) + Vector((0, 0, COIL_Z + 49 * math.copysign(abs(q) ** 0.6, q))))
                m.rope_path(ring, r * 0.8, sides, s)
        end = ms.smooth_path([(62, 22, 0), (58, 20, 34), (34, 10, 82), (19, 3, 128), (15, 0, 150), (6, 0, 150)], 4 if lod == 1 else 2)
        m.rope_path(end, r, sides, (0, 1, 0))
        # The rope's end about the eye: three turns and the bar they close on.
        m.rope_turns((0, 0, 140), (0, 0, 1), 18, r * 0.9, -14, 14, 14 if lod == 1 else 8, sides)
    else:
        segs, sides = (14, 6) if lod == 3 else (8, 4)
        for z in (-60, -20) + ((18, 58) if extra else ()):
            m.rope_bundle((0, 0, z), (0, 0, 1), COIL_R, [(0, 0)], 22, segs, sides)


def hook_bare_rope(m, lod):
    """The bare hook's rope (ROPE-11, ROPE-05, THR-03): only its end made fast to the eye, from which the drawn rope
    runs on; no coil."""
    r = 5.6
    sides = (7, 5, 4, 4)[lod - 1]
    m.rope_turns((0, 0, 140), (0, 0, 1), 18, r * 0.9, -14, 14, (14, 8, 6, 4)[lod - 1], sides)


def gun_hook_tail(m):
    """The rope's tail that leaves the bare hook's eye in the picture of the grapple gun's round (ITM-03, ITM-04), and
    runs on down past the prongs. It is in no model."""
    pts = [(18, 0, 150), (50, 0, 185), (100, 0, 200), (150, 0, 180), (185, 0, 140),
           (210, 0, 80), (205, 0, 0), (180, 0, -80), (140, 0, -140), (90, 0, -170)]
    m.rope_path(ms.smooth_path(pts, 4), 5.6, 7, (0, 1, 0))


def hook_bare_shadow():
    """The hook's shadow without the coil's."""
    parts = hook_shadow()
    del parts[1]
    return parts


def hook_shadow():
    parts = [ms._lathe((0, 0, 0), (0, 0, 1), [(0, -205), (14, -205), (12, 160), (0, 160)], 5),
             ms._lathe((0, 0, 0), (0, 0, 1), [(0, -78), (90, -78), (90, -4), (0, -4)], 8)]
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        d = Vector((math.cos(a), math.sin(a), 0))
        parts.append(_bar(Vector((0, 0, -202)), d * 100 + Vector((0, 0, -120)), 8))
        parts.append(_bar(d * 98 + Vector((0, 0, -126)), d * 112 + Vector((0, 0, -30)), 6))
    return parts


def _bar(p, q, r):
    return ms._lathe(p, q - p, [(0, 0), (r, 0), (r * 0.8, (q - p).length), (0, (q - p).length)], 4)


# --- The gun ---------------------------------------------------------------------------------------------------

BORE = 22.0
SPOOL = (98.0, -61.0)
SIGHT = 87.0
MUZZLE = 205.0
TIP = 306.0


def _mirror(f):
    for side in (-1, 1):
        f(side)


def _x(side, a, b):
    return (min(side * a, side * b), max(side * a, side * b))


def gun_hard(m):
    _frame(m)
    _barrel(m)
    _rail_and_sights(m)
    _grip(m)
    _spool(m)
    _hook(m)


def _frame(m):
    # The receiver: an alloy block, bored for the barrel and open at its sides.
    cuts = [ms._lathe((0, 0, BORE), (0, 1, 0), [(0, -62), (23.2, -62), (23.2, 180), (0, 180)], 32),
            ms.slot("x", -4, 112, 10, 35, -40, 40), ms.slot("z", 20, 60, -4, 4, 50, 80)]
    for side in (-1, 1):
        cuts.append(ms._prism("x", [(-76, 6), (-34, 6), (-26, 14), (-26, 34), (-34, 42), (-66, 42), (-76, 32)], *_x(side, 24.8, 40)))
        cuts.append(ms.slot("x", -18, 112, 41, 44.5, *_x(side, 25.0, 40)))
        cuts.append(ms.slot("x", 36, 150, -3.5, -0.5, *_x(side, 25.0, 40)))
    m.prism("x", [(-88, 2), (-88, 42), (-75, 55), (146, 55), (158, 44), (158, -8), (-78, -8)], -26, 26, "alloy", 2.4, 2, cuts)
    # The breech's cap at the rear, its striker's bush and the sling loop.
    m.lathe((0, -87, BORE), (0, 1, 0), [(0, 2), (19, 2), (19, -3.5), (17, -5.5), (9, -5.5), (8, -8), (4.5, -8), (4, -6.5), (0, -6.5)], 28, "steel")
    m.box((-3.5, -94, 40), (3.5, -80, 49), "steel", 1.2)
    m.torus((0, -97, 44), (0, 0.5, 1), 7.5, 1.7, 20, 8, "steel")
    # The barrel's hinge at the front right, its knuckles round a pin with a spring, and the latch at the rear left.
    m.box((24, 122, 10), (29.5, 152, 50), "steel", 1.0)
    hx, hy = 32.0, 137.0
    for lo, hi in ((8, 19), (41, 52)):
        m.lathe((hx, hy, 0), (0, 0, 1), [(0, lo), (5.4, lo), (6, lo + 0.8), (6, hi - 0.8), (5.4, hi), (0, hi)], 18, "steel")
        m.box((25, hy - 5, lo + 1), (hx, hy + 5, hi - 1), "steel")
    m.lathe((hx, hy, 0), (0, 0, 1), [(0, 6), (2.6, 6), (2.6, 54), (0, 54)], 10, "bare")
    coil = [Vector((hx + 4.1 * math.cos(t), hy + 4.1 * math.sin(t), 19.5 + 21 * i / 60)) for i, t in ((i, 2 * math.pi * 6 * i / 60) for i in range(61))]
    m.sweep(coil, ms._circle(0.95, 5), (0, 0, 1), "bare", steps=1)
    m.prism("x", [(-72, 20), (-40, 20), (-33, 24), (-33, 31), (-40, 34), (-72, 34)], -30.5, -23, "steel", 1.0)
    for i in range(6):
        y = -69 + i * 4.2
        m.box((-32.0, y, 21.5), (-30, y + 2.0, 32.5), "steel", 0.5)
    m.screw((-30.5, -38, 27.5), (-1, 0, 0), 3.2)
    # Bolts of the frame.
    def bolts(side):
        for y, z in ((-80, 46), (64, 49.5), (118, 49.5), (148, 4) if side < 0 else (18, 49.5)):
            m.screw((side * 26, y, z), (side, 0, 0), 3.0)
    _mirror(bolts)


def _barrel(m):
    m.lathe((0, 0, BORE), (0, 1, 0), [(0, -60), (21.6, -60), (22.2, -59), (22.2, 14), (21.6, 15), (21.6, 18), (22.2, 19), (22.2, 168), (21.2, 169.5),
                                     (21.2, 174), (22.2, 175.5), (22.2, 184), (24.6, 186), (24.6, 190), (23.8, 191), (23.8, 193.5), (24.6, 194.5), (24.6, MUZZLE - 2),
                                     (23.4, MUZZLE), (20.8, MUZZLE), (19.9, MUZZLE - 1.2), (19.9, 188), (0, 188)], 32, "steel",
            cuts=[ms._lathe((0, 0, BORE), (0, 1, 0), [(0, 80), (19.8, 80), (19.8, 200), (0, 200)], 32)])
    # The bore's dark lining.
    m.lathe((0, 0, BORE), (0, 1, 0), [(19.85, 78), (19.85, 187), (19.0, 187.5), (18.9, 80), (0, 80), (0, 78), (19.85, 78)], 28, "bore")


def _rail_and_sights(m):
    # The rail on top: a base and its teeth, 10 mm apart.
    m.box((-7.8, -72, 53), (7.8, 146, 59.2), "alloy", 0.6)
    tooth = [(-7.4, 59), (-10.6, 62.0), (-10.6, 63.0), (-8.4, 65.2), (8.4, 65.2), (10.6, 63.0), (10.6, 62.0), (7.4, 59)]
    for i in range(22):
        m.prism("y", tooth, -71 + i * 10, -71 + i * 10 + 5.2, "alloy")
    # The rear sight: a folding leaf with a notch between two ears, clamped on the rail.
    m.box((-12.5, -67, 60.2), (12.5, -50, 69), "steel", 1.0)
    m.prism("y", [(-9.5, 66), (9.5, 66), (9.5, SIGHT - 3), (6.5, SIGHT), (-6.5, SIGHT), (-9.5, SIGHT - 3)], -61, -57.6, "steel", 0.4,
            cuts=[ms._prism("y", [(-2.4, SIGHT - 6), (2.4, SIGHT - 6), (2.4, SIGHT + 4), (-2.4, SIGHT + 4)], -70, -50)])
    # The front sight: a post between two wings.
    m.box((-12.5, 124, 60.2), (12.5, 142, 69), "steel", 1.0)
    m.prism("y", [(-2.2, 68), (2.2, 68), (1.5, SIGHT), (-1.5, SIGHT)], 131.5, 135, "steel")
    m.lathe((0, 131.6, SIGHT - 2.6), (0, -1, 0), [(0, -0.4), (1.0, -0.4), (1.0, 0.25), (0, 0.25)], 10, "orange")

    def ears(side):
        m.prism("x", [(-66, 66), (-52, 66), (-54, 76), (-57, 79), (-61, 79), (-64, 76)], *_x(side, 10.2, 12.8), "steel", 0.5)
        m.screw((side * 12.7, -59, 71.5), (side, 0, 0), 2.4)
        m.lathe((side * 5.0, -61.0, SIGHT - 3.4), (0, -1, 0), [(0, -0.4), (1.1, -0.4), (1.1, 0.2), (0, 0.2)], 10, "white")
        m.prism("x", [(125, 66), (141, 66), (138, 88), (135, 91), (131, 91), (128, 88)], *_x(side, 8.4, 11.0), "steel", 0.6)
        for y in (-58, 133):
            m.screw((side * 12.5, y, 64.2), (side, 0, 0), 2.6)
    _mirror(ears)


def _ring(cy, z, half_y, half_x, n=24, power=2.7, front=1.0):
    """A superellipse round (0, cy, z), its front a little flatter than its back."""
    out = []
    for k in range(n):
        t = 2 * math.pi * k / n
        c, s = math.cos(t), math.sin(t)
        e = 2 / power
        y = half_y * math.copysign(abs(c) ** e, c)
        out.append(Vector((half_x * math.copysign(abs(s) ** e, s), cy + (y * front if y > 0 else y), z)))
    return out


def _grip(m):
    # The trigger housing under the frame.
    m.prism("x", [(-92, -15), (-90, -6.5), (33, -6.5), (39, -10), (38, -19), (30, -21.5), (-28, -24), (-84, -24)], -16.5, 16.5, "polymer", 2.2, 2)
    # The grip, raked 13 degrees, waisted at the top and filling the palm.
    rows = [(-16, -57.0, 25.0, 13.6), (-24, -58.5, 23.0, 13.6), (-34, -60.0, 20.6, 14.0), (-46, -62.6, 19.6, 14.8), (-60, -65.6, 20.2, 15.6),
            (-76, -69.2, 20.6, 15.8), (-92, -72.8, 20.2, 15.4), (-106, -76.0, 20.6, 15.2), (-113, -77.6, 21.6, 15.6)]
    m.loft([_ring(cy, z, hy, hx) for z, cy, hy, hx in rows], "grip")
    # The battery in the grip's foot, with its latch.
    m.loft([_ring(-77.5, -112.6, 22.6, 16.4), _ring(-78.0, -114.4, 23.8, 17.4), _ring(-80.4, -125.5, 24.2, 17.6), _ring(-80.8, -127.6, 22.8, 16.4)], "polymer")
    m.box((-6, -56.5, -124), (6, -53.6, -116), "orange", 0.8)
    # The trigger guard and the trigger.
    strap = [(-5.2, -1.6), (5.2, -1.6), (6, -0.8), (6, 0.8), (5.2, 1.6), (-5.2, 1.6), (-6, 0.8), (-6, -0.8)]
    m.sweep([(0, 33.5, -16), (0, 34.5, -28), (0, 31.5, -41), (0, 22, -49.5), (0, 6, -52), (0, -14, -51), (0, -30, -48), (0, -42, -45)], strap, (0, 1, 0), "polymer", steps=4)
    m.sweep([(0, -6, -18), (0, -4.5, -27), (0, -6.5, -35), (0, -3.5, -43.5)],
            [(-3.6, -3.2), (3.6, -3.2), (4.2, -2), (4.2, 1.6), (2.6, 3.0), (-2.6, 3.0), (-4.2, 1.6), (-4.2, -2)], (0, 1, 0), "steel", [1.15, 1.0, 0.85, 0.6], steps=4)

    def sides(side):
        for y, z in ((28, -13.5), (-82, -15.5)):
            m.screw((side * 16.5, y, z), (side, 0, 0), 3.4)
        # The safety: a lever on a boss, a white mark where it is safe and a red one where it fires.
        m.lathe((side * 16.3, -64, -14.5), (side, 0, 0), [(0, -2), (6, -2), (6, 2.4), (5.2, 3.2), (0, 3.2)], 18, "steel")
        m.prism("x", [(-66, -11), (-48, -12.5), (-45, -15), (-46, -18), (-50, -18.5), (-66, -18)], *_x(side, 18.2, 21.0), "steel", 0.8)
        for (y, z), c in (((-40, -11.5), "white"), ((-41.5, -19.5), "red")):
            m.lathe((side * 16.5, y, z), (side, 0, 0), [(0, -0.5), (1.5, -0.5), (1.5, 0.15), (0, 0.15)], 10, c)
    _mirror(sides)


def _spool(m):
    cy, cz = SPOOL
    # The bed the spool's arms are bolted to, along the frame's underside.
    m.box((-22, 50, -13), (22, 146, -7), "alloy", 1.2)
    # The right arm carries the motor; the left one is a narrow strap, so the line shows.
    m.prism("x", [(62, 6), (134, 6), (134, -12), (123, -46), (119, -72), (109, -86), (87, -86), (77, -72), (73, -46), (62, -12)], 26.4, 31.2, "alloy", 1.2, 2,
            cuts=[ms.slot("x", 78, 88, -34, -24, 20, 40), ms.slot("x", 108, 118, -34, -24, 20, 40)])
    m.prism("x", [(80, 6), (116, 6), (116, -10), (107, -30), (107, -70), (103, -75), (93, -75), (89, -70), (89, -30), (80, -10)], -31.0, -26.4, "alloy", 1.2, 2)
    for y in (70, 126):
        m.screw((31.2, y, -1.5), (1, 0, 0), 3.4)
    for y in (87, 109):
        m.screw((-31.0, y, -1.5), (-1, 0, 0), 3.4)
    # The flanges, lipped and pierced.
    for side in (-1, 1):
        holes = []
        for k in range(6):
            t = math.radians(30 + 60 * k)
            holes.append(ms._lathe((0, cy + 25.5 * math.cos(t), cz + 25.5 * math.sin(t)), (1, 0, 0), [(0, -40), (7.4, -40), (7.4, 40), (0, 40)], 12))
        m.lathe((0, cy, cz), (side, 0, 0), [(0, 21.4), (37.5, 21.4), (39, 20.6), (41.2, 20.6), (41.8, 21.4), (41.8, 23.6), (41.2, 24.2), (38.5, 24.2), (37.5, 23.2), (14, 23.2), (12, 25.6), (0, 25.6)], 32, "bare", cuts=holes)
    m.lathe((0, cy, cz), (1, 0, 0), [(0, -26), (9, -26), (9, 26), (0, 26)], 16, "steel")
    m.screw((-31.0, cy, cz), (-1, 0, 0), 7.5, "bare", 4.0, 6)
    # The motor: a gearbox on the arm, and a finned can with its end cap.
    m.lathe((0, cy, cz), (1, 0, 0), [(0, 30.5), (27, 30.5), (28, 31.5), (28, 39), (26.5, 40.5), (0, 40.5)], 32, "alloy")
    can = [(0, 40), (22.5, 40), (22.5, 43.5)]
    for i in range(6):
        x = 43.5 + i * 3.6
        can += [(24.6, x), (24.6, x + 1.8), (22.0, x + 1.8), (22.0, x + 3.6)]
    can += [(24.6, 65.1), (24.6, 72), (22.6, 74), (9.5, 74), (9.0, 76.5), (7.6, 77), (0, 77)]
    m.lathe((0, cy, cz), (1, 0, 0), can, 24, "motor")
    m.lathe((0, cy, cz), (1, 0, 0), [(24.4, 67.2), (24.9, 67.4), (24.9, 69.4), (24.4, 69.6), (23, 69.6), (23, 67.2), (24.4, 67.2)], 24, "orange")
    for k in range(4):
        t = math.radians(45 + 90 * k)
        m.screw((74, cy + 16.5 * math.cos(t), cz + 16.5 * math.sin(t)), (1, 0, 0), 2.3)
    for k in range(6):
        t = math.radians(60 * k)
        if abs(math.sin(t)) > 0.2:
            m.screw((39.5, cy + 25.2 * math.cos(t), cz + 25.2 * math.sin(t)), (1, 0, 0), 2.0, sides=8)
    # Its cable, from a gland on the can to one on the housing.
    m.box((50, 66.5, -56), (62, 76, -44), "polymer", 1.5)
    m.sweep([(56, 70, -50), (56, 60, -48), (50, 47, -38), (36, 37, -23), (22, 31, -15), (14, 30, -14)], ms._circle(2.7, 8), (0, 0, 1), "polymer", steps=4)
    m.lathe((15.5, 30.6, -14.2), (1, 0.14, -0.1), [(0, 0), (5, 0), (5, 4), (4, 6.5), (0, 6.5)], 12, "steel")
    # The fairlead under the muzzle, through which the line runs.
    m.box((-6, 150, -13), (6, 169, -6.6), "steel", 1.2)
    m.torus((0, 168, -17), (0, 1, 0), 7.0, 2.3, 22, 8, "steel")


def _hook(m):
    """The grapnel in the muzzle: a driving cup in the bore, a shank and four prongs swept back round it. Its own
    selection, which the model hides while the hook is out."""
    m.group = "hook"
    _folded_hook(m, ((6, 293), (17, 292), (29, 285), (37, 272), (40.5, 256), (41.5, 242), (44.5, 226)))
    m.group = None


def _folded_hook(m, prong):
    """A grapnel folded to be fired along y: its cup, its shank with the line's eye, and its prongs through the points
    given, (from the middle, along y)."""
    m.lathe((0, 0, BORE), (0, 1, 0), [(0, 180), (19.2, 180), (19.2, 210), (17.6, 212.5), (11, 213.5), (10, 216), (0, 216)], 28, "polymer")
    m.lathe((0, 0, BORE), (0, 1, 0), [(19.0, 206.2), (19.6, 206.4), (19.6, 209.2), (19.0, 209.4), (17, 209.4), (17, 206.2), (19.0, 206.2)], 28, "orange")
    m.lathe((0, 0, BORE), (0, 1, 0), [(0, 212), (9.5, 212), (9.5, 224), (7.6, 226), (7.6, 276), (11.5, 282), (13.5, 286), (13.5, 296), (10, 302), (5, TIP - 0.8), (0, TIP)], 20, "titan")
    m.torus((0, 219, BORE - 13.5), (1, 0, 0), 5.2, 1.8, 18, 8, "titan")
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        d = Vector((math.cos(a), 0, math.sin(a)))
        c = Vector((0, 0, BORE))
        pts = [c + d * r + Vector((0, y, 0)) for r, y in prong]
        m.sweep(pts, [(-2.6, -4.2), (2.6, -4.2), (3.8, -2.6), (3.8, 2.6), (2.6, 4.2), (-2.6, 4.2), (-3.8, 2.6), (-3.8, -2.6)], d, "titan", [1.1, 1.1, 1.05, 1.0, 0.92, 0.72, 0.12], steps=3)
        # The lug each prong turns on.
        s = Vector((-d.z, 0, d.x))
        p = c + d * 13.5 + Vector((0, 291.5, 0))
        for off in (-5.2, 5.2):
            m.lathe(p + s * off, s * math.copysign(1, off), [(0, -1.5), (4.6, -1.5), (4.6, 1.2), (3.8, 1.8), (0, 1.8)], 12, "titan")


def gun_rope(m, lod):
    """The line: wound on the spool turn beside turn, and led through the fairlead to the hook's tail."""
    cy, cz = SPOOL
    r = 2.6
    if lod <= 2:
        segs, sides = ((26, 6), (14, 4))[lod - 1]
        m.rope_drum((0, cy, cz), (1, 0, 0), 9, 34.4, -20.9, 20.9, r, 28 if lod == 1 else 16)
        m.rope_turns((0, cy, cz), (1, 0, 0), 35.6, r, -18.2, 18.2, segs, sides)
    else:
        m.rope_drum((0, cy, cz), (1, 0, 0), 9, 37.5, -20.9, 20.9, r, 14 if lod == 3 else 8)
        sides = 4 if lod == 3 else 3
    steps = {1: 5, 2: 3}.get(lod, 1)
    t = math.radians(48)
    lead = Vector((0, cy + 35.6 * math.sin(t), cz + 35.6 * math.cos(t)))
    along = Vector((0, math.cos(t), -math.sin(t)))
    m.rope_path(ms.smooth_path([lead - along * 8, lead, (0, 146, -27), (0, 168, -17)], steps), r, sides, (1, 0, 0))
    m.group = "hook"
    m.rope_path(ms.smooth_path([(0, 167, -17), (0, 184, -15), (0, 204, -15), (0, 219, -9), (0, 224, 0), (0, 219, 5)], steps), r, sides, (1, 0, 0))
    m.group = None


def gun_shadow():
    cy, cz = SPOOL
    return [ms._box((-23, -85, -20), (23, 155, 52)),
            ms._box((-11, -64, 50), (11, -54, 80)), ms._box((-10, 127, 50), (10, 139, 84)),
            ms._prism("x", [(-80, -18), (-36, -18), (-58, -124), (-100, -124)], -13, 13),
            ms._lathe((0, cy, cz), (1, 0, 0), [(0, -23), (39, -23), (39, 23), (0, 23)], 10),
            ms._lathe((0, cy, cz), (1, 0, 0), [(0, 22), (23, 22), (23, 73), (0, 73)], 8),
            ms._lathe((0, 0, BORE), (0, 1, 0), [(0, 150), (21, 150), (21, 203), (0, 203)], 8),
            ms._lathe((0, 0, BORE), (0, 1, 0), [(0, 200), (7, 200), (10, 300), (0, 300)], 5)]


# --- The 40mm round --------------------------------------------------------------------------------------------

CASE = 134.0


def round_hard(m):
    """The 40mm grapple round (GL-01): a single-shot launcher's low-pressure case, 40 mm wide and 46 mm long with its rim
    and primer, and in it the gun's grapnel with its prongs folded in to the bore."""
    m.lathe((0, 0, BORE), (0, 1, 0), [(0, CASE), (5, CASE), (5, CASE + 0.6), (21.2, CASE + 0.6), (22, CASE + 1.4), (22, CASE + 3.2), (21.2, CASE + 4), (19.4, CASE + 4),
                                     (19.4, CASE + 6.5), (20.2, CASE + 7.3), (20.2, CASE + 45.2), (19.8, CASE + 46), (0, CASE + 46)], 32, "bare")
    m.lathe((0, CASE + 0.3, BORE), (0, -1, 0), [(0, -0.6), (4.2, -0.6), (4.2, 0.1), (3.4, 0.5), (0, 0.5)], 18, "steel")
    m.lathe((0, 0, BORE), (0, 1, 0), [(20.0, CASE + 30), (20.6, CASE + 30.3), (20.6, CASE + 37.7), (20.0, CASE + 38), (17, CASE + 38), (17, CASE + 30), (20.0, CASE + 30)], 32, "orange")
    _folded_hook(m, ((6, 293), (11, 292), (15, 287.5), (16.6, 278), (16.8, 258), (16.8, 242), (18.6, 230)))


def round_rope(m, lod):
    """Its line: wound on the shank between the cup and the prongs' lugs, its end made fast to the eye at the tail."""
    sides = (7, 5, 4, 4)[lod - 1]
    m.rope_turns((0, 248, BORE), (0, 1, 0), 9.7, 2.0, -20, 24, (18, 10, 8, 6)[lod - 1], sides)
    if lod <= 2:
        steps = 4 if lod == 1 else 2
        m.rope_path(ms.smooth_path([(0, 229, BORE - 9.7), (0, 224, BORE - 12.5), (0, 219, BORE - 17.6), (0, 215.5, BORE - 13.5)], steps), 2.0, sides, (1, 0, 0))


def round_shadow():
    return [ms._lathe((0, 0, BORE), (0, 1, 0), [(0, CASE + 1), (20, CASE + 1), (20, 210), (0, 210)], 8),
            ms._lathe((0, 0, BORE), (0, 1, 0), [(0, 226), (17, 226), (13, 292), (0, 302)], 8)]


# Where the round stands in its game model: along y, its middle at the origin.
ROUND_PLACE = Matrix.Translation((0, -(CASE + TIP) / 2000, -BORE / 1000))

# Where the gun stands in its game model. The game holds a hand weapon by its model's axes: its barrel runs
# along -x, 21.5 mm left of the middle, and the aiming eye is 0.43 m behind, as the memory points of the game's
# own pistols show. The parts above are laid out along y, with the grip where a pistol's is.
GUN_PLACE = Matrix.Translation((0, -0.0215, 0)) @ Matrix.Rotation(math.pi / 2, 4, "Z")

GUN_POINTS = [("usti hlavne", (0, MUZZLE, BORE)), ("konec hlavne", (0, -60, BORE)), ("eye", (0, -426, SIGHT)),
              ("nabojnicestart", (0, 30, BORE)), ("nabojniceend", (50, 30, BORE + 10))]
