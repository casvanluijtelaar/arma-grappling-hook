# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""Makes the mod's own animations (CLB-03, PLAT-04, docs/animations.md).

    blender --background --python tools/make_anims.py -- [--from-blend] [--preview DIR] [name ...]

The poses below are keyed on the game's man skeleton, OFP2_ManSkeleton, whose joints are read from the
skeleton Arma 3 Tools ships (FBXToRTM\\Skeleton\\Male\\Male.p3d) by the Arma 3 Object Builder add-on. The script
saves them as one action each in addons/anims/source/agh_anims.blend, the Blender source of the animations,
and exports each action with the add-on into addons/anims/data/<name>.rtm. With --from-blend it keys nothing
and exports the actions of the .blend as they are, after a person has changed them in Blender. With names it
exports only those actions. With --preview it also renders each pose, on the skeleton's own body, into DIR.
"""

import math
import os
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_blender as a3  # noqa: E402
import anim_game  # noqa: E402

BLEND = os.path.join(a3.ROOT, "addons", "anims", "source", "agh_anims.blend")
DATA = os.path.join(a3.ROOT, "addons", "anims", "data")
RIG = "agh_man"

# The skeleton of Arma 3 Tools is the game's man in its bind pose, the pose an animation moves (measured in the game
# with an animation that moves no bone, docs/animations.md, "The skeleton"): its joints lie within 3 cm of the
# game's, and as the add-on writes a .rtm it faces the way the game's man does, so CAL_YAW turns it by nothing.
# The bind pose has the pelvis
# at the model's origin; the game stands a man with the soles there and the pelvis CAL_UP above them. The poses
# are written for a man standing on the origin, so the rig's rest is lifted CAL_UP for them, and each bone's
# move from the bind pose, which the .rtm holds, takes the lift in (key_pose).
CAL_UP = 1.0
CAL_YAW = 0.0

# Where the rope is tied to the climber, from the pelvis' joint: the front of the left hip, as to a harness.
HARNESS = (-0.155, 0.075, 0.02)


# --- The rig ---------------------------------------------------------------------------------------------------

def build_rig():
    a3.empty_scene()
    data = a3.addon_module("utilities.data")
    rig = bpy.context.scene.a3ob_rigging
    sk = rig.skeletons.add()
    sk.name = "ofp2_manskeleton"
    sk.protected = True
    for bone, parent in data.ofp2_manskeleton.items():
        item = sk.bones.add()
        item.name = bone.lower()
        item.parent = parent.lower()
    skeleton = skeleton_file()
    bpy.ops.a3ob.import_armature(filepath=skeleton, skeleton_index=0, ignore_without_pivot=False)
    obj = bpy.context.view_layer.objects.active
    obj.name = RIG
    obj.data.name = RIG
    obj.matrix_world = Matrix.Rotation(math.radians(CAL_YAW), 4, "Z")
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for pb in obj.pose.bones:
        pb.rotation_mode = "QUATERNION"
    return obj


def skeleton_file():
    path = os.path.join(a3.arma3_tools(), "FBXToRTM", "Skeleton", "Male", "Male.p3d")
    if not os.path.isfile(path):
        a3.fail("Arma 3 Tools has no man skeleton at %s." % path)
    return path


def bone_order():
    data = a3.addon_module("utilities.data")
    return [(b.lower(), p.lower()) for b, p in data.ofp2_manskeleton.items()]


class Rest:
    """The rig's rest, the bind pose standing on the origin: each bone's joint and the axes of the body, in the
    model's space; `bind` holds each bone's matrix in the bind pose itself."""

    def __init__(self, obj):
        self.obj = obj
        lift = Matrix.Translation((0, 0, CAL_UP))
        self.lift = lift
        self.head = {b.name: lift @ b.head_local for b in obj.data.bones}
        self.local = {b.name: lift @ b.matrix_local for b in obj.data.bones}
        self.bind = {b.name: b.matrix_local.copy() for b in obj.data.bones}
        self.order = bone_order()
        self.parent = dict(self.order)
        h = self.head
        # The body's axes: up the spine, forward the way the toes point, right across the hips.
        self.up = Vector((0, 0, 1))
        toe = (h["lefttoebase"] + h["righttoebase"]) / 2 - (h["leftfoot"] + h["rightfoot"]) / 2
        toe.z = 0
        self.fwd = toe.normalized()
        self.right = self.fwd.cross(self.up).normalized()
        # The fingers' and palm's directions of each hand, and the bones of each finger.
        self.hand = {}
        for s in ("left", "right"):
            f0 = (h[s + "handmiddle1"] - h[s + "hand"]).normalized()
            t0 = (h[s + "handthumb1"] - h[s + "hand"]).normalized()
            n0 = f0.cross(t0) * (1 if s == "left" else -1)
            n0 = (n0 - f0 * n0.dot(f0)).normalized()
            self.hand[s] = (f0, n0)

    def p(self, r, f, u):
        return self.right * r + self.fwd * f + self.up * u

    def v(self, xyz):
        return self.p(*xyz)


# --- Posing ----------------------------------------------------------------------------------------------------

def rot(axis, deg):
    return Matrix.Rotation(math.radians(deg), 4, axis.normalized())


def about(point, r4):
    return Matrix.Translation(point) @ r4 @ Matrix.Translation(-point)


def basis(a, b):
    x = a.normalized()
    z = x.cross(b).normalized()
    y = z.cross(x)
    return Matrix((x, y, z)).transposed()


def frame_rot(a0, b0, a1, b1):
    """The rotation that takes the frame of direction a0 and side b0 to that of a1 and b1."""
    return (basis(a1, b1) @ basis(a0, b0).transposed()).to_4x4()


def placed(r4, at, rest_point):
    """The bone matrix that turns a bone by r4 and puts its joint, rest_point at rest, at `at`."""
    return Matrix.Translation(at) @ r4 @ Matrix.Translation(-rest_point)


# Limbs whose target lay out of reach in the last pose solved, printed by key_action.
SHORT = []


def two_bone(s, l1, l2, w, pole, what=""):
    d = w - s
    if d.length > l1 + l2 + 0.02:
        SHORT.append("%s %.2f m short" % (what, d.length - l1 - l2))
    dist = min(max(d.length, abs(l1 - l2) + 1e-4), l1 + l2 - 1e-4)
    dn = d.normalized()
    w = s + dn * dist
    a = (l1 * l1 + dist * dist - l2 * l2) / (2 * dist)
    h = math.sqrt(max(l1 * l1 - a * a, 0.0))
    pn = pole - dn * pole.dot(dn)
    pn = pn.normalized() if pn.length > 1e-6 else dn.orthogonal().normalized()
    return s + dn * a + pn * h, w


def ypr(rest, pitch=0.0, roll=0.0, yaw=0.0):
    """A turn of the body's axes: pitch tips the top forward, roll tips it right, yaw turns it right."""
    up, fwd, right = rest.up, rest.fwd, rest.right
    return rot(up.cross(fwd), pitch) @ rot(up.cross(right), roll) @ rot(fwd.cross(right), yaw)


def solve(rest, spec):
    """Every bone's matrix, the bind pose to the pose `spec` in the model's space, as the .rtm keeps it."""
    h = rest.head
    c = {}
    s = dict(spec)
    root = s.get("root", {})
    game = s.get("game")
    turned = s.get("turned")
    if turned and not game:
        s = turned_arms(rest, s)
    if "hip" in s:
        c["pelvis"] = hung_pelvis(rest, s["hip"])
        if turned:
            c["pelvis"] = about(rest.v(s["hip"]["at"]), ypr(rest, yaw=-turned["turn"])) @ c["pelvis"]
        if game:
            game = dict(game, shift=leant_body(rest, c, getattr(anim_game, game["pose"]), game["lean"], turned))
    else:
        c["pelvis"] = Matrix.Translation(rest.v(root.get("move", (0, 0, 0)))) @ about(h["pelvis"], ypr(rest, *root.get("turn", (0, 0, 0))))
    turns = {
        "spine": s.get("spine", (0, 0, 0)), "spine1": s.get("spine1", (0, 0, 0)),
        "spine2": s.get("spine2", (0, 0, 0)), "spine3": s.get("spine3", (0, 0, 0)),
        "neck": s.get("neck", (0, 0, 0)), "neck1": (0, 0, 0), "head": s.get("head", (0, 0, 0)),
        "leftshoulder": s.get("lshoulder", (0, 0, 0)), "rightshoulder": s.get("rshoulder", (0, 0, 0)),
    }
    for bone, parent in rest.order:
        if bone in c:
            continue
        if bone in turns:
            c[bone] = c[parent] @ about(h[bone], ypr(rest, *turns[bone]))
        elif bone == "camera":
            continue
        elif bone == "weapon":
            c[bone] = weapon(rest, c, s, game)
        elif bone in ("leftarm", "rightarm"):
            side = bone[:-3]
            given = s.get(side[0] + "arm")
            if given == "game":
                given = game_arm(rest, c, side, getattr(anim_game, game["pose"]), game["shift"])
            arm(rest, c, side, given)
        elif bone in ("leftupleg", "rightupleg"):
            side = bone[:-5]
            leg(rest, c, side, s.get(side[0] + "leg"))
        elif bone not in c:
            c[bone] = c[parent]
    # The camera, the eyes of the first person view, moves with the head.
    c["camera"] = c["head"]
    return c


def to_body(rest, vec):
    """A direction in the rig's space as (right, forward, up)."""
    return (vec.dot(rest.right), vec.dot(rest.fwd), vec.dot(rest.up))


def game_turn(rest, d, u):
    """The turn of a bone the game measured with direction d and up u, in the rig's space."""
    return frame_rot(rest.fwd, rest.up, rest.v(d), rest.v(u))


def game_c(rest, meas, name, shift):
    """The matrix of the bone of the game's memory point `name` in the measured pose meas, moved by shift."""
    at, d, u = meas[name]
    bind = rest.v(anim_game.BIND[name][0]) + Vector((0, 0, CAL_UP))
    return Matrix.Translation(rest.v(at) + rest.v(shift)) @ game_turn(rest, d, u) @ Matrix.Translation(-bind)


def chained(c, parent, joint, r4):
    """A bone turned by r4 about its joint, which stays where its parent has put it."""
    return placed(r4, c[parent] @ joint, joint)


def hung_pelvis(rest, hip):
    """The pelvis turned by hip["turn"] with the harness point of its left hip at hip["at"], where the rope is
    tied to the climber: every pose on the rope hangs from that point (CLB-14, ROPE-01)."""
    tie = rest.head["pelvis"] + rest.v(HARNESS)
    return placed(ypr(rest, *hip.get("turn", (0, 0, 0))), rest.v(hip["at"]), tie)


def turned_arms(rest, s):
    """The pose of a climber with no weapon in hand, turned: the hands keep their place beside the chest, which
    the turn of the hips carries round the rope."""
    at = []
    for spec in (s, {k: v for k, v in s.items() if k != "turned"}):
        c = {"pelvis": hung_pelvis(rest, spec["hip"])}
        if "turned" in spec:
            c["pelvis"] = about(rest.v(spec["hip"]["at"]), ypr(rest, yaw=-spec["turned"]["turn"])) @ c["pelvis"]
        for bone, parent in (("spine", "pelvis"), ("spine1", "spine"), ("spine2", "spine1"), ("spine3", "spine2")):
            turn = spec.get(bone, (0, 0, 0)) if "turned" in spec else spec["turned0"].get(bone, (0, 0, 0))
            c[bone] = c[parent] @ about(rest.head[bone], ypr(rest, *turn))
        at.append(c["spine3"] @ ((rest.head["leftarm"] + rest.head["rightarm"]) / 2))
    r, f, u = to_body(rest, at[0] - at[1])
    out = dict(s)
    for key in ("larm", "rarm"):
        x, y, z = s[key]["hand"]
        out[key] = dict(s[key], hand=(x + r, y + f, z + u))
    return out


def leant_body(rest, c, meas, lean, turned=None):
    """The spine, neck and head of the game's measured aim leant back by lean degrees on the pelvis the pose has
    hung: the chest keeps the turn the game gives it, the spine bends to it from the pelvis in even steps, and the
    head stays level, as a climber looks along their weapon. Returns how far the weapon, its hands and the eyes
    behind it move with the body: halfway between where the lean takes the shoulders and where it takes the head."""
    h = rest.head
    back = ypr(rest, pitch=-lean)
    if turned:
        # The part of the lean that is away from the face stays away from it, whichever way the climber is turned;
        # the rest straightens the chest the game's aim bends forward.
        off = ypr(rest, yaw=-turned["turn"])
        back = off @ ypr(rest, pitch=-turned["off"]) @ off.inverted() @ ypr(rest, pitch=-(turned["back"]))
    q0 = c["pelvis"].to_quaternion()
    q3 = (back @ game_turn(rest, *meas["spine3"][1:])).to_quaternion()
    for bone, k in (("spine", 0.25), ("spine1", 0.5), ("spine2", 0.75), ("spine3", 1.0)):
        c[bone] = chained(c, rest.parent[bone], h[bone], q0.slerp(q3, k).to_matrix().to_4x4())
    level = ypr(rest, pitch=-0.2 * lean) @ game_turn(rest, *meas["head"][1:])
    neck = q3.slerp(level.to_quaternion(), 0.5).to_matrix().to_4x4()
    c["neck"] = chained(c, "spine3", h["neck"], neck)
    c["neck1"] = chained(c, "neck", h["neck1"], neck)
    c["head"] = chained(c, "neck1", h["head"], level)
    # The same joints as the game's standing pose has them.
    g = {"pelvis": game_c(rest, meas, "pelvis", (0, 0, 0))}
    p3 = game_turn(rest, *meas["spine3"][1:]).to_quaternion()
    p0 = game_turn(rest, *meas["pelvis"][1:]).to_quaternion()
    for bone, k in (("spine", 0.25), ("spine1", 0.5), ("spine2", 0.75), ("spine3", 1.0)):
        g[bone] = chained(g, rest.parent[bone], h[bone], p0.slerp(p3, k).to_matrix().to_4x4())
    n = game_turn(rest, *meas["neck"][1:])
    g["neck"] = chained(g, "spine3", h["neck"], n)
    g["neck1"] = chained(g, "neck", h["neck1"], n)
    g["head"] = chained(g, "neck1", h["head"], game_turn(rest, *meas["head"][1:]))
    arm_mid = (h["leftarm"] + h["rightarm"]) / 2
    moved = ((c["spine3"] @ arm_mid - g["spine3"] @ arm_mid) + (c["head"] @ h["head"] - g["head"] @ h["head"])) / 2
    return to_body(rest, moved)


def game_arm(rest, c, side, meas, shift):
    """An arm spec that puts the wrist, the elbow and the hand where the game's measured pose has them."""
    h = rest.head
    w = "lwrist" if side == "left" else "rwrist"
    wrist = rest.v(meas[w][0]) + rest.v(shift)
    elbow = rest.v(meas[side + "forearm"][0]) + rest.v(shift)
    sh = c[side + "shoulder"] @ h[side + "arm"]
    r = game_turn(rest, *meas[side + "hand"][1:]).to_3x3()
    f0, n0 = rest.hand[side]
    return {"hand": to_body(rest, wrist), "pole": to_body(rest, elbow - (sh + wrist) / 2),
            "fingers": to_body(rest, r @ f0), "palm": to_body(rest, r @ n0), "grip": 0.85}


def weapon(rest, c, s, game):
    """The weapon bone: in the hands as the game's measured pose has it ("game"), or, in every other pose,
    slung on the back, at the right shoulder blade, where the game has it on a man with the sidearm up. The game draws the rifle at the weapon bone whenever it is
    not in hand, the sidearm or nothing in hand included, so a bone left where the bind pose has it would put
    the rifle some 0.8 m off the climber (CLB-09); the sidearm is drawn in its holster in these states."""
    if s.get("weapon") == "game":
        return game_c(rest, getattr(anim_game, game["pose"]), "weapon", game["shift"])
    pst = anim_game.PISTOL
    rel = game_c(rest, pst, "spine3", (0, 0, 0)).inverted() @ game_c(rest, pst, "weapon", (0, 0, 0))
    # That man's chest is turned and bent over; on a straighter back the rifle hangs further back and in.
    off = (0, 0, 0) if game else (-0.05, -0.12, 0.05)
    return c["spine3"] @ Matrix.Translation(rest.v(off)) @ rel


def blend(rest, a, b, k):
    """The poses a and b, solved, mixed by k: each bone's move from its parent is mixed, so no bone stretches."""
    out = {}
    for bone, parent in rest.order:
        la = a[bone] if not parent else a[parent].inverted() @ a[bone]
        lb = b[bone] if not parent else b[parent].inverted() @ b[bone]
        ta, qa, _ = la.decompose()
        tb, qb, _ = lb.decompose()
        m = Matrix.Translation(ta.lerp(tb, k)) @ qa.slerp(qb, k).to_matrix().to_4x4()
        out[bone] = m if not parent else out[parent] @ m
    return out


def solve_frame(rest, spec):
    """A frame: a pose, or ("mix", a, b, k), two poses mixed by k."""
    if isinstance(spec, tuple) and spec[0] == "mix":
        return blend(rest, solve(rest, spec[1]), solve(rest, spec[2]), spec[3])
    return solve(rest, spec)


def arm(rest, c, side, spec):
    h = rest.head
    names = [side + n for n in ("arm", "armroll", "forearm", "forearmroll", "hand")]
    if spec is None:
        for n in names:
            c[n] = c[rest.parent[n]]
        fingers(rest, c, side, 0.0, 0.0)
        return
    sh = c[side + "shoulder"] @ h[side + "arm"]
    l1 = (h[side + "forearm"] - h[side + "arm"]).length
    l2 = (h[side + "hand"] - h[side + "forearm"]).length
    elbow, wrist = two_bone(sh, l1, l2, rest.v(spec["hand"]), rest.v(spec["pole"]), side + " hand")
    d0 = h[side + "forearm"] - h[side + "arm"]
    d0f = h[side + "hand"] - h[side + "forearm"]
    hinge0 = d0.cross(-rest.fwd)
    pole = rest.v(spec["pole"])
    hinge = (elbow - sh).cross(pole)
    if hinge.length < 1e-6:
        hinge = (elbow - sh).orthogonal()
    r_up = frame_rot(d0, hinge0, elbow - sh, hinge)
    c[side + "arm"] = placed(r_up, sh, h[side + "arm"])
    c[side + "armroll"] = c[side + "arm"]
    r_fo = frame_rot(d0f, hinge0, wrist - elbow, hinge)
    c[side + "forearm"] = placed(r_fo, elbow, h[side + "forearm"])
    f0, n0 = rest.hand[side]
    r_h = frame_rot(f0, n0, rest.v(spec["fingers"]), rest.v(spec["palm"]))
    # The roll bone of the forearm takes half the hand's twist about the forearm, as a wrist does.
    tw = twist(r_fo, r_h, (wrist - elbow).normalized())
    c[side + "forearmroll"] = placed(rot((wrist - elbow), tw / 2) @ r_fo, c[side + "forearm"] @ h[side + "forearmroll"], h[side + "forearmroll"])
    c[side + "hand"] = placed(r_h, wrist, h[side + "hand"])
    fingers(rest, c, side, spec.get("grip", 0.0), spec.get("thumb", spec.get("grip", 0.0)))


def twist(r_a, r_b, axis):
    """The angle, in degrees, by which r_b is turned about axis from r_a, taken from a side of the axis."""
    ref = axis.orthogonal().normalized()
    a = (r_a.to_3x3() @ (r_a.to_3x3().inverted() @ ref))
    b = r_b.to_3x3() @ (r_a.to_3x3().inverted() @ ref)
    a = (a - axis * a.dot(axis)).normalized()
    b = (b - axis * b.dot(axis)).normalized()
    ang = math.degrees(math.atan2(axis.dot(a.cross(b)), a.dot(b)))
    return ang


def fingers(rest, c, side, grip, thumb):
    """Curls the fingers toward the palm by grip, 0 open and 1 a fist about a rope, and the thumb by thumb."""
    h = rest.head
    f0, n0 = rest.hand[side]
    k = f0.cross(n0)
    # The ring and the little finger hang from a bone of the palm, which moves with the hand.
    c[side + "handring"] = c[side + "hand"]
    for f in ("index", "middle", "ring", "pinky"):
        for j, deg in ((1, 70), (2, 85), (3, 55)):
            b = side + "hand" + f + str(j)
            c[b] = c[rest.parent[b]] @ about(h[b], rot(k, deg * grip))
    # The thumb comes in to the fingers and over the palm.
    d = (h[side + "handthumb2"] - h[side + "handthumb1"]).normalized()
    over, beside = d.cross(n0), d.cross(f0)
    for j, deg, close in ((1, 25, 35), (2, 30, 5), (3, 30, 0)):
        b = side + "handthumb" + str(j)
        c[b] = c[rest.parent[b]] @ about(h[b], rot(over, deg * thumb) @ rot(beside, close * thumb))


def leg(rest, c, side, spec):
    h = rest.head
    names = [side + n for n in ("upleg", "uplegroll", "leg", "legroll", "foot", "toebase")]
    if spec is None:
        for n in names:
            c[n] = c[rest.parent[n]]
        return
    hip = c["pelvis"] @ h[side + "upleg"]
    l1 = (h[side + "leg"] - h[side + "upleg"]).length
    l2 = (h[side + "foot"] - h[side + "leg"]).length
    pole = rest.v(spec["pole"])
    knee, ankle = two_bone(hip, l1, l2, rest.v(spec["foot"]), pole, side + " foot")
    d0 = h[side + "leg"] - h[side + "upleg"]
    d0s = h[side + "foot"] - h[side + "leg"]
    hinge0 = d0.cross(rest.fwd)
    hinge = (knee - hip).cross(pole)
    if hinge.length < 1e-6:
        hinge = (knee - hip).orthogonal()
    r_th = frame_rot(d0, hinge0, knee - hip, hinge)
    c[side + "upleg"] = placed(r_th, hip, h[side + "upleg"])
    c[side + "uplegroll"] = c[side + "upleg"]
    r_sh = frame_rot(d0s, hinge0, ankle - knee, hinge)
    c[side + "leg"] = placed(r_sh, knee, h[side + "leg"])
    c[side + "legroll"] = c[side + "leg"]
    t0 = h[side + "toebase"] - h[side + "foot"]
    r_ft = frame_rot(t0, rest.up, rest.v(spec["toes"]), rest.v(spec.get("sole", (0, 0, 1))))
    c[side + "foot"] = placed(r_ft, ankle, h[side + "foot"])
    toe_bend = spec.get("toe", 0.0)
    b = side + "toebase"
    c[b] = c[side + "foot"] @ about(h[b], rot(rest.right, -toe_bend))


def bone_moves(rest, c):
    """The pose c as each bone's own move and turn from its parent's, which Blender keeps: {bone: (x, y, z, w, i, j,
    k)}. c moves the rest, which stands on the origin; the rig is in the bind pose, so each bone's move takes the
    lift in."""
    c = {b: m @ rest.lift for b, m in c.items()}
    out = {}
    for bone, parent in rest.order:
        local = rest.bind[bone]
        mine = c[bone] if not parent else c[parent].inverted() @ c[bone]
        basis_m = local.inverted() @ mine @ local
        loc, q, _ = basis_m.decompose()
        out[bone] = tuple(loc) + tuple(q)
    return out


def key_action(obj, rest, name, frames):
    """Keys the action `name` from frames, a list of pose specs a frame apart. A channel that stays the same has one
    key, so the source stays small."""
    act = bpy.data.actions.get(name) or bpy.data.actions.new(name)
    act.use_fake_user = True
    obj.animation_data_create()
    obj.animation_data.action = act
    moves = []
    for i, spec in enumerate(frames):
        del SHORT[:]
        moves.append(bone_moves(rest, solve_frame(rest, spec)))
        if SHORT:
            print("tools: %s frame %d: %s" % (name, i, ", ".join(SHORT)))
    linear = bpy.types.Keyframe.bl_rna.properties["interpolation"].enum_items["LINEAR"].value
    for bone, _ in rest.order:
        rows = [list(m[bone]) for m in moves]
        # A turn and its negative are the same: each frame's is the one nearer the last frame's, so none runs through
        # the other way round between them.
        for a, b in zip(rows, rows[1:]):
            if sum(x * y for x, y in zip(a[3:], b[3:])) < 0:
                b[3:] = [-x for x in b[3:]]
        for ch in range(7):
            path = 'pose.bones["%s"].%s' % (bone, "location" if ch < 3 else "rotation_quaternion")
            values = [r[ch] for r in rows]
            if max(values) - min(values) < 1e-6:
                values = values[:1]
            fc = act.fcurves.new(path, index=ch if ch < 3 else ch - 3, action_group=bone)
            fc.keyframe_points.add(len(values))
            fc.keyframe_points.foreach_set("co", [x for i, v in enumerate(values) for x in (i, v)])
            fc.keyframe_points.foreach_set("interpolation", [linear] * len(values))
            fc.update()
    act.frame_range = (0, max(len(frames) - 1, 1))
    return act


def write_model_cfg():
    """The skeleton the animations move, OFP2_ManSkeleton, for Arma 3 Tools' binarize, which makes each .rtm
    the game's binary form from it as HEMTT builds the mod."""
    lines = ["// Made by tools/make_anims.py: the game's man skeleton, which the animations of this folder move.",
             "class CfgSkeletons {", "    class OFP2_ManSkeleton {", "        isDiscrete = 0;",
             "        skeletonInherit = \"\";", "        skeletonBones[] = {"]
    pairs = ['            "%s", "%s"' % (b, p) for b, p in bone_order()]
    lines.append(",\n".join(pairs))
    lines += ["        };", "    };", "};", ""]
    with open(os.path.join(DATA, "model.cfg"), "w", newline="\n") as f:
        f.write("\n".join(lines))


def export(obj, act, path):
    obj.animation_data.action = act
    start, end = int(act.frame_range[0]), int(act.frame_range[1])
    bpy.context.scene.frame_start = start
    bpy.context.scene.frame_end = end
    bpy.context.scene.frame_set(start)
    bpy.context.view_layer.objects.active = obj
    static = act.get("agh_static", False)
    res = bpy.ops.a3ob.export_rtm(
        filepath=path, static_pose=bool(static), frame_start=start, frame_end=end,
        frame_source="SAMPLE_STEP", frame_step=1, force_lowercase=True, skeleton_index=0)
    if "FINISHED" not in res or not os.path.isfile(path):
        a3.fail("the export of %s failed." % act.name)


# --- Previews --------------------------------------------------------------------------------------------------

def preview(obj, rest, act, folder, frames):
    """Renders the pose at each of frames, on the skeleton's own body, with the rope down to the hip and from it,
    the face anim_poses.WALL_F ahead and a bar where the rifle lies, and prints how far the body reaches toward
    the face and which part does."""
    import anim_poses
    body = bpy.data.objects.get("agh_preview_body")
    if body is None:
        before = set(bpy.data.objects)
        bpy.ops.a3ob.import_p3d(filepath=skeleton_file(), first_lod_only=False, enclose=False)
        new = [o for o in bpy.data.objects if o not in before]
        # The body of the bind pose: the LOD with the most vertices that stands in it, as wide as the arms.
        fits = [o for o in new if o.type == "MESH" and o.dimensions.x < 1.6 and o.dimensions.z > 1.5
                and any(vg.name.lower() == "head" for vg in o.vertex_groups)]
        body = max(fits, key=lambda o: len(o.data.vertices))
        for o in new:
            if o is not body:
                bpy.data.objects.remove(o)
        body.name = "agh_preview_body"
        for vg in body.vertex_groups:
            vg.name = vg.name.lower()
        body.matrix_world = Matrix.Rotation(math.radians(CAL_YAW), 4, "Z") @ body.matrix_world
        mod = body.modifiers.new("arm", "ARMATURE")
        mod.object = obj
        for a, b in (((0, 0, anim_poses.HIP_UP), (0, -0.1, 3.5)), ((0, 0, anim_poses.HIP_UP), (0, 0, -1.5))):
            a, b = rest.v(a), rest.v(b)
            bpy.ops.mesh.primitive_cylinder_add(radius=0.012, depth=(b - a).length, location=(a + b) / 2)
            bpy.context.object.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
            bpy.context.object.color = (0.8, 0.5, 0.1, 1)
        bpy.ops.mesh.primitive_cube_add(size=1)
        gun = bpy.context.object
        gun.name = "agh_preview_gun"
        gun.color = (0.1, 0.1, 0.1, 1)
        bpy.ops.mesh.primitive_plane_add(size=4, location=rest.p(0, anim_poses.WALL_F, 1.0), rotation=(math.radians(90), 0, 0))
        wall = bpy.context.object
        wall.name = "agh_preview_wall"
        wall.rotation_euler = (math.radians(90), 0, math.atan2(rest.fwd.y, rest.fwd.x) - math.radians(90))
        bpy.ops.object.camera_add()
        cam = bpy.context.object
        cam.name = "agh_preview_cam"
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = 2.4
        sc = bpy.context.scene
        sc.camera = cam
        sc.render.engine = "BLENDER_WORKBENCH"
        sc.render.resolution_x = 480
        sc.render.resolution_y = 480
        sc.display.shading.light = "STUDIO"
        sc.display.shading.color_type = "OBJECT"
    obj.animation_data.action = act
    cam = bpy.data.objects["agh_preview_cam"]
    wall = bpy.data.objects["agh_preview_wall"]
    target = rest.p(0, 0.15, 1.0)
    views = {"side": rest.right * 4, "front": rest.fwd * 4 + rest.right * 0.001, "back": rest.fwd * -4 + rest.right * 0.001,
             "quarter": (rest.right * 3 - rest.fwd * 3 + rest.up * 1.5), "left": rest.right * -4}
    for fr in frames:
        bpy.context.scene.frame_set(fr)
        dg = bpy.context.evaluated_depsgraph_get()
        mesh = body.evaluated_get(dg).to_mesh()
        far = max(mesh.vertices, key=lambda v: (body.matrix_world @ v.co).dot(rest.fwd))
        at = body.matrix_world @ far.co
        groups = [body.vertex_groups[g.group].name for g in far.groups if g.weight > 0.3]
        print("tools: %s frame %d reaches %.3f m forward at %.2f m up (%s), the face is at %.3f"
              % (act.name, fr, at.dot(rest.fwd), at.dot(rest.up), ", ".join(groups), anim_poses.WALL_F))
        # The rifle: 0.8 m along the weapon bone's forward from its grip, as the game's standing aim has it.
        gun = bpy.data.objects["agh_preview_gun"]
        w = obj.pose.bones["weapon"].matrix @ obj.data.bones["weapon"].matrix_local.inverted() @ rest.lift.inverted()
        held = Vector(rest.v(anim_game.RIFLE["weapon"][0])) - rest.v(anim_game.BIND["weapon"][0]) - Vector((0, 0, CAL_UP))
        mid = w @ (rest.v((0.25, 0.55, 1.42)) - held)
        gun.matrix_world = Matrix.Translation(mid) @ w.to_quaternion().to_matrix().to_4x4() @ Matrix.Diagonal((0.04, 0.8, 0.08, 1))
        for vname, off in views.items():
            wall.hide_render = vname == "front"
            cam.location = target + off
            direction = target - cam.location
            cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
            bpy.context.scene.render.filepath = os.path.join(folder, "%s_%02d_%s.png" % (act.name, fr, vname))
            bpy.ops.render.render(write_still=True)


# --- Main ------------------------------------------------------------------------------------------------------

def main():
    a3.check_versions()
    argv = a3.args()
    from_blend = "--from-blend" in argv
    folder = None
    if "--preview" in argv:
        folder = argv[argv.index("--preview") + 1]
        argv = argv[:argv.index("--preview")] + argv[argv.index("--preview") + 2:]
    names = [a for a in argv if not a.startswith("--")]
    if from_blend:
        if not os.path.isfile(BLEND):
            a3.fail("there is no %s." % BLEND)
        bpy.ops.wm.open_mainfile(filepath=BLEND)
        obj = bpy.data.objects[RIG]
        rest = Rest(obj)
    else:
        import anim_poses
        obj = build_rig()
        rest = Rest(obj)
        for name, frames in anim_poses.actions(rest):
            act = key_action(obj, rest, name, frames)
            if len(frames) == 1:
                act["agh_static"] = True
        os.makedirs(os.path.dirname(BLEND), exist_ok=True)
        obj.animation_data.action = None
        bpy.context.preferences.filepaths.save_version = 0
        bpy.ops.wm.save_as_mainfile(filepath=BLEND, compress=True)
    os.makedirs(DATA, exist_ok=True)
    write_model_cfg()
    acts = sorted([a for a in bpy.data.actions if a.name.startswith("agh_")], key=lambda a: a.name)
    for act in acts:
        if names and act.name not in names:
            continue
        export(obj, act, os.path.join(DATA, act.name + ".rtm"))
        print("tools: made %s" % os.path.relpath(os.path.join(DATA, act.name + ".rtm"), a3.ROOT))
        if folder:
            end = int(act.frame_range[1])
            preview(obj, rest, act, folder, sorted({0, end // 4, end // 2, 3 * end // 4}) if not act.get("agh_static") else [0])


if __name__ == "__main__":
    main()
