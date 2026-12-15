# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""The poses of the mod's own animations, which tools/make_anims.py keys and exports (docs/animations.md).

A point is (right, forward, up) in metres from the unit's origin, its feet, the way the climber faces. The
rope runs up through (0, ROPE_F, *): the climber's machine hangs a climber with the rope AGH_ROPE_HANDS_OUT in
front of the origin (addons/main/script_macros.hpp), so every pose on the rope holds it there. A face the
climber walks or pushes off is the keep-out of 0.3 m beyond the rope (CLB-14), so no part a pose draws from
the feet to the hands reaches further forward than the rope.

A pose is a dict that tools/make_anims.py solves: "root" moves and turns the pelvis; "spine" to "spine3",
"neck" and "head" turn by (pitch forward, roll right, yaw right) in degrees; "larm" and "rarm" put the wrist
at "hand", the elbow toward "pole", the fingers along "fingers" and the palm toward "palm", with "grip" from 0
open to 1 closed round a rope; "lleg" and "rleg" put the ankle at "foot", the knee toward "pole" and the toes
along "toes"; "weapon" places the weapon bone. "game" takes the pelvis, spine, neck and head from a pose of
the game's own man (tools/anim_game.py), moved by "shift"; an arm "game" then puts the hand where that pose has
it, and "weapon" is "game" for the weapon where that pose has it or "slung" for the rifle across the back. A
frame ("mix", a, b, k) mixes the poses a and b by k.
"""

import math

ROPE_F = 0.55
# One loop of the climb up or down: two pulls of PULL each, one a hand.
PULL = 0.3
LOOP = 2 * PULL
# How far the drawn foot reaches in front of the ankle a pose puts: a foot on the rope keeps its ankle that
# much behind the rope so the toes, not the heel, are at the hands' line (CLB-14).
FOOT_TOE = 0.15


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


def keyed(keys, frames):
    """frames poses, from keys [(time 0..1, pose)], eased between each pair."""
    out = []
    for i in range(frames):
        t = i / (frames - 1)
        for (t0, a), (t1, b) in zip(keys, keys[1:]):
            if t0 <= t <= t1:
                out.append(lerp(a, b, smooth((t - t0) / (t1 - t0)) if t1 > t0 else 0))
                break
    return out


def grip(side, u, out=0.0, back=0.0, g=1.0):
    """A hand closed on the rope at height u, the palm toward it; out and back move it off the rope."""
    s = 1 if side == "r" else -1
    return {"hand": (s * (0.06 + out), ROPE_F - 0.05 - back, u), "pole": (s, -0.2, -0.6),
            "fingers": (-s, 0, 0), "palm": (0, 1, 0), "grip": g}


def foot_lock(side, u, up=0.0):
    """A foot on the rope, locked against the other's instep: right below, left on top of it."""
    s = 1 if side == "r" else -1
    return {"foot": (s * 0.06, ROPE_F - FOOT_TOE - 0.06 - up * 0.1, u + (0.07 if side == "l" else 0.0)),
            "pole": (s * 0.25, 1, 0.1), "toes": (-s * 0.35, 1, -0.25 + up * 0.4)}


def body(pelvis=(0, 0.33, -0.05), turn=(0, 0, 0), spine=(4, 0, 0), head=(-12, 0, 0)):
    return {"root": {"move": pelvis, "turn": turn}, "spine1": spine, "spine2": spine, "head": head}


def hold():
    p = body()
    p.update(rarm=grip("r", 1.88), larm=grip("l", 1.66), rleg=foot_lock("r", 0.25), lleg=foot_lock("l", 0.25))
    return p


def swing(k):
    """Hanging on with the legs loose under the body, swaying a little with phase k."""
    p = body(pelvis=(0, 0.36, -0.06), spine=(2, 0, 0))
    sway = 0.04 * math.sin(2 * math.pi * k)
    p.update(rarm=grip("r", 1.88), larm=grip("l", 1.68),
             rleg={"foot": (0.12, 0.30 + sway, 0.08), "pole": (0.2, 1, 0), "toes": (0.1, 1, -0.6)},
             lleg={"foot": (-0.10, 0.28 - sway, 0.10), "pole": (-0.2, 1, 0), "toes": (-0.1, 1, -0.6)})
    return p


def line():
    """On the grapple gun's line: both hands on it close together over the head, the legs hanging free."""
    p = body(pelvis=(0, 0.36, -0.06), spine=(2, 0, 0))
    p.update(rarm=grip("r", 1.86), larm=grip("l", 1.75),
             rleg={"foot": (0.13, 0.30, 0.05), "pole": (0.2, 1, 0), "toes": (0.15, 1, -0.6)},
             lleg={"foot": (-0.13, 0.28, 0.07), "pole": (-0.2, 1, 0), "toes": (-0.15, 1, -0.6)})
    return p


def climb(t):
    """The climb up at phase t of one loop: each hand pulls PULL while the other reaches, and the feet clamp
    the rope and push for most of the loop, then come up under the body. The climber rises LOOP a loop, so a
    hand or a foot that holds the rope moves down the body at the climb's pace."""
    p = body()

    def hand(side, ph):
        ph %= 1.0
        if ph < 0.5:  # holding and pulling: down from the top of the reach
            return grip(side, 1.90 - LOOP * ph)
        k = (ph - 0.5) / 0.5  # reaching up past the other hand, off the rope
        arc = math.sin(math.pi * k)
        return grip(side, 1.60 + PULL * k, out=0.07 * arc, back=0.08 * arc, g=1.0 - 0.8 * arc)

    def feet(side, ph):
        ph %= 1.0
        if ph < 0.6:
            return foot_lock(side, 0.45 - LOOP * ph)
        k = (ph - 0.6) / 0.4
        return foot_lock(side, 0.09 + 0.36 * k, up=math.sin(math.pi * k))

    p.update(rarm=hand("r", t), larm=hand("l", t + 0.5), rleg=feet("r", t), lleg=feet("l", t))
    bob = 0.02 * math.sin(4 * math.pi * t)
    p["root"]["move"] = (0, 0.33, -0.05 + bob)
    return p


def slide():
    """Sliding: both hands loose round the rope together, the feet clamped, leaning back a little."""
    p = body(spine=(-4, 0, 0), head=(-18, 0, 0))
    p.update(rarm=grip("r", 1.84, g=0.75), larm=grip("l", 1.70, g=0.75), rleg=foot_lock("r", 0.25), lleg=foot_lock("l", 0.25))
    return p


def wall(t):
    """Walking the wall: leaning back on the rope, the feet out at the hands' line toward the face, stepping one
    foot then the other; the keep-out (CLB-14) holds the drawn feet 0.3 m off the face."""
    p = body(pelvis=(0, 0.24, -0.20), spine=(-4, 0, 0), head=(-8, 0, 0))
    p["root"]["turn"] = (-8, 0, 0)

    def step(side, ph):
        s = 1 if side == "r" else -1
        ph %= 1.0
        lift = math.sin(math.pi * ph / 0.5) if ph < 0.5 else 0.0
        return {"foot": (s * 0.17, ROPE_F - 0.16 - 0.12 * lift, 0.62 + 0.08 * lift), "pole": (s * 0.3, 0.3, 1),
                "toes": (0, 0.3, 1)}

    p.update(rarm=grip("r", 1.64), larm=grip("l", 1.42), rleg=step("r", t), lleg=step("l", t + 0.5))
    return p


def push():
    """Pushing off: the legs out toward the face as far as the hands' line, the body back on the rope."""
    p = body(pelvis=(0, 0.25, -0.16), spine=(-4, 0, 0), head=(-6, 0, 0))
    p["root"]["turn"] = (-6, 0, 0)
    p.update(rarm=grip("r", 1.70), larm=grip("l", 1.48),
             rleg={"foot": (0.15, ROPE_F - 0.08, 0.38), "pole": (0.3, 0.4, 1), "toes": (0, 0.4, 1)},
             lleg={"foot": (-0.15, ROPE_F - 0.08, 0.42), "pole": (-0.3, 0.4, 1), "toes": (0, 0.4, 1)})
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
    for i in range(frames):
        t = i / (frames - 1)
        k = min(t / 0.6, 1.0)
        # Where the lip is from the origin as the move takes it up and in.
        lip_f = 0.90 + (0.20 - 0.90) * k if t < 0.6 else 0.20 - 0.45 * (t - 0.6) / 0.4
        lip_u = 1.80 + (-0.30 - 1.80) * k if t < 0.6 else -0.30 + 0.30 * (t - 0.6) / 0.4
        low = min(max((1.6 - lip_u) / 1.35, 0.0), 1.0)
        p = body(pelvis=(0, 0.33 - 0.30 * low, -0.05 - 0.40 * low), spine=(4 + 18 * low, 0, 0), head=(-12 - 10 * low, 0, 0))
        p["root"]["turn"] = (14 * low, 0, 0)
        p["spine3"] = (8 * low, 0, 0)
        p["rleg"] = lerp(foot_lock("r", 0.25), {"foot": (0.14, 0.12, 0.08), "pole": (0.1, 1, 0.3), "toes": (0, 1, -0.2)}, smooth(low))
        p["lleg"] = lerp(foot_lock("l", 0.25), {"foot": (-0.14, 0.28, 0.14), "pole": (-0.1, 1, 0.3), "toes": (0, 1, -0.1)}, smooth(low))
        reach = min(max((lip_u - 0.15) / 0.25, 0.0), 1.0)
        for side in ("r", "l"):
            on_top = top_hand(side, lip_f, lip_u)
            if t < 0.15:
                p[side + "arm"] = lerp(hold()[side + "arm"], on_top, smooth(t / 0.15))
            else:
                p[side + "arm"] = lerp(crouch()[side + "arm"], on_top, smooth(reach))
        if t > 0.6:
            p = lerp(p, crouch(), smooth((t - 0.6) / 0.4))
        out.append(p)
    return out


def top_hand(side, lip_f, lip_u):
    s = 1 if side == "r" else -1
    return {"hand": (s * 0.24, lip_f + 0.10, lip_u + 0.07), "pole": (s, -1, 0.3), "fingers": (0, 1, 0),
            "palm": (0, 0, -1), "grip": 0.2}


def loop(fn, frames):
    """frames + 1 poses of a loop, the last the first again, so the game plays it round without a jump."""
    return [fn(i / frames) for i in range(frames)] + [fn(0.0)]


# With a weapon up the climber hangs off to the right of the rope, the rope at the left shoulder, so the rifle
# and the sidearm point clear of it; the legs keep the rope locked between the feet.
WEAPON_SHIFT = (0.30, -0.20, 0.04)


def rfl():
    """Holding still with the rifle up: the game's standing aim above the hips (the hand IK of the game's state
    keeps the hands on the rifle), the feet locked on the rope."""
    return {"game": {"pose": "RIFLE", "shift": WEAPON_SHIFT}, "weapon": "game", "rarm": "game", "larm": "game",
            "rleg": foot_lock("r", 0.30), "lleg": foot_lock("l", 0.30)}


def pst():
    """Holding still with the sidearm up in the right hand, the left hand on the rope, the rifle slung."""
    p = {"game": {"pose": "PISTOL", "shift": WEAPON_SHIFT}, "weapon": "slung", "rarm": "game",
         "larm": grip("l", 1.72), "rleg": foot_lock("r", 0.30), "lleg": foot_lock("l", 0.30)}
    return p


def drawing():
    """Between the rifle and the sidearm: the rifle slung, the right hand down at the holster on the right hip,
    the left hand on the rope."""
    p = pst()
    p["rarm"] = {"hand": (WEAPON_SHIFT[0] + 0.20, WEAPON_SHIFT[1] + 0.02, 0.98), "pole": (1, -0.3, 0),
                 "fingers": (0, 0.2, -1), "palm": (-1, 0, 0), "grip": 0.6}
    return p


def mixed(a, b, frames):
    return [("mix", a, b, smooth(i / (frames - 1))) for i in range(frames)]


def slung(frames):
    """The same frames with the rifle slung across the back."""
    out = []
    for f in frames:
        f = dict(f)
        f["weapon"] = "slung"
        out.append(f)
    return out


def actions(rest):
    yield "agh_rope_hold", [hold()]
    yield "agh_rope_swing", loop(swing, 60)
    yield "agh_rope_line", [line()]
    up = loop(climb, 30)
    yield "agh_rope_up", up
    yield "agh_rope_down", list(reversed(up))
    yield "agh_rope_slide", [slide()]
    yield "agh_rope_side", loop(wall, 30)
    yield "agh_rope_push", [push()]
    yield "agh_rope_over", over(37)
    yield "agh_rope_up_rfl", slung(up)
    yield "agh_rope_down_rfl", slung(list(reversed(up)))
    yield "agh_rope_slide_rfl", slung([slide()])
    yield "agh_rope_side_rfl", slung(loop(wall, 30))
    yield "agh_rope_push_rfl", slung([push()])
    yield "agh_rope_over_rfl", slung(over(37))
    yield "agh_rope_rfl", [rfl()]
    yield "agh_rope_pst", [pst()]
    # The switches, each in the game's two parts: the rifle to the back and the right hand to the holster,
    # then the sidearm up; and back again.
    yield "agh_rope_rfl_pst", mixed(rfl(), drawing(), 16)
    yield "agh_rope_rfl_pst_end", mixed(drawing(), pst(), 16)
    yield "agh_rope_pst_rfl", mixed(pst(), drawing(), 16)
    yield "agh_rope_pst_rfl_end", mixed(drawing(), rfl(), 16)
