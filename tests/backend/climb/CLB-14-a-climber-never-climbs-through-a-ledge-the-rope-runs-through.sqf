// @check CLB-14 A climber never climbs through a ledge the rope runs through: sliding down onto it takes them off the rope onto it, and climbing up from below stops under it
// @tags backend backend-m17 backend-climb CLB-14 CLB-16 US-072 US-080
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-14 and CLB-16, the user's look at US-003 "the motor and the balcony" of 2026-12-20: a rope shot over a balcony
// runs through it, and a climber climbed up through it. A 1 m cube sticks out of the stack's face from 10 m to 11 m
// above the ground, below the long rope A, whose line runs through it. p1 gets on at the top and slides: its feet come
// down onto the cube, and it stands on it off the rope, OFF, the rope free on the server (CLB-16). p1 then gets on the
// rope at the ground below and climbs up for 25 s: it stays on the rope, the top of its head, 0.8 m above the
// hip, never goes above the cube's underside, and it comes to a stop below it. It then lets go, and retrieves the rope.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
// The face is the stack's south side; the cube stands 0.11 m out from it, its front 0.4 m out from where the climber
// hangs, 0.31 m out from the rope's line.
private _cube = ["Land_VR_Shape_01_cube_1m_F", [_onTop select 0, (_onTop select 1) - 1.21, _ground + 10], 0] call skd_fnc_create;
_cube enableSimulationGlobal false;
_cube setPosASL [_onTop select 0, (_onTop select 1) - 1.21, _ground + 10];
private _bb = [_cube modelToWorldWorld ((boundingBoxReal _cube) select 0), _cube modelToWorldWorld ((boundingBoxReal _cube) select 1)];
private _under = ((_bb select 0) select 2) min ((_bb select 1) select 2);
private _topC = ((_bb select 0) select 2) max ((_bb select 1) select 2);
["the cube's corners", _bb] call skd_fnc_evidence;
["p1", { !isNull (_this select 0) }, "p1 has the cube", 20, [_cube]] call skd_fnc_waitUntil;
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");

["the rope's line runs through the cube", {
    private _top = ([_a] call agh_fnc_ropeLine) select 0;
    private _y = _top select 1;
    ["the rope's top", _top] call skd_fnc_evidence;
    [(_y > ((_bb select 0) select 1) min ((_bb select 1) select 1)) && { _y < ((_bb select 0) select 1) max ((_bb select 1) select 1) }, "==", true, "the rope's line runs through the cube"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 gets on at the top and slides down onto the cube, where it stands off the rope", {
    ["p1", {
        params ["_u", "_a"];
        [_u, _a] call ((call skd_lib_backend_swing) get "getOn");
        [_u, "slide"] call agh_fnc_setClimbInput;
        true
    }, [_p1, _a], 60] call skd_fnc_on;
    ["p1", { isNil "agh_climb_hold" }, "the slide ends", 30, [_p1]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_u"];
        private _t = diag_tickTime;
        waitUntil { vectorMagnitude velocity _u < 0.1 || { diag_tickTime - _t > 3 } };
        [getPosASL _u, _u getVariable ["agh_climbState", ""]]
    }, [_p1], 10] call skd_fnc_on;
    ["p1's feet, the climb state", _r] call skd_fnc_evidence;
    [abs (((_r select 0) select 2) - _topC), "<", 0.15, "p1's feet are on the cube's top"] call skd_fnc_expect;
    [_r select 1, "==", "OFF", "p1 is off the rope (CLB-16)"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 5, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 gets on at the ground below and climbs up: it stops under the cube, on the rope", {
    private _b = _scene get "belowA";
    ["p1", [_b select 0, (_b select 1) + 0.3, _b select 2], 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands at the face's foot", 10] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_u", "_a"];
        if !([_u, _a] call ((call skd_lib_backend_swing) get "getOn")) exitWith { [false] };
        private _up = agh_speedUp;
        agh_speedUp = 1;
        [_u, "up"] call agh_fnc_setClimbInput;
        private _head = -1e9;
        private _lens = [];
        private _t = diag_tickTime;
        waitUntil {
            if (!isNil "agh_climb_hold") then {
                _head = _head max (((agh_climb_hold get "hang") select 2) + 0.8);
                _lens pushBack [diag_tickTime - _t, agh_climb_hold get "len"];
            };
            isNil "agh_climb_hold" || { diag_tickTime - _t > 25 }
        };
        agh_speedUp = _up;
        private _on = !isNil "agh_climb_hold";
        if (_on) then { [_u, "none"] call agh_fnc_setClimbInput };
        // How much the length above the hip still shortened over the last 3 s of the climb.
        private _late = _lens select { (_x select 0) >= 22 };
        private _still = if (_late isEqualTo []) then { -1 } else { ((_late select 0) select 1) - ((_late select -1) select 1) };
        [true, _on, _head, _still, if (_on) then { agh_climb_hold get "state" } else { "" }]
    }, [_p1, _a], 60] call skd_fnc_on;
    ["got on, still on the rope, the head's highest, how much the rope above the hip shortened over the last 3 s, the state", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "p1 gets on at the ground"] call skd_fnc_expect;
    [_r select 1, "==", true, "p1 stays on the rope"] call skd_fnc_expect;
    [_r select 2, "<=", _under + 0.05, "p1's head never goes up through the cube's underside (CLB-14)"] call skd_fnc_expect;
    [_r select 3, "<", 0.05, "p1's climb has stopped under the cube"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", {
        _this call (call skd_lib_backend_rope get "keepAlive");
        [_this select 0] call agh_fnc_letGo;
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", _onTop, 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
