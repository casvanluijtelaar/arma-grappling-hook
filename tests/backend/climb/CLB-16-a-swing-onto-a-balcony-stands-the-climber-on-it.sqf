// @check CLB-16 A climber whose swing puts a balcony under their feet stands on it, still tied at the rope they had above the hip, held back by it, and gets on again at its edge
// @tags backend backend-m17 backend-climb CLB-16 GUN-02 GUN-05
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-16 (docs/climbing.md, "Ground under the feet"). A balcony: a container against the stack's south face, its
// top 8 m up, its west end 1 m east of the rope from lip A, so the rope's foot is the ground beside it. p1 places
// the long hook at lip A, gets on, climbs down until their feet are 0.03 m above the balcony's top, and is swung
// east at 2.5 m/s: their feet come down on the balcony and they stand on it, ON_FOOT, standing, the server's
// anchor agh_onFoot true and p1 its holder, at the length they had above the hip or the distance from the top
// to the hip, whichever is longer. Walked east 3 m, the hip stays within that length plus 0.1 m of the rope's
// top. Back at the balcony's edge by the rope, climb down gets them on the rope again.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
private _faceY = 1040 - 1.24;
private _bx = (_onTop select 0) + 4;
private _balcony = ["Land_Cargo20_military_green_F", [_bx, _faceY - 1.3, _ground + 5.4], 0] call skd_fnc_create;
_balcony enableSimulationGlobal false;
_balcony setPosASL [_bx, _faceY - 1.3, _ground + 5.4];
["p1", { !isNull (_this select 0) && { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 0.5 } }, "p1 has the balcony", 20, [_balcony, [_bx, _faceY - 1.3]]] call skd_fnc_waitUntil;
private _topB = ([[_bx, _faceY - 1.5], _ground + 20] call (bk_throw get "topAt")) param [2, -1];
["the balcony's top", _topB] call skd_fnc_evidence;
[_topB - _ground, ">", 6, "the balcony's top is well above the ground"] call skd_fnc_expect;
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");

["p1 swings onto the balcony and stands on it, still tied", {
    private _r = ["p1", {
        params ["_u", "_a", "_topB"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [false] };
        private _lip = getPosASL _a;
        [_u, (_lip select 2) - (_topB + 0.03) - 1, 1.5] call (_s get "toLen");
        if (isNil "agh_climb_hold") exitWith { [false] };
        private _len = agh_climb_hold get "len";
        agh_climb_hold set ["vel", [2.5, 0, 0]];
        agh_climb_hold set ["atRest", false];
        private _t = diag_tickTime;
        waitUntil { (_u getVariable ["agh_climbState", ""]) isEqualTo "ON_FOOT" || { diag_tickTime - _t > 8 } || { isNil "agh_climb_hold" && { isNil "agh_foot_hold" } } };
        [true, _len, _u getVariable ["agh_climbState", ""], if (isNil "agh_foot_hold") then { -1 } else { agh_foot_hold get "len" }, (getPosASL _u) apply { round (_x * 100) / 100 }, stance _u]
    }, [_p1, _a, _topB], 120] call skd_fnc_on;
    ["got on, the length before the swing, the climb state, the length on foot, where p1 is, the stance", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "p1 gets on and climbs down"] call skd_fnc_expect;
    [_r select 2, "==", "ON_FOOT", "p1 goes onto their feet on the balcony"] call skd_fnc_expect;
    [abs (((_r select 4) select 2) - _topB), "<", 0.2, "p1 stands on the balcony's top"] call skd_fnc_expect;
    [_r select 5, "==", "STAND", "standing, with room for it"] call skd_fnc_expect;
    [_r select 3, ">=", (_r select 1) - 0.01, "tied at the length they had above the hip, at least"] call skd_fnc_expect;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) && { (_this select 0) getVariable ["agh_onFoot", false] } }, "the server has p1 the holder on foot", 5, [_a, _p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["walked east along the balcony, p1 is held back at the length", {
    private _r = ["p1", {
        params ["_u", "_a"];
        private _top = (getPosASL _a) vectorAdd ([sin (_a getVariable ["agh_facing", 0]), cos (_a getVariable ["agh_facing", 0]), 0] vectorMultiply 0.71);
        private _len = agh_foot_hold get "len";
        private _max = 0;
        private _t = diag_tickTime;
        waitUntil {
            _u setVelocity [1, 0, (velocity _u) select 2];
            _max = _max max (((getPosASL _u) vectorAdd [0, 0, 1]) distance _top);
            diag_tickTime - _t > 3 || { isNil "agh_foot_hold" }
        };
        [_len, _max, !isNil "agh_foot_hold"]
    }, [_p1, _a], 30] call skd_fnc_on;
    ["the length, the hip's furthest from the top, still held", _r] call skd_fnc_evidence;
    [_r select 2, "==", true, "p1 still holds the rope on foot"] call skd_fnc_expect;
    [_r select 1, "<=", (_r select 0) + 0.1, "the hip stays within the length plus 0.1 m of the top"] call skd_fnc_expect;
}] call skd_fnc_step;

["at the balcony's edge by the rope, climb down gets p1 on again", {
    private _edge = [(_onTop select 0) + 1.4, _faceY - 2.3, _topB];
    ["p1", _edge, 180] call skd_fnc_place;
    ["p1", { !isNil "agh_foot_hold" && { [_this select 0, agh_foot_hold get "anchor"] call agh_fnc_footAtWall } }, "p1 is at the wall: the balcony's edge toward the rope", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "down"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" }, "p1 is on the rope again", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "none"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;
