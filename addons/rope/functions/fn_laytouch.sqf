// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [touchedASL, arrival, solid, past, ignore] call agh_fnc_layTouch: the surface a hook touched, found again on the
// geometry LOD the trace reads, [posASL, normal, rays], or [[], [], rays]. The engine reports the touch on the
// surface the flight met, which may be another LOD's, up to 0.4 m off (docs/thrown-hook.md, "The edge finder"): of the
// surfaces facing the arrival from 0.5 m before the touched point to 1 m past it, the one nearest to it. At most 6
// rays, each from 0.05 m past the surface before.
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
    if ((_hit select 1) vectorDotProduct _a < 0 && { _at distance _p < _near }) then {
        _near = _at distance _p;
        _best = [_at, _hit select 1];
    };
    // Past the touched point every further surface lies further off.
    if ((_at vectorDiff _p) vectorDotProduct _a >= 0) exitWith {};
    _from = _at vectorAdd (_a vectorMultiply 0.05);
};
_best + [_rays]
