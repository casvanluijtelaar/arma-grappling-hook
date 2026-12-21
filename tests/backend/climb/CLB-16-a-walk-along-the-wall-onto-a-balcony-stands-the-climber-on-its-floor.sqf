// @check CLB-16 A climber who walks the wall onto a balcony beside them at the sideways speed stands on its floor off the rope, and does not sink into it
// @tags backend backend-m17 backend-climb CLB-16 CLB-11 US-080
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-16, CLB-11 and US-080 criterion 1 (docs/climbing.md, "Ground under the feet"). A balcony: a container against the
// stack's south face, its top 8 m up, its west end 0.6 m east of the rope from lip A. p1, with the kit it starts with,
// gets on the long rope, climbs down until their feet are 0.02 m above the balcony's top and hangs at rest, then walks
// the wall east at the sideways speed slowed by load (CLB-04). Within 8 s they are off the rope, OFF, standing; for 2 s
// after, their feet stay within 0.1 m of the balcony's top and they move less than 0.15 m.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
private _faceY = 1040 - 1.24;
private _bx = (_onTop select 0) + 3.6;
private _balcony = ["Land_Cargo20_military_green_F", [_bx, _faceY - 1.3, _ground + 5.4], 0] call skd_fnc_create;
_balcony enableSimulationGlobal false;
_balcony setPosASL [_bx, _faceY - 1.3, _ground + 5.4];
["p1", { !isNull (_this select 0) && { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 0.5 } }, "p1 has the balcony", 20, [_balcony, [_bx, _faceY - 1.3]]] call skd_fnc_waitUntil;
private _topB = ([[_bx, _faceY - 1.5], _ground + 20] call (bk_throw get "topAt")) param [2, -1];
["the balcony's top", _topB] call skd_fnc_evidence;
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");

["p1 walks the wall onto the balcony and stands on its floor, off the rope", {
    private _r = ["p1", {
        params ["_u", "_a", "_topB"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [false] };
        private _lip = getPosASL _a;
        [_u, (_lip select 2) - (_topB + 0.02) - 1, 1.5] call (_s get "toLen");
        if (isNil "agh_climb_hold") exitWith { [false] };
        _u setStamina 60;
        private _t = diag_tickTime;
        waitUntil { (agh_climb_hold getOrDefault ["atRest", false]) || { diag_tickTime - _t > 15 } };
        [_u, "right"] call agh_fnc_setSideInput;
        _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { diag_tickTime - _t > 8 } };
        if (!isNil "agh_climb_hold") then { [_u, "none"] call agh_fnc_setSideInput };
        private _off = [_u getVariable ["agh_climbState", ""], stance _u, round (load _u * 1000) / 1000, round ((((getPosASL _u) select 2) - _topB) * 1000) / 1000];
        private _p0 = getPosASL _u;
        private _low = 9;
        private _moved = 0;
        _t = diag_tickTime;
        waitUntil {
            _low = _low min (((getPosASL _u) select 2) - _topB);
            _moved = _moved max ((getPosASL _u) distance _p0);
            diag_tickTime - _t > 2
        };
        [true, _off, round (_low * 1000) / 1000, round (_moved * 1000) / 1000, round ((((getPosASL _u) select 2) - _topB) * 1000) / 1000]
    }, [_p1, _a, _topB], 120] call skd_fnc_on;
    ["got on, [state, stance, load, feet above the top] when off, the lowest feet above the top over 2 s, the most moved, the feet then", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "p1 gets on and climbs down"] call skd_fnc_expect;
    [(_r select 1) select [0, 2], "==", ["OFF", "STAND"], "p1 stands off the rope"] call skd_fnc_expect;
    [abs (_r select 2), "<=", 0.1, "p1's feet stay on the balcony's floor"] call skd_fnc_expect;
    [_r select 3, "<", 0.15, "p1 stands steady"] call skd_fnc_expect;
}] call skd_fnc_step;
