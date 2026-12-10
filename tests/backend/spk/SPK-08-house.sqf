// @check SPK-08 A climber beside a house's balcony steps off onto it, and lets go mid-swing onto it and away from it
// @tags backend backend-m02 SPK-08 CLB-15 CLB-02 CLB-12 US-070 US-071
// @setups sp-cba
// @timeout 400

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-08's house (plan/implementation-plan.md): Land_i_House_Big_02_V1_F, whose north balcony has a floor
// 3.59 m up behind a parapet whose top is 4.52 m up and whose outer face stands 7.09 m north of the house's
// position, the balcony door (door_6) at its west end. The house stands turned east beside the stack of
// seven containers (docs/testing.md), so that its balcony's parapet runs north to south 1 m to the west of
// the rope down the stack's south face, its north end just short of the stack. p1 hangs with its feet 0.3 m
// above the parapet's top: walking the wall left, the look finds the balcony, and climb over steps p1 off
// onto it, crouched, with the rope free. Then, with the feet 1 m above the parapet's top, p1 pushes off to
// the left toward the balcony and lets go once the feet are over it: p1 lands on the balcony's floor. A push
// off straight out, let go at its furthest, lands p1 on the ground, whole.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _ropeX = (_scene get "onTopA") select 0;
private _faceY = 1040 - 1.24;
private _ground = _scene get "ground";

// The parapet's outer face 1 m west of the rope's line; the balcony's north end 0.1 m short of the face.
private _hx = (_ropeX - 1) - 7.09;
private _hy = (_faceY - 0.1) - 3.99;
private _house = ["Land_i_House_Big_02_V1_F", [_hx, _hy, getTerrainHeightASL [_hx, _hy]], 90] call skd_fnc_create;
_house enableSimulationGlobal false;
private _o = getPosASL _house;
private _topHit = lineIntersectsSurfaces [[_ropeX - 1.05, _faceY - 1.5, (_o select 2) + 8], [_ropeX - 1.05, _faceY - 1.5, _o select 2], objNull, objNull, true, 1, "GEOM", "VIEW"];
private _parapetZ = if (_topHit isEqualTo []) then { -1 } else { ((_topHit select 0) select 0) select 2 };
private _floorHit = lineIntersectsSurfaces [[_ropeX - 2, _faceY - 1.5, (_o select 2) + 5.2], [_ropeX - 2, _faceY - 1.5, _o select 2], objNull, objNull, true, 1, "GEOM", "VIEW"];
private _floorZ = if (_floorHit isEqualTo []) then { -1 } else { ((_floorHit select 0) select 0) select 2 };
["the house: position, the parapet's top and the balcony's floor", [_o, _parapetZ, _floorZ]] call skd_fnc_evidence;
[_parapetZ - (_o select 2), "~=", [4.52, 0.1], "the parapet's top stands 4.52 m up"] call skd_fnc_expect;
[_floorZ - (_o select 2), "~=", [3.59, 0.1], "the balcony's floor lies 3.59 m up"] call skd_fnc_expect;
["p1", {
    params ["_px", "_py", "_z"];
    private _hit = lineIntersectsSurfaces [[_px, _py, _z + 3], [_px, _py, _z - 1], objNull, objNull, true, 1, "GEOM", "VIEW"];
    _hit isNotEqualTo [] && { abs ((((_hit select 0) select 0) select 2) - _z) < 0.05 }
}, "p1 has the house", 30, [_ropeX - 1.05, _faceY - 1.5, _parapetZ]] call skd_fnc_waitUntil;

// [feet above the parapet] call _hang (body): p1 gets on from below and hangs with its feet that high.
private _hang = {
    params ["_above"];
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_z"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { false };
        [_u, ((agh_climb_hold get "top") select 2) - (_z + 1.6)] call (_s get "toLen");
        true
    }, [_p1, _a, _parapetZ + _above], 90] call skd_fnc_on;
    [_r, "==", true, "p1 is on the rope"] call skd_fnc_expect;
};

["p1 hangs with its feet 0.3 m above the parapet and walks the wall left; the look finds the balcony", {
    [0.3] call _hang;
    private _r = ["p1", {
        params ["_u", "_ropeX"];
        private _s = call skd_lib_backend_swing;
        private _lib = call skd_lib_backend_rope;
        [_u, "left"] call agh_fnc_setSideInput;
        private _g = time;
        private _t = diag_tickTime;
        waitUntil { ((agh_climb_hold get "stepTop") && { ((getPosASL _u) select 0) < _ropeX - 0.4 }) || { time - _g > 10 } || { diag_tickTime - _t > 30 } };
        [_u, "none"] call agh_fnc_setSideInput;
        [agh_climb_hold get "stepTop", [_u, "Climb over"] call (_lib get "offered"), (time - _g) call (_s get "r"), getPosASL _u]
    }, [_p1, _ropeX], 60] call skd_fnc_on;
    ["the look", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "the climber's machine finds the balcony in reach"] call skd_fnc_expect;
    [_r select 1, "==", true, "climb over is offered in the scroll menu"] call skd_fnc_expect;
}] call skd_fnc_step;

["climb over steps p1 off onto the balcony, crouched; the rope is free", {
    private _look = ["server", {
        params ["_u"];
        private _f = [_u] call agh_fnc_findStepTop;
        [_f, getPosASL _u, if (_f select 0) then { [_f select 1, _f select 2, _u] call agh_fnc_roomCheck } else { [] }]
    }, [_p1]] call skd_fnc_on;
    ["the server's look and room check at the balcony", _look] call skd_fnc_evidence;
    ["p1", "agh_refused"] call skd_fnc_record;
    private _press = ["p1", {
        params ["_u"];
        private _r = [agh_climb_hold get "state", [_u] call agh_fnc_findStepTop, getPosASL _u];
        [_u] call agh_fnc_climbOver;
        _r
    }, [_p1]] call skd_fnc_on;
    ["the climber's machine at the press: state, look, position", _press] call skd_fnc_evidence;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "the climb over ends", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { stance (_this select 0) isEqualTo "CROUCH" }, "p1 ends crouched", 5, [_p1]] call skd_fnc_waitUntil;
    private _end = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    ["where p1 ends", _end] call skd_fnc_evidence;
    [abs ((_end select 2) - _floorZ), "<", 0.3, "p1 is on the balcony's floor"] call skd_fnc_expect;
    [(_end select 0) < (_ropeX - 1.1), "==", true, "p1 is behind the parapet"] call skd_fnc_expect;
}] call skd_fnc_step;

// [push side, westOf] call _letGo (body): p1 hangs with its feet 1 m above the parapet, pushes off, and lets
// go in the first frame p1 is west of westOf, or with westOf -1 in the first frame p1 no longer moves out,
// at most 4 s on. Returns [the swing's velocity let go with, where p1 was let go, where p1 comes to rest,
// damage].
private _letGo = {
    params ["_side", "_westOf"];
    [1.0] call _hang;
    ["p1", {
        params ["_u", "_side", "_westOf"];
        private _when = if (_westOf < 0) then {
            { ((agh_climb_hold get "vel") vectorDotProduct (agh_climb_hold get "out")) <= 0 }
        } else {
            { ((getPosASL (_this select 0)) select 0) < _westOf }
        };
        private _s = call skd_lib_backend_swing;
        private _lib = call skd_lib_backend_rope;
        [_u] call (_lib get "keepAlive");
        // The climb up to the height can tire the climber, and a tired climber cannot push off (CLB-12).
        _u setStamina 60;
        private _r0 = diag_tickTime;
        waitUntil { !(agh_climb_hold get "tired") || { diag_tickTime - _r0 > 30 } };
        if (_side isNotEqualTo "none") then { [_u, _side] call agh_fnc_setSideInput };
        [_u] call agh_fnc_pushOff;
        [_u, "none"] call agh_fnc_setSideInput;
        private _g = time;
        private _t = diag_tickTime;
        waitUntil { (time - _g > 0.1 && { [_u] call _when }) || { time - _g > 4 } || { diag_tickTime - _t > 15 } };
        private _v = agh_climb_hold get "vel";
        private _at = getPosASL _u;
        [_u] call agh_fnc_letGo;
        [_u, "none"] call agh_fnc_setSideInput;
        _t = diag_tickTime;
        waitUntil { [_u] call (_lib get "landed") || { diag_tickTime - _t > 15 } };
        private _rest = getPosASL _u;
        private _damage = damage _u;
        [_u] call (_lib get "stopKeepAlive");
        [_u] call (_lib get "heal");
        [_v apply { _x call (_s get "r") }, _at apply { _x call (_s get "r") }, _rest apply { _x call (_s get "r") }, _damage call (_s get "r")]
    }, [_p1, _side, _westOf], 60] call skd_fnc_on
};

// The parapet's outer face stands 1 m west of the rope's line, and a push off to the side with about 8 m of
// rope above the hands swings the climber about 1.1 m to the side: p1 is let go once the feet are past the
// face, over the parapet's top, and lands on the balcony: on its floor, or on the parapet's top.
["a push off to the left toward the balcony, let go over its parapet, lands p1 on the balcony", {
    private _r = ["left", _ropeX - 1.1] call _letGo;
    ["toward the balcony: velocity, let go at, rest, damage", _r] call skd_fnc_evidence;
    [((_r select 1) select 0) <= (_ropeX - 1.1), "==", true, "p1 is let go with the feet over the parapet"] call skd_fnc_expect;
    private _z = (_r select 2) select 2;
    [(abs (_z - _floorZ) < 0.3) || { abs (_z - _parapetZ) < 0.3 }, "==", true, "p1 lands on the balcony's floor or the parapet's top"] call skd_fnc_expect;
    [((_r select 2) select 0) < (_ropeX - 0.9), "==", true, "p1 lands on the balcony, not outside it"] call skd_fnc_expect;
}] call skd_fnc_step;

["a push off straight out, let go at its furthest, lands p1 on the ground, whole", {
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 10, [_a]] call skd_fnc_waitUntil;
    private _r = ["none", -1] call _letGo;
    ["away from the balcony: velocity, let go at, rest, damage", _r] call skd_fnc_evidence;
    [abs (((_r select 2) select 2) - _ground), "<", 0.3, "p1 lands on the ground"] call skd_fnc_expect;
    [(_r select 3) < 1, "==", true, "p1 is alive"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 retrieves the rope from the top", {
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
