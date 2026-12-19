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
// origin, one from each point of the rope to the next, at its own size at every distance (ROPE-05).
#define AGH_ROPE_MODEL "\A3\Data_F\proxies\Rope\rope.p3d"
#define AGH_ROPE_SEG 0.3
// Within this of the player's view a held rope is drawn at its climber's hip in every frame it moves (PERF-02).
#define AGH_ROPE_NEAR 50
// A climber hangs from the rope by the hip, as from a harness: the rope is tied to them straight above the unit's
// origin, its feet when it stands, this far up. Every pose of the mod's on a rope puts the left hip there
// (tools/anim_poses.py, HIP_UP), so a turn of the unit is a turn round the rope and the drawn rope meets the hip
// whichever way the climber faces (ROPE-01, CLB-03, CLB-14).
#define AGH_HIP_UP 1.0
// The condition of an action offered to a holder on foot on their own machine (GUN-02, CLB-16): "Let go of the rope" and
// "Get on rope" (agh_fnc_addClimbActions, agh_fnc_addActions).
#define AGH_FOOT_COND "_this isEqualTo _target && {!isNil 'agh_foot_hold'} && {(agh_foot_hold get 'unit') isEqualTo _target}"
// The climber swings about this point, this far out over the drop from the anchor on the lip (CLB-14): 1 cm beyond
// the reach of the climber's body from the hip, 0.4 m, and the keep-out of 0.3 m together. So below a face flush
// with the lip the hip rests 0.71 m off it with the feet on the wall, at the top, on getting on and after a push
// off alike, and a push off comes back to rest against the keep-out with no swing back out. The keep-out does not
// push a body out of the distance it is already in, so a rest point nearer the face would leave the body there.
#define AGH_HANG_OUT 0.71
// The speed the grapple gun fires a hook at, m/s, whichever hook it holds (C9).
#define AGH_GUN_SPEED 80
// The model of the bare hook: the hook's own parts without the coil (ROPE-11, ROPE-05, THR-03).
#define AGH_BARE_HOOK_MODEL "\z\agh\addons\items\data\hook_bare.p3d"
// The bare hook with no geometry, drawn where nothing must meet it: in flight in front of its projectile, and on a
// rope's lip (ROPE-05, ROPE-11).
#define AGH_BARE_HOOK_DRAWN "\z\agh\addons\items\data\hook_bare_fly.p3d"
// The bare hook's crown, where its prongs meet, this far down its shank from the model's origin, m.
#define AGH_HOOK_CROWN 0.21
// The bare hook's eye, where the rope is tied, this far up its shank from the model's origin, m.
#define AGH_HOOK_EYE 0.17
