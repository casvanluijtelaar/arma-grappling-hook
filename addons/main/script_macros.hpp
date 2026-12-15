// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CBA's common macros, and the mod's own. Every addon's script_component.hpp includes this file.
#include "\x\cba\addons\main\script_macros_common.hpp"
#include "\x\cba\addons\xeh\script_xeh.hpp"

// A function of the contract, spec/07-tech-stack.md section 6.5: agh_fnc_<name>.
#define AFUNC(var1) TRIPLES(PREFIX,fnc,var1)
#define QAFUNC(var1) QUOTE(AFUNC(var1))

// A CfgFunctions entry whose file is functions\fn_<file>.sqf of the addon. The file name is written out in
// lower case (PLAT-02), because the engine would build it from the class name's case.
#define AGH_CFGFUNC(var1,file1) class var1 { file = QPATHTOF(functions\DOUBLES(fn,file1).sqf); }

// The CfgPatches entries every addon of the mod shares.
#define AGH_PATCH_COMMON \
    author = "arma-grappling-hook authors"; \
    requiredVersion = REQUIRED_VERSION; \
    version = VERSION; \
    versionStr = QUOTE(VERSION_STR); \
    versionAr[] = {VERSION_AR}

// The climber's feet run from the rope's bottom to this far below the anchor, where they hang at the top.
#define AGH_TOP_DROP 1.8
// The rope's line runs this far out from the lip, over the drop.
#define AGH_LINE_OUT 0.4
// The drawn rope (C4): the game's own rope segment model, AGH_ROPE_SEG long along its model z axis from its
// origin, one from each point of the rope to the next.
#define AGH_ROPE_MODEL "\A3\Data_F\proxies\Rope\rope.p3d"
#define AGH_ROPE_SEG 0.3
// Far off, a machine draws the rope with fewer, larger segments, so it shows as far as the wall it hangs on
// (ROPE-05, agh_fnc_ropeStride): the game stops drawing an object by how small it shows, which for a segment
// as it is happens about 20 m away, a feature or not. A segment spans AGH_ROPE_NEAR times its stride of
// points away from the camera, a power of two up to AGH_ROPE_STRIDE_MAX, scaled to span them.
#define AGH_ROPE_NEAR 15
#define AGH_ROPE_STRIDE_MAX 64
// A held rope is drawn through the holder's hands: this far in front of the holder's feet, the unit's
// origin, and this far above them. The climbing pose (laddercivilstatic) draws the hands, and the feet,
// 0.48 m to 0.51 m in front of the origin; the front of the climber's body is taken this far in front of
// it, with a margin for the pose's sway (CLB-14, US-072).
#define AGH_ROPE_HANDS_OUT 0.55
#define AGH_ROPE_HANDS_UP 1.6
// The climber swings about this point, this far out over the drop from the anchor on the lip (CLB-14): 1 cm
// beyond the keep-out of 0.3 m, so that hanging below a face flush with the lip the front of the climber's
// body, the hands' line, rests 0.3 m off it as US-072 promises, at the top, on getting on and after a push off
// alike, and a push off comes back to rest against the keep-out with no swing back out. The keep-out does not
// push a body out of the distance it is already in, so a rest point nearer the face would leave the body
// there. A rider of the grapple gun's line hangs at the anchor below the same point (GUN-02).
#define AGH_SWING_OUT 0.31
