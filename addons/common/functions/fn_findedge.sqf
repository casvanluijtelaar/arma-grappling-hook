// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [touchedASL, arrival, originASL, ignore, touchedObject] call agh_fnc_findEdge, on the server: the edge check
// of a hook's landing (PR-04 step 1.3, ROPE-03). The hook touched a surface at touchedASL moving along arrival;
// its rope runs back toward originASL; ignore is the thrower, whom no ray hits; touchedObject, which may be left
// out, is the object the report names. Returns [found, reason, lipASL, facing, host], facing being the
// direction out over the drop in degrees.
//
// The touched surface is found again on the geometry LOD with a ray along arrival, from 0.5 m before the
// touched point to 1 m past it: of the surfaces on it that face the arrival and are not hidden inside a solid,
// the one nearest the touched point within 0.25 m of it, else the first past it. A face touched within 0.05 m
// above a top at its foot is that top. An arrival that goes into a gap in a face
// narrower than 0.1 m, such as a slit between a floor's edge and the parapet on it, met that face; and a level ledge
// narrower than the top depth with a face behind it is part of that face. On a top, the hook is dragged back
// across it toward the origin, up to the catch depth, and on to twice it for the top of a railing, parapet or
// sill. On a face, which may face up to 30 degrees below level, the
// finder looks up the face, out along it where it leans out, to where it ends, up to the catch height, judged to
// 0.05 m; the hook
// goes over it onto the first surface 0.05 m, 0.4 m or 1 m behind where it ended, and is dragged back
// out from there, down any step it comes to. agh_fnc_edgeWalk and agh_fnc_edgeJudge decide the lip
// (docs/thrown-hook.md).
#include "..\script_component.hpp"

params ["_p", "_a", "_origin", ["_ignore", objNull], ["_touchedObj", objNull]];
agh_edge_ignore = _ignore;
private _res = call {
    // The object the hook's report names is evidence only of what it touched: one that holds no edge is a miss
    // (ROPE-03 part 3), and no object it names makes a catch.
    if (!isNull _touchedObj && { !([_touchedObj] call agh_fnc_isEdgeHost) }) exitWith { [false, "host", [], 0, _touchedObj] };
    _a = vectorNormalized _a;
    // The engine reports the touch on the surface the hook's flight met, which may be another LOD than the
    // geometry LOD the server decides on: a shutter the geometry LOD leaves open, a rock's fire geometry 0.2 m to
    // 0.4 m out from its geometry, a wall flush with a ledge's front. The touched surface is found again on the
    // geometry LOD along the arrival, from 0.5 m before the touched point to 1 m past it: of the surfaces
    // facing the arrival and not hidden inside a solid, the one nearest the touched point within 0.25 m of it,
    // else the first past it, where the hook flies on to. A shallow arrival's ray can begin beyond, or inside,
    // a parapet or railing the hook came over, whose face is the ray's first surface, hence the nearest. A ray
    // gives one surface of each object, and one that begins inside a solid meets it where it begins, so it is
    // cast again from 0.05 m past each surface it meets.
    private _hits = [];
    private _start = _p vectorAdd (_a vectorMultiply -0.5);
    private _from = _start;
    private _to = _p vectorAdd _a;
    private _stop = false;
    for "_i" from 1 to 30 do {
        if (_stop) exitWith {};
        private _hi = [_from, _to] call agh_fnc_edgeRay;
        if (_hi isEqualTo []) exitWith {};
        private _c = _hi select 0;
        private _n0 = _hi select 1;
        // Hidden: just out from the surface lies inside a solid, such as a wall's face behind a ledge in front.
        if ((_n0 vectorDotProduct _a) < 0 && { ([_c vectorAdd (_n0 vectorMultiply 0.03), _c vectorAdd (_n0 vectorMultiply 0.02)] call agh_fnc_edgeRay) isEqualTo [] }) then {
            _hits pushBack _hi;
            // A surface facing the arrival at or past the touched point is nearer than any beyond it.
            _stop = ((_c vectorDiff _p) vectorDotProduct _a) >= -0.01;
        };
        _from = _c vectorAdd (_a vectorMultiply 0.05);
        if ((_from vectorDiff _p) vectorDotProduct _a >= 1) then { _stop = true };
    };
    private _near = _hits select { (((_x select 0) vectorDiff _p) vectorDotProduct _a) <= 0.25 };
    // The arrival can go into a gap in a face narrower than 0.1 m, such as the slit of 3 mm the geometry LOD leaves
    // between a balcony's floor and its parapet: that is no gap, and the hook touched the face (ROPE-03). Where the same
    // arrival 0.05 m higher and 0.05 m lower both meet a face there, the touch is on the nearer, at its own height. Over
    // a sill or a roof the higher one meets nothing, and the hook flies on.
    if (_near isEqualTo []) then {
        private _sides = [];
        {
            private _hi = [_start vectorAdd [0, 0, _x], _to vectorAdd [0, 0, _x]] call agh_fnc_edgeRay;
            if (_hi isEqualTo [] || { ((_hi select 1) vectorDotProduct _a) >= 0 } || { abs ((_hi select 1) select 2) >= 0.5 } || { (((_hi select 0) vectorDiff _p) vectorDotProduct _a) > 0.25 }) exitWith {};
            _sides pushBack [(_hi select 0) vectorAdd [0, 0, -_x], _hi select 1, _hi select 2, _hi select 3];
        } forEach [0.05, -0.05];
        if (count _sides == 2 && { ((_sides select 0) select 0) distance ((_sides select 1) select 0) < 0.1 }) then { _near = _sides };
    };
    if (_near isEqualTo []) then { _near = _hits select [0, 1] };
    private _h = [];
    private _best = 1e6;
    { if (((_x select 0) distance _p) < _best) then { _best = (_x select 0) distance _p; _h = _x } } forEach _near;
    if (_h isEqualTo []) exitWith { [false, "no surface", [], 0, objNull] };
    private _host = [_h select 3, _h select 2] select (isNull (_h select 3));
    if !([_host] call agh_fnc_isEdgeHost) exitWith { [false, "host", [], 0, _host] };
    _h params ["_hp", "_n"];
    private _nz = _n select 2;
    // A face touched within 0.05 m above a top at its foot, such as a wall just above the ledge in front of it:
    // the hook lies on that top, in the corner (ROPE-03).
    if (_nz < agh_edgeTopNormal && { _nz >= -0.5 }) then {
        private _fo = vectorNormalized [_n select 0, _n select 1, 0];
        private _fq = _hp vectorAdd (_fo vectorMultiply 0.05);
        private _ft = [_fq vectorAdd [0, 0, 0.01], _fq vectorAdd [0, 0, -0.05]] call agh_fnc_edgeRay;
        if (_ft isNotEqualTo [] && { ((_ft select 1) select 2) >= agh_edgeTopNormal }) then {
            _hp = _ft select 0;
            _n = _ft select 1;
            _nz = _n select 2;
            _a = _fo vectorMultiply -1;
        };
    };
    private _u = _origin vectorDiff _hp;
    _u set [2, 0];
    if (vectorMagnitude _u < 0.01) then { _u = [-(_a select 0), -(_a select 1), 0] };
    _u = vectorNormalized _u;
    if (_nz < -0.5) exitWith { [false, "underside", [], 0, objNull] };
    private _r = [];
    private _isFace = _nz < agh_edgeTopNormal;
    if (!_isFace) then {
        _r = [_hp, _u, agh_edgeCatchDepth, true, 0, true] call agh_fnc_edgeWalk;
        // Behind a railing, parapet or sill the hook is dragged on to twice the catch depth: level rays along the
        // walk, 0.35 m and 0.9 m above the floor, find what rises from it there; the floor up to it is followed
        // every 0.3 m, and the walk goes on from 0.25 m before it, taking only a lip that is its top.
        if (!(_r select 0) && { (_r select 1) isEqualTo "no lip within reach" }) then {
            private _z0 = _hp select 2;
            private _d = 1e6;
            {
                private _a0 = _hp vectorAdd (_u vectorMultiply (agh_edgeCatchDepth - 0.2)) vectorAdd [0, 0, _x];
                private _hr = [_a0, _a0 vectorAdd (_u vectorMultiply (agh_edgeCatchDepth + 0.25))] call agh_fnc_edgeRay;
                if (_hr isNotEqualTo [] && { abs (((_hr select 1) select 2)) < 0.5 }) then {
                    _d = _d min (((_hr select 0) vectorDiff _hp) vectorDotProduct _u);
                };
            } forEach [0.35, 0.9];
            if (_d > 2 * agh_edgeCatchDepth) exitWith {};
            private _floor = true;
            for "_s" from (agh_edgeCatchDepth - 0.2) to (_d - 0.25) step 0.3 do {
                private _q = _hp vectorAdd (_u vectorMultiply _s);
                private _hf = [[_q select 0, _q select 1, _z0 + 0.3], [_q select 0, _q select 1, _z0 - 0.15]] call agh_fnc_edgeRay;
                if (_hf isEqualTo [] || { ((_hf select 1) select 2) < agh_edgeTopNormal }) exitWith { _floor = false };
            };
            private _q2 = _hp vectorAdd (_u vectorMultiply (_d - 0.25));
            private _hf = [[_q2 select 0, _q2 select 1, _z0 + 0.3], [_q2 select 0, _q2 select 1, _z0 - 0.15]] call agh_fnc_edgeRay;
            if (!_floor || { _hf isEqualTo [] } || { ((_hf select 1) select 2) < agh_edgeTopNormal }) exitWith {};
            private _w = [_hf select 0, _u, 0, true, 0.6] call agh_fnc_edgeWalk;
            if (_w select 0) then { _r = _w };
        };
        // A level ledge narrower than the top depth is part of the face behind it (ROPE-03 part 2), such as the
        // centimetre of a balcony's floor in front of its parapet: a hook that finds no edge from it touched that face.
        if !(_r select 0) then {
            private _b0 = _hp vectorAdd (_u vectorMultiply 0.05) vectorAdd [0, 0, 0.05];
            private _hf = [_b0, _b0 vectorAdd (_u vectorMultiply -(0.05 + agh_edgeTopDepth))] call agh_fnc_edgeRay;
            if (_hf isEqualTo [] || { abs ((_hf select 1) select 2) >= 0.5 }) exitWith {};
            private _q = (_hf select 0) vectorAdd ((vectorNormalized [(_hf select 1) select 0, (_hf select 1) select 1, 0]) vectorMultiply agh_edgeTopDepth);
            private _t = [_q vectorAdd [0, 0, 0.05], _q vectorAdd [0, 0, -0.15]] call agh_fnc_edgeRay;
            if (_t isNotEqualTo [] && { ((_t select 1) select 2) >= agh_edgeTopNormal }) exitWith {};
            _isFace = true;
            _n = _hf select 1;
            _nz = _n select 2;
            _hp = [(_hf select 0) select 0, (_hf select 0) select 1, _hp select 2];
        };
    };
    if (_isFace) then {
        // A face or a slope: the rope's side is out from it.
        private _f = [_n select 0, _n select 1, 0];
        if (vectorMagnitude _f > 0.2) then { _u = vectorNormalized _f };
        // A face that faces down, up to 30 degrees below level, leans out as it rises: the scan follows it out,
        // by this much per metre up.
        private _lean = if (_nz < 0) then { -_nz / (sqrt (1 - _nz * _nz)) } else { 0 };
        // Up the face in steps of 0.1 m, rays from 0.5 m out to the top-depth setting behind it, until one goes
        // through: there the face has ended. The last ray is 0.05 m above the catch height, as heights against it are
        // judged to 0.05 m (ROPE-03).
        private _end = -1;
        private _max = agh_edgeCatchHeight + 0.05;
        for "_k" from 1 to (ceil (_max / 0.1 - 0.001)) do {
            private _up = (_k * 0.1) min _max;
            private _o = _hp vectorAdd (_u vectorMultiply (0.5 + _lean * _up)) vectorAdd [0, 0, _up];
            if (([_o, _o vectorAdd (_u vectorMultiply -(0.5 + agh_edgeTopDepth))] call agh_fnc_edgeRay) isEqualTo []) exitWith { _end = (_hp select 2) + _up };
        };
        // Behind where the face ended, each surface up to the catch height below is a place the hook may lie,
        // and it is dragged back out from the first one that holds.
        _r = [false, "no top within reach", [], objNull];
        if (_end >= 0) then {
            private _out = _lean * (_end - (_hp select 2));
            {
                private _q = _hp vectorAdd (_u vectorMultiply (_out - _x));
                // The face's end is found to the 0.1 m of the scan's steps, so the catch height below it is
                // reached to 0.1 m further.
                private _t = [[_q select 0, _q select 1, _end + 0.05], [_q select 0, _q select 1, _end - agh_edgeCatchHeight - 0.1], _u, _end] call agh_fnc_edgeDown;
                if (_t isNotEqualTo [] && { ((_t select 1) select 2) > 0 }) then {
                    // Back out past the face, and on down a top that rounds over to its lip, 1.2 m more
                    // (ROPE-03 part 1).
                    private _w = [_t select 0, _u, _x + 1.7, ((_t select 1) select 2) >= agh_edgeTopNormal, 0, true] call agh_fnc_edgeWalk;
                    if ((_w select 0) || { !(_r select 0) && { (_r select 1) == "no top within reach" } }) then { _r = _w };
                };
                if (_r select 0) exitWith {};
            } forEach [0.05, 0.4, 1.0];
        };
    };
    _r params ["_ok", "_why", "_lip", "_h2"];
    [_ok, _why, _lip, (((_u select 0) atan2 (_u select 1)) + 360) mod 360, _h2]
};
agh_edge_ignore = objNull;
_res
