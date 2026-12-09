// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [touchedASL, arrival, originASL, ignore] call agh_fnc_findEdge, on the server: the edge check of a hook's
// landing (PR-04 step 1.3, ROPE-03). The hook touched a surface at touchedASL moving along arrival; its rope
// runs back toward originASL; ignore is the thrower, whom no ray hits. Returns [found, reason, lipASL,
// facing, host], facing being the direction out over the drop in degrees.
//
// The touched surface is found again with a ray along arrival, 0.25 m either side of the touched point: of the
// surfaces on it that face the arrival, the one nearest the touched point. On a top, the hook is dragged back
// across it toward the origin, up to the catch depth, and on to twice it for the top of a railing, parapet or
// sill. On a face, which may face up to 30 degrees below level, the
// finder looks up the face, out along it where it leans out, to where it ends, up to the catch height; the hook
// goes over it onto the first surface 0.05 m, 0.4 m or 1 m behind where it ended, and is dragged back
// out from there. agh_fnc_edgeWalk and agh_fnc_edgeJudge decide the lip (docs/thrown-hook.md).
#include "..\script_component.hpp"

params ["_p", "_a", "_origin", ["_ignore", objNull]];
agh_edge_ignore = _ignore;
private _res = call {
    _a = vectorNormalized _a;
    // The surface nearest the touched point on the ray, of those facing the arrival: a shallow arrival's ray can
    // begin beyond, or inside, a parapet or railing the hook came over, whose face is the ray's first surface.
    // A ray gives one surface of each object, and one that begins inside a solid meets it where it begins, so it
    // is cast again from 0.05 m past each surface it meets.
    private _hits = [];
    private _from = _p vectorAdd (_a vectorMultiply -0.25);
    private _to = _p vectorAdd (_a vectorMultiply 0.25);
    for "_i" from 1 to 10 do {
        private _hi = [_from, _to] call agh_fnc_edgeRay;
        if (_hi isEqualTo []) exitWith {};
        _hits pushBack _hi;
        // A surface facing the arrival at or past the touched point is nearer than any beyond it.
        if (((_hi select 1) vectorDotProduct _a) < 0 && { ((_hi select 0) vectorDiff _p) vectorDotProduct _a >= -0.01 }) exitWith {};
        _from = (_hi select 0) vectorAdd (_a vectorMultiply 0.05);
        if ((_from vectorDiff _p) vectorDotProduct _a >= 0.25) exitWith {};
    };
    private _front = _hits select { ((_x select 1) vectorDotProduct _a) < 0 };
    if (_front isNotEqualTo []) then { _hits = _front };
    private _h = [];
    private _best = 1e6;
    { if (((_x select 0) distance _p) < _best) then { _best = (_x select 0) distance _p; _h = _x } } forEach _hits;
    if (_h isEqualTo []) exitWith { [false, "no surface", [], 0, objNull] };
    private _host = [_h select 3, _h select 2] select (isNull (_h select 3));
    if !([_host] call agh_fnc_isEdgeHost) exitWith { [false, "host", [], 0, _host] };
    _h params ["_hp", "_n"];
    private _nz = _n select 2;
    private _u = _origin vectorDiff _hp;
    _u set [2, 0];
    if (vectorMagnitude _u < 0.01) then { _u = [-(_a select 0), -(_a select 1), 0] };
    _u = vectorNormalized _u;
    if (_nz < -0.5) exitWith { [false, "underside", [], 0, objNull] };
    private _r = [];
    if (_nz >= agh_edgeTopNormal) then {
        _r = [_hp, _u, agh_edgeCatchDepth, true] call agh_fnc_edgeWalk;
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
    } else {
        // A face or a slope: the rope's side is out from it.
        private _f = [_n select 0, _n select 1, 0];
        if (vectorMagnitude _f > 0.2) then { _u = vectorNormalized _f };
        // A face that faces down, up to 30 degrees below level, leans out as it rises: the scan follows it out,
        // by this much per metre up.
        private _lean = if (_nz < 0) then { -_nz / (sqrt (1 - _nz * _nz)) } else { 0 };
        // Up the face in steps of 0.1 m, rays from 0.5 m out to the top-depth setting behind it, until one goes
        // through: there the face has ended.
        private _end = -1;
        for "_k" from 1 to (round (agh_edgeCatchHeight / 0.1)) do {
            private _o = _hp vectorAdd (_u vectorMultiply (0.5 + _lean * _k * 0.1)) vectorAdd [0, 0, _k * 0.1];
            if (([_o, _o vectorAdd (_u vectorMultiply -(0.5 + agh_edgeTopDepth))] call agh_fnc_edgeRay) isEqualTo []) exitWith { _end = (_hp select 2) + _k * 0.1 };
        };
        // Behind where the face ended, each surface up to the catch height below is a place the hook may lie,
        // and it is dragged back out from the first one that holds.
        _r = [false, "no top within reach", [], objNull];
        if (_end >= 0) then {
            private _out = _lean * (_end - (_hp select 2));
            {
                private _q = _hp vectorAdd (_u vectorMultiply (_out - _x));
                private _t = [[_q select 0, _q select 1, _end + 0.05], [_q select 0, _q select 1, _end - agh_edgeCatchHeight]] call agh_fnc_edgeRay;
                if (_t isNotEqualTo [] && { ((_t select 1) select 2) > 0 }) then {
                    // Back out past the face, and on down a top that rounds over to its lip, 1.2 m more
                    // (ROPE-03 part 1).
                    private _w = [_t select 0, _u, _x + 1.7, ((_t select 1) select 2) >= agh_edgeTopNormal] call agh_fnc_edgeWalk;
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
