# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""The poses of the mod's own animations, which tools/make_anims.py keys and exports (docs/animations.md).

A point is (right, forward, up) in metres from the unit's origin, its feet, the way the climber faces. On a rope
the climber hangs by the hip: the rope is tied at (0, 0, HIP_UP), where the climber's machine has the rope hold
them (AGH_HIP_UP, addons/main/script_macros.hpp), so every pose on a rope puts the harness point of the left hip
there. A face the climber walks lies WALL_F ahead of that point, the distance the keep-out leaves (CLB-14), and
the soles of a pose on the wall rest on it. On the grapple gun's line the climber hangs by the hands from the gun,
the line through (0, LINE_F, *).

A pose is a dict that tools/make_anims.py solves: "hip" hangs the pelvis by the harness point "at", turned by
"turn"; "root" moves and turns the pelvis of a pose that hangs from nothing; "spine" to "spine3", "neck" and "head"
turn by (pitch forward, roll right, yaw right) in degrees; "larm" and "rarm" put the wrist at "hand", the elbow
toward "pole", the fingers along "fingers" and the palm toward "palm", with "grip" from 0 open to 1 closed; "lleg"
and "rleg" put the ankle at "foot", the knee toward "pole", the toes along "toes" and the top of the foot toward
"sole"; "weapon" places the weapon bone. With "hip", "game" takes the spine, neck and head from the game's own
standing aim (tools/anim_game.py) leant back by "lean" degrees; an arm "game" then puts the hand where that aim has
it, moved with the body, and "weapon" is "game" for the weapon where that aim has it or "slung" for the rifle
on the back. A frame ("mix", a, b, k) mixes the poses a and b by k.
"""

import math

# The rope is tied to the climber this far above the unit's origin.
HIP_UP = 1.0
# The face a climber hangs against, from the rope at the hip.
WALL_F = 0.71
# The grapple gun's line, in front of the unit's origin.
LINE_F = 0.55
# The ankle of a foot flat on the face, from the face.
SOLE = 0.13
# One loop of the walk up or down the face: two steps, one a foot (AGH_ANIM_LOOP, addons/climb).
LOOP = 0.6
# One loop of the walk along the face (AGH_ANIM_SIDE_LOOP).
SIDE_LOOP = 0.4
# The share of a loop a foot stays where it stands on the face.
STANCE = 0.6
# The body hangs to the right of the rope, which is tied at the left hip: the middle of the feet.
MID = 0.155
# How far the body leans back from the rope with the feet on the face.
LEAN = 26
# Of a turn on the wall, the share the hips take, the spine the rest, and the share the toes roll on the wall; and
# the share of the chest's lean that is away from the wall.
HIPS = 0.56
TOES = 0.22
OFF_WALL = 0.3
# A climber with their feet on the wall turns this far to each side (AGH_TURN_MAX, addons/climb). A still pose has a
# frame every TURN_FINE degrees; a walk and a weapon switch have a row every TURN_ROW degrees.
TURN_MAX = 120
TURN_FINE = 5
TURN_ROW = 10
WALK_FRAMES = 12
WALK_OVER = 3
# The frames of each half of a weapon switch.
SWITCH_FRAMES = 12


def lerp(a, b, k):
    if isinstance(a, dict):
        return {key: lerp(a[key], b[key], k) if key in b else a[key] for key in a}
    if isinstance(a, (tuple, list)):
        return tuple(lerp(x, y, k) for x, y in zip(a, b))
    if isinstance(a, (int, float)) and isinstance(b, (int, float)):
        return a + (b - a) * k
    return a if k < 0.5 else b


def smooth(k):
    return k * k * (3 - 2 * k)


def grip(side, u, out=0.0, back=0.0, g=1.0):
    """A hand closed on the grapple gun's line at height u, the palm toward it; out and back move it off the line."""
    s = 1 if side == "r" else -1
    return {"hand": (s * (0.06 + out), LINE_F - 0.05 - back, u), "pole": (s, -0.2, -0.6),
            "fingers": (-s, 0, 0), "palm": (0, 1, 0), "grip": g}


def body(pelvis=(0, 0.36, -0.06), turn=(0, 0, 0), spine=(4, 0, 0), head=(-12, 0, 0)):
    return {"root": {"move": pelvis, "turn": turn}, "spine1": spine, "spine2": spine, "head": head}


def flat(side, x, down, lift=0.0):
    """A foot on the face, its sole flat on it, the ankle down metres below the hip and x to the right of the
    rope; lift, 0 to 1, takes it off the face for a step, the toes pulled up."""
    s = 1 if side == "r" else -1
    k = math.radians(14 * lift)
    toes = (s * 0.08, 0.47 * math.cos(k) - 0.88 * math.sin(k), 0.88 * math.cos(k) + 0.47 * math.sin(k))
    return {"foot": (x, WALL_F - SOLE - 0.10 * lift, HIP_UP - down), "pole": (s * 0.30, 0.35, 1), "toes": toes,
            "sole": (0, -math.cos(k), -math.sin(k))}


def loose(side, f, u, x=0.11):
    """A leg hanging free, the ankle f ahead of the rope and u above the origin, the toes drooping."""
    s = 1 if side == "r" else -1
    return {"foot": (MID + s * x, f, u), "pole": (s * 0.25, 1, 0.25), "toes": (s * 0.12, 1, -0.75)}


def relaxed(out=0.0, sway=0.0):
    """The arms of a climber with no weapon in hand: clear of the rope, the elbows bent, the hands low ahead of
    the hips, ready; sway moves one forward and the other back."""
    return {"rarm": {"hand": (MID + 0.25 + out, 0.10 + sway, 1.10), "pole": (1, -0.9, -0.5), "fingers": (-0.35, 1, 0.1),
                     "palm": (-0.8, 0, -0.6), "grip": 0.35},
            "larm": {"hand": (MID - 0.36 - out, 0.06 - sway, 1.10), "pole": (-1, -0.9, -0.5), "fingers": (0.3, 1, 0.1),
                     "palm": (0.8, 0, -0.6), "grip": 0.35}}


def hung(kind, lean, yaw=0.0, roll=0.0, sway=0.0):
    """A climber hung by the hip and leant back by lean degrees, with kind in hand: "" nothing, "rfl" the rifle
    up and "pst" the sidearm up in both hands, the rifle slung."""
    p = {"hip": {"at": (0, 0, HIP_UP), "turn": (-0.8 * lean, roll, yaw)}}
    if kind:
        # The game's aim bends the chest 37 degrees forward, so it takes more lean to bring it back off the rope.
        p["game"] = {"pose": {"rfl": "RIFLE", "pst": "PISTOL"}[kind], "lean": 1.6 * lean}
        p["hip"]["turn"] = (-1.1 * lean, roll, yaw + {"rfl": 14, "pst": 10}[kind])
        p.update(rarm="game", larm="game", weapon="game" if kind == "rfl" else "slung")
        return p
    p.update(spine1=(-0.1 * lean, 0, 0), spine2=(-0.1 * lean, -0.3 * roll, 0), neck=(0.35 * lean, 0, 0), head=(0.35 * lean, -0.5 * roll, 0))
    p.update(relaxed(sway=sway), weapon="slung")
    return p


def spun(v, deg):
    """A direction or point turned deg degrees to the right about the rope, seen from above."""
    a = math.radians(deg)
    return (v[0] * math.cos(a) + v[1] * math.sin(a), v[1] * math.cos(a) - v[0] * math.sin(a), v[2])


def turn_on_wall(pose, turn):
    """The pose on the wall of a climber turned by turn degrees from facing it, right positive: the feet stay where
    they stand on the wall and the toes roll a little after the turn, the hips take HIPS of it and the spine the
    rest, so the chest, the head and the weapon face the way the unit faces. The game turns the unit, so in the
    unit's own space the wall, and the feet with it, turn the other way."""
    if not turn:
        return pose
    p = dict(pose)
    hips = HIPS * turn
    pitch, roll, yaw = p["hip"]["turn"]
    p["hip"] = {"at": p["hip"]["at"], "turn": (pitch, roll, yaw + hips)}
    p["turned"] = {"turn": turn}
    if "game" in p:
        # How far the chest leans away from the wall, and how far it straightens up out of the game's aim.
        lean = p["game"]["lean"]
        away = OFF_WALL * lean * (1 if turn > 0 else math.cos(math.radians(turn)) ** 2 if turn > -90 else 0)
        p["turned"].update(off=away, back=lean - away)
    else:
        p["turned0"] = {k: pose[k] for k in ("spine", "spine1", "spine2", "spine3") if k in pose}
        twist = (turn - hips) / 4
        for bone in ("spine", "spine1", "spine2", "spine3"):
            a, b, c = p.get(bone, (0, 0, 0))
            p[bone] = (a, b, c + twist)
        # The head stays level over a chest that leans away from the wall.
        k = math.radians(turn)
        for bone in ("neck", "head"):
            a, b, c = p.get(bone, (0, 0, 0))
            p[bone] = (a * math.cos(k), b - a * math.sin(k), c)
    toes = TOES * turn
    # Turned far to the right the right hip swings off the wall: a leg that steps wide steps nearer under it.
    near = p.get("reach", 0) * min(max((turn - 60) / 60, 0), 1)
    for leg in ("rleg", "lleg"):
        q = dict(p[leg])
        if leg == "rleg":
            x, y, z = q["foot"]
            q["foot"] = (x - near, y, z + 0.4 * near)
        x, y, z = q["toes"]
        t = math.radians(toes)
        q["toes"] = (x * math.cos(t) + z * math.sin(t), y, z * math.cos(t) - x * math.sin(t))
        q["pole"] = spun(q["pole"], 0.6 * hips)
        for key in ("foot", "toes", "sole", "pole"):
            q[key] = spun(q[key], -turn)
        p[leg] = q
    return p


def hold(kind):
    """Holding still against the face: leant back from the rope, the feet apart on the wall, where both legs reach
    them at every turn."""
    p = hung(kind, LEAN)
    p.update(rleg=flat("r", MID + 0.12, 0.31), lleg=flat("l", MID - 0.15, 0.27))
    return p


def free(kind):
    """Hanging with no wall at the feet: sat in the harness, the legs loose under the body and swaying."""
    def at(k):
        p = hung(kind, 12)
        sway = 0.035 * math.sin(2 * math.pi * k)
        p.update(rleg=loose("r", 0.27 + sway, 0.30), lleg=loose("l", 0.21 - sway, 0.25))
        return p
    return at


def step(ph, travel):
    """Where a foot is at phase ph of its loop, -1 to 1 of half its travel on the face against the body's way, and
    how far it is lifted: it stands for STANCE of the loop, then swings back to where it stands next."""
    ph %= 1.0
    if ph < STANCE:
        return travel * (0.5 - ph / STANCE), 0.0
    k = (ph - STANCE) / (1 - STANCE)
    return travel * (smooth(k) - 0.5), math.sin(math.pi * k)


def climb(kind):
    """Walking up the face at phase t of one loop of two steps: the body rises LOOP a loop, so a foot that stands
    on the face moves down the body at the climb's pace, and comes up past the other for its next step."""
    def at(t):
        bob = math.sin(4 * math.pi * t + 0.6)
        p = hung(kind, LEAN + 4 + 1.5 * bob, yaw=5 * math.cos(2 * math.pi * t), roll=2.5 * math.sin(2 * math.pi * t), sway=0.05 * math.cos(2 * math.pi * t))
        for side, ph in (("r", t), ("l", t + 0.5)):
            s = 1 if side == "r" else -1
            up, lift = step(ph, LOOP * STANCE)
            p[side + "leg"] = flat(side, MID + s * 0.14, 0.30 - up, lift)
        return p
    return at


def along(kind, way):
    """Walking along the face, way 1 to the right and -1 to the left, at phase t of one loop of two side steps."""
    def at(t):
        bob = math.sin(4 * math.pi * t + 0.6)
        p = hung(kind, LEAN + 2 + bob, roll=way * 4)
        for side, ph in (("r", t), ("l", t + 0.5)):
            s = 1 if side == "r" else -1
            x, lift = step(ph, SIDE_LOOP * STANCE)
            p[side + "leg"] = flat(side, MID + s * 0.18 + way * x, 0.33 - 0.03 * lift, 0.7 * lift)
        p["reach"] = 0.16
        return p
    return at


def clamp(side, x, f, u, out=0.25):
    """A foot on the rope below the hip, as a fast-roper's: the ankle x to the right of the rope, f ahead of it and u
    above the origin, the knee bent a little forward, the toes forward and out, so the instep and the inner edge of the
    boot sole lie against the rope (research/15-real-rope-positions.md)."""
    s = 1 if side == "r" else -1
    return {"foot": (x, f, u), "pole": (s * 0.15, 1, 0.15), "toes": (s * out, 1, -0.35)}


def slide(kind):
    """Sliding, as a fast-roper slides (research/15-real-rope-positions.md): upright under the hip, leant back a little
    into a shallow J, the legs together round the rope that hangs straight down from the hip, the knees a little bent
    and the boots pressed in on it from both sides, the left a hand higher than the right. The feet are off the face,
    so one pose holds at every turn."""
    p = hung(kind, 8)
    p.update(rleg=clamp("r", 0.07, 0.04, 0.15), lleg=clamp("l", -0.06, 0.03, 0.22))
    return p


def push(kind):
    """Pushing off: the legs straight out at the face the climber has left and comes back to feet first."""
    p = hung(kind, LEAN + 6)
    for side, x, down in (("r", 0.16, 0.20), ("l", -0.14, 0.12)):
        leg = flat(side, MID + x, down)
        leg["foot"] = (leg["foot"][0], WALL_F + 0.04, leg["foot"][2])
        p[side + "leg"] = leg
    p["reach"] = 0.16
    return p


def motor(kind):
    """Going up or down by the grapple gun's motor (GUN-07), as a rider of a powered ascender sits in the harness
    (research/15-real-rope-positions.md): sat back a little, the legs taking no step and off the face, the knees bent
    and together in front of the rope that hangs from the hip, the feet hanging side by side on either side of it, the
    toes drooping. The feet are off the face, so one pose holds at every turn."""
    p = hung(kind, 14)
    p.update(rleg={"foot": (0.07, 0.16, 0.30), "pole": (0.2, 1, 0.3), "toes": (0.15, 1, -0.6)},
             lleg={"foot": (-0.05, 0.13, 0.28), "pole": (-0.2, 1, 0.3), "toes": (-0.15, 1, -0.6)})
    return p


def crouch():
    """The game's own crouch the climb over ends in: on the right knee, the left foot forward."""
    p = body(pelvis=(0, 0.02, -0.42), spine=(12, 0, 0), head=(-10, 0, 0))
    p["spine3"] = (4, 0, 0)
    p.update(rarm={"hand": (0.20, 0.30, 0.55), "pole": (1, -0.5, -0.5), "fingers": (0, 1, -0.5), "palm": (-1, 0, 0), "grip": 0.4},
             larm={"hand": (-0.12, 0.36, 0.62), "pole": (-1, -0.5, -0.5), "fingers": (0, 1, -0.5), "palm": (1, 0, 0), "grip": 0.4},
             rleg={"foot": (0.13, -0.35, 0.12), "pole": (0, 1, -1.2), "toes": (0, 0.25, -1), "toe": 60},
             lleg={"foot": (-0.14, 0.32, 0.09), "pole": (-0.1, 1, 0.4), "toes": (0, 1, 0)})
    return p


def over(frames):
    """Up over the lip into the crouch, 1.2 s (agh_fnc_climbOverMove): the origin rises from hanging to 0.3 m
    over the lip and 0.2 m short of it by 0.6 of the move, then goes onto the top. The hands go onto the top
    and stay where they are put while the body comes up past them, bending over them as the lip comes down to
    the hips, and the feet come up the face under the body."""
    out = []
    start = hold("")
    for i in range(frames):
        t = i / (frames - 1)
        k = min(t / 0.6, 1.0)
        # Where the lip is from the origin as the move takes it up and in.
        lip_f = WALL_F + (0.20 - WALL_F) * k if t < 0.6 else 0.20 - 0.45 * (t - 0.6) / 0.4
        lip_u = 1.80 + (-0.30 - 1.80) * k if t < 0.6 else -0.30 + 0.30 * (t - 0.6) / 0.4
        low = min(max((1.6 - lip_u) / 1.35, 0.0), 1.0)
        p = {"hip": {"at": (0, 0.30 * smooth(min(t / 0.12, 1)) * (1 - low) + 0.06 * low, HIP_UP - 0.42 * low), "turn": (-0.8 * LEAN + (0.8 * LEAN + 16) * smooth(min(4 * k, 1)), 0, 0)},
             "spine1": (-0.1 * LEAN + (22 + 0.1 * LEAN) * low, 0, 0), "spine2": (-0.1 * LEAN + (22 + 0.1 * LEAN) * low, 0, 0),
             "spine3": (8 * low, 0, 0), "head": (-22 * low + 0.35 * LEAN * (1 - low), 0, 0), "neck": (0.35 * LEAN * (1 - low), 0, 0),
             "weapon": "slung"}
        # The feet walk up the face under the lip, then onto the top under the body.
        wall = {"r": flat("r", MID + 0.15, 0.36, 0.0), "l": flat("l", MID - 0.15, 0.27, 0.0)}
        for side in ("r", "l"):
            wall[side]["foot"] = (wall[side]["foot"][0], min(lip_f - SOLE, WALL_F - SOLE), wall[side]["foot"][2] - 0.45 * low)
        p["rleg"] = lerp(wall["r"], dict(flat("r", 0, 0), foot=(MID + 0.14, 0.12, 0.08), pole=(0.1, 1, 0.3), toes=(0, 1, -0.2), sole=(0, 0.2, 1)), smooth(min(max(2 * low - 1, 0), 1)))
        p["lleg"] = lerp(wall["l"], dict(flat("l", 0, 0), foot=(MID - 0.14, 0.28, 0.14), pole=(-0.1, 1, 0.3), toes=(0, 1, -0.1), sole=(0, 0.1, 1)), smooth(min(max(2 * low - 1, 0), 1)))
        reach = min(max((lip_u - 0.15) / 0.25, 0.0), 1.0)
        for side in ("r", "l"):
            on_top = top_hand(side, lip_f, lip_u)
            if t < 0.15:
                p[side + "arm"] = lerp(start[side + "arm"], on_top, smooth(t / 0.15))
            else:
                p[side + "arm"] = lerp(crouch()[side + "arm"], on_top, smooth(reach))
        out.append(("mix", p, crouch(), smooth((t - 0.6) / 0.4)) if t > 0.6 else p)
    return out


def top_hand(side, lip_f, lip_u):
    s = 1 if side == "r" else -1
    return {"hand": (MID * min(max(lip_u, 0), 1) + s * 0.24, lip_f + 0.10, lip_u + 0.07), "pole": (s, -1, 0.3), "fingers": (0, 1, 0),
            "palm": (0, 0, -1), "grip": 0.2}


def loop(fn, frames):
    """frames + 1 poses of a loop, the last the first again, so the game plays it round without a jump."""
    return [fn(i / frames) for i in range(frames)] + [fn(0.0)]


def turned(pose):
    """The still pose on the wall at every turn, TURN_FINE degrees a frame: from facing the wall to the limit on the
    right, then from the limit on the left back to facing it. Frame 0 faces the wall, so a machine that sets no
    turn shows the climber facing it. The game's script picks the place in it (agh_fnc_turnPlace)."""
    n = TURN_MAX // TURN_FINE
    return [turn_on_wall(pose, t * TURN_FINE) for t in list(range(n + 1)) + list(range(-n, 1))]


def turns():
    """The turns of a moving pose's rows: facing the wall, to the limit on the right, then from the limit on the
    left back."""
    n = TURN_MAX // TURN_ROW
    return [t * TURN_ROW for t in list(range(n + 1)) + list(range(-n, 0))]


def rows(fn):
    """A walk on the wall at every turn, TURN_ROW degrees a row: each row is a loop of WALK_FRAMES frames and the
    WALK_OVER frames that follow on, so the script has that long to take it back to the start of the row."""
    return [turn_on_wall(fn((i % WALK_FRAMES) / WALK_FRAMES), t) for t in turns() for i in range(WALK_FRAMES + WALK_OVER + 1)]


def drawing():
    """Between the rifle and the sidearm: the rifle slung, the right hand down at the holster on the right hip."""
    p = hold("pst")
    p["rarm"] = {"hand": (MID + 0.24, -0.02, 1.00), "pole": (1, -0.6, 0), "fingers": (0, 0.2, -1), "palm": (-1, 0, 0), "grip": 0.6}
    p["larm"] = relaxed()["larm"]
    return p


def mixed(a, b):
    """From the pose a to the pose b at every turn, a row of SWITCH_FRAMES frames each, the last twice, so a frame of
    the game that runs on past the row's end shows its last pose."""
    ks = [smooth(i / (SWITCH_FRAMES - 1)) for i in range(SWITCH_FRAMES)] + [1.0]
    return [("mix", turn_on_wall(a, t), turn_on_wall(b, t), k) for t in turns() for k in ks]


KINDS = (("", ""), ("rfl", "_rfl"), ("pst", "_pst"))


def actions(rest):
    for kind, tail in KINDS:
        # Holding still with the rifle or the sidearm up has the weapon's name alone: agh_rope_rfl, agh_rope_pst.
        yield "agh_rope_" + (kind or "hold"), turned(hold(kind))
        yield "agh_rope_swing" + tail, loop(free(kind), 60)
        yield "agh_rope_up" + tail, rows(climb(kind))
        yield "agh_rope_down" + tail, rows(lambda t, up=climb(kind): up(-t % 1.0))
        yield "agh_rope_side_left" + tail, rows(along(kind, -1))
        yield "agh_rope_side_right" + tail, rows(along(kind, 1))
        yield "agh_rope_slide" + tail, [slide(kind)]
        yield "agh_rope_push" + tail, turned(push(kind))
    yield "agh_rope_over", over(37)
    # The grapple gun's motor, the gun in hand: a pose of its own, not a faster walk (GUN-07).
    yield "agh_rope_motor", [motor("pst")]
    # The switches, each in the game's two parts: the rifle to the back and the right hand to the holster,
    # then the sidearm up; and back again.
    yield "agh_rope_rfl_pst", mixed(hold("rfl"), drawing())
    yield "agh_rope_rfl_pst_end", mixed(drawing(), hold("pst"))
    yield "agh_rope_pst_rfl", mixed(hold("pst"), drawing())
    yield "agh_rope_pst_rfl_end", mixed(drawing(), hold("rfl"))
