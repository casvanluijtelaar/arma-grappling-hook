// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [touchedASL, arrival, solid, past, ignore] call agh_fnc_layTouch: the surface a hook touched, found again on the
// geometry LOD the trace reads, [posASL, normal, rays], or [[], [], rays]. The engine reports the touch on the
// surface the flight met, which may be another LOD's, up to 0.4 m off (docs/thrown-hook.md, "The edge finder"): of the
// surfaces facing the arrival from 0.5 m before the touched point to 1 m past it, the one nearest to it. At most 6
// rays, each from 0.05 m past the surface before, and up to three more for what ROPE-03 says of two touches: a hook on a top
// whose way there, 0.05 m higher, goes through a face came through a gap too narrow to be one, as the slit of 3 mm
// under a balcony's parapet, and touched that face, as did one on a ledge before a face narrower than the top depth;
// and a face touched within 0.05 m above a top at its foot is a touch on that top. A ray that begins in a solid meets a
// surface that is none right where it begins, which is not counted.
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_p", "_a", "_solid", "_past", "_ign"];
_a = vectorNormalized _a;
private _from = _p vectorAdd (_a vectorMultiply -0.5);
private _to = _p vectorAdd _a;
private _best = [[], []];
private _near = 1e6;
private _rays = 0;
private _hit = [];
while { _rays < 6 } do {
    LAY_RAY(_hit,_from,_to);
    _rays = _rays + 1;
    if (_hit isEqualTo []) exitWith {};
    private _at = _hit select 0;
    if (_at distance _from > 0.005 && { (_hit select 1) vectorDotProduct _a < 0 } && { _at distance _p < _near }) then {
        _near = _at distance _p;
        _best = [_at, _hit select 1];
    };
    // Past the touched point every further surface lies further off.
    if ((_at vectorDiff _p) vectorDotProduct _a >= 0) exitWith {};
    _from = _at vectorAdd (_a vectorMultiply 0.05);
};
_best params ["_at", "_n"];
if (_at isEqualTo []) exitWith { [[], [], _rays] };
_rays = _rays + 1;
if (_n select 2 >= agh_edgeTopNormal) then {
    private _on = [_a select 0, _a select 1, 0] vectorMultiply agh_edgeTopDepth;
    private _high = _at vectorAdd [0, 0, 0.05];
    _from = _high vectorDiff _a;
    LAY_RAY(_hit,_from,_high);
    if (_hit isEqualTo []) then {
        _to = _high vectorAdd _on;
        LAY_RAY(_hit,_high,_to);
        _rays = _rays + 1;
        if (_hit isEqualTo []) exitWith {};
        // The face behind the ledge: a hook on a ledge as deep as a top lies on that top.
        private _face = _hit;
        _from = (_face select 0) vectorDiff _on;
        _to = _from vectorAdd [0, 0, -0.1];
        LAY_RAY(_hit,_from,_to);
        _rays = _rays + 1;
        _hit = [_face, []] select (_hit isNotEqualTo []);
    };
    if (_hit isNotEqualTo [] && { abs ((_hit select 1) select 2) < 0.5 } && { (_hit select 1) vectorDotProduct _a < 0 }) then { _best = [_hit select 0, _hit select 1] };
} else {
    _from = (_at vectorDiff (_a vectorMultiply 0.02)) vectorAdd [0, 0, 0.01];
    _to = _from vectorAdd [0, 0, -0.06];
    LAY_RAY(_hit,_from,_to);
    if (_hit isNotEqualTo [] && { (_hit select 1) select 2 >= agh_edgeTopNormal }) then { _best = [_hit select 0, _hit select 1] };
};
_best + [_rays]
