// @check ROPE-03 A hook thrown onto a top whose drag comes off a lip onto a sloping top within the drop setting below is dragged down the step and catches on the lip beyond
// @tags backend backend-m01 backend-throw ROPE-03 US-025 M01-007
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-03, "down any step", and US-025 criterion 4, at the south lip of Land_Cargo_Patrol_V1_F's platform where
// a throw of finding M01-007 missed with "drop too short" (docs/thrown-hook.md, "The edge finder"). Below that
// lip, 0.4 m down, a top rises outward at 15 degrees, 1 m deep; its own lip is the edge. First the server's
// edge check at the touch the check reported, then p1 throws with the game's throw (backend_throw, "throw"),
// steered from 7 m out, straight on and 45 degrees either way, onto the platform 0.3 m in from the lip. Each
// must catch: agh_decided [p1, item, catch, ""]. The evidence holds each throw's report and decision.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;

private _o = objNull;
["the patrol tower stands on VR, facing north, with its simulation off", {
    _o = ["Land_Cargo_Patrol_V1_F", [1100, 3000, getTerrainHeightASL [1100, 3000]], 0] call skd_fnc_create;
    _o enableSimulationGlobal false;
    _o setDir 0;
    _o setPosATL [1100, 3000, 0];
    ["server", { ((getPosATL (_this select 0)) select 1) > 2999 }, "the tower stands", 10, [_o]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_o"];
        private _ix = lineIntersectsSurfaces [(getPosASL _o) vectorAdd [0, -2, 8], (getPosASL _o) vectorAdd [0, -2, 2], objNull, objNull, true, 1, "GEOM", "NONE"];
        _ix isNotEqualTo []
    }, "p1 has the tower", 20, [_o]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

// The touch the check of M01-007 reported (run r-20261218-112121-17, the tower at [130, 130] facing north),
// relative to the tower's position, with the way it was thrown.
["the server's edge check finds an edge at the touch the check of M01-007 reported", {
    private _p = (getPosASL _o) vectorAdd [0.114, -2.28, 6.6629];
    private _arr = vectorNormalized [3.716, -3.392, -1];
    private _r = [_p, _arr, _p vectorAdd ((vectorNormalized [3.716, -3.392, 0]) vectorMultiply 5), objNull, _o] call agh_fnc_findEdge;
    ["reported touch", [_r select 0, _r select 1, (_r select 2) apply { round (_x * 1000) / 1000 }]] call skd_fnc_evidence;
    [_r select [0, 2], "==", [true, "edge"], "the touch has an edge (ROPE-03), [found, reason]"] call skd_fnc_expect;
}] call skd_fnc_step;

private _aim = [];
["the aim, the platform 0.3 m in from its south lip, is found", {
    private _q = (getPosASL _o) vectorAdd [0, -2.17, 0];
    private _ix = lineIntersectsSurfaces [_q vectorAdd [0, 0, 30], _q vectorAdd [0, 0, -5], objNull, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isNotEqualTo []) then { _aim = (_ix select 0) select 0 };
    [_aim isNotEqualTo [], "==", true, "the aim lies on the platform"] call skd_fnc_expect;
}] call skd_fnc_step;

private _results = [];
{
    private _yaw = _x;
    private _w = [sin _yaw * -1, -(cos _yaw), 0];
    [format ["the south lip, %1 degrees off straight on, catches", _yaw], {
        private _st = _aim vectorAdd (_w vectorMultiply 7);
        _st set [2, getTerrainHeightASL _st];
        [_st, ((-(_w select 0)) atan2 (-(_w select 1)) + 360) mod 360] call (bk_throw get "stand");
        ["p1", { params ["_u"]; _u removeMagazines "agh_hook_short"; _u addMagazine "agh_hook_short" }, [_p1]] call skd_fnc_on;
        (["agh_hook_short", _aim, 45] call (bk_throw get "decideP1")) params ["_t", "_dec"];
        private _rep = _t get "report";
        private _row = [_yaw, _aim apply { round (_x * 1000) / 1000 }, if (_rep isEqualTo []) then { [] } else { [(_rep select 3) apply { round (_x * 1000) / 1000 }, (_rep select 4) apply { round (_x * 100) / 100 }, (_rep select 6) apply { round (_x * 100) / 100 }] }, _dec select [2, 2]];
        _results pushBack _row;
        [format ["%1: aim, [touched, normal, arrival], decision", _yaw], _row] call skd_fnc_evidence;
        [_dec select [2, 2], "==", ["catch", ""], format ["%1 degrees: the server decides a catch (ROPE-03)", _yaw]] call skd_fnc_expect;
    }] call skd_fnc_step;
} forEach [0, -45, 45];
["every throw", _results] call skd_fnc_evidence;
