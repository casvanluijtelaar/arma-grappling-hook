// @check CTL-02 The scroll menu of a player on a rope offers its actions while they apply, and each does what its key does
// @tags backend backend-m02 backend-climb CTL-02 CLB-11 CLB-12 US-014 US-066 US-067
// @setups sp-cba sp-cba-ace
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CTL-02 on the long rope down the stack of seven containers (docs/testing.md), each action chosen with
// skd_fnc_useAction as the player's own choice: at the top, climb over is offered and climb up, move left,
// move right and push off are not; climb down moves 1 m; climb up moves 1 m; move right walks the wall 1 m or
// until gravity holds p1, then lets p1 swing back; push off swings p1 out and back; slide slides p1 to the
// ground. Off the rope none of them is offered.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _titles = ["Climb over", "Climb up the rope", "Climb down the rope", "Slide down the rope", "Move left along the wall", "Move right along the wall", "Push off the wall"];
private _offered = {
    ["p1", { params ["_u", "_titles"]; private _o = call skd_lib_backend_rope get "offered"; _titles select { [_u, _x] call _o } }, [_p1, _titles]] call skd_fnc_on
};

["off the rope none is offered; at the top, climb over, climb down and slide are", {
    [call _offered, "==", [], "off the rope no climb action is offered"] call skd_fnc_expect;
    ["p1", { [_this select 0, _this select 1] call (call skd_lib_backend_swing get "getOn") }, [_p1, _a], 30] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "AT_TOP" }, "p1 is AT_TOP", 10, [_p1]] call skd_fnc_waitUntil;
    [call _offered, "==", ["Climb over", "Climb down the rope", "Slide down the rope"], "at the top: climb over, climb down, slide"] call skd_fnc_expect;
}] call skd_fnc_step;

["climb down and climb up in the menu each move 1 m", {
    private _l0 = ["p1", { agh_climb_hold get "len" }] call skd_fnc_on;
    ["p1", _p1, "Climb down the rope"] call skd_fnc_useAction;
    ["p1", { (agh_climb_hold get "input") isEqualTo "none" && { (agh_climb_hold get "len") > (_this select 0) + 0.5 } }, "the climb down ends", 15, [_l0]] call skd_fnc_waitUntil;
    private _l1 = ["p1", { agh_climb_hold get "len" }] call skd_fnc_on;
    [_l1 - _l0, "~=", [1, 0.1], "climb down moved 1 m"] call skd_fnc_expect;
    ["p1", { _this call (call skd_lib_backend_swing get "toLen") }, [_p1, 6], 60] call skd_fnc_on;
    private _l2 = ["p1", { agh_climb_hold get "len" }] call skd_fnc_on;
    ["p1", _p1, "Climb up the rope"] call skd_fnc_useAction;
    ["p1", { (agh_climb_hold get "input") isEqualTo "none" && { (agh_climb_hold get "len") < (_this select 0) - 0.5 } }, "the climb up ends", 15, [_l2]] call skd_fnc_waitUntil;
    private _l3 = ["p1", { agh_climb_hold get "len" }] call skd_fnc_on;
    [_l2 - _l3, "~=", [1, 0.1], "climb up moved 1 m"] call skd_fnc_expect;
}] call skd_fnc_step;

["on the face, move left, move right and push off are offered; move right walks the wall, then p1 swings back", {
    ["p1", { (agh_climb_hold get "wall") >= 0 }, "p1 finds the face within the wall reach", 5] call skd_fnc_waitUntil;
    private _o = call _offered;
    {
        [_x in _o, "==", true, format ["%1 is offered", _x]] call skd_fnc_expect;
    } forEach ["Move left along the wall", "Move right along the wall", "Push off the wall", "Climb up the rope", "Climb down the rope", "Slide down the rope"];
    ["p1", { bk_menuH0 = agh_climb_hold get "hands"; true }] call skd_fnc_on;
    ["p1", _p1, "Move right along the wall"] call skd_fnc_useAction;
    ["p1", { (agh_climb_hold get "menuSide") isNotEqualTo [] }, "the walk starts", 5] call skd_fnc_waitUntil;
    ["p1", { (agh_climb_hold get "menuSide") isEqualTo [] }, "the walk ends", 15] call skd_fnc_waitUntil;
    private _moved = ["p1", {
        private _out = agh_climb_hold get "out";
        ((agh_climb_hold get "hands") vectorDiff bk_menuH0) vectorDotProduct [-(_out select 1), _out select 0, 0]
    }] call skd_fnc_on;
    [_moved, ">", 0.5, "p1 walked right along the face"] call skd_fnc_expect;
    ["p1", { agh_climb_hold get "atRest" }, "p1 swings back and comes to rest", 25] call skd_fnc_waitUntil;
    private _back = ["p1", { (agh_climb_hold get "hands") distance2D bk_menuH0 }] call skd_fnc_on;
    [_back, "<", 0.1, "p1 rests straight below the top again"] call skd_fnc_expect;
}] call skd_fnc_step;

["push off in the menu swings p1 out and back", {
    ["p1", _p1, "Push off the wall"] call skd_fnc_useAction;
    ["p1", { agh_climb_hold get "pushing" }, "p1 pushes off", 5] call skd_fnc_waitUntil;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "PUSHING_OFF" }, "the climb state is PUSHING_OFF", 5, [_p1]] call skd_fnc_waitUntil;
    ["p1", { !(agh_climb_hold get "pushing") }, "p1 is back on the face", 10] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["slide in the menu slides p1 to the ground", {
    ["p1", _p1, "Slide down the rope"] call skd_fnc_useAction;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "p1 reaches the ground", 20, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    [call _offered, "==", [], "off the rope no climb action is offered"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
