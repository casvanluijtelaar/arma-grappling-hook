# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""Poses of the game's own man, measured in the game, which the mod's weapon poses take their upper body from
(docs/animations.md, "The skeleton").

Each pose maps a memory point of the man's model to (position, direction, up) in the model's space: x right,
y forward, z up, in metres from the soles, as selectionPosition and selectionVectorDirAndUp give them on a man
in that state (Arma 3 2.20, B_Soldier_F's model, an MX and a P07). The direction and up are the turn of the
point's bone from the bind pose: (0, 1, 0) and (0, 0, 1) in "bind", the pose an animation that moves no bone
leaves, which stands with the pelvis at the origin.
"""

BIND = {
    "pelvis": ((0, -0.0013, 0.0095), (0, 1, 0), (0, 0, 1)),
    "spine3": ((-0.0104, -0.011, 0.3415), (0, 1, 0), (0, 0, 1)),
    "neck": ((0, -0.0079, 0.6257), (0, 1, 0), (0, 0, 1)),
    "head": ((0.055, 0.1018, 0.5847), (0, 1, 0), (0, 0, 1)),
    "weapon": ((0.5255, -0.5439, 0.2382), (0, 1, 0), (0, 0, 1)),
    "leftforearm": ((-0.3949, -0.0765, 0.2993), (0, 1, 0), (0, 0, 1)),
    "rightforearm": ((0.4021, -0.0764, 0.2865), (0, 1, 0), (0, 0, 1)),
    "lwrist": ((-0.5751, -0.0521, 0.0917), (0, 1, 0), (0, 0, 1)),
    "rwrist": ((0.5803, -0.0521, 0.083), (0, 1, 0), (0, 0, 1)),
    "lefthand": ((-0.6351, -0.0775, -0.0304), (0, 1, 0), (0, 0, 1)),
    "righthand": ((0.6935, -0.019, -0.0399), (0, 1, 0), (0, 0, 1)),
}

# AmovPercMstpSrasWrflDnon: standing, the rifle up.
RIFLE = {
    "pelvis": ((-0.0001, 0.0002, 0.9212), (0.5444, 0.8271, -0.1401), (0.0604, 0.128, 0.99)),
    "spine3": ((0.0399, 0.1142, 1.224), (0.36, 0.7144, -0.6001), (0.2021, 0.5683, 0.7977)),
    "neck": ((0.1069, 0.2582, 1.4627), (0.3749, 0.8511, -0.3676), (0.1853, 0.3197, 0.9292)),
    "head": ((0.1749, 0.3271, 1.3811), (0.2473, 0.9252, -0.2877), (0.297, 0.2103, 0.9314)),
    "weapon": ((-0.2514, 0.0675, 1.5874), (0, 1, 0), (0, 0, 1)),
    "leftforearm": ((0.0341, 0.525, 1.1832), (-0.7133, -0.2105, 0.6687), (-0.6987, 0.1345, -0.7029)),
    "rightforearm": ((0.3399, 0.2026, 1.14), (-0.1141, -0.7079, 0.6971), (0.8342, -0.4493, -0.3197)),
    "lwrist": ((0.1568, 0.6785, 1.3748), (-0.8717, 0.4467, 0.2025), (-0.207, 0.0394, -0.9777)),
    "rwrist": ((0.2688, 0.3769, 1.3352), (0.1306, -0.6653, 0.7351), (0.8293, -0.333, -0.4488)),
    "lefthand": ((0.2502, 0.7631, 1.4036), (-0.7989, 0.5266, 0.2912), (-0.5947, -0.6169, -0.5159)),
    "righthand": ((0.2511, 0.5556, 1.3743), (0.026, 0.0681, 0.9974), (0.7369, -0.6755, 0.0269)),
}

# AmovPercMstpSrasWpstDnon: standing, the sidearm up in both hands, the rifle on the back.
PISTOL = {
    "pelvis": ((-0.0001, 0.0001, 0.9212), (0.384, 0.9126, -0.14), (0.0359, 0.1367, 0.99)),
    "spine3": ((0.0218, 0.1191, 1.224), (0.2849, 0.7475, -0.6), (0.1427, 0.5859, 0.7977)),
    "neck": ((0.0683, 0.2703, 1.4631), (0.2501, 0.8993, -0.3585), (0.0841, 0.3487, 0.9334)),
    "head": ((0.1286, 0.3557, 1.3895), (0.0214, 0.9596, -0.2804), (0.0836, 0.2777, 0.957)),
    "weapon": ((0.5422, -0.5555, 0.9016), (0.1292, 0.3858, 0.9135), (0.8978, 0.3457, -0.273)),
    "leftforearm": ((-0.1052, 0.515, 1.2435), (0.01, -0.5126, 0.8587), (-0.9997, -0.0272, -0.0046)),
    "rightforearm": ((0.2761, 0.404, 1.244), (-0.1028, -0.4486, 0.8878), (0.8475, -0.5068, -0.1579)),
    "lwrist": ((0.0911, 0.6735, 1.3521), (-0.3861, -0.0972, 0.9174), (-0.9213, 0.0921, -0.378)),
    "rwrist": ((0.1977, 0.6291, 1.3735), (0.0755, -0.408, 0.9099), (0.8478, -0.454, -0.274)),
    "lefthand": ((0.1799, 0.7755, 1.3346), (-0.193, 0.1707, 0.9664), (-0.8376, -0.5417, -0.0717)),
    "righthand": ((0.1909, 0.7956, 1.4273), (0.0084, -0.0822, 0.9966), (0.6841, -0.7264, -0.0657)),
}

# LadderRifleStatic: on a ladder, the rifle slung across the back.
LADDER_RIFLE = {
    "pelvis": ((-0.0035, -0.0795, 0.8883), (-0.1691, 0.9555, 0.242), (0.1048, -0.2267, 0.9683)),
    "spine3": ((-0.0202, -0.1256, 1.2128), (-0.0497, 0.9819, -0.1824), (-0.1184, 0.1756, 0.9773)),
    "weapon": ((0.437, -0.3135, 1.485), (-0.9029, -0.1761, -0.3922), (-0.4081, 0.064, 0.9107)),
}
