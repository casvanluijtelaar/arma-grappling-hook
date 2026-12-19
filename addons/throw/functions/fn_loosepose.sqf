// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [looseRope] call agh_fnc_loosePose, on a machine with a player: poses and draws a loose rope (ROPE-11, C18;
// section 1 of 04, "The loose rope's fall"). From the hook's eye back along the stations of its path, each part at
// the height it falls to from where the hook passed it, as a body falls from rest, z0 - g t^2 / 2, but no lower than
// the surface found below it and below the stations beside it, so that a rope crossing the edge of a roof stays on
// the roof up to the edge and drops beside it; as long as the rope measures along it, its loose end cut there, and
// the rest coiled where the hook left, the coil falling from there as a body falls from rest until it lies on the
// surface below. Each piece between two points is drawn with as many of the game's rope segments as its length needs,
// and only a piece that moved is drawn again, joined to its neighbours as they are drawn. Keeps the points, from the hook to the
// loose end and on round the coil, in agh_looseRope on the hook in flight or the missed hook. Returns whether every
// part lies on what is below it.
#include "..\script_component.hpp"

params ["_l"];
private _now = time;
private _st = _l get "st";
private _n = count _st;
private _len = _l get "len";
private _settled = true;
// The points from the hook's eye back, and the station each piece leads to. The rope is tied at the eye (ROPE-11).
// A hook that lies may have its eye in what it lies on or against, where the hook's model sinks into it: its end of
// the rope is taken back from the eye toward the holder to the first surface between them, and lies no lower than the
// surface found below the holder, nor more than 0.25 m above it: a hook that has come down on its prongs or its side,
// before the server lays it flat (agh_fnc_hookRest), holds its eye up to 0.3 m off the ground, and the rope's end
// lies on the ground below it (section 1 of 04, "The loose rope as a check reads it", M17-009).
private _eye = +(_l get "eye");
if ((_l get "state") isEqualTo "lying") then {
    private _h = getPosASL (_l get "holder");
    private _in = (lineIntersectsSurfaces [_h, _eye, _l get "holder", objNull, true, 8, "GEOM", "VIEW"]) select {
        private _o = _x select 2;
        isNull _o || { !(_o isKindOf "AllVehicles") && { !(((getModelInfo _o) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) } }
    };
    if (_in isNotEqualTo []) then {
        private _at = (_in select 0) select 0;
        _eye = _at vectorAdd ((_h vectorDiff _at) vectorMultiply (0.03 / ((_h distance _at) max 0.03)));
    };
    private _fl = [_h] call agh_fnc_looseFloor;
    _eye set [2, ((_eye select 2) max _fl) min (_fl + 0.25)];
};
private _from = _n - 1;
private _pts = [_eye];
private _keys = [];
private _used = 0;
private _cut = false;
for "_i" from _from to 0 step -1 do {
    private _s = _st select _i;
    // A station that lies on its floor, with the stations on both sides of it recorded, lies there for good: its
    // point is kept with it and not worked out again.
    private _q = _s param [3, []];
    if (_q isEqualTo []) then {
        _s params ["_p", "_t", "_raw"];
        private _floor = _raw;
        if (_i > 0) then { _floor = _floor max ((_st select (_i - 1)) select 2) };
        if (_i < _n - 1) then { _floor = _floor max ((_st select (_i + 1)) select 2) };
        private _dt = _now - _t;
        private _z = ((_p select 2) - 0.5 * AGH_GRAVITY * _dt * _dt) max _floor;
        _q = [_p select 0, _p select 1, _z];
        if (_z > _floor + 0.001) then { _settled = false } else { if (_i < _n - 1) then { _s set [3, _q] } };
    };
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
private _coilObjs = _l get "coilObjs";
private _shown = _l get "coilShown";
if (_coilN != _shown) then {
    for "_i" from (_coilN min _shown) to ((_coilN max _shown) - 1) do { (_coilObjs select _i) hideObject (_i >= _coilN) };
    _l set ["coilShown", _coilN];
};
// The coil falls from where the hook left as a body falls from rest, all of it at once, flat, until it lies on the
// surface below. Its shown objects follow it no more than AGH_LOOSE_COIL_MAX in a frame, round the coil from where the
// last frame stopped, which keeps a long rope's coil of some 100 objects within PERF-02's 2.0 ms as it falls.
private _coil = _l get "coil";
private _cz = _l get "coilZ";
private _cFloor = (_coil select 0) select 2;
private _cAt = _l getOrDefault ["coilAt", []];
if (count _cAt != count _coilObjs) then { _cAt = _coilObjs apply { _cz }; _l set ["coilAt", _cAt] };
if (_cz > _cFloor || { _l getOrDefault ["coilLag", false] }) then {
    if (_cz > _cFloor) then {
        private _t = _now - ((_st select 0) select 1);
        _cz = (((_l get "origin") select 2) - 0.5 * AGH_GRAVITY * _t * _t) max _cFloor;
        _l set ["coilZ", _cz];
    };
    private _j = _l getOrDefault ["coilCur", 0];
    private _k = 0;
    private _moved = 0;
    while { _k < _coilN && { _moved < AGH_LOOSE_COIL_MAX } } do {
        if (_j >= _coilN) then { _j = 0 };
        if (abs ((_cAt select _j) - _cz) > 0.005) then {
            private _c = _coil select _j;
            (_coilObjs select _j) setPosWorld [_c select 0, _c select 1, _cz];
            _cAt set [_j, _cz];
            _moved = _moved + 1;
        };
        _j = _j + 1;
        _k = _k + 1;
    };
    _l set ["coilCur", _j];
    // Every shown object looked at and fewer than the most moved: all lie at the coil's height.
    private _lag = _moved >= AGH_LOOSE_COIL_MAX;
    _l set ["coilLag", _lag];
    if (_lag || { _cz > _cFloor }) then { _settled = false };
};

// Each piece, from the hook toward the loose end, with its own objects, drawn again only where it moved. In one frame
// no more than AGH_LOOSE_DRAW_MAX of the game's segments are drawn, which keeps the frame within PERF-02's 2.0 ms at
// the engine's some 50 us to 65 us a segment. When more moved: the piece at the hook, then every piece not drawn
// yet, from the hook on, then one run of the others from where the last frame's run ended, round the rope frame by
// frame. A piece drawn beside one that waits is joined to it, its end where that piece's end is drawn, so the drawn
// rope never comes apart between its pieces, whichever of them are drawn in the frame.
private _pool = _l get "pool";
private _live = [];
private _pieces = [];
private _known = 0;
{
    private _key = _x;
    // From the end of the piece nearer the hook back along the rope: the game's segment reaches up to 0.3 m past the
    // point it is set toward, so no segment reaches ahead of the hook's eye, where the projectile, which meets the
    // game's rope segments, flies next. The piece at the eye starts 0.1 m behind it, out of the projectile's way.
    private _a = _pts select _forEachIndex;
    private _b = _pts select (_forEachIndex + 1);
    if (_forEachIndex == 0 && { (_l get "state") isEqualTo "flying" }) then { _a = _a vectorAdd ((_b vectorDiff _a) vectorMultiply ((0.1 / ((_a distance _b) max 0.001)) min 0.5)) };
    if ((_a distance _b) < 0.01) then { continue };
    _live pushBack _key;
    if (_key in _pool) then { _known = _known + 1 };
    (_pool getOrDefault [_key, [[], [], []]]) params ["", "_ea", "_eb"];
    private _far = if (_ea isEqualTo []) then { 1e6 } else { (_a distance _ea) max (_b distance _eb) };
    _pieces pushBack [_key, _a, _b, _far > 0.005, _ea isEqualTo [], ceil ((_a distance _b) / AGH_ROPE_SEG) max 1];
} forEach _keys;
private _stale = count _pool > _known;
private _np = count _pieces;
private _cost = 0;
{ if (_x select 3) then { _cost = _cost + (_x select 5) } } forEach _pieces;
private _draw = _pieces apply { _x select 3 };
if (_cost > AGH_LOOSE_DRAW_MAX) then {
    _settled = false;
    _draw = _pieces apply { false };
    private _budget = AGH_LOOSE_DRAW_MAX;
    private _take = {
        params ["_j"];
        private _m = (_pieces select _j) select 5;
        if (_m > _budget && { _budget < AGH_LOOSE_DRAW_MAX }) exitWith { false };
        _budget = _budget - _m;
        _draw set [_j, true];
        true
    };
    if ((_pieces select 0) select 3) then { [0] call _take };
    for "_j" from 1 to (_np - 1) do {
        if (_budget <= 0) exitWith {};
        if ((_pieces select _j) select 4) then { [_j] call _take };
    };
    private _j = _l getOrDefault ["cursor", 1];
    if (_j < 1 || { _j >= _np }) then { _j = 1 };
    private _seen = 0;
    private _full = false;
    while { _budget > 0 && { _seen < _np - 1 } && { !_full } } do {
        if (((_pieces select _j) select 3) && { !(_draw select _j) }) then { _full = !([_j] call _take) };
        if (!_full) then {
            _j = _j + 1;
            if (_j >= _np) then { _j = 1 };
            _seen = _seen + 1;
        };
    };
    _l set ["cursor", _j];
};
{
    if !(_draw select _forEachIndex) then { continue };
    _x params ["_key", "_a", "_b"];
    // Joined to a neighbour that waits, at the end of it that is drawn.
    if (_forEachIndex > 0 && { !(_draw select (_forEachIndex - 1)) }) then {
        private _n = (_pool getOrDefault [(_pieces select (_forEachIndex - 1)) select 0, [[], [], []]]) select 2;
        if (_n isNotEqualTo []) then { _a = _n };
    };
    if (_forEachIndex < _np - 1 && { !(_draw select (_forEachIndex + 1)) }) then {
        private _n = (_pool getOrDefault [(_pieces select (_forEachIndex + 1)) select 0, [[], [], []]]) select 1;
        if (_n isNotEqualTo []) then { _b = _n };
    };
    (_pool getOrDefault [_key, [[], [], []]]) params ["_objs"];
    private _ab = _b vectorDiff _a;
    private _m = ceil ((vectorMagnitude _ab) / AGH_ROPE_SEG) max 1;
    while { count _objs < _m } do { _objs pushBack ([_a] call agh_fnc_ropeObject) };
    while { count _objs > _m } do { deleteVehicle (_objs deleteAt (count _objs - 1)) };
    for "_k" from 0 to (_m - 1) do {
        [_objs select _k, _a vectorAdd (_ab vectorMultiply (_k / _m)), _a vectorAdd (_ab vectorMultiply ((_k + 1) / _m))] call agh_fnc_ropeSegment;
    };
    _pool set [_key, [_objs, _a, _b]];
} forEach _pieces;
// A piece no longer on the rope gives its objects back, looked for only when the pool held pieces off the rope.
if (_stale) then {
    private _liveSet = createHashMapFromArray (_live apply { [_x, true] });
    {
        if !(_x in _liveSet) then {
            { deleteVehicle _x } forEach (_y select 0);
            _pool deleteAt _x;
        };
    } forEach +_pool;
};

// The coil's points are worked out again only when it shows more or less of itself or falls.
private _cKey = [_coilN, _cz];
if ((_l getOrDefault ["coilKey", []]) isNotEqualTo _cKey) then {
    _l set ["coilPts", ((_l get "coil") select [1, _coilN]) apply { [_x select 0, _x select 1, _cz] }];
    _l set ["coilKey", _cKey];
};
private _all = _pts + (_l get "coilPts");
private _on = [_l get "holder", _l get "proj"] select ((_l get "state") isEqualTo "flying");
if (!isNull _on) then { _on setVariable ["agh_looseRope", _all] };
_l set ["points", _all];
_settled
