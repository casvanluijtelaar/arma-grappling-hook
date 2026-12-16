// @check US-001 A hook thrown with the game's throw onto an edge catches: a rope from the lip toward the thrower, drawn within 1 s, and the catch sound once
// @tags backend backend-m01 backend-throw US-001 US-025 THR-02 ROPE-01 ROPE-02 FB-02 PR-04 US-015 US-018
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-001 and US-025 criterion 3 (docs/thrown-hook.md), as M01's test mission m01-thrown-hook threw them. p1
// throws with the game's throw (backend_throw, "throw"), steered onto: the top of two stacked containers 1 m
// behind the south lip, descending at 45 degrees; their south face 0.3 m below the lip, level; the top of a
// wall Land_CncWall4_F; and, with the long hook, the stack's top from 20.5 m, beyond the short rope's reach
// (US-015 criterion 3, US-018). Each catches: agh_decided [p1, item, catch, ""], one new anchor at the lip,
// source thrown, the item thrown, facing the thrower; the rope reaches the ground with its spare length
// coiled out from the face; p1 draws it within 1 s of the hook's contact; one agh_snd_catch at the anchor;
// one hook fewer, the count one higher, no missed hook.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _s = call (bk_throw get "stack");
private _ground = _s get "ground";
private _topZ = _s get "topZ";
private _southY = _s get "southY";
private _wall = ["Land_CncWall4_F", [1008, 1036, getTerrainHeightASL [1008, 1036]], 0] call skd_fnc_create;
private _wallTop = [[1008, 1035.65], _ground + 10] call (bk_throw get "topAt");
[(_wallTop param [2, 0]) - _ground, ">", 2, "the wall's top stands more than 2 m above the ground"] call skd_fnc_expect;
// p1 throws, so p1 must have the wall where the server has it, its top in the geometry and in the fire
// geometry a hook in flight hits, before the wall step throws at it; the stack's own wait does not cover it.
// The wall's simulation goes off only once p1 has it: early in a fresh dedicated session a wall made and
// turned off at once stayed on p1 for 50 s where it was made, by the map's origin, and a hook thrown then
// passed where the wall's top is on the server and landed behind it, a miss for noEdge. With the simulation on,
// p1 took up to 11 s for it at the first check of a fresh session, and 0.1 s after; hence a ceiling of 60 s.
// On p1, per LOD, the first surface straight down at the wall's top within 1 m of it, or -1.
private _p1Wall = "params ['_xy', '_z']; ['GEOM', 'FIRE'] apply { private _ix = lineIntersectsSurfaces [[_xy select 0, _xy select 1, _z + 1], [_xy select 0, _xy select 1, _z - 1], objNull, objNull, true, 1, _x, 'NONE']; if (_ix isEqualTo []) then { -1 } else { ((_ix select 0) select 0) select 2 } }";
private _wallT0 = diag_tickTime;
["p1 sees the wall's top in GEOM and FIRE as the wall is made", ["p1", { (_this select [1]) call compile (_this select 0) }, [_p1Wall, [1008, 1035.65], _wallTop select 2]] call skd_fnc_on] call skd_fnc_evidence;
["p1", {
    params ["_code", "_xy", "_z"];
    (([_xy, _z] call compile _code) findIf { abs (_x - _z) > 0.1 }) < 0
}, "p1 has the wall's top where the server has it, in the geometry and the fire geometry", 60, [_p1Wall, [1008, 1035.65], _wallTop select 2]] call skd_fnc_waitUntil;
["seconds until p1 has the wall", diag_tickTime - _wallT0] call skd_fnc_evidence;
_wall enableSimulationGlobal false;

// [name, item, stand, target, angle, lip] call _catch: p1 stands there facing north and throws; the rope
// must hang from within 0.5 m of the lip.
private _catch = {
    params ["_name", "_mag", "_stand", "_target", "_angle", "_lip"];
    [_stand, 0] call (bk_throw get "stand");
    ["p1", { params ["_u", "_m"]; _u removeMagazines _m; _u addMagazine _m; { _x in ["agh_hook_short", "agh_hook_long"] } count magazines _u }, [_p1, _mag]] call skd_fnc_on;
    private _count0 = agh_ropeCount;
    ([_mag, _target, _angle] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors", "_holders", "_snd"];
    [_name + ": the hook's report and last position", [_t get "report", _t get "last"]] call skd_fnc_evidence;
    [_dec, "==", [_p1, _mag, "catch", ""], format ["%1: agh_decided names p1, the item, a catch and no reason", _name]] call skd_fnc_expect;
    [count _anchors, "==", 1, format ["%1: one new rope", _name]] call skd_fnc_expect;
    [count _holders, "==", 0, format ["%1: no missed hook", _name]] call skd_fnc_expect;
    private _a = _anchors select 0;
    [(getPosASL _a) distance _lip, "<", 0.5, format ["%1: the anchor lies within 0.5 m of the lip", _name]] call skd_fnc_expect;
    [_a getVariable ["agh_source", ""], "==", "thrown", format ["%1: the rope's source is thrown", _name]] call skd_fnc_expect;
    [_a getVariable ["agh_item", ""], "==", _mag, format ["%1: the rope gives the item thrown back", _name]] call skd_fnc_expect;
    private _facing = _a getVariable ["agh_facing", -1];
    [abs (((_facing - 180 + 540) mod 360) - 180), "<", 30, format ["%1: the rope faces south, toward the thrower", _name]] call skd_fnc_expect;
    [((_a getVariable ["agh_bottomASL", [0, 0, 0]]) select 2), "~=", [_ground, 0.3], format ["%1: the rope reaches the ground", _name]] call skd_fnc_expect;
    private _ref = [_a, []] call agh_fnc_ropePose;
    ([_ref, (_a getVariable "agh_bottomASL") select 2] call (bk_rope get "coil")) params ["_onGround", "_coilAt"];
    [_onGround, ">", 0, format ["%1: the rope's spare length lies on the ground", _name]] call skd_fnc_expect;
    [(_coilAt param [1, 1e9]) < (_lip select 1), "==", true, format ["%1: the coil lies out from the face, toward the thrower", _name]] call skd_fnc_expect;
    [_t get "drawnS", "<=", 1, format ["%1: p1 draws the rope within 1 s of the hook's contact", _name]] call skd_fnc_expect;
    [_t get "drawnS", ">=", 0, format ["%1: p1 draws the rope", _name]] call skd_fnc_expect;
    [_snd apply { _x select 0 }, "==", ["agh_snd_catch"], format ["%1: one sound, the catch sound", _name]] call skd_fnc_expect;
    [((_snd select 0) select 1) distance (getPosASL _a), "<", 0.5, format ["%1: the catch sound plays at the anchor", _name]] call skd_fnc_expect;
    [agh_ropeCount, "==", _count0 + 1, format ["%1: the rope count is one higher", _name]] call skd_fnc_expect;
    ["p1", { { _x in ["agh_hook_short", "agh_hook_long"] } count magazines (_this select 0) }, "==", 0, format ["%1: p1's hook is gone from the inventory", _name], 10, [_p1]] call skd_fnc_expectOn;
    _a
};

["a short hook onto the stack's top, 1 m behind the south lip, descending at 45 degrees, catches", {
    ["top", "agh_hook_short", [1000, 1030, _ground], [998, _southY + 1, _topZ], 45, [998, _southY, _topZ]] call _catch;
}] call skd_fnc_step;

["a short hook onto the stack's south face, 0.3 m below the lip, level, catches", {
    ["face", "agh_hook_short", [1000, 1030, _ground], [1001, _southY - 0.05, _topZ - 0.3], 0, [1001, _southY, _topZ]] call _catch;
}] call skd_fnc_step;

["a short hook onto the wall's top catches", {
    ["wall", "agh_hook_short", [1008, 1031, _ground], _wallTop, 60, _wallTop vectorAdd [0, -0.17, 0]] call _catch;
}] call skd_fnc_step;

["a long hook onto the stack's top from 20.5 m, beyond the short rope's reach, catches", {
    ["far-long", "agh_hook_long", [997, _southY - 20.5, _ground], [997, _southY + 1, _topZ], 45, [997, _southY, _topZ]] call _catch;
}] call skd_fnc_step;
