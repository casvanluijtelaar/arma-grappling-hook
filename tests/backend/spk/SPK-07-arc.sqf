// @check SPK-07 The flight arc rebuilt from the origin and the first contact, within 0.25 m of the recorded flight of throws and shots
// @tags backend backend-m14 backend-rope SPK-07 ROPE-10 THR-02 GUN-06
// @setups sp-cba dedicated-hc-cba
// @timeout 600

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-07 step 3 (plan/implementation-plan.md, section 4). p1 throws hooks and fires them at a stack of containers and
// at open ground, near and far, on arcs from flat to steep; its machine keeps each flight's path a frame at a time,
// and the server rebuilds the arc from what a landing report carries: the origin, the touched point and the arrival.

call skd_lib_backend_lay;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
private _s = call (bk_throw get "stack");
private _u = ["p1"] call skd_fnc_player;
private _x0 = _s get "x0";
private _y = _s get "southY";
private _g = _s get "ground";
private _top = _s get "topZ";
private _rows = [];
private _take = {
    params ["_what", "_n"];
    ["p1", { (bk_flight select 2) isNotEqualTo [] }, "the hook has touched something", 15] call skd_fnc_waitUntil;
    private _f = ["p1", { bk_flight }] call skd_fnc_on;
    ([_f] call (bk_lay get "arcOff")) params ["_off", "_where", "_count", "_span", "_arc"];
    _rows pushBack [_what, _n, _off, _where, _count, _span, _arc, vectorMagnitude (_f select 4)];
};
["throws", {
    {
        _x params ["_back", "_target", "_angle"];
        [[_x0, _y - _back, _g], 0] call (bk_throw get "stand");
        ["p1", { [_this select 0] call (call skd_lib_backend_lay get "record"); true }, [_u]] call skd_fnc_on;
        ["p1", { _this call (call skd_lib_backend_throw get "throw"); true }, [_u, "agh_hook_long", _target, _angle]] call skd_fnc_on;
        ["throw", _forEachIndex] call _take;
    } forEach [
        [5, [_x0, _y + 0.5, _top], 45], [8, [_x0, _y + 0.5, _top], 30], [12, [_x0, _y + 1, _top], 45], [8, [_x0, _y, _top - 0.3], -15],
        [12, [_x0, _y, _top - 1.5], 0], [14, [_x0 + 1, _y + 1, _top], 60], [20, [_x0 + 2, _y - 6, _g], 30], [15, [_x0 - 3, _y - 3, _g], 60], [10, [], 0], [15, [], 0]
    ];
}] call skd_fnc_step;
["shots", {
    {
        _x params ["_back", "_target"];
        [[_x0, _y - _back, _g], 0] call (bk_throw get "stand");
        private _armed = ["p1", { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm") }, [_u]] call skd_fnc_on;
        [_armed, "==", true, "the gun holds a hook"] call skd_fnc_expect;
        ["p1", { [_this select 0] call (call skd_lib_backend_lay get "record"); true }, [_u]] call skd_fnc_on;
        ["p1", { _this call (call skd_lib_backend_gun get "fire"); true }, [_u, _target]] call skd_fnc_on;
        ["shot", _forEachIndex] call _take;
    } forEach [
        [8, [_x0, _y, _top - 0.3]], [15, [_x0, _y, _top - 0.3]], [25, [_x0, _y, _top - 0.3]], [28, [_x0, _y, _top - 1.5]], [25, [_x0 + 1, _y + 1, _top]], [15, []], [28, []]
    ];
}] call skd_fnc_step;
["every arc within 0.25 m of its flight", {
    ["what, which, worst distance m, that far along, points, length of the throw, the arc, speed at the touch", _rows] call skd_fnc_evidence;
    [count _rows, "==", 17, "every flight was recorded"] call skd_fnc_expect;
    [_rows select { (_x select 4) < 3 }, "==", [], "every flight has points to compare"] call skd_fnc_expect;
    [_rows select { (_x select 2) > 0.25 }, "==", [], "no point of a flight more than 0.25 m from the arc"] call skd_fnc_expect;
}] call skd_fnc_step;
