# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""Makes the walks a climber plays facing the wall (MP-06, CLB-01, docs/animations.md, "The walk facing the wall").

    python tools/anim_ahead.py

Each walk that tools/make_anims.py exports, addons/anims/data/<walk>.rtm, holds a row of 16 frames for every turn on
the wall, a loop of 12 and 4 that run on into it. This script writes addons/anims/data/<walk>_ahead.rtm beside it:
the loop of the first row, facing the wall, over and over, frame for frame, in as many frames as the walk has, so the
walk facing the wall plays 33.25 loops at the speed of its state with no move of the climber's own machine to put it
back a loop, which every other machine sees as a fall (MP-06). It reads and writes the .rtm as the Arma 3 Object
Builder add-on writes it (RTM_0101: the movement, the frames, the bones and, for each frame, its place and each bone's
matrix) and copies each frame's bones unchanged, so it needs no Blender. Run it after each export of the walks.
"""

import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "addons", "anims", "data")
WALKS = [
    f"agh_rope_{move}{tail}"
    for move in ("up", "down", "side_left", "side_right")
    for tail in ("", "_rfl", "_pst")
]
ROW = 16
LOOP = 12
NAME = 32


def ahead(src, dst):
    with open(src, "rb") as f:
        data = f.read()
    if data[:8] != b"RTM_0101":
        raise SystemExit(f"{src}: not an RTM_0101 file")
    frames, bones = struct.unpack_from("<ii", data, 20)
    head = 28 + bones * NAME
    size = 4 + bones * (NAME + 48)
    if len(data) != head + frames * size:
        raise SystemExit(f"{src}: {len(data)} bytes, not the {head + frames * size} its header gives")
    if frames < ROW:
        raise SystemExit(f"{src}: {frames} frames, fewer than a row")
    out = bytearray(data[:head])
    for i in range(frames):
        # The frame keeps its own place in the animation and takes the bones of the loop's frame it plays.
        place = data[head + i * size:head + i * size + 4]
        loop = head + (i % LOOP) * size
        out += place + data[loop + 4:loop + size]
    with open(dst, "wb") as f:
        f.write(out)
    return frames


def main():
    for walk in WALKS:
        src = os.path.join(DATA, walk + ".rtm")
        dst = os.path.join(DATA, walk + "_ahead.rtm")
        n = ahead(src, dst)
        print(f"{walk}_ahead.rtm: {n} frames, the loop of the first row")
    return 0


if __name__ == "__main__":
    sys.exit(main())
