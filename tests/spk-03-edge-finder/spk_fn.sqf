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
    if (!isNil "SPK_trace") then { SPK_trace pushBack [_a apply { round (_x * 100) / 100 }, _b apply { round (_x * 100) / 100 }, if (_ix isEqualTo []) then { "-" } else { [((_ix select 0) select 0) apply { round (_x * 100) / 100 }, round ((((_ix select 0) select 1) select 2) * 100) / 100, typeOf ((_ix select 0) select 2)] }] };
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

// [lipASL, u, floorOk] call SPK_fnc_judge: whether a lip, where a walk came off a surface, is an edge (ROPE-03,
// parts 1 to 3). floorOk is whether the hook came there across a level floor the top-depth setting deep before
// it rose onto a railing, parapet or sill. Returns [found, reason, host].
SPK_fnc_judge = {
    params ["_l", "_u", "_floorOk"];
    private _z = _l select 2;
    // Top: the lip's own top, level and the top-depth setting deep, or the floor the hook came from.
    private _b = _l vectorAdd (_u vectorMultiply -(SPK_cfg get "depth"));
    private _top = [_b vectorAdd [0, 0, 0.15], _b vectorAdd [0, 0, -0.15]] call SPK_fnc_ray;
    private _own = _top isNotEqualTo [] && { ((_top select 1) select 2) >= (SPK_cfg get "topN") };
    if (!_own && !_floorOk) exitWith { [false, "no top of the depth", objNull] };
    private _c = _l vectorAdd (_u vectorMultiply -0.03);
    private _hl = [_c vectorAdd [0, 0, 0.1], _c vectorAdd [0, 0, -0.3]] call SPK_fnc_ray;
    private _host = objNull;
    if (_hl isNotEqualTo []) then { _host = [_hl] call SPK_fnc_hostOf } else { if (_top isNotEqualTo []) then { _host = [_top] call SPK_fnc_hostOf } };
    if !([_host] call SPK_fnc_isHost) exitWith { [false, "host", _host] };
    // Drop: 1 m out from the lip, nothing within the drop setting below it.
    private _o = _l vectorAdd (_u vectorMultiply 1.0);
    if (([_o vectorAdd [0, 0, -0.05], _o vectorAdd [0, 0, -(SPK_cfg get "drop")]] call SPK_fnc_ray) isNotEqualTo []) exitWith {
        [false, "drop too short", _host]
    };
    // Open: the rope can come over the lip from its side; nothing stands in front of it at the hook's height.
    private _q = _l vectorAdd [0, 0, 0.12];
    if (([_q vectorAdd (_u vectorMultiply 1.0), _q vectorAdd (_u vectorMultiply -0.05)] call SPK_fnc_ray) isNotEqualTo []) exitWith {
        [false, "lip closed", _host]
    };
    [true, "edge", _host]
};

// [startASL, u, maxWalk, floorLevel] call SPK_fnc_walk: from a point on a surface, walks toward u (horizontal,
// toward the rope's side) the way a hook is dragged when the rope is pulled, and judges each place the surface
// falls away, until one is an edge or the walk has gone maxWalk. floorLevel is whether the start lies on a top
// as level as the top-normal setting. Returns [found, reason, lipASL, host].
SPK_fnc_walk = {
    params ["_t", "_u", "_max", "_floorLevel"];
    private _faceH = SPK_cfg get "faceH";
    private _drop = SPK_cfg get "drop";
    private _depth = SPK_cfg get "depth";
    private _topN = SPK_cfg get "topN";
    private _z = _t select 2;
    private _last = 0;
    // The level surface the hook has crossed: the longest run of level steps, and where the last one was. A
    // lip up to 0.6 m beyond a level run the top-depth setting long holds the hook: a rounded rock shoulder,
    // or a railing, parapet or sill the hook is dragged up onto.
    private _run = [0, 0.1] select _floorLevel;
    private _bestRun = _run;
    private _lastLevel = [-1, 0] select _floorLevel;
    private _res = [false, "no lip within reach", [], objNull];
    // Steps of 0.1 m. Each probe starts the catch height above the surface, so the hook is dragged up and over
    // what rises in its way (a railing, a parapet, a sill), and reaches the drop setting below it. The surface
    // falls away where nothing lies within the drop setting below, or where it falls more than 0.3 m in a step
    // (a face steeper than about 70 degrees); a fall that is not an edge is a step the hook is dragged down.
    // A railing or a sheet thinner than a step is found by a ray along the walk at the hook's height where the
    // surface seems to fall away; the hook is dragged up onto its top, and the lip is there.
    private _obst = [];
    private _obstS = -1;
    private _done = false;
    private _judged = 0;
    for "_s" from 0.1 to (_max + 0.05) step 0.1 do {
        if (_done) exitWith {};
        private _p = _t vectorAdd (_u vectorMultiply _s);
        private _h = [[_p select 0, _p select 1, _z + _faceH], [_p select 0, _p select 1, _z - _drop]] call SPK_fnc_ray;
        // A probe whose first surface faces down started inside something solid: the hook cannot be dragged there.
        if (_h isNotEqualTo [] && { ((_h select 1) select 2) < 0 }) exitWith {};
        private _hz = if (_h isEqualTo []) then { -1e6 } else { (_h select 0) select 2 };
        private _climbed = false;
        if (_hz < _z - 0.3) then {
            private _pl = _t vectorAdd (_u vectorMultiply _last);
            private _hb = [[_pl select 0, _pl select 1, _z + 0.1], [_p select 0, _p select 1, _z + 0.1] vectorAdd (_u vectorMultiply 0.05)] call SPK_fnc_ray;
            if (_hb isNotEqualTo [] && { abs (((_hb select 1) select 2)) < 0.5 }) then {
                private _c = (_hb select 0) vectorAdd (_u vectorMultiply 0.02);
                private _ht = [[_c select 0, _c select 1, _z + _faceH], [_c select 0, _c select 1, _z + 0.05]] call SPK_fnc_ray;
                private _top = if (_ht isEqualTo []) then { [] } else { _ht select 0 };
                private _pa = _pl vectorAdd [0, 0, (_top param [2, 0]) - (_pl select 2) + 0.1];
                if (_ht isNotEqualTo [] && { ([[_pa select 0, _pa select 1, (_top select 2) + 0.1], [_top select 0, _top select 1, (_top select 2) + 0.1] vectorAdd (_u vectorMultiply 0.1)] call SPK_fnc_ray) isEqualTo [] }) then {
                    _climbed = true;
                    _obst = _ht select 0; _obstS = _s;
                    _z = _obst select 2;
                };
            };
        };
        if (!_climbed && { _hz < _z - 0.3 } && { _judged < 3 }) then {
            private _l = [];
            if (_obstS >= 0 && { _s - _obstS < 0.15 }) then { _l = +_obst } else {
                // Refine where the surface ends, between the last probe on it and this one.
                private _lo = _last; private _hi = _s;
                for "_i" from 1 to 3 do {
                    private _m = (_lo + _hi) / 2;
                    private _pm = _t vectorAdd (_u vectorMultiply _m);
                    private _hm = [[_pm select 0, _pm select 1, _z + 0.15], [_pm select 0, _pm select 1, _z - 0.3]] call SPK_fnc_ray;
                    if (_hm isEqualTo []) then { _hi = _m } else { _lo = _m };
                };
                _l = _t vectorAdd (_u vectorMultiply _lo);
                _l set [2, _z];
            };
            _judged = _judged + 1;
            private _j = [_l, _u, _bestRun >= _depth && { _lastLevel >= 0 } && { _s - _lastLevel <= 0.6 }] call SPK_fnc_judge;
            _res = [_j select 0, _j select 1, [[], _l] select (_j select 0), _j select 2];
        };
        if (!_climbed) then {
            if ((_res select 0) || { _h isEqualTo [] } || { (_res select 1) in ["host", "lip closed"] }) then { _done = true } else {
                if (((_h select 1) select 2) >= _topN && { abs (_hz - _z) <= 0.15 }) then {
                    _run = _run + 0.1; _bestRun = _bestRun max _run; _lastLevel = _s;
                } else { _run = 0 };
                _z = _hz;
            };
        };
        _last = _s;
    };
    _res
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
    private _topN = SPK_cfg get "topN";
    private _u = _origin vectorDiff _hp;
    _u set [2, 0];
    if (vectorMagnitude _u < 0.01) then { _u = [-(_a select 0), -(_a select 1), 0] };
    _u = vectorNormalized _u;
    if (_nz < -0.5) exitWith { [false, "underside", [], _u, objNull] };
    private _res = [];
    if (_nz >= _topN) then {
        // A top: the hook is dragged back across it toward the thrower, up to the catch depth.
        _res = [_hp, _u, SPK_cfg get "drag", true] call SPK_fnc_walk;
    } else {
        // A face or a slope: the rope's side is out from it, and the hook holds only on a surface up to the
        // catch height above, just behind the touched point.
        private _f = [_n select 0, _n select 1, 0];
        if (vectorMagnitude _f > 0.2) then { _u = vectorNormalized _f };
        // Up the face in steps of 0.1 m, rays from 0.5 m out to the top-depth setting behind it, until one goes
        // through: there the face has ended, and the top is just below.
        private _depth = SPK_cfg get "depth";
        private _end = -1;
        for "_k" from 1 to (round ((SPK_cfg get "faceH") / 0.1)) do {
            private _o = _hp vectorAdd (_u vectorMultiply 0.5) vectorAdd [0, 0, _k * 0.1];
            if (([_o, _o vectorAdd (_u vectorMultiply -(0.6 + _depth))] call SPK_fnc_ray) isEqualTo []) exitWith { _end = (_hp select 2) + _k * 0.1 };
        };
        // The hook goes over where the face ended and lands behind it: down from there, 0.05 m to 1 m behind the
        // face, each surface up to the catch height below is a place it may lie, and it is dragged back out
        // from the first one that holds.
        _res = [false, "no top within reach", [], objNull];
        if (_end >= 0) then {
            {
                private _q = _hp vectorAdd (_u vectorMultiply -_x);
                private _t = [[_q select 0, _q select 1, _end + 0.05], [_q select 0, _q select 1, _end - (SPK_cfg get "faceH")]] call SPK_fnc_ray;
                if (_t isNotEqualTo [] && { ((_t select 1) select 2) > 0 }) then {
                    private _r = [_t select 0, _u, _x + 0.5, ((_t select 1) select 2) >= _topN] call SPK_fnc_walk;
                    if ((_r select 0) || { !(_res select 0) && { (_res select 1) == "no top within reach" } }) then { _res = _r };
                };
                if (_res select 0) exitWith {};
            } forEach [0.05, 0.4, 1.0];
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
    private _h = [_f vectorAdd [0, 0, 0.2], _f vectorAdd [0, 0, -0.5]] call SPK_fnc_ray;
    if (_h isEqualTo []) exitWith { [false, "no top", [], [], objNull] };
    private _level = ((_h select 1) select 2) >= (SPK_cfg get "topN");
    private _best = [false, "no lip within reach", [], [], objNull];
    {
        private _d = _facing + _x;
        private _u = [sin _d, cos _d, 0];
        private _r = [_h select 0, _u, 1.5, _level] call SPK_fnc_walk;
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
