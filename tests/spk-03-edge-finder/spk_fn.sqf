// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-03: the reworked edge finder (ROPE-03, PLC-01) and the room check (CLB-08). See README.md.
//
// SPK_cfg holds the values the finder runs with: the ROPE-03 values of spec/04-functional-requirements.md,
// section 1, and the LOD pair. A run of the spike changes them to measure each value's margin.

SPK_cfg = createHashMapFromArray [
    ["topN", 0.8],      // Edge: top normal (z)
    ["depth", 0.15],    // Edge: top depth
    ["drop", 1.5],      // Edge: drop below the lip
    ["faceH", 1.0],     // Edge: catch height, how far up a touched face the lip may be
    ["drag", 3.0],      // Edge: catch depth, how far back across a touched top the lip may be
    ["lod1", "GEOM"], ["lod2", "VIEW"]
];

// [begin, end] call SPK_fnc_ray: the first surface on the line, in the LOD pair of SPK_cfg, or [].
SPK_fnc_ray = {
    params ["_a", "_b"];
    private _ix = lineIntersectsSurfaces [_a, _b, objNull, objNull, true, 1, SPK_cfg get "lod1", SPK_cfg get "lod2"];
    if (_ix isEqualTo []) then { [] } else { _ix select 0 }
};

// [object] call SPK_fnc_isHost: whether a surface's object can hold a hook (ROPE-03, part 3). objNull is
// terrain. Not a vehicle, person or animal (AllVehicles), not a tree, bush or fence, by the map type of a
// map object and by the class and model path of any other.
SPK_fnc_isHost = {
    params ["_obj"];
    if (isNull _obj) exitWith { true };
    if (_obj isKindOf "AllVehicles") exitWith { false };
    if (_obj in (nearestTerrainObjects [getPosATL _obj, ["TREE", "SMALL TREE", "BUSH", "FENCE"], 1, false, true])) exitWith { false };
    private _s = toLowerANSI (((getModelInfo _obj) select 1) + "|" + typeOf _obj);
    (["\plants", "plants_f", "vegetation", "\tree\", "\bush\", "fence", "wired", "wire_"] findIf { (_s find _x) > -1 }) == -1
};

// [hit] call SPK_fnc_hostOf: the object a hit of lineIntersectsSurfaces belongs to.
SPK_fnc_hostOf = {
    params ["_h"];
    [_h select 3, _h select 2] select (isNull (_h select 3))
};

// [topASL, u, maxWalk] call SPK_fnc_walk: from a point on a top, walks toward u (horizontal, toward the rope's
// side) across the top until it ends, and judges the lip there. Returns [found, reason, lipASL, host].
SPK_fnc_walk = {
    params ["_t", "_u", "_max"];
    private _topN = SPK_cfg get "topN";
    private _faceH = SPK_cfg get "faceH";
    private _z = _t select 2;
    private _x0 = _t;
    private _last = 0;
    private _lipS = -1;
    private _host = objNull;
    private _bad = "";
    // Steps of 0.1 m; each probe starts up to the catch height above the top, so a top that steps up (a
    // parapet, a coping) is followed, and falls 0.3 m below it, so a top that drops away ends the walk.
    for "_s" from 0.1 to (_max + 0.05) step 0.1 do {
        private _p = _x0 vectorAdd (_u vectorMultiply _s);
        private _h = [[_p select 0, _p select 1, _z + _faceH], [_p select 0, _p select 1, _z - 0.3]] call SPK_fnc_ray;
        if (_h isEqualTo []) exitWith { _lipS = _s };
        if (((_h select 1) select 2) < _topN) exitWith { _bad = "top too steep" };
        _z = (_h select 0) select 2;
        _last = _s;
    };
    if (_bad != "") exitWith { [false, _bad, [], objNull] };
    if (_lipS < 0) exitWith { [false, "no lip within reach", [], objNull] };
    // Refine the lip between the last top probe and the first probe off it.
    private _lo = _last; private _hi = _lipS;
    for "_i" from 1 to 3 do {
        private _m = (_lo + _hi) / 2;
        private _p = _x0 vectorAdd (_u vectorMultiply _m);
        private _h = [[_p select 0, _p select 1, _z + 0.3], [_p select 0, _p select 1, _z - 0.3]] call SPK_fnc_ray;
        if (_h isEqualTo [] || { ((_h select 1) select 2) < _topN }) then { _hi = _m } else { _lo = _m; _z = (_h select 0) select 2 };
    };
    private _l = _x0 vectorAdd (_u vectorMultiply _lo);
    _l set [2, _z];
    // Top: level and deep enough back from the lip, on a host.
    private _depth = SPK_cfg get "depth";
    private _tops = [0.03, _depth] apply {
        private _p = _l vectorAdd (_u vectorMultiply -_x);
        [_p vectorAdd [0, 0, 0.3], _p vectorAdd [0, 0, -0.3]] call SPK_fnc_ray
    };
    if ((_tops findIf { _x isEqualTo [] || { ((_x select 1) select 2) < _topN } || { abs (((_x select 0) select 2) - _z) > 0.15 } }) > -1) exitWith {
        [false, "no top of the depth", [], objNull]
    };
    _host = [_tops select 0] call SPK_fnc_hostOf;
    if !([_host] call SPK_fnc_isHost) exitWith { [false, "host", [], _host] };
    // Drop: nothing within the drop setting below the lip on the outer side.
    private _o = _l vectorAdd (_u vectorMultiply 0.3);
    if (([_o vectorAdd [0, 0, -0.05], _o vectorAdd [0, 0, -(SPK_cfg get "drop")]] call SPK_fnc_ray) isNotEqualTo []) exitWith {
        [false, "drop too short", [], _host]
    };
    // Open: the rope can come over the lip from its side; nothing stands in front of it at the hook's height.
    private _q = _l vectorAdd [0, 0, 0.12];
    if (([_q vectorAdd (_u vectorMultiply 1.0), _q vectorAdd (_u vectorMultiply -0.05)] call SPK_fnc_ray) isNotEqualTo []) exitWith {
        [false, "lip closed", [], _host]
    };
    [true, "edge", _l, _host]
};

// [touchedASL, arrival, originASL] call SPK_fnc_findEdge: the landing decision of PR-04 step 1.3. The hook
// touched the surface at touchedASL moving along arrival; the rope runs back toward originASL.
// Returns [found, reason, lipASL, outward, host].
SPK_fnc_findEdge = {
    params ["_p", "_a", "_origin"];
    _a = vectorNormalized _a;
    private _h = [_p vectorAdd (_a vectorMultiply -0.25), _p vectorAdd (_a vectorMultiply 0.25)] call SPK_fnc_ray;
    if (_h isEqualTo []) exitWith { [false, "no surface", [], [], objNull] };
    private _host = [_h] call SPK_fnc_hostOf;
    if !([_host] call SPK_fnc_isHost) exitWith { [false, "host", [], [], _host] };
    _h params ["_hp", "_n"];
    private _nz = _n select 2;
    private _u = _origin vectorDiff _hp;
    _u set [2, 0];
    if (vectorMagnitude _u < 0.01) then { _u = [-(_a select 0), -(_a select 1), 0] };
    _u = vectorNormalized _u;
    private _res = [];
    if (_nz >= (SPK_cfg get "topN")) then {
        _res = [_hp, _u, SPK_cfg get "drag"] call SPK_fnc_walk;
    } else {
        if (abs _nz < 0.5) then {
            // A face: the rope's side is out from the face; the lip is up to the catch height above.
            private _f = [_n select 0, _n select 1, 0];
            _u = vectorNormalized _f;
            private _q = _hp vectorAdd (_u vectorMultiply -0.1);
            private _t = [_q vectorAdd [0, 0, SPK_cfg get "faceH"], _q vectorAdd [0, 0, -0.05]] call SPK_fnc_ray;
            if (_t isEqualTo [] || { (((_t select 1) select 2) < (SPK_cfg get "topN")) }) then {
                _res = [false, "no top within reach", [], objNull];
            } else {
                _res = [_t select 0, _u, 0.6] call SPK_fnc_walk;
            };
        } else {
            _res = [false, ["underside", "top too steep"] select (_nz > 0), [], objNull];
        };
    };
    _res params ["_ok", "_why", "_lip", "_h2"];
    [_ok, _why, _lip, _u, _h2]
};

// [feetASL, facing] call SPK_fnc_findEdgeTop: the placement scan of PR-05 step 3 (PLC-01): an edge whose lip
// is within 1.5 m horizontally and 0.5 m up or down of the feet, the player facing it or turned up to 60 deg
// from it. Returns [found, reason, lipASL, outward, host].
SPK_fnc_findEdgeTop = {
    params ["_f", "_facing"];
    private _h = [_f vectorAdd [0, 0, 0.5], _f vectorAdd [0, 0, -0.5]] call SPK_fnc_ray;
    if (_h isEqualTo []) exitWith { [false, "no top", [], [], objNull] };
    if (((_h select 1) select 2) < (SPK_cfg get "topN")) exitWith { [false, "top too steep", [], [], objNull] };
    private _best = [false, "no lip within reach", [], [], objNull];
    {
        private _d = _facing + _x;
        private _u = [sin _d, cos _d, 0];
        private _r = [_h select 0, _u, 1.5] call SPK_fnc_walk;
        if ((_r select 0) && { abs (((_r select 2) select 2) - (_f select 2)) <= 0.5 }) exitWith { _best = [true, "edge", _r select 2, _u, _r select 3] };
        if (_forEachIndex == 0) then { _best = [false, _r select 1, [], [], _r select 3] };
    } forEach [0, -30, 30, -60, 60];
    _best
};

// [lipASL, outward] call SPK_fnc_room: the room check of CLB-08 with the room-to-climb-over values: a
// crouching body fits on the top behind the lip, 1.0 m high, 0.8 m deep and 0.6 m wide.
SPK_fnc_room = {
    params ["_l", "_u"];
    private _in = _u vectorMultiply -1;
    private _side = [_u select 1, -(_u select 0), 0];
    private _ok = true;
    {
        private _o = _l vectorAdd (_side vectorMultiply _x);
        private _v = _o vectorAdd (_in vectorMultiply 0.3) vectorAdd [0, 0, 0.05];
        if (([_v, _v vectorAdd [0, 0, 1.0]] call SPK_fnc_ray) isNotEqualTo []) exitWith { _ok = false };
        {
            private _b = _o vectorAdd [0, 0, _x];
            if (([_b, _b vectorAdd (_in vectorMultiply 0.8)] call SPK_fnc_ray) isNotEqualTo []) exitWith { _ok = false };
        } forEach [0.3, 0.8];
        if (!_ok) exitWith {};
    } forEach [-0.3, 0, 0.3];
    _ok
};
