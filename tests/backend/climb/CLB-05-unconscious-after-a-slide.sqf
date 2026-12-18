// @check CLB-05 A climber who slid down a face and is knocked unconscious there drops at its foot and wakes there
// @tags backend backend-m05 backend-climb CLB-05 US-032 US-020 M02-013
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-05, US-032 2, finding M02-013. Two VR blocks, Land_VR_Block_04_F, stand one on the other, an 18 m face. p1
// places a long rope on the top and slides down the face until its feet hang 3 m above the ground, then holds until
// it is at rest against the face, its feet on the wall. It is knocked unconscious, by ACE's own state where ACE is
// loaded, else the game's. Its feet are logged each frame for 1 s: over its first half second off the rope they move
// no faster than 1.5 m/s across the ground on average, where a body thrown off the face goes 6 to 9 m/s (ACE's
// unconscious state shifts the feet a few centimetres in one frame, which a bar on single frames would catch). Its
// body comes to rest, and woken it stands, within 1 m across the ground of below where it hung.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _x0 = 1100;
private _y0 = 1100;
private _ground = getTerrainHeightASL [_x0, _y0 - 8];
{
    private _b = ["Land_VR_Block_04_F", [_x0, _y0, _ground + _x], 0] call skd_fnc_create;
    _b enableSimulationGlobal false;
    _b setPosASL [_x0, _y0, _ground + _x];
} forEach [0, 9];
private _bb = boundingBoxReal ((nearestObjects [[_x0, _y0, _ground], ["Land_VR_Block_04_F"], 2]) select 0);
private _faceY = _y0 + ((_bb select 0) select 1);
private _topZ = _ground + 9 + (((_bb select 1) select 2) - ((_bb select 0) select 2));
private _onTop = [_x0, _faceY + 0.6, _topZ];
{
    [_x, {
        params ["_p", "_topZ"];
        private _hit = lineIntersectsSurfaces [_p vectorAdd [0, 0, 5], _p vectorAdd [0, 0, -5], objNull, objNull, true, 1, "GEOM", "VIEW"];
        _hit isNotEqualTo [] && { abs ((((_hit select 0) select 0) select 2) - _topZ) < 0.05 }
    }, format ["%1 has the blocks", _x], 20, [_onTop, _topZ]] call skd_fnc_waitUntil;
} forEach (call (bk_rope get "players"));
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");
// A check that ends early leaves p1 awake, its damage handler gone.
[{
    if (!isNil "bk_downEh") then { removeMissionEventHandler ["EachFrame", bk_downEh]; bk_downEh = nil };
    [player] call (call skd_lib_backend_rope get "stopKeepAlive");
    [player] call (call skd_lib_backend_rope get "heal");
}, [], "p1"] call skd_fnc_cleanup;

private _hung = [];
["p1 gets on at the top, slides down until its feet hang 3 m above the ground and comes to rest there", {
    ["p1", _onTop, 180] call skd_fnc_place;
    _hung = ["p1", {
        params ["_u", "_a", "_toZ"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [] };
        [_u, "slide"] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { ((getPosASL _u) select 2) <= _toZ } || { diag_tickTime - _t > 60 } };
        if (isNil "agh_climb_hold") exitWith { [] };
        [_u, "none"] call agh_fnc_setClimbInput;
        _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { agh_climb_hold get "atRest" } || { diag_tickTime - _t > 30 } };
        if (isNil "agh_climb_hold") exitWith { [] };
        [getPosASL _u, agh_climb_hold get "onWall", agh_climb_hold get "state"]
    }, [_p1, _a, _ground + 3], 120] call skd_fnc_on;
    ["p1's feet as it hangs at rest, whether its feet are on the wall, its climb state", _hung] call skd_fnc_evidence;
    [count _hung, "==", 3, "p1 hangs on the rope at rest"] call skd_fnc_expect;
    _hung = _hung select 0;
}] call skd_fnc_step;

["knocked unconscious, p1 leaves the rope and is not thrown off the face", {
    ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        bk_downLog = [];
        bk_downAt = diag_tickTime;
        bk_downEh = addMissionEventHandler ["EachFrame", {
            bk_downLog pushBack [diag_tickTime - bk_downAt, getPosASL player, !isNil "agh_climb_hold"];
            if (diag_tickTime - bk_downAt > 1) then { removeMissionEventHandler ["EachFrame", bk_downEh]; bk_downEh = nil };
        }];
        if (!isNil "ace_medical_fnc_setUnconscious") then { [_u, true] call ace_medical_fnc_setUnconscious } else { _u setUnconscious true };
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { isNil "agh_climb_hold" && { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" } }, "p1 is off the rope", 0.5, [_p1]] call skd_fnc_waitUntil;
    ["p1", { isNil "bk_downEh" }, "p1's first second down is logged", 5] call skd_fnc_waitUntil;
    private _log = ["p1", { bk_downLog }] call skd_fnc_on;
    // How fast the feet move across the ground on average over the first half second off the rope.
    private _first = _log select 0;
    private _i = _log findIf { ((_x select 0) - (_first select 0)) >= 0.5 };
    private _last = _log select ([_i, count _log - 1] select (_i < 0));
    private _dt = (_last select 0) - (_first select 0);
    private _p0 = _first select 1;
    private _p9 = _last select 1;
    private _speed = if (_dt > 0.001) then { ([_p9 select 0, _p9 select 1, 0] distance [_p0 select 0, _p0 select 1, 0]) / _dt } else { -1 };
    ["p1's feet every frame of its first second down, [time, feet, on the rope], and its mean speed across the ground over the first half second", [_log select [0, 40], _speed]] call skd_fnc_evidence;
    [_speed >= 0 && { _speed <= 1.5 }, "==", true, "p1 is not thrown off the face: over its first half second down its feet move no faster than 1.5 m/s across the ground on average"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 2, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1's body comes to rest at the foot of the face; woken, p1 stands there", {
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1's body comes to rest", 20, [_p1]] call skd_fnc_waitUntil;
    private _at = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    private _across = [_at select 0, _at select 1, 0] distance [_hung select 0, _hung select 1, 0];
    ["where p1's body lies, and how far across the ground from below where it hung", [_at, _across]] call skd_fnc_evidence;
    [_across, "<=", 1, "p1 lies within 1 m across the ground of below where it hung"] call skd_fnc_expect;
    ["p1", { private _u = _this select 0; [_u] call (call skd_lib_backend_rope get "stopKeepAlive"); [_u] call (call skd_lib_backend_rope get "heal"); true }, [_p1]] call skd_fnc_on;
    ["p1", { lifeState (_this select 0) in ["HEALTHY", "INJURED"] }, "p1 wakes", 20, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20, [_p1]] call skd_fnc_waitUntil;
    _at = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    _across = [_at select 0, _at select 1, 0] distance [_hung select 0, _hung select 1, 0];
    ["where p1 stands woken, and how far across the ground from below where it hung", [_at, _across]] call skd_fnc_evidence;
    [_across, "<=", 1, "woken, p1 stands within 1 m across the ground of below where it hung"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", _onTop, 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
