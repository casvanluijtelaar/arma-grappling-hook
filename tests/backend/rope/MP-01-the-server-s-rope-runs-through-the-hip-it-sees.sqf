// @check MP-01 The server's rope, [anchor] call agh_fnc_ropePose, runs through the hip the server sees, out at the side after a walk along the wall
// @tags backend backend-m06 backend-rope MP-01 CLB-11 C4 M06-003
// @setups sp-cba dedicated-hc-cba
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// MP-01 and the contract's server's rope (spec/07-tech-stack.md, section 6.5), finding M06-003. p1 gets on the long
// rope A, climbs to 6 m of rope above the hip, and walks the wall to the right for 4 s. Out at the side, the server's
// [anchor] call agh_fnc_ropePose, the hip left out, is the pose through the hip the server sees,
// [anchor, [anchor] call agh_fnc_ropeHands] call agh_fnc_ropePose, and every point p1 draws, read in the same second,
// lies within 1 m of it; [anchor, []] still poses the rope with nobody on it, straight down from the lip.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from below and climbs to 6 m above the hip", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 6] call (_s get "toLen")
    }, [_p1, _a], 120] call skd_fnc_on;
    [_len, "~=", [6, 0.1], "p1 hangs with 6 m of rope above the hip"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 walks the wall to the right: the server's rope runs through the hip out at the side", {
    ["p1", {
        params ["_u"];
        [_u, "right"] call agh_fnc_setSideInput;
        [4] call (call skd_lib_backend_swing get "waitGame");
        true
    }, [_p1], 30] call skd_fnc_on;
    private _srv = ["server", {
        params ["_a"];
        private _hip = [_a] call agh_fnc_ropeHands;
        private _line = [_a] call agh_fnc_ropeLine;
        [[_a] call agh_fnc_ropePose, [_a, _hip] call agh_fnc_ropePose, [_a, []] call agh_fnc_ropePose, _hip, _line select 0]
    }, [_a]] call skd_fnc_on;
    private _drawn = ["p1", { +((_this select 0) getVariable ["agh_ropeDrawn", []]) }, [_a]] call skd_fnc_on;
    ["p1", { [_this select 0, "none"] call agh_fnc_setSideInput; true }, [_p1]] call skd_fnc_on;
    _srv params ["_pose", "_withHip", "_none", "_hip", "_top"];
    private _apart = bk_rope get "apart";
    private _r = [
        [_pose, _withHip] call _apart,
        [_drawn, _pose] call _apart,
        [_none, _pose] call _apart,
        if (_hip isEqualTo []) then { -1 } else { _hip distance2D _top }
    ];
    ["[server's [anchor] pose from its pose through ropeHands, p1's drawn rope from it, the pose with no hip from it, the hip out from the line's top m]", _r apply { round (_x * 100) / 100 }] call skd_fnc_evidence;
    [_r select 3, ">", 1.5, "p1 walked out to the side"] call skd_fnc_expect;
    [_r select 0, "<", 0.01, "the server's rope runs through the hip the server sees"] call skd_fnc_expect;
    [_r select 1, "<=", 1, "every point p1 draws lies within 1 m of the server's rope (MP-01)"] call skd_fnc_expect;
    [_r select 2, ">", 1, "the pose with no hip hangs straight from the lip"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 slides to the ground and retrieves the rope from the top", {
    ["p1", { [_this select 0, "slide"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "p1 reaches the ground", 30, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
