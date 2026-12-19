// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [looseRope] call agh_fnc_loosePose, on a machine with a player: poses and draws a loose rope (ROPE-11, C18;
// section 1 of 04, "The loose rope's fall"). From the hook's eye back along the stations of its path, each part at
// the height it falls to from where the hook passed it, as a body falls from rest, z0 - g t^2 / 2, but no lower than
// the surface found below it and below the stations beside it, so that a rope crossing the edge of a roof stays on
// the roof up to the edge and drops beside it; as long as the rope measures along it, its loose end cut there, and
// the rest coiled where the hook left. Each piece between two points is drawn with as many of the game's rope
// segments as its length needs, and only a piece that moved is drawn again. Keeps the points, from the hook to the
// loose end and on round the coil, in agh_looseRope on the hook in flight or the missed hook. Returns whether every
// part lies on what is below it.
#include "..\script_component.hpp"

params ["_l"];
private _now = time;
private _st = _l get "st";
private _n = count _st;
private _len = _l get "len";
private _settled = true;
// The points from the hook back, and the station each piece leads to. In flight the drawn rope starts at the first
// station 0.6 m behind the hook's eye and as far again as the hook goes in a frame, so the projectile, which meets
// the game's rope segments, never sweeps through one drawn the frame before, the game's segment reaching up to 0.3 m
// past the point it is set to.
private _eye = _l get "eye";
private _from = _n - 1;
if ((_l get "state") isEqualTo "flying") then {
    private _gap = 0.6 + (vectorMagnitude velocity (_l get "proj")) * (diag_deltaTime min 0.1);
    while { _from > 0 && { (((_st select _from) select 0) distance _eye) < _gap } } do { _from = _from - 1 };
    _eye = (_st select _from) select 0;
    _from = _from - 1;
};
private _pts = [_eye];
private _keys = [];
private _used = 0;
private _cut = false;
for "_i" from _from to 0 step -1 do {
    (_st select _i) params ["_p", "_t", "_raw"];
    private _floor = _raw;
    if (_i > 0) then { _floor = _floor max ((_st select (_i - 1)) select 2) };
    if (_i < _n - 1) then { _floor = _floor max ((_st select (_i + 1)) select 2) };
    private _dt = _now - _t;
    private _z = ((_p select 2) - 0.5 * AGH_GRAVITY * _dt * _dt) max _floor;
    if (_z > _floor + 0.001) then { _settled = false };
    private _q = [_p select 0, _p select 1, _z];
    private _prev = _pts select -1;
    private _d = _prev distance _q;
    if (_used + _d >= _len) exitWith {
        // The loose end, where the rope's length runs out along it.
        _pts pushBack (_prev vectorAdd ((_q vectorDiff _prev) vectorMultiply ((_len - _used) / (_d max 0.001))));
        _keys pushBack _i;
        _used = _len;
        _cut = true;
    };
    _used = _used + _d;
    _pts pushBack _q;
    _keys pushBack _i;
};
private _coilN = if (_cut) then { 0 } else { (floor ((_len - _used) / AGH_ROPE_SEG) max 0) min count (_l get "coilObjs") };
if (_coilN != (_l get "coilShown")) then {
    { _x hideObject (_forEachIndex >= _coilN) } forEach (_l get "coilObjs");
    _l set ["coilShown", _coilN];
};

// Each piece, from the station end toward the hook, with its own objects: drawn again only where it moved, and in
// one frame no more than AGH_LOOSE_DRAW_MAX of the game's segments, those that moved furthest first, which keeps the
// frame within PERF-02's 2.0 ms at the engine's some 60 us a segment; the rest follow in the frames after.
private _pool = _l get "pool";
private _live = [];
private _moved = [];
{
    private _key = _x;
    private _a = _pts select (_forEachIndex + 1);
    private _b = _pts select _forEachIndex;
    if ((_a distance _b) < 0.01) then { continue };
    _live pushBack _key;
    (_pool getOrDefault [_key, [[], [], []]]) params ["", "_ea", "_eb"];
    private _far = if (_ea isEqualTo []) then { 1e6 } else { (_a distance _ea) max (_b distance _eb) };
    if (_far > 0.005) then { _moved pushBack [_far, _key, _a, _b] };
} forEach _keys;
_moved sort false;
private _drawn = 0;
{
    _x params ["", "_key", "_a", "_b"];
    if (_drawn >= AGH_LOOSE_DRAW_MAX) exitWith { _settled = false };
    (_pool getOrDefault [_key, [[], [], []]]) params ["_objs"];
    call {
        private _ab = _b vectorDiff _a;
        private _m = ceil ((vectorMagnitude _ab) / AGH_ROPE_SEG) max 1;
        while { count _objs < _m } do { _objs pushBack ([_a] call agh_fnc_ropeObject) };
        while { count _objs > _m } do { deleteVehicle (_objs deleteAt (count _objs - 1)) };
        for "_k" from 0 to (_m - 1) do {
            [_objs select _k, _a vectorAdd (_ab vectorMultiply (_k / _m)), _a vectorAdd (_ab vectorMultiply ((_k + 1) / _m))] call agh_fnc_ropeSegment;
        };
        _pool set [_key, [_objs, _a, _b]];
        _drawn = _drawn + _m;
    };
} forEach _moved;
{
    if !(_x in _live) then {
        { deleteVehicle _x } forEach (_y select 0);
        _pool deleteAt _x;
    };
} forEach +_pool;

private _all = _pts + ((_l get "coil") select [1, _coilN]);
private _on = [_l get "holder", _l get "proj"] select ((_l get "state") isEqualTo "flying");
if (!isNull _on) then { _on setVariable ["agh_looseRope", _all] };
_l set ["points", _all];
_settled
