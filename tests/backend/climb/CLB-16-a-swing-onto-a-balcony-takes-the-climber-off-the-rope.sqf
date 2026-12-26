// @check CLB-16 A climber whose swing puts a balcony under their feet stands on it off the rope, as at the rope's foot, and the rope stays where it was
// @tags backend backend-m17 backend-climb CLB-16 CLB-07 US-080
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-16 (docs/climbing.md, "Ground under the feet"). A balcony: a container against the stack's south face, its
// top 8 m up, its west end 0.5 m east of the rope from lip A, so the rope's foot is the ground beside it. p1 places
// the long hook at lip A, gets on, climbs down until their feet are 0.03 m above the balcony's top, and is swung
// east at 3.5 m/s, past the feet's brake on the face (CLB-11): their feet come down on the balcony and they stand on it, OFF, standing, the hold over on their
// machine, and the server has the rope free, its anchor, length and bottom as before. Walked east 3 m along the
// balcony, beyond the length of rope they had above the hip, nothing holds them back and the rope stays free.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
private _faceY = 1040 - 1.24;
// Its west end 0.5 m east of the rope's line: a climber swung along the face rises on the swing as on any pendulum,
// about 0.07 m at 1.2 m out on this rope, and the feet stand on a top only within AGH_FEET_GROUND, 0.1 m, above it and
// once they are AGH_FOOT_SIDE onto it; with the end 1 m out, the feet rose past 0.1 m first in about half the swings.
private _bx = (_onTop select 0) + 3.5;
private _balcony = ["Land_Cargo20_military_green_F", [_bx, _faceY - 1.3, _ground + 5.4], 0] call skd_fnc_create;
_balcony enableSimulationGlobal false;
_balcony setPosASL [_bx, _faceY - 1.3, _ground + 5.4];
["p1", { !isNull (_this select 0) && { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 0.5 } }, "p1 has the balcony", 20, [_balcony, [_bx, _faceY - 1.3]]] call skd_fnc_waitUntil;
private _topB = ([[_bx, _faceY - 1.5], _ground + 20] call (bk_throw get "topAt")) param [2, -1];
["the balcony's top", _topB] call skd_fnc_evidence;
[_topB - _ground, ">", 6, "the balcony's top is well above the ground"] call skd_fnc_expect;
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");
private _before = ["server", { params ["_a"]; [getPosASL _a, _a getVariable "agh_length", _a getVariable "agh_bottomASL"] }, [_a]] call skd_fnc_on;

private _len = -1;
["p1 swings onto the balcony and stands on it, off the rope", {
    private _r = ["p1", {
        params ["_u", "_a", "_topB"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [false] };
        private _lip = getPosASL _a;
        [_u, (_lip select 2) - (_topB + 0.03) - 1, 1.5] call (_s get "toLen");
        if (isNil "agh_climb_hold") exitWith { [false] };
        private _len = agh_climb_hold get "len";
        agh_climb_hold set ["vel", [3.5, 0, 0]];
        agh_climb_hold set ["atRest", false];
        private _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { diag_tickTime - _t > 8 } };
        _t = diag_tickTime;
        waitUntil { vectorMagnitude velocity _u < 0.1 || { diag_tickTime - _t > 3 } };
        [true, _len, _u getVariable ["agh_climbState", ""], isNil "agh_climb_hold", (getPosASL _u) apply { round (_x * 100) / 100 }, stance _u, _u getVariable ["agh_onRope", objNull]]
    }, [_p1, _a, _topB], 120] call skd_fnc_on;
    ["got on, the length before the swing, the climb state, the hold over, where p1 is, the stance, agh_onRope", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "p1 gets on and climbs down"] call skd_fnc_expect;
    [_r select 3, "==", true, "the hold on the rope is over"] call skd_fnc_expect;
    [_r select 2, "==", "OFF", "p1 is off the rope, as at the rope's foot (CLB-07)"] call skd_fnc_expect;
    [abs (((_r select 4) select 2) - _topB), "<", 0.2, "p1 stands on the balcony's top"] call skd_fnc_expect;
    [_r select 5, "==", "STAND", "standing, with room for it"] call skd_fnc_expect;
    _len = _r select 1;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) && { isNull ((_this select 1) getVariable ["agh_onRope", objNull]) } }, "the server has the rope free and p1 on no rope", 5, [_a, _p1]] call skd_fnc_waitUntil;
    private _after = ["server", { params ["_a"]; [getPosASL _a, _a getVariable "agh_length", _a getVariable "agh_bottomASL"] }, [_a]] call skd_fnc_on;
    [_after, "==", _before, "the rope stays where it was: its anchor, length and bottom unchanged"] call skd_fnc_expect;
}] call skd_fnc_step;

["walked east along the balcony past the length, nothing holds p1 back", {
    private _r = ["p1", {
        params ["_u", "_a"];
        private _top = (getPosASL _a) vectorAdd ([sin (_a getVariable ["agh_facing", 0]), cos (_a getVariable ["agh_facing", 0]), 0] vectorMultiply 0.71);
        private _max = 0;
        private _states = [];
        private _t = diag_tickTime;
        waitUntil {
            _u setVelocity [1.5, 0, (velocity _u) select 2];
            _max = _max max (((getPosASL _u) vectorAdd [0, 0, 1]) distance _top);
            _states pushBackUnique (_u getVariable ["agh_climbState", ""]);
            diag_tickTime - _t > 3
        };
        [_max, _states, isNil "agh_climb_hold"]
    }, [_p1, _a], 30] call skd_fnc_on;
    ["the hip's furthest from the rope's top, the states seen, no hold", _r] call skd_fnc_evidence;
    [_r select 0, ">", _len + 0.5, "p1 walks on past the length they had above the hip"] call skd_fnc_expect;
    [[_r select 1, _r select 2], "==", [["OFF"], true], "p1 stays off the rope"] call skd_fnc_expect;
    [["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, [_a]] call skd_fnc_on, "==", true, "the rope stays free"] call skd_fnc_expect;
}] call skd_fnc_step;
