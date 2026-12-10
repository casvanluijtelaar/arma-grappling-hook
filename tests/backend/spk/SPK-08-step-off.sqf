// @check SPK-08 A climber steps off the rope onto a ledge beside it, and is refused under a low overhang
// @tags backend backend-m02 SPK-08 CLB-15 CLB-08 US-071
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-08's step off (CLB-15) on a ledge beside the rope: beside the stack of seven containers (docs/testing.md)
// stand three more, turned to run out from the stack's face 1 m to the west of the rope, so their top, 7.8 m
// up, is a ledge to the climber's left. p1 hangs with their feet 0.3 m above the ledge, walks the wall left
// until the ledge's side stops them, and climb over is offered in the scroll menu while the look finds the
// ledge. Under a HESCO barrier hung 0.8 m above the ledge, lower than the room height, the climb over is refused
// with noRoom and p1 stays on the rope. Without it, climb over steps p1 off onto the ledge, crouched, holding
// the rifle, and the rope is free.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

private _x0 = 1000;
private _y0 = 1040;
private _first = ["Land_Cargo20_military_green_F", [_x0 - 4.3, _y0 - 4.3, getTerrainHeightASL [_x0 - 4.3, _y0 - 4.3]], 90] call skd_fnc_create;
_first enableSimulationGlobal false;
private _base = getPosASL _first;
private _bb = boundingBoxReal _first;
private _h = ((_bb select 1) select 2) - ((_bb select 0) select 2);
for "_i" from 1 to 2 do {
    private _c = ["Land_Cargo20_military_green_F", _base vectorAdd [0, 0, _i * _h], 90] call skd_fnc_create;
    _c enableSimulationGlobal false;
    _c setPosASL (_base vectorAdd [0, 0, _i * _h]);
};
private _hit = lineIntersectsSurfaces [[_x0 - 4.3, _y0 - 4.3, (_base select 2) + 20], [_x0 - 4.3, _y0 - 4.3, _base select 2], objNull, objNull, true, 1, "GEOM", "VIEW"];
private _ledgeZ = ((_hit select 0) select 0) select 2;
["the ledge's top", [_ledgeZ, (_bb select 0), (_bb select 1)]] call skd_fnc_evidence;
["p1", {
    params ["_x0", "_y0", "_z"];
    private _hit = lineIntersectsSurfaces [[_x0 - 4.3, _y0 - 4.3, _z + 5], [_x0 - 4.3, _y0 - 4.3, _z - 1], objNull, objNull, true, 1, "GEOM", "VIEW"];
    _hit isNotEqualTo [] && { abs ((((_hit select 0) select 0) select 2) - _z) < 0.05 }
}, "p1 has the ledge", 20, [_x0, _y0, _ledgeZ]] call skd_fnc_waitUntil;

["p1 hangs with its feet 0.3 m above the ledge and walks the wall left until the ledge stops it; climb over is offered", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_ledgeZ"];
        private _s = call skd_lib_backend_swing;
        private _lib = call skd_lib_backend_rope;
        if !([_u, _a] call (_s get "getOn")) exitWith { ["not on"] };
        private _top = (agh_climb_hold get "top") select 2;
        [_u, _top - (_ledgeZ + 0.3 + 1.6)] call (_s get "toLen");
        [_u, "left"] call agh_fnc_setSideInput;
        private _g = time;
        private _t = diag_tickTime;
        waitUntil { (agh_climb_hold get "stepTop") || { time - _g > 10 } || { diag_tickTime - _t > 30 } };
        [_u, "none"] call agh_fnc_setSideInput;
        [agh_climb_hold get "stepTop", [_u, "Climb over"] call (_lib get "offered"), (((getPosASL _u) select 2) - _ledgeZ) call (_s get "r"), (time - _g) call (_s get "r")]
    }, [_p1, _a, _ledgeZ], 120] call skd_fnc_on;
    ["the look", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "the climber's machine finds the ledge in reach"] call skd_fnc_expect;
    [_r select 1, "==", true, "climb over is offered in the scroll menu"] call skd_fnc_expect;
}] call skd_fnc_step;

["under a HESCO barrier 0.8 m above the ledge, climb over is refused with noRoom and p1 stays on the rope", {
    // The overhang is a HESCO barrier, solid and 1.4 m thick, so that its top is out of the reach to step
    // off and only its underside, 0.8 m above the ledge, lies over the ledge's lip beside the climber; a
    // container is hollow, and its floor would be a top of its own within the reach. Its underside is set
    // by a ray, as a model's position is not its bottom.
    private _ox = (_x0 - 4.3) + 1.24 - 0.77;
    private _oy = (["p1", { (getPosASL (_this select 0)) select 1 }, [_p1]] call skd_fnc_on);
    private _roof = ["Land_HBarrier_5_F", [_ox, _oy, _ledgeZ + 1.5], 90] call skd_fnc_create;
    _roof enableSimulationGlobal false;
    _roof setPosASL [_ox, _oy, _ledgeZ + 1.5];
    private _under = lineIntersectsSurfaces [[_ox, _oy, _ledgeZ + 0.1], [_ox, _oy, _ledgeZ + 4], objNull, objNull, true, 1, "GEOM", "VIEW"];
    _roof setPosASL ((getPosASL _roof) vectorAdd [0, 0, (_ledgeZ + 0.8) - ((((_under select 0) select 0)) select 2)]);
    ["p1", {
        params ["_px", "_py", "_z"];
        private _hit = lineIntersectsSurfaces [[_px, _py, _z + 0.2], [_px, _py, _z + 3], objNull, objNull, true, 1, "GEOM", "VIEW"];
        _hit isNotEqualTo [] && { abs ((((_hit select 0) select 0) select 2) - (_z + 0.8)) < 0.05 }
    }, "p1 has the overhang 0.8 m above the ledge", 20, [_ox, _oy, _ledgeZ]] call skd_fnc_waitUntil;
    ["p1", "agh_refused"] call skd_fnc_record;
    private _look = ["server", {
        params ["_u"];
        private _f = [_u] call agh_fnc_findStepTop;
        [_f, getPosASL _u, if (_f select 0) then { [_f select 1, _f select 2, _u] call agh_fnc_roomCheck } else { [] }]
    }, [_p1]] call skd_fnc_on;
    ["the server's look and room check under the overhang", _look] call skd_fnc_evidence;
    ["p1", { [_this select 0] call agh_fnc_climbOver; true }, [_p1]] call skd_fnc_on;
    private _args = ["p1", "agh_refused", 10] call skd_fnc_waitEvent;
    [_args, "==", [_p1, "noRoom"], "the climb over is refused with noRoom"] call skd_fnc_expect;
    [_a getVariable ["agh_holder", objNull], "==", _p1, "p1 still holds the rope"] call skd_fnc_expect;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) in ["HOLDING", "MOVING_SIDEWAYS"] }, "p1 stays on the rope", 5, [_p1]] call skd_fnc_waitUntil;
    deleteVehicle _roof;
    ["p1", { params ["_px", "_py", "_z"]; private _hit = lineIntersectsSurfaces [[_px, _py, _z + 0.2], [_px, _py, _z + 3], objNull, objNull, true, 1, "GEOM", "VIEW"]; _hit isEqualTo [] }, "the overhang is gone on p1", 20, [_ox, _oy, _ledgeZ]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["climb over steps p1 off onto the ledge, crouched, holding its weapon; the rope is free", {
    private _weapon = ["p1", { currentWeapon (_this select 0) }, [_p1]] call skd_fnc_on;
    ["p1", { [_this select 0, "Climb over"] call (call skd_lib_backend_rope get "offered") }, "climb over is offered", 10, [_p1]] call skd_fnc_waitUntil;
    // What the room check's rays meet above the lip the server finds, as evidence of a refusal.
    private _room = ["server", {
        params ["_u"];
        private _f = [_u] call agh_fnc_findStepTop;
        if !(_f select 0) exitWith { [_f, []] };
        _f params ["", "_lip", "_in"];
        private _d = [sin _in, cos _in, 0];
        private _s = [cos _in, -(sin _in), 0];
        private _hits = [];
        {
            private _off = _s vectorMultiply _x;
            {
                private _p = (_lip vectorAdd _off) vectorAdd [0, 0, _x];
                private _h = lineIntersectsSurfaces [_p vectorAdd (_d vectorMultiply -0.1), _p vectorAdd (_d vectorMultiply agh_roomDepth), _u, objNull, true, 1, "GEOM", "VIEW"];
                if (_h isNotEqualTo []) then { _hits pushBack ["across", _x, (_h select 0) select 0, typeOf ((_h select 0) select 2), (getModelInfo ((_h select 0) select 2)) select 0] };
            } forEach [0.15, agh_roomHeight / 2, agh_roomHeight];
            {
                private _p = (_lip vectorAdd _off) vectorAdd (_d vectorMultiply _x);
                private _h = lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.15], _p vectorAdd [0, 0, agh_roomHeight], _u, objNull, true, 1, "GEOM", "VIEW"];
                if (_h isNotEqualTo []) then { _hits pushBack ["up", _x, (_h select 0) select 0, typeOf ((_h select 0) select 2), (getModelInfo ((_h select 0) select 2)) select 0] };
            } forEach [0.1, agh_roomDepth];
        } forEach [-agh_roomWidth / 2, 0, agh_roomWidth / 2];
        [_f, _hits]
    }, [_p1]] call skd_fnc_on;
    ["the server's look and what the room check's rays meet", _room] call skd_fnc_evidence;
    ["p1", { [_this select 0] call agh_fnc_climbOver; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "CLIMBING_OVER" }, "p1 is CLIMBING_OVER", 5, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "the climb over ends", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { stance (_this select 0) isEqualTo "CROUCH" }, "p1 ends crouched", 5, [_p1]] call skd_fnc_waitUntil;
    private _end = ["p1", { [getPosASL (_this select 0), currentWeapon (_this select 0)] }, [_p1]] call skd_fnc_on;
    ["where p1 ends", _end] call skd_fnc_evidence;
    [abs (((_end select 0) select 2) - _ledgeZ), "<", 0.2, "p1 is on the ledge"] call skd_fnc_expect;
    [_end select 1, "==", _weapon, "p1 holds the weapon it held on the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 retrieves the rope from the top", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
